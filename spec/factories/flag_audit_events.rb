FactoryBot.define do
  factory :flag_audit_event do
    environment_feature_flag { nil }
    actor_id { "" }
    action { "MyString" }
    before_state { "" }
    after_state { "" }
  end
end
