module AuthLayout
  extend ActiveSupport::Concern

  included do
    layout "auth"
  end
end
