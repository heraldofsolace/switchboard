module Admin
  class EnvironmentsController < BaseController
    before_action :set_project

    def new
      @environment = @project.environments.new
    end

    def create
      @environment = @project.environments.new(environment_params)

      Environment.transaction do
        @environment.save!
        initialize_feature_flags!
      end

      redirect_to admin_project_path(@project),
        notice: "Environment created",
        status: :see_other
    rescue ActiveRecord::RecordInvalid
      render :new, status: :unprocessable_entity
    end

    def destroy
      @environment = @project.environments.find(params[:id])
    
      if @environment.protected?
        redirect_to admin_project_path(@project),
          alert: "Protected environments cannot be deleted",
          status: :see_other
        return
      end
    
      @environment.archive!
    
      redirect_to admin_project_path(@project),
        notice: "Environment deleted",
        status: :see_other
    end
    

    private

    def set_project
      @project = @current_account.projects.find(params[:project_id])
    end

    def environment_params
      params.require(:environment).permit(:name, :key, :protected)
    end

    def initialize_feature_flags!
      @project.feature_flags.find_each do |flag|
        EnvironmentFeatureFlag.create!(
          environment: @environment,
          feature_flag: flag,
          enabled: false,
          rollout: 0,
          updated_by: current_user
        )
      end
    end
  end
end
