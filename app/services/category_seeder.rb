class CategorySeeder
  DEFAULT_CATEGORIES = [
    "Salary", "Freelance/Contract", "Investment Income", "Rental Income",
    "Refunds", "Gifts Received",
    "Rent/Mortgage", "Electricity", "Water", "Gas/Heating",
    "Internet & Phone", "Home Maintenance",
    "Groceries", "Dining Out", "Coffee & Snacks", "Clothing",
    "Fuel", "Public Transport", "Car Maintenance", "Parking & Tolls",
    "Healthcare", "Pharmacy", "Fitness & Sports",
    "Entertainment", "Subscriptions", "Education", "Travel & Vacation",
    "Gifts & Donations",
    "Insurance", "Taxes & Fees"
  ].freeze

  def self.call(user)
    existing = user.categories.pluck(:name)
    new_categories = DEFAULT_CATEGORIES - existing

    new_categories.each do |name|
      user.categories.create!(name: name)
    end
  end
end
