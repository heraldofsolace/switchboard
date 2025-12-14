module Admin
  class FlagRulesController < BaseController
    before_action :set_env_flag

    def create
      rule = @env_flag.flag_rules.create!(rule_params)
      audit!("rule_added", rule)
      redirect_back fallback_location: admin_project_environment_feature_flag_path(
        @project, @environment, @env_flag
      ), status: :see_other
    end

    def update
      rule = @env_flag.flag_rules.find(params[:id])
      before = rule.attributes
      rule.update!(rule_params)
      audit!("rule_updated", before, rule.attributes)
      redirect_back fallback_location: admin_project_environment_feature_flag_path(
        @project, @environment, @env_flag
      ), status: :see_other
    end

    def destroy
      rule = @env_flag.flag_rules.find(params[:id])
      rule.destroy!
      audit!("rule_removed", rule)
      redirect_back fallback_location: admin_project_environment_feature_flag_path(
        @project, @environment, @env_flag
      ), status: :see_other
    end

    private

    def set_env_flag
      @project = @current_account.projects.find(params[:project_id])
      @environment = @project.environments.find(params[:environment_id])
      @env_flag = @environment.environment_feature_flags.find(params[:environment_feature_flag_id])
    end

    def rule_params
      params.require(:flag_rule).permit(:rule_type, :operator, :value, :priority)
    end

    def audit!(action, before = nil, after = nil)
      FlagAuditEvent.create!(
        environment_feature_flag: @env_flag,
        actor: current_user,
        action: action,
        before_state: before,
        after_state: after
      )
    end
  end
end
