class FeatureFlag < ApplicationRecord
  belongs_to :project
  has_many :environment_feature_flags, dependent: :destroy

  validates :key, presence: true, uniqueness: { scope: :project_id }
end
