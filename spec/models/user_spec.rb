require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:categories).dependent(:destroy) }
    it { is_expected.to have_many(:budgets).dependent(:destroy) }
  end

  describe "after_create callback" do
    it "seeds default categories on creation" do
      user = create(:user)
      expect(user.categories.count).to eq(30)
    end
  end
end
