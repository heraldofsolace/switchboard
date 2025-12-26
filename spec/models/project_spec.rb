require 'rails_helper'

RSpec.describe Project, type: :model do
  let(:account) { create(:account) }

  describe 'associations' do
    it 'belongs to an account' do
      project = create(:project, account: account)
      expect(project.account).to eq(account)
    end

    it 'has many environments' do
      project = create(:project, account: account)
      environment1 = create(:environment, project: project)
      environment2 = create(:environment, project: project)

      expect(project.environments).to include(environment1, environment2)
    end

    it 'has many feature_flags' do
      project = create(:project, account: account)
      flag1 = create(:feature_flag, project: project)
      flag2 = create(:feature_flag, project: project)

      expect(project.feature_flags).to include(flag1, flag2)
    end
  end

  describe 'validations' do
    it 'validates presence of name' do
      project = build(:project, account: account, name: nil)
      expect(project).not_to be_valid
      expect(project.errors[:name]).to include("can't be blank")
    end

    it 'validates presence of key' do
      project = build(:project, account: account, key: nil)
      expect(project).not_to be_valid
      expect(project.errors[:key]).to include("can't be blank")
    end

    it 'validates key format (lowercase letters, numbers, and underscores only)' do
      valid_keys = ['my_project', 'project_v2', 'test123', 'project_1']
      valid_keys.each do |key|
        project = build(:project, account: account, key: key)
        expect(project).to be_valid, "Expected key '#{key}' to be valid"
      end
    end

    it 'rejects invalid key formats' do
      invalid_keys = ['MyProject', 'project-v2', 'test.project', 'project 1', 'project@1', 'project#1']
      invalid_keys.each do |key|
        project = build(:project, account: account, key: key)
        expect(project).not_to be_valid, "Expected key '#{key}' to be invalid"
        expect(project.errors[:key]).to be_present
      end
    end

    it 'validates uniqueness of key scoped to account_id' do
      create(:project, account: account, key: 'my_project')

      duplicate = build(:project, account: account, key: 'my_project')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:key]).to include('has already been taken')
    end

    it 'allows same key in different accounts' do
      account2 = create(:account)
      create(:project, account: account, key: 'my_project')
      
      project2 = build(:project, account: account2, key: 'my_project')
      expect(project2).to be_valid
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:project, account: account)).to be_valid
    end

    it 'creates a valid project' do
      project = create(:project, account: account)
      
      expect(project).to be_persisted
      expect(project.account).to eq(account)
      expect(project.name).to be_present
      expect(project.key).to be_present
    end
  end

  describe 'dependent destroy' do
    let(:project) { create(:project, account: account) }

    it 'destroys associated environments when destroyed' do
      environment = create(:environment, project: project)

      expect { project.destroy }.to change { Environment.count }.by(-1)
      expect(Environment.exists?(environment.id)).to be false
    end

    it 'destroys all associated environments' do
      environment1 = create(:environment, project: project)
      environment2 = create(:environment, project: project)

      expect { project.destroy }.to change { Environment.count }.by(-2)
      expect(Environment.exists?(environment1.id)).to be false
      expect(Environment.exists?(environment2.id)).to be false
    end

    it 'destroys associated feature_flags when destroyed' do
      feature_flag = create(:feature_flag, project: project)

      expect { project.destroy }.to change { FeatureFlag.count }.by(-1)
      expect(FeatureFlag.exists?(feature_flag.id)).to be false
    end

    it 'destroys all associated feature_flags' do
      flag1 = create(:feature_flag, project: project)
      flag2 = create(:feature_flag, project: project)

      expect { project.destroy }.to change { FeatureFlag.count }.by(-2)
      expect(FeatureFlag.exists?(flag1.id)).to be false
      expect(FeatureFlag.exists?(flag2.id)).to be false
    end

    it 'destroys environments and feature_flags together' do
      environment = create(:environment, project: project)
      feature_flag = create(:feature_flag, project: project)

      expect { project.destroy }.to change { Environment.count }.by(-1)
        .and change { FeatureFlag.count }.by(-1)
      
      expect(Environment.exists?(environment.id)).to be false
      expect(FeatureFlag.exists?(feature_flag.id)).to be false
    end
  end
end
