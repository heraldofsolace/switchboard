FactoryBot.define do
  factory :flag_rule do
    environment_feature_flag { nil }
    rule_type { "MyString" }
    operator { "MyString" }
    value { "MyString" }
    priority { 1 }
  end
end
