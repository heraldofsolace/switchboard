class FlagRule < ApplicationRecord
  belongs_to :environment_feature_flag

  enum :rule_type, {
    user_id: "user_id",
    email:   "email",
    domain:  "domain"
  }, validate: true

  enum :operator, {
    equals:   "equals",
    contains: "contains"
  }, validate: true

  validates :value, presence: true
  validates :priority,
            numericality: { only_integer: true }

  default_scope { order(priority: :asc) }
end
