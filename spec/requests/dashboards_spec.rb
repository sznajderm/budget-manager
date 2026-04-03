require "rails_helper"

RSpec.describe "Dashboard", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /" do
    it "returns a successful response" do
      get root_path
      expect(response).to have_http_status(:success)
    end

    it "displays total balance across all budgets" do
      budget = create(:budget, user: user)
      category = user.categories.first
      create(:transaction, :income, budget: budget, category: category, amount: 5000)
      create(:transaction, :expense, budget: budget, category: category, amount: 2000)

      get root_path
      expect(response.body).to include("3,000.00")
    end

    it "displays per-budget balances" do
      budget1 = create(:budget, user: user, name: "Personal")
      budget2 = create(:budget, user: user, name: "Business")
      category = user.categories.first

      create(:transaction, :income, budget: budget1, category: category, amount: 1000)
      create(:transaction, :income, budget: budget2, category: category, amount: 2000)

      get root_path
      expect(response.body).to include("Personal")
      expect(response.body).to include("Business")
    end
  end
end
