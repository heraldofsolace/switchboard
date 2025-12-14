FactoryBot.define do
  factory :environment do
    project { nil }
    name { "MyString" }
    key { "MyString" }
    protected { false }
  end
end
