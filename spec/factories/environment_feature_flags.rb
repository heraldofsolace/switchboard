FactoryBot.define do
  factory :environment_feature_flag do
    association :environment
    association :feature_flag
    association :updated_by, factory: :user
    enabled { false }
    rollout { 0 }
  end
end
