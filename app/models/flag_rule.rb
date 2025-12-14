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

  def matches?(context)
    candidate = context[rule_type.to_sym]
    return false if candidate.blank?
  
    case operator
    when "equals"
      candidate.to_s == value
    when "contains"
      candidate.to_s.include?(value)
    else
      false
    end
  end
end
