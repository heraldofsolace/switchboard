# frozen_string_literal: true

class Users::PasswordsController < Devise::PasswordsController
  include AuthLayout
end
