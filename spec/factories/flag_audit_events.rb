FactoryBot.define do
  factory :flag_audit_event do
    association :environment_feature_flag
    association :actor, factory: :user
    action { :updated }
    before_state { {} }
    after_state { {} }
  end
end
