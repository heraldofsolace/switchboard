FactoryBot.define do
  factory :environment_api_key do
    environment { nil }
    token { "MyString" }
    revoked_at { "2025-12-14 18:36:00" }
    last_used_at { "2025-12-14 18:36:00" }
  end
end
