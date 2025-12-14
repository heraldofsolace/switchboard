class Project < ApplicationRecord
  belongs_to :account
  has_many :environments, dependent: :destroy
  has_many :feature_flags, dependent: :destroy

  validates :name, presence: true
  validates :key,
            presence: true,
            format: { with: /\A[a-z0-9_]+\z/ },
            uniqueness: { scope: :account_id }
end
