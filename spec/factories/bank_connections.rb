FactoryBot.define do
  factory :bank_connection do
    user
    budget
    provider { "tink" }
    status { "active" }
    bank_name { "Alior Bank" }
    account_id { "test-account-123" }
    access_token_ciphertext { "test-access-token" }
    token_expires_at { 2.hours.from_now }
    tink_credentials_id { "test-credentials-123" }

    trait :expired do
      token_expires_at { 1.hour.ago }
    end

    trait :pending do
      status { "pending" }
    end
  end
end
