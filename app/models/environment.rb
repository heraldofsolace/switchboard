class Environment < ApplicationRecord
  belongs_to :project
  has_many :environment_feature_flags, dependent: :destroy
  has_many :environment_api_keys, dependent: :destroy
end
