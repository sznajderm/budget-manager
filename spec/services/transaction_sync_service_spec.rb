require "rails_helper"

RSpec.describe TransactionSyncService do
  let(:user) { create(:user) }
  let(:budget) { create(:budget, user: user) }
  let(:bank_connection) { create(:bank_connection, user: user, budget: budget) }

  let(:tink_client) { instance_double(TinkClient) }

  before do
    allow(TinkClient).to receive(:new).and_return(tink_client)
  end

  def tink_transaction(id:, amount:, scale: 2, description: "Test payment", date: "2026-03-15")
    {
      "id" => id,
      "accountId" => bank_connection.account_id,
      "amount" => {
        "currencyCode" => "PLN",
        "value" => {
          "unscaledValue" => amount.to_s,
          "scale" => scale.to_s
        }
      },
      "dates" => { "booked" => date },
      "descriptions" => {
        "display" => description,
        "original" => description
      },
      "status" => "BOOKED"
    }
  end

  describe "#sync" do
    it "imports new transactions from Tink" do
      allow(tink_client).to receive(:fetch_all_transactions).and_return([
        tink_transaction(id: "t1", amount: -15000, description: "Groceries"),
        tink_transaction(id: "t2", amount: 850000, description: "Salary")
      ])

      service = described_class.new(bank_connection)
      count = service.sync

      expect(count).to eq(2)
      expect(budget.transactions.count).to eq(2)

      expense = budget.transactions.find_by(external_id: "t1")
      expect(expense.description).to eq("Groceries")
      expect(expense.amount).to eq(150.00)
      expect(expense.transaction_type).to eq("expense")

      income = budget.transactions.find_by(external_id: "t2")
      expect(income.description).to eq("Salary")
      expect(income.amount).to eq(8500.00)
      expect(income.transaction_type).to eq("income")
    end

    it "skips duplicate transactions based on external_id" do
      create(:transaction, budget: budget, external_id: "t1", category: create(:category, user: user))

      allow(tink_client).to receive(:fetch_all_transactions).and_return([
        tink_transaction(id: "t1", amount: -15000),
        tink_transaction(id: "t2", amount: -5000)
      ])

      service = described_class.new(bank_connection)
      count = service.sync

      expect(count).to eq(1)
      expect(budget.transactions.count).to eq(2)
    end

    it "assigns 'Uncategorized' category to imported transactions" do
      allow(tink_client).to receive(:fetch_all_transactions).and_return([
        tink_transaction(id: "t1", amount: -5000)
      ])

      service = described_class.new(bank_connection)
      service.sync

      transaction = budget.transactions.find_by(external_id: "t1")
      expect(transaction.category.name).to eq("Uncategorized")
    end

    it "updates last_synced_at on the bank connection" do
      allow(tink_client).to receive(:fetch_all_transactions).and_return([])

      service = described_class.new(bank_connection)
      service.sync

      expect(bank_connection.reload.last_synced_at).to be_within(2.seconds).of(Time.current)
    end

    it "uses last sync date for subsequent syncs" do
      bank_connection.update!(last_synced_at: 2.days.ago)

      allow(tink_client).to receive(:fetch_all_transactions)
        .with(
          bank_connection.access_token_ciphertext,
          account_id: bank_connection.account_id,
          booked_date_gte: 2.days.ago.to_date.to_s
        )
        .and_return([])

      service = described_class.new(bank_connection)
      service.sync

      expect(tink_client).to have_received(:fetch_all_transactions)
    end

    it "uses 90 days lookback for first sync" do
      bank_connection.update!(last_synced_at: nil)

      allow(tink_client).to receive(:fetch_all_transactions)
        .with(
          bank_connection.access_token_ciphertext,
          account_id: bank_connection.account_id,
          booked_date_gte: 90.days.ago.to_date.to_s
        )
        .and_return([])

      service = described_class.new(bank_connection)
      service.sync

      expect(tink_client).to have_received(:fetch_all_transactions)
    end

    it "falls back to original description when display is missing" do
      txn = tink_transaction(id: "t1", amount: -1000)
      txn["descriptions"].delete("display")

      allow(tink_client).to receive(:fetch_all_transactions).and_return([txn])

      service = described_class.new(bank_connection)
      service.sync

      expect(budget.transactions.find_by(external_id: "t1").description).to eq("Test payment")
    end
  end
end
