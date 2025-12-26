require 'rails_helper'

RSpec.describe FeatureFlag, type: :model do
  let(:account) { create(:account) }
  let(:project) { create(:project, account: account) }

  describe 'associations' do
    it 'belongs to a project' do
      feature_flag = create(:feature_flag, project: project)
      expect(feature_flag.project).to eq(project)
    end

    it 'has many environment_feature_flags' do
      feature_flag = create(:feature_flag, project: project)
      environment = create(:environment, project: project)
      user = create(:user, account: account)
      
      env_flag1 = create(:environment_feature_flag, feature_flag: feature_flag, environment: environment, updated_by: user)
      env_flag2 = create(:environment_feature_flag, feature_flag: feature_flag, environment: create(:environment, project: project), updated_by: user)

      expect(feature_flag.environment_feature_flags).to include(env_flag1, env_flag2)
    end
  end

  describe 'validations' do
    it 'validates presence of key' do
      feature_flag = build(:feature_flag, project: project, key: nil)
      expect(feature_flag).not_to be_valid
      expect(feature_flag.errors[:key]).to include("can't be blank")
    end

    it 'validates key format (lowercase letters, numbers, and underscores only)' do
      valid_keys = ['new_feature', 'checkout_v2', 'test123', 'feature_1']
      valid_keys.each do |key|
        feature_flag = build(:feature_flag, project: project, key: key)
        expect(feature_flag).to be_valid, "Expected key '#{key}' to be valid"
      end
    end

    it 'rejects invalid key formats' do
      invalid_keys = ['NewFeature', 'checkout-v2', 'test.feature', 'feature 1', 'feature@1', 'feature#1']
      invalid_keys.each do |key|
        feature_flag = build(:feature_flag, project: project, key: key)
        expect(feature_flag).not_to be_valid, "Expected key '#{key}' to be invalid"
        expect(feature_flag.errors[:key]).to be_present
      end
    end

    it 'validates uniqueness of key scoped to project_id' do
      create(:feature_flag, project: project, key: 'new_feature')

      duplicate = build(:feature_flag, project: project, key: 'new_feature')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:key]).to include('has already been taken')
    end

    it 'allows same key in different projects' do
      project2 = create(:project, account: account)
      create(:feature_flag, project: project, key: 'new_feature')
      
      feature_flag2 = build(:feature_flag, project: project2, key: 'new_feature')
      expect(feature_flag2).to be_valid
    end
  end

  describe 'scopes' do
    describe '.active' do
      it 'returns only non-archived feature flags' do
        active_flag = create(:feature_flag, project: project, archived_at: nil)
        archived_flag = create(:feature_flag, project: project, archived_at: Time.current)

        expect(FeatureFlag.active).to include(active_flag)
        expect(FeatureFlag.active).not_to include(archived_flag)
      end

      it 'excludes feature flags with archived_at set' do
        create(:feature_flag, project: project, archived_at: 1.day.ago)
        create(:feature_flag, project: project, archived_at: Time.current)

        expect(FeatureFlag.active.count).to eq(0)
      end
    end
  end

  describe '#archived?' do
    it 'returns true when archived_at is present' do
      feature_flag = create(:feature_flag, project: project, archived_at: Time.current)
      expect(feature_flag.archived?).to be true
    end

    it 'returns false when archived_at is nil' do
      feature_flag = create(:feature_flag, project: project, archived_at: nil)
      expect(feature_flag.archived?).to be false
    end

    it 'returns false for newly created feature flags' do
      feature_flag = create(:feature_flag, project: project)
      expect(feature_flag.archived?).to be false
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:feature_flag, project: project)).to be_valid
    end

    it 'creates a valid feature flag' do
      feature_flag = create(:feature_flag, project: project)
      
      expect(feature_flag).to be_persisted
      expect(feature_flag.project).to eq(project)
      expect(feature_flag.key).to be_present
      expect(feature_flag.archived_at).to be_nil
    end
  end

  describe 'dependent destroy' do
    let(:feature_flag) { create(:feature_flag, project: project) }

    it 'destroys associated environment_feature_flags when destroyed' do
      environment = create(:environment, project: project)
      user = create(:user, account: account)
      env_flag = create(:environment_feature_flag, feature_flag: feature_flag, environment: environment, updated_by: user)

      expect { feature_flag.destroy }.to change { EnvironmentFeatureFlag.count }.by(-1)
      expect(EnvironmentFeatureFlag.exists?(env_flag.id)).to be false
    end

    it 'destroys all associated environment_feature_flags' do
      environment1 = create(:environment, project: project)
      environment2 = create(:environment, project: project)
      user = create(:user, account: account)
      
      env_flag1 = create(:environment_feature_flag, feature_flag: feature_flag, environment: environment1, updated_by: user)
      env_flag2 = create(:environment_feature_flag, feature_flag: feature_flag, environment: environment2, updated_by: user)

      expect { feature_flag.destroy }.to change { EnvironmentFeatureFlag.count }.by(-2)
      expect(EnvironmentFeatureFlag.exists?(env_flag1.id)).to be false
      expect(EnvironmentFeatureFlag.exists?(env_flag2.id)).to be false
    end
  end

  describe 'description' do
    it 'can have a description' do
      feature_flag = create(:feature_flag, project: project, description: 'This is a test feature')
      expect(feature_flag.description).to eq('This is a test feature')
    end

    it 'can have a nil description' do
      feature_flag = create(:feature_flag, project: project, description: nil)
      expect(feature_flag.description).to be_nil
    end
  end

  describe 'default values' do
    it 'defaults archived_at to nil' do
      feature_flag = create(:feature_flag, project: project)
      expect(feature_flag.archived_at).to be_nil
    end
  end
end
