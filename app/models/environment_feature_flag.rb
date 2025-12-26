class EnvironmentFeatureFlag < ApplicationRecord
  belongs_to :environment
  belongs_to :feature_flag

  belongs_to :updated_by, class_name: "User"

  has_many :flag_rules, dependent: :destroy
  has_many :flag_audit_events, dependent: :destroy

  validates :enabled, inclusion: { in: [ true, false ] }
  validates :rollout,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: 100
            }
  validates :feature_flag_id, uniqueness: { scope: :environment_id }

  def fully_enabled?
    enabled && rollout == 100
  end
end
