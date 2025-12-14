module Api
  module V1
    class FlagsController < BaseController
      def evaluate
        result = Switchboard::FeatureFlags::Evaluator.call(
          project_key: current_environment.project.key,
          environment_key: current_environment.key,
          flag_key: params.require(:flag),
          context: params.fetch(:context, {}).permit!.to_h
        )

        render json: {
          flag: params[:flag],
          value: result.value,
          reason: result.reason
        }
      end
    end
  end
end
