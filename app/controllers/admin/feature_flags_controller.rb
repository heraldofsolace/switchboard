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

    def new
      @feature_flag = @project.feature_flags.new
    end

    def create
      FeatureFlag.transaction do
        flag = @project.feature_flags.create!(feature_flag_params)

        @project.environments.find_each do |env|
          EnvironmentFeatureFlag.create!(
            environment: env,
            feature_flag: flag,
            enabled: false,
            rollout: 0,
            updated_by: current_user
          )
        end
      end

      redirect_to admin_project_environment_feature_flags_path(
        @project,
        @environment
      ),
      notice: "Feature flag created",
      status: :see_other

    rescue ActiveRecord::RecordInvalid => e
      @feature_flag = @project.feature_flags.new(feature_flag_params)
      flash.now[:alert] = e.record.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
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
    def feature_flag_params
      params.require(:feature_flag).permit(:description, :key)
    end
  end
end
