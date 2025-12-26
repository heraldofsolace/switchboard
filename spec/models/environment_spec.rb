require 'rails_helper'

RSpec.describe Environment, type: :model do
  let(:account) { create(:account) }
  let(:project) { create(:project, account: account) }

  describe 'associations' do
    it 'belongs to a project' do
      environment = create(:environment, project: project)
      expect(environment.project).to eq(project)
    end

    it 'has many environment_feature_flags' do
      environment = create(:environment, project: project)
      env_flag1 = create(:environment_feature_flag, environment: environment)
      env_flag2 = create(:environment_feature_flag, environment: environment)

      expect(environment.environment_feature_flags).to include(env_flag1, env_flag2)
    end

    it 'has many environment_api_keys' do
      environment = create(:environment, project: project)
      api_key1 = create(:environment_api_key, environment: environment)
      api_key2 = create(:environment_api_key, environment: environment)

      expect(environment.environment_api_keys).to include(api_key1, api_key2)
    end
  end

  describe 'validations' do
    it 'validates presence of name' do
      environment = build(:environment, project: project, name: nil)
      expect(environment).not_to be_valid
      expect(environment.errors[:name]).to include("can't be blank")
    end

    it 'validates presence of key' do
      environment = build(:environment, project: project, key: nil)
      expect(environment).not_to be_valid
      expect(environment.errors[:key]).to include("can't be blank")
    end

    it 'validates key format (lowercase letters, numbers, and underscores only)' do
      valid_keys = ['production', 'staging', 'dev_env', 'test123', 'env_1']
      valid_keys.each do |key|
        environment = build(:environment, project: project, key: key)
        expect(environment).to be_valid, "Expected key '#{key}' to be valid"
      end
    end

    it 'rejects invalid key formats' do
      invalid_keys = ['Production', 'staging-env', 'dev.env', 'test env', 'env@1', 'env#1']
      invalid_keys.each do |key|
        environment = build(:environment, project: project, key: key)
        expect(environment).not_to be_valid, "Expected key '#{key}' to be invalid"
        expect(environment.errors[:key]).to be_present
      end
    end

    it 'validates uniqueness of key scoped to project_id' do
      create(:environment, project: project, key: 'production')

      duplicate = build(:environment, project: project, key: 'production')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:key]).to include('has already been taken')
    end

    it 'allows same key in different projects' do
      project2 = create(:project, account: account)
      create(:environment, project: project, key: 'production')
      
      environment2 = build(:environment, project: project2, key: 'production')
      expect(environment2).to be_valid
    end
  end

  describe 'scopes' do
    describe '.protected_envs' do
      it 'returns only protected environments' do
        protected_env = create(:environment, project: project, protected: true)
        unprotected_env = create(:environment, project: project, protected: false)

        expect(Environment.protected_envs).to include(protected_env)
        expect(Environment.protected_envs).not_to include(unprotected_env)
      end
    end

    describe '.active' do
      it 'returns only non-archived environments' do
        active_env = create(:environment, project: project, archived_at: nil)
        archived_env = create(:environment, project: project, archived_at: Time.current)

        expect(Environment.active).to include(active_env)
        expect(Environment.active).not_to include(archived_env)
      end

      it 'excludes environments with archived_at set' do
        create(:environment, project: project, archived_at: 1.day.ago)
        create(:environment, project: project, archived_at: Time.current)

        expect(Environment.active.count).to eq(0)
      end
    end
  end

  describe '#archived?' do
    it 'returns true when archived_at is present' do
      environment = create(:environment, project: project, archived_at: Time.current)
      expect(environment.archived?).to be true
    end

    it 'returns false when archived_at is nil' do
      environment = create(:environment, project: project, archived_at: nil)
      expect(environment.archived?).to be false
    end

    it 'returns false for newly created environments' do
      environment = create(:environment, project: project)
      expect(environment.archived?).to be false
    end
  end

  describe '#archive!' do
    it 'sets archived_at to current time' do
      environment = create(:environment, project: project, archived_at: nil)
      expect(environment.archived?).to be false

      environment.archive!
      environment.reload

      expect(environment.archived?).to be true
      expect(environment.archived_at).to be_present
      expect(environment.archived_at).to be_within(1.second).of(Time.current)
    end

    it 'updates the record' do
      environment = create(:environment, project: project)
      expect(environment.archived_at).to be_nil

      environment.archive!
      environment.reload

      expect(environment.archived_at).to be_present
    end
  end

  describe '#protected?' do
    it 'returns true when protected is true' do
      environment = create(:environment, project: project, protected: true)
      expect(environment.protected?).to be true
    end

    it 'returns false when protected is false' do
      environment = create(:environment, project: project, protected: false)
      expect(environment.protected?).to be false
    end

    it 'defaults to false' do
      environment = create(:environment, project: project)
      expect(environment.protected?).to be false
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:environment, project: project)).to be_valid
    end

    it 'creates a valid environment' do
      environment = create(:environment, project: project)
      
      expect(environment).to be_persisted
      expect(environment.project).to eq(project)
      expect(environment.name).to be_present
      expect(environment.key).to be_present
      expect(environment.protected).to be false
    end
  end

  describe 'dependent destroy' do
    let(:environment) { create(:environment, project: project) }

    it 'destroys associated environment_api_keys when destroyed' do
      api_key = create(:environment_api_key, environment: environment)
      
      expect { environment.destroy }.to change { EnvironmentApiKey.count }.by(-1)
      expect(EnvironmentApiKey.exists?(api_key.id)).to be false
    end

    it 'prevents destruction when environment_feature_flags exist (restrict_with_error)' do
      user = create(:user, account: account)
      feature_flag = create(:feature_flag, project: project)
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)

      expect(environment.destroy).to be false
      expect(environment.errors[:base]).to be_present
      expect(Environment.exists?(environment.id)).to be true
    end

    it 'raises error when using destroy! with environment_feature_flags' do
      user = create(:user, account: account)
      feature_flag = create(:feature_flag, project: project)
      env_flag = create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user)

      expect { environment.destroy! }.to raise_error(ActiveRecord::RecordNotDestroyed)
      expect(Environment.exists?(environment.id)).to be true
    end

    it 'allows destruction when no environment_feature_flags exist' do
      api_key = create(:environment_api_key, environment: environment)
      
      expect { environment.destroy }.to change { Environment.count }.by(-1)
      expect(Environment.exists?(environment.id)).to be false
    end
  end

  describe 'default values' do
    it 'defaults protected to false' do
      environment = create(:environment, project: project)
      expect(environment.protected).to be false
    end

    it 'defaults archived_at to nil' do
      environment = create(:environment, project: project)
      expect(environment.archived_at).to be_nil
    end
  end
end
