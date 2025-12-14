FactoryBot.define do
  factory :environment_feature_flag do
    environment { nil }
    feature_flag { nil }
    enabled { false }
    rollout { 1 }
    updated_by_id { "" }
  end
end
