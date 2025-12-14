module Admin
  class FeatureFlagsController < BaseController
    before_action :set_project
    before_action :set_environment

    def index
      @flags = @environment
        .environment_feature_flags
        .includes(:feature_flag)
    end

    def show
      @env_flag = @environment
        .environment_feature_flags
        .includes(:feature_flag, :flag_rules)
        .find(params[:id])
    end

    def update
      @env_flag = @environment.environment_feature_flags.find(params[:id])

      @env_flag.update!(
        params.require(:environment_feature_flag)
              .permit(:enabled, :rollout, :updated_by_id)
      )

      FlagAuditEvent.create!(
        environment_feature_flag: @env_flag,
        actor: current_user,
        action: "updated",
        before_state: @env_flag.previous_changes.transform_values(&:first),
        after_state: @env_flag.previous_changes.transform_values(&:last)
      )


      redirect_to admin_project_environment_feature_flag_path(
        @project, @environment, @env_flag
      ), notice: "Flag updated",
      status: :see_other
    end

    def simulate
      project     = @current_account.projects.find(params[:project_id])
      environment = project.environments.find(params[:environment_id])
      flag        = project.feature_flags.find(params[:id])
    
      result = Switchboard::FeatureFlags::Evaluator.call(
        project_key: project.key,
        environment_key: environment.key,
        flag_key: flag.key,
        context: simulator_params
      )
    
      render json: {
        value: result.value,
        reason: result.reason,
        rule: result.rule,
        rollout: result.rollout,
        bucket: result.bucket
      }
    end
    
    private
    
    def simulator_params
      params.fetch(:context, {}).permit!.to_h
    end

    def set_project
      @project = @current_account.projects.find(params[:project_id])
    end

    def set_environment
      @environment = @project.environments.find(params[:environment_id])
    end
  end
end
