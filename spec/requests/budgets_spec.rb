require "rails_helper"

RSpec.describe "Budgets", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /budgets" do
    it "returns a successful response" do
      get budgets_path
      expect(response).to have_http_status(:success)
    end

    it "displays user's budgets" do
      create(:budget, user: user, name: "My Account")
      get budgets_path
      expect(response.body).to include("My Account")
    end
  end

  describe "GET /budgets/:id" do
    it "returns a successful response" do
      budget = create(:budget, user: user)
      get budget_path(budget)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /budgets/new" do
    it "returns a successful response" do
      get new_budget_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /budgets" do
    it "creates a new budget" do
      expect {
        post budgets_path, params: { budget: { name: "Savings", description: "My savings" } }
      }.to change(Budget, :count).by(1)
      expect(response).to redirect_to(budget_path(Budget.last))
    end

    it "renders new on invalid params" do
      post budgets_path, params: { budget: { name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /budgets/:id" do
    let(:budget) { create(:budget, user: user) }

    it "updates the budget" do
      patch budget_path(budget), params: { budget: { name: "Updated" } }
      expect(budget.reload.name).to eq("Updated")
      expect(response).to redirect_to(budget_path(budget))
    end
  end

  describe "DELETE /budgets/:id" do
    it "deletes the budget and its transactions" do
      budget = create(:budget, user: user)
      category = user.categories.first
      budget.transactions.create!(
        description: "Test", amount: 100, transaction_type: :income,
        date: Date.current, category: category
      )
      expect {
        delete budget_path(budget)
      }.to change(Budget, :count).by(-1)
        .and change(Transaction, :count).by(-1)
      expect(response).to redirect_to(budgets_path)
    end
  end

  describe "authorization" do
    it "does not allow access to another user's budget" do
      other_user = create(:user)
      other_budget = create(:budget, user: other_user)
      get budget_path(other_budget)
      expect(response).to redirect_to(budgets_path)
    end
  end
end
