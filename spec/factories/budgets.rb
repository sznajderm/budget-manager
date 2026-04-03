FactoryBot.define do
  factory :budget do
    sequence(:name) { |n| "Budget #{n}" }
    description { "Test budget" }
    user
  end
end
