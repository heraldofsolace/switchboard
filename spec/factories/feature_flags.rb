FactoryBot.define do
  factory :feature_flag do
    project { nil }
    key { "MyString" }
    description { "MyText" }
    archived_at { nil }
  end
end
