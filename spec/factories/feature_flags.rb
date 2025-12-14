FactoryBot.define do
  factory :feature_flag do
    project { nil }
    key { "MyString" }
    description { "MyText" }
    archived_at { "2025-12-14 18:35:57" }
  end
end
