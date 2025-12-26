FactoryBot.define do
  factory :project do
    association :account
    name { "Project Name" }
    sequence(:key) { |n| "project_key_#{n}" }
  end
end
