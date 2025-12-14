class EnvironmentApiKey < ApplicationRecord
  belongs_to :environment
  has_secure_token :token

  scope :active, -> { where(revoked_at: nil) }

  def revoked?
    revoked_at.present?
  end
end
