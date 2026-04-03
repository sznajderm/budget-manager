FactoryBot.define do
  factory :transaction do
    description { "MyString" }
    amount { "9.99" }
    date { "2026-04-03" }
    transaction_type { 1 }
    budget { nil }
    category { nil }
  end
end
