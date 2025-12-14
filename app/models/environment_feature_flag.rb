class EnvironmentFeatureFlag < ApplicationRecord
  belongs_to :environment
  belongs_to :feature_flag

  has_many :flag_rules, dependent: :destroy
  has_many :flag_audit_events, dependent: :destroy
end
