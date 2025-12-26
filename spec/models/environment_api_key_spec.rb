require 'rails_helper'

RSpec.describe EnvironmentApiKey, type: :model do
  let(:account) { create(:account) }
  let(:project) { create(:project, account: account) }
  let(:environment) { create(:environment, project: project) }

  describe 'associations' do
    it 'belongs to an environment' do
      api_key = create(:environment_api_key, environment: environment)
      
      expect(api_key.environment).to eq(environment)
    end
  end

  describe 'token generation' do
    it 'generates a unique token on creation' do
      api_key = create(:environment_api_key, environment: environment)
      
      expect(api_key.token).to be_present
      expect(api_key.token.length).to be > 20 # Secure tokens are typically long
    end

    it 'generates different tokens for different keys' do
      api_key1 = create(:environment_api_key, environment: environment)
      api_key2 = create(:environment_api_key, environment: environment)
      
      expect(api_key1.token).not_to eq(api_key2.token)
    end

    it 'generates unique tokens' do
      tokens = 10.times.map { create(:environment_api_key, environment: environment).token }
      
      # All tokens should be unique
      expect(tokens.uniq.length).to eq(tokens.length)
    end
  end

  describe 'scope :active' do

    it 'returns only non-revoked keys' do
      active_key = create(:environment_api_key, environment: environment, revoked_at: nil)
      revoked_key = create(:environment_api_key, environment: environment, revoked_at: Time.current)
      
      expect(EnvironmentApiKey.active).to include(active_key)
      expect(EnvironmentApiKey.active).not_to include(revoked_key)
    end

    it 'excludes keys with revoked_at set' do
      create(:environment_api_key, environment: environment, revoked_at: 1.day.ago)
      create(:environment_api_key, environment: environment, revoked_at: Time.current)
      
      expect(EnvironmentApiKey.active.count).to eq(0)
    end
  end

  describe '#revoked?' do
    it 'returns true when revoked_at is present' do
      api_key = create(:environment_api_key, environment: environment, revoked_at: Time.current)
      expect(api_key.revoked?).to be true
    end

    it 'returns false when revoked_at is nil' do
      api_key = create(:environment_api_key, environment: environment, revoked_at: nil)
      expect(api_key.revoked?).to be false
    end

    it 'returns false for newly created keys' do
      api_key = create(:environment_api_key, environment: environment)
      expect(api_key.revoked?).to be false
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:environment_api_key, environment: environment)).to be_valid
    end

    it 'creates a valid api key with environment' do
      api_key = create(:environment_api_key, environment: environment)
      
      expect(api_key).to be_persisted
      expect(api_key.environment).to eq(environment)
      expect(api_key.token).to be_present
    end
  end

  describe 'validations' do
    it 'requires an environment' do
      api_key = build(:environment_api_key, environment: nil)
      expect(api_key).not_to be_valid
      expect(api_key.errors[:environment]).to include("must exist")
    end

    it 'automatically generates a token on creation' do
      api_key = create(:environment_api_key, environment: environment)
      expect(api_key.token).to be_present
      expect(api_key.token).not_to be_nil
    end
  end

  describe 'last_used_at tracking' do
    let(:api_key) { create(:environment_api_key, environment: environment) }

    it 'can update last_used_at' do
      expect(api_key.last_used_at).to be_nil
      
      api_key.update!(last_used_at: Time.current)
      
      expect(api_key.last_used_at).to be_present
    end

    it 'can be touched to update last_used_at' do
      expect(api_key.last_used_at).to be_nil
      
      api_key.touch(:last_used_at)
      api_key.reload
      
      expect(api_key.last_used_at).to be_present
    end
  end

  describe 'revocation' do
    let(:api_key) { create(:environment_api_key, environment: environment) }

    it 'can be revoked by setting revoked_at' do
      expect(api_key.revoked?).to be false
      
      api_key.update!(revoked_at: Time.current)
      
      expect(api_key.revoked?).to be true
      expect(api_key.revoked_at).to be_present
    end

    it 'is excluded from active scope after revocation' do
      expect(EnvironmentApiKey.active).to include(api_key)
      
      api_key.update!(revoked_at: Time.current)
      
      expect(EnvironmentApiKey.active).not_to include(api_key)
    end
  end
end
