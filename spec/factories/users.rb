FactoryBot.define do
  factory :user do
    association :account
    email { Faker::Internet.email }
    password { "password" }
  end
end
