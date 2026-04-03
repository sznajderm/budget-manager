require "rails_helper"

RSpec.describe "Imports", type: :request do
  let(:user) { create(:user) }
  let(:budget) { create(:budget, user: user) }

  before { sign_in user }

  describe "GET /budgets/:budget_id/imports/new" do
    it "returns a successful response" do
      get new_budget_import_path(budget)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /budgets/:budget_id/imports" do
    context "with confirm step" do
      it "imports transactions from stored CSV data" do
        post budget_imports_path(budget), params: {
          csv_data: "date,description,amount,type,category\n2026-04-01,Salary,8500.00,income,Salary",
          confirm: "true"
        }

        expect(budget.transactions.count).to eq(1)
        expect(response).to redirect_to(budget_path(budget))
        follow_redirect!
        expect(response.body).to include("Successfully imported 1 transactions")
      end
    end
  end
end
