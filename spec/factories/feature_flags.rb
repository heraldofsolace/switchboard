FactoryBot.define do
  factory :feature_flag do
    association :project
    sequence(:key) { |n| "flag_key_#{n}" }
    description { "MyText" }
    archived_at { nil }
  end
end
