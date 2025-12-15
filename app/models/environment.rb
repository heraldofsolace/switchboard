class Environment < ApplicationRecord
  belongs_to :project
  has_many :environment_feature_flags, dependent: :restrict_with_error
  has_many :environment_api_keys, dependent: :destroy


  validates :name, presence: true
  validates :key,
            presence: true,
            format: { with: /\A[a-z0-9_]+\z/ },
            uniqueness: { scope: :project_id }

  scope :protected_envs, -> { where(protected: true) }
  scope :active, -> { where(archived_at: nil) }

  def archived?
    archived_at.present?
  end

  def archive!
    update!(archived_at: Time.current)
  end
end
