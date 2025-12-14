module Switchboard
  module FeatureFlags
    class Evaluator
      Result = Struct.new(:value, :reason, keyword_init: true)

      def self.call(...)
        new(...).call
      end

      def initialize(project_key:, environment_key:, flag_key:, context: {})
        @project_key     = project_key
        @environment_key = environment_key
        @flag_key        = flag_key
        @context         = context.symbolize_keys
      end

      def call
        return disabled(:flag_not_found) unless env_flag
        return disabled(:flag_archived) if feature_flag.archived?

        rule_result = evaluate_rules
        return rule_result if rule_result

        rollout_result = evaluate_rollout
        return rollout_result if rollout_result

        fallback
      end

      private

      attr_reader :project_key, :environment_key, :flag_key, :context

      def env_flag
        @env_flag ||= EnvironmentFeatureFlag
          .joins(environment: :project)
          .joins(:feature_flag)
          .find_by(
            projects: { key: project_key },
            environments: { key: environment_key },
            feature_flags: { key: flag_key }
          )
      end

      def feature_flag
        env_flag.feature_flag
      end

      # -------------------------
      # Evaluation stages
      # -------------------------

      def evaluate_rules
        env_flag.flag_rules.each do |rule|
          return enabled(:rule_match) if rule_matches?(rule)
        end

        nil
      end

      def evaluate_rollout
        return nil if env_flag.rollout.zero?
        return enabled(:rollout) if env_flag.rollout == 100
        return enabled(:rollout) if in_rollout_bucket?

        disabled(:rollout_excluded)
      end

      def fallback
        env_flag.enabled ? enabled(:enabled) : disabled(:disabled)
      end

      # -------------------------
      # Rule matching
      # -------------------------

      def rule_matches?(rule)
        value = context[rule.rule_type.to_sym]
        return false if value.nil?

        case rule.operator
        when "equals"
          value.to_s == rule.value
        when "contains"
          value.to_s.include?(rule.value)
        else
          false
        end
      end

      # -------------------------
      # Rollout logic
      # -------------------------

      def in_rollout_bucket?
        return false unless context[:user_id]

        bucket < env_flag.rollout
      end

      def bucket
        @bucket ||= begin
          input = "#{flag_key}:#{context[:user_id]}"
          Digest::SHA256.hexdigest(input).to_i(16) % 100
        end
      end

      # -------------------------
      # Helpers
      # -------------------------

      def enabled(reason)
        Result.new(value: true, reason: reason)
      end

      def disabled(reason)
        Result.new(value: false, reason: reason)
      end
    end
  end
end
