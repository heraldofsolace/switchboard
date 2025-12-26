require 'rails_helper'

RSpec.describe EnvironmentFeatureFlag, type: :model do
  let(:account) { create(:account) }
  let(:project) { create(:project, account: account) }
  let(:environment) { create(:environment, project: project) }
  let(:feature_flag) { create(:feature_flag, project: project) }
  let(:user) { create(:user, account: account) }

  describe 'associations' do
    it 'belongs to an environment' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      expect(env_flag.environment).to eq(environment)
    end

    it 'belongs to a feature flag' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      expect(env_flag.feature_flag).to eq(feature_flag)
    end

    it 'belongs to updated_by (user)' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      expect(env_flag.updated_by).to eq(user)
    end

    it 'has many flag rules' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      rule1 = create(:flag_rule, environment_feature_flag: env_flag)
      rule2 = create(:flag_rule, environment_feature_flag: env_flag)

      expect(env_flag.flag_rules).to include(rule1, rule2)
    end

    it 'has many flag audit events' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      event1 = create(:flag_audit_event, environment_feature_flag: env_flag)
      event2 = create(:flag_audit_event, environment_feature_flag: env_flag)

      expect(env_flag.flag_audit_events).to include(event1, event2)
    end
  end

  describe 'validations' do
    it 'validates enabled is boolean' do
      env_flag = build(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, enabled: true)
      expect(env_flag).to be_valid

      env_flag.enabled = false
      expect(env_flag).to be_valid

      env_flag.enabled = nil
      expect(env_flag).not_to be_valid
      expect(env_flag.errors[:enabled]).to be_present
    end

    it 'validates rollout is an integer' do
      env_flag = build(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, rollout: 50)
      expect(env_flag).to be_valid

      env_flag.rollout = 50.5
      expect(env_flag).not_to be_valid
      expect(env_flag.errors[:rollout]).to be_present
    end

    it 'validates rollout is greater than or equal to 0' do
      env_flag = build(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, rollout: 0)
      expect(env_flag).to be_valid

      env_flag.rollout = -1
      expect(env_flag).not_to be_valid
      expect(env_flag.errors[:rollout]).to be_present
    end

    it 'validates rollout is less than or equal to 100' do
      env_flag = build(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, rollout: 100)
      expect(env_flag).to be_valid

      env_flag.rollout = 101
      expect(env_flag).not_to be_valid
      expect(env_flag.errors[:rollout]).to be_present
    end

    it 'accepts rollout values from 0 to 100' do
      [0, 1, 50, 99, 100].each do |value|
        env_flag = build(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, rollout: value)
        expect(env_flag).to be_valid, "Expected rollout #{value} to be valid"
      end
    end
  end

  describe 'uniqueness constraint' do
    it 'enforces uniqueness of environment and feature_flag combination' do
      create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)

      duplicate = build(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:feature_flag_id]).to include('has already been taken')
    end

    it 'allows same feature flag in different environments' do
      environment2 = create(:environment, project: project)
      
      env_flag1 = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      env_flag2 = create(:environment_feature_flag, environment: environment2, feature_flag: feature_flag, updated_by: user)

      expect(env_flag1).to be_persisted
      expect(env_flag2).to be_persisted
    end

    it 'allows different feature flags in same environment' do
      feature_flag2 = create(:feature_flag, project: project)
      
      env_flag1 = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      env_flag2 = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag2, updated_by: user)

      expect(env_flag1).to be_persisted
      expect(env_flag2).to be_persisted
    end
  end

  describe '#fully_enabled?' do
    it 'returns true when enabled is true and rollout is 100' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, enabled: true, rollout: 100)
      expect(env_flag.fully_enabled?).to be true
    end

    it 'returns false when enabled is false' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, enabled: false, rollout: 100)
      expect(env_flag.fully_enabled?).to be false
    end

    it 'returns false when rollout is less than 100' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, enabled: true, rollout: 99)
      expect(env_flag.fully_enabled?).to be false
    end

    it 'returns false when enabled is false and rollout is less than 100' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user, enabled: false, rollout: 50)
      expect(env_flag.fully_enabled?).to be false
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)).to be_valid
    end

    it 'creates a valid environment feature flag' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      
      expect(env_flag).to be_persisted
      expect(env_flag.environment).to eq(environment)
      expect(env_flag.feature_flag).to eq(feature_flag)
      expect(env_flag.updated_by).to eq(user)
      expect(env_flag.enabled).to be false
      expect(env_flag.rollout).to eq(0)
    end
  end

  describe 'dependent destroy' do
    it 'destroys associated flag rules when destroyed' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      rule = create(:flag_rule, environment_feature_flag: env_flag)

      expect { env_flag.destroy }.to change { FlagRule.count }.by(-1)
      expect(FlagRule.exists?(rule.id)).to be false
    end

    it 'destroys associated flag audit events when destroyed' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      event = create(:flag_audit_event, environment_feature_flag: env_flag)

      expect { env_flag.destroy }.to change { FlagAuditEvent.count }.by(-1)
      expect(FlagAuditEvent.exists?(event.id)).to be false
    end
  end

  describe 'default values' do
    it 'defaults enabled to false' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      expect(env_flag.enabled).to be false
    end

    it 'defaults rollout to 0' do
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)
      expect(env_flag.rollout).to eq(0)
    end
  end
end
