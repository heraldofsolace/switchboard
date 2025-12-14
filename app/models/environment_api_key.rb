class EnvironmentApiKey < ApplicationRecord
  belongs_to :environment
  has_secure_token :token
end
