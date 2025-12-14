class FlagRule < ApplicationRecord
  belongs_to :environment_feature_flag

  enum :rule_type, {
    user_id: "user_id",
    email: "email",
    domain: "domain"
  }
end
