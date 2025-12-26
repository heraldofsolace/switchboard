FactoryBot.define do
  factory :account do
    name { "MyString" }
    sequence(:slug) { |n| "account_slug_#{n}" }
  end
end
