module Switchboard
  module FeatureFlags
    class Evaluator
      Result = Struct.new(
        :value,
        :reason,
        :rule,
        :rollout,
        :bucket,
        keyword_init: true
      )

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
        return disabled(:environment_archived) if env_flag.environment.archived?
        return disabled(:flag_archived) if feature_flag.archived?

        rule_result = evaluate_rules
        return rule_result if rule_result

        rollout_result = evaluate_rollout
        return rollout_result if rollout_result

        fallback
      end

      private

      attr_reader :project_key, :environment_key, :flag_key, :context

      # -------------------------
      # Lookup
      # -------------------------

      def env_flag
        @env_flag ||= EnvironmentFeatureFlag
          .joins(environment: :project)
          .joins(:feature_flag)
          .find_by(
            projects:     { key: project_key },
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
        env_flag.flag_rules.order(priority: :asc).each do |rule|
          next unless rule_matches?(rule)

          return enabled(
            :rule_match,
            rule: {
              id:       rule.id,
              type:     rule.rule_type,
              operator: rule.operator,
              value:    rule.value
            }
          )
        end

        nil
      end

      def evaluate_rollout
        return nil if env_flag.rollout.zero?

        if env_flag.rollout == 100
          return enabled(
            :rollout_included,
            rollout: 100,
            bucket: 0
          )
        end

        return disabled(:missing_context) unless context[:user_id]

        if bucket < env_flag.rollout
          enabled(
            :rollout_included,
            rollout: env_flag.rollout,
            bucket: bucket
          )
        else
          disabled(
            :rollout_excluded,
            rollout: env_flag.rollout,
            bucket: bucket
          )
        end
      end

      def fallback
        if env_flag.enabled
          enabled(:enabled)
        else
          disabled(:disabled)
        end
      end

      # -------------------------
      # Rule matching
      # -------------------------

      def rule_matches?(rule)
        candidate = context[rule.rule_type.to_sym]
        return false if candidate.blank?

        case rule.operator
        when "equals"
          candidate.to_s == rule.value
        when "contains"
          candidate.to_s.include?(rule.value)
        else
          false
        end
      end

      # -------------------------
      # Rollout logic
      # -------------------------

      def bucket
        @bucket ||= begin
          input = "#{flag_key}:#{context[:user_id]}"
          Digest::SHA256.hexdigest(input).to_i(16) % 100
        end
      end

      # -------------------------
      # Helpers
      # -------------------------

      def enabled(reason, **meta)
        Result.new(
          value: true,
          reason: reason,
          **meta
        )
      end

      def disabled(reason, **meta)
        Result.new(
          value: false,
          reason: reason,
          **meta
        )
      end
    end
  end
end
