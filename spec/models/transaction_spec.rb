require "rails_helper"

RSpec.describe Transaction, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:budget) }
    it { is_expected.to belong_to(:category) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:amount) }
    it { is_expected.to validate_numericality_of(:amount).is_greater_than(0) }
    it { is_expected.to validate_presence_of(:date) }
    it { is_expected.to validate_presence_of(:transaction_type) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:transaction_type).with_values(income: 0, expense: 1) }
  end

  describe "scopes" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    describe ".by_category" do
      it "filters by category" do
        t1 = create(:transaction, budget: budget, category: category)
        other_category = create(:category, user: user, name: "Other")
        t2 = create(:transaction, budget: budget, category: other_category)
        expect(Transaction.by_category(category.id)).to contain_exactly(t1)
      end

      it "returns all when category_id is blank" do
        t1 = create(:transaction, budget: budget, category: category)
        expect(Transaction.by_category(nil)).to include(t1)
      end
    end

    describe ".by_type" do
      it "filters by transaction type" do
        t_income = create(:transaction, :income, budget: budget, category: category)
        t_expense = create(:transaction, :expense, budget: budget, category: category)
        expect(Transaction.by_type("income")).to contain_exactly(t_income)
      end

      it "returns all when type is blank" do
        t1 = create(:transaction, budget: budget, category: category)
        expect(Transaction.by_type(nil)).to include(t1)
      end
    end

    describe ".by_date_range" do
      it "filters by date range" do
        t1 = create(:transaction, budget: budget, category: category, date: Date.new(2026, 4, 1))
        t2 = create(:transaction, budget: budget, category: category, date: Date.new(2026, 5, 1))
        result = Transaction.by_date_range(Date.new(2026, 3, 1), Date.new(2026, 4, 30))
        expect(result).to contain_exactly(t1)
      end
    end
  end
end
