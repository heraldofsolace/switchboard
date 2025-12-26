module Admin
  class EnvironmentApiKeysController < BaseController
    before_action :set_project
    before_action :set_environment

    def new
      @api_key = @environment.environment_api_keys.new
    end

    def create
      @api_key = @environment.environment_api_keys.create!

      # Store in session to allow one-time token display
      session[:new_api_key_id] = @api_key.id

      redirect_to admin_project_environment_environment_api_key_path(
        @project,
        @environment,
        @api_key
      ),
      notice: "API key created successfully",
      status: :see_other
    rescue ActiveRecord::RecordInvalid => e
      @api_key = @environment.environment_api_keys.new
      flash.now[:alert] = e.record.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end

    def index
      @api_keys = @environment.environment_api_keys.order(created_at: :desc)
    end

    def show
      @api_key = @environment.environment_api_keys.find(params[:id])
      @show_token = session[:new_api_key_id] == @api_key.id
      # Clear the session flag after checking
      session.delete(:new_api_key_id) if @show_token
    end

    def revoke
      @api_key = @environment.environment_api_keys.find(params[:id])
      @api_key.update!(revoked_at: Time.current)
      
      redirect_to admin_project_environment_environment_api_keys_path(
        @project,
        @environment
      ),
      notice: "API key revoked successfully",
      status: :see_other
    end

    private

    def set_project
      @project = @current_account.projects.find(params[:project_id])
    end

    def set_environment
      @environment = @project.environments.find(params[:environment_id])
    end
  end
end

