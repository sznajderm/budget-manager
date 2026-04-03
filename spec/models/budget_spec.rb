require "rails_helper"

RSpec.describe Budget, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:transactions).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
  end

  describe "#balance" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    it "returns 0 when no transactions exist" do
      expect(budget.balance).to eq(0)
    end

    it "computes balance from income and expense transactions" do
      budget.transactions.create!(
        description: "Salary", amount: 5000, transaction_type: :income,
        date: Date.current, category: category
      )
      budget.transactions.create!(
        description: "Rent", amount: 2000, transaction_type: :expense,
        date: Date.current, category: category
      )
      expect(budget.balance).to eq(3000)
    end
  end

  describe "#total_income" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    it "sums all income transactions" do
      budget.transactions.create!(
        description: "Salary", amount: 5000, transaction_type: :income,
        date: Date.current, category: category
      )
      budget.transactions.create!(
        description: "Freelance", amount: 1000, transaction_type: :income,
        date: Date.current, category: category
      )
      expect(budget.total_income).to eq(6000)
    end
  end

  describe "#total_expenses" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    it "sums all expense transactions" do
      budget.transactions.create!(
        description: "Rent", amount: 2000, transaction_type: :expense,
        date: Date.current, category: category
      )
      budget.transactions.create!(
        description: "Food", amount: 500, transaction_type: :expense,
        date: Date.current, category: category
      )
      expect(budget.total_expenses).to eq(2500)
    end
  end
end
