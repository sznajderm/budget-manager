require "rails_helper"

RSpec.describe "Categories", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /categories" do
    it "returns a successful response" do
      get categories_path
      expect(response).to have_http_status(:success)
    end

    it "displays user's categories" do
      get categories_path
      expect(response.body).to include("Salary")
    end
  end

  describe "GET /categories/new" do
    it "returns a successful response" do
      get new_category_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /categories" do
    it "creates a new category" do
      expect {
        post categories_path, params: { category: { name: "Custom Category" } }
      }.to change(Category, :count).by(1)
      expect(response).to redirect_to(categories_path)
    end

    it "renders new on invalid params" do
      post categories_path, params: { category: { name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "rejects duplicate names for the same user" do
      post categories_path, params: { category: { name: "Salary" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /categories/:id" do
    it "updates the category" do
      category = user.categories.find_by(name: "Salary")
      patch category_path(category), params: { category: { name: "Monthly Salary" } }
      expect(category.reload.name).to eq("Monthly Salary")
      expect(response).to redirect_to(categories_path)
    end
  end

  describe "DELETE /categories/:id" do
    context "when category has no transactions" do
      it "deletes the category" do
        category = user.categories.find_by(name: "Salary")
        expect {
          delete category_path(category)
        }.to change(Category, :count).by(-1)
      end
    end

    context "when category has transactions" do
      it "reassigns transactions to the specified category and deletes" do
        budget = create(:budget, user: user)
        old_category = user.categories.find_by(name: "Salary")
        new_category = user.categories.find_by(name: "Groceries")
        transaction = create(:transaction, budget: budget, category: old_category)

        expect {
          delete category_path(old_category), params: { reassign_to: new_category.id }
        }.to change(Category, :count).by(-1)

        expect(transaction.reload.category).to eq(new_category)
      end

      it "does not delete if no reassignment target provided" do
        budget = create(:budget, user: user)
        category = user.categories.find_by(name: "Salary")
        create(:transaction, budget: budget, category: category)

        expect {
          delete category_path(category)
        }.not_to change(Category, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
