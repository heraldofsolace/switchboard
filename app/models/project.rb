class Project < ApplicationRecord
  belongs_to :account
  has_many :environments, dependent: :destroy
  has_many :feature_flags, dependent: :destroy
end
