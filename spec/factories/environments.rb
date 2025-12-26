FactoryBot.define do
  factory :environment do
    association :project
    name { "MyString" }
    sequence(:key) { |n| "env_key_#{n}" }
    protected { false }
  end
end
