require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:categories).dependent(:destroy) }
    it "has many budgets with dependent destroy (Budget model created in Task 3)" do
      pending "Budget model not yet created"
      is_expected.to have_many(:budgets).dependent(:destroy)
    end
  end

  describe "after_create callback" do
    it "seeds default categories on creation" do
      user = create(:user)
      expect(user.categories.count).to eq(30)
    end
  end
end
