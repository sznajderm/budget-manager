require "rails_helper"

RSpec.describe "Transactions", type: :request do
  let(:user) { create(:user) }
  let(:budget) { create(:budget, user: user) }
  let(:category) { user.categories.first }

  before { sign_in user }

  describe "GET /budgets/:budget_id/transactions/new" do
    it "returns a successful response" do
      get new_budget_transaction_path(budget)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /budgets/:budget_id/transactions" do
    let(:valid_params) do
      {
        transaction: {
          description: "Groceries",
          amount: 150.50,
          transaction_type: "expense",
          date: "2026-04-01",
          category_id: category.id
        }
      }
    end

    it "creates a new transaction" do
      expect {
        post budget_transactions_path(budget), params: valid_params
      }.to change(Transaction, :count).by(1)
      expect(response).to redirect_to(budget_path(budget))
    end

    it "renders new on invalid params" do
      post budget_transactions_path(budget), params: { transaction: { description: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /budgets/:budget_id/transactions/:id/edit" do
    it "returns a successful response" do
      transaction = create(:transaction, budget: budget, category: category)
      get edit_budget_transaction_path(budget, transaction)
      expect(response).to have_http_status(:success)
    end
  end

  describe "PATCH /budgets/:budget_id/transactions/:id" do
    let(:transaction) { create(:transaction, budget: budget, category: category) }

    it "updates the transaction" do
      patch budget_transaction_path(budget, transaction),
            params: { transaction: { description: "Updated" } }
      expect(transaction.reload.description).to eq("Updated")
      expect(response).to redirect_to(budget_path(budget))
    end
  end

  describe "DELETE /budgets/:budget_id/transactions/:id" do
    it "deletes the transaction" do
      transaction = create(:transaction, budget: budget, category: category)
      expect {
        delete budget_transaction_path(budget, transaction)
      }.to change(Transaction, :count).by(-1)
      expect(response).to redirect_to(budget_path(budget))
    end
  end
end
