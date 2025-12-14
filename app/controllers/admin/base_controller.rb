# app/controllers/admin/base_controller.rb
module Admin
  class BaseController < ApplicationController
    layout "admin"
    before_action :authenticate_user!
    before_action :set_account

    private

    def set_account
      @current_account = current_user.account
    end
  end
end
