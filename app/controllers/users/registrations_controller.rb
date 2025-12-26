# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  include AuthLayout

  def create
    ActiveRecord::Base.transaction do
      build_resource(sign_up_params)
  
      account = Account.create!(
        name: params[:account_name],
        slug: params[:account_slug] || sign_up_params[:account_name].parameterize
      )
  
      resource.account = account
      resource.save!
    end
  
    sign_up(resource_name, resource)
    redirect_to after_sign_up_path_for(resource),
      notice: "Welcome to Switchboard!"
  rescue ActiveRecord::RecordInvalid => e
    clean_up_passwords resource
    flash.now[:alert] = e.record.errors.full_messages.to_sentence
    render :new, status: :unprocessable_entity
  end

  def after_sign_up_path_for(_resource)
    admin_projects_path
  end

  private

  def sign_up_params
    params.require(:user).permit(
      :email,
      :password,
      :password_confirmation
    )
  end
end
