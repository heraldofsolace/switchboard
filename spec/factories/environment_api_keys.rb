FactoryBot.define do
  factory :environment_api_key do
    environment { nil }
    token { "MyString" }
    revoked_at { nil }
    last_used_at { nil }
  end
end
