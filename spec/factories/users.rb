FactoryBot.define do
  factory :user do
    account { nil }
    email { Faker::Internet.email }
    password { "password" }
  end
end
