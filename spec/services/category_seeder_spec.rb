require "rails_helper"

RSpec.describe CategorySeeder do
  describe ".call" do
    let(:user) do
      User.skip_callback(:create, :after, :seed_default_categories)
      user = create(:user)
      User.set_callback(:create, :after, :seed_default_categories)
      user
    end

    it "creates 30 default categories for the user" do
      expect { CategorySeeder.call(user) }.to change { user.categories.count }.by(30)
    end

    it "creates expected category names" do
      CategorySeeder.call(user)
      expect(user.categories.pluck(:name)).to include(
        "Salary", "Groceries", "Rent/Mortgage", "Entertainment", "Insurance"
      )
    end

    it "does not create duplicates when called twice" do
      CategorySeeder.call(user)
      expect { CategorySeeder.call(user) }.not_to change { user.categories.count }
    end
  end
end
