FactoryBot.define do
  factory :transaction do
    sequence(:description) { |n| "Transaction #{n}" }
    amount { 100.00 }
    transaction_type { :expense }
    date { Date.current }
    budget
    category

    trait :income do
      transaction_type { :income }
      description { "Income transaction" }
    end

    trait :expense do
      transaction_type { :expense }
      description { "Expense transaction" }
    end
  end
end
