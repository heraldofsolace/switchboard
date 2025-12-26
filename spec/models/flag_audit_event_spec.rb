require 'rails_helper'

RSpec.describe FlagAuditEvent, type: :model do
  let(:account) { create(:account) }
  let(:project) { create(:project, account: account) }
  let(:environment) { create(:environment, project: project) }
  let(:feature_flag) { create(:feature_flag, project: project) }
  let(:user) { create(:user, account: account) }
  let(:env_flag) { create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user) }

  describe 'associations' do
    it 'belongs to an environment_feature_flag' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user)
      expect(event.environment_feature_flag).to eq(env_flag)
    end

    it 'belongs to an actor (user)' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user)
      expect(event.actor).to eq(user)
    end
  end

  describe 'enum :action' do
    it 'has the correct action values' do
      expect(FlagAuditEvent.actions.keys).to match_array(['created', 'updated', 'rule_added', 'rule_removed'])
    end

    it 'can be created with created action' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user, action: :created)
      expect(event.action).to eq('created')
      expect(event.created?).to be true
    end

    it 'can be created with updated action' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user, action: :updated)
      expect(event.action).to eq('updated')
      expect(event.updated?).to be true
    end

    it 'can be created with rule_added action' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user, action: :rule_added)
      expect(event.action).to eq('rule_added')
      expect(event.rule_added?).to be true
    end

    it 'can be created with rule_removed action' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user, action: :rule_removed)
      expect(event.action).to eq('rule_removed')
      expect(event.rule_removed?).to be true
    end

    it 'validates action is one of the enum values' do
      event = build(:flag_audit_event, environment_feature_flag: env_flag, actor: user, action: 'invalid_action')
      expect(event).not_to be_valid
      expect(event.errors[:action]).to be_present
    end
  end

  describe 'validations' do
    it 'requires an environment_feature_flag' do
      event = build(:flag_audit_event, environment_feature_flag: nil, actor: user)
      expect(event).not_to be_valid
      expect(event.errors[:environment_feature_flag]).to include("must exist")
    end

    it 'requires an actor' do
      event = build(:flag_audit_event, environment_feature_flag: env_flag, actor: nil)
      expect(event).not_to be_valid
      expect(event.errors[:actor]).to include("must exist")
    end

    it 'requires an action' do
      event = build(:flag_audit_event, environment_feature_flag: env_flag, actor: user, action: nil)
      expect(event).not_to be_valid
      expect(event.errors[:action]).to be_present
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:flag_audit_event, environment_feature_flag: env_flag, actor: user)).to be_valid
    end

    it 'creates a valid flag audit event' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user)
      
      expect(event).to be_persisted
      expect(event.environment_feature_flag).to eq(env_flag)
      expect(event.actor).to eq(user)
      expect(event.action).to eq('updated')
    end
  end

  describe 'before_state and after_state' do
    it 'can store before_state as JSON' do
      before_state = { 'enabled' => false, 'rollout' => 0 }
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     before_state: before_state)
      
      expect(event.before_state).to eq(before_state)
    end

    it 'can store after_state as JSON' do
      after_state = { 'enabled' => true, 'rollout' => 50 }
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     after_state: after_state)
      
      expect(event.after_state).to eq(after_state)
    end

    it 'can store both before_state and after_state' do
      before_state = { 'enabled' => false, 'rollout' => 0 }
      after_state = { 'enabled' => true, 'rollout' => 50 }
      
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     before_state: before_state,
                     after_state: after_state)
      
      expect(event.before_state).to eq(before_state)
      expect(event.after_state).to eq(after_state)
    end

    it 'can have nil before_state and after_state' do
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     before_state: nil,
                     after_state: nil)
      
      expect(event.before_state).to be_nil
      expect(event.after_state).to be_nil
    end

    it 'can store complex nested JSON structures' do
      complex_state = {
        'enabled' => true,
        'rollout' => 75,
        'rules' => [
          { 'rule_type' => 'user_id', 'operator' => 'equals', 'value' => '123' }
        ]
      }
      
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     after_state: complex_state)
      
      expect(event.after_state).to eq(complex_state)
      expect(event.after_state['rules']).to be_present
    end

    it 'converts symbol keys to string keys when storing' do
      # JSONB stores keys as strings, so symbol keys get converted
      before_state = { enabled: false, rollout: 0 }
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     before_state: before_state)
      
      expect(event.before_state['enabled']).to eq(false)
      expect(event.before_state['rollout']).to eq(0)
    end
  end

  describe 'timestamps' do
    it 'has created_at timestamp' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user)
      expect(event.created_at).to be_present
    end

    it 'has updated_at timestamp' do
      event = create(:flag_audit_event, environment_feature_flag: env_flag, actor: user)
      expect(event.updated_at).to be_present
    end
  end

  describe 'usage scenarios' do
    it 'can track flag creation' do
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     action: :created)
      
      expect(event.action).to eq('created')
      expect(event.actor).to eq(user)
    end

    it 'can track flag updates with state changes' do
      before_state = { 'enabled' => false, 'rollout' => 0 }
      after_state = { 'enabled' => true, 'rollout' => 100 }
      
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     action: :updated,
                     before_state: before_state,
                     after_state: after_state)
      
      expect(event.action).to eq('updated')
      expect(event.before_state).to eq(before_state)
      expect(event.after_state).to eq(after_state)
    end

    it 'can track rule additions' do
      rule_data = { 'rule_type' => 'user_id', 'operator' => 'equals', 'value' => '123' }
      
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     action: :rule_added,
                     after_state: rule_data)
      
      expect(event.action).to eq('rule_added')
      expect(event.after_state).to eq(rule_data)
    end

    it 'can track rule removals' do
      rule_data = { 'rule_type' => 'email', 'operator' => 'contains', 'value' => '@example.com' }
      
      event = create(:flag_audit_event, 
                     environment_feature_flag: env_flag, 
                     actor: user, 
                     action: :rule_removed,
                     before_state: rule_data)
      
      expect(event.action).to eq('rule_removed')
      expect(event.before_state).to eq(rule_data)
    end
  end
end
