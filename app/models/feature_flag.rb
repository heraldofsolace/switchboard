class FeatureFlag < ApplicationRecord
  belongs_to :project
  has_many :environment_feature_flags, dependent: :destroy

  validates :key,
            presence: true,
            format: { with: /\A[a-z0-9_]+\z/ },
            uniqueness: { scope: :project_id }

  scope :active, -> { where(archived_at: nil) }

  def archived?
    archived_at.present?
  end
end
