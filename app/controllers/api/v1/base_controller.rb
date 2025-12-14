module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_environment!

      private

      attr_reader :current_environment

      def authenticate_environment!
        token = bearer_token
        key   = EnvironmentApiKey.active.find_by(token:)

        if key.nil?
          render json: { error: "unauthorized" }, status: :unauthorized
          return
        end

        key.touch(:last_used_at)
        @current_environment = key.environment
      end

      def bearer_token
        header = request.authorization
        return nil unless header&.start_with?("Bearer ")

        header.delete_prefix("Bearer ").strip
      end
    end
  end
end
