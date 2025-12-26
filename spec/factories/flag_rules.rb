FactoryBot.define do
  factory :flag_rule do
    association :environment_feature_flag
    rule_type { :user_id }
    operator { :equals }
    value { "123" }
    priority { 0 }
  end
end
