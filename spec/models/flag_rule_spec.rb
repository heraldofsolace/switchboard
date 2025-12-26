require 'rails_helper'

RSpec.describe FlagRule, type: :model do
  let(:account) { create(:account) }
  let(:project) { create(:project, account: account) }
  let(:environment) { create(:environment, project: project) }
  let(:feature_flag) { create(:feature_flag, project: project) }
  let(:user) { create(:user, account: account) }
  let(:env_flag) { create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user) }

  describe 'associations' do
    it 'belongs to an environment_feature_flag' do
      rule = create(:flag_rule, environment_feature_flag: env_flag)
      expect(rule.environment_feature_flag).to eq(env_flag)
    end
  end

  describe 'enum :rule_type' do
    it 'has the correct rule_type values' do
      expect(FlagRule.rule_types.keys).to match_array(['user_id', 'email', 'domain'])
    end

    it 'can be created with user_id rule_type' do
      rule = create(:flag_rule, environment_feature_flag: env_flag, rule_type: :user_id)
      expect(rule.rule_type).to eq('user_id')
      expect(rule.user_id?).to be true
    end

    it 'can be created with email rule_type' do
      rule = create(:flag_rule, environment_feature_flag: env_flag, rule_type: :email)
      expect(rule.rule_type).to eq('email')
      expect(rule.email?).to be true
    end

    it 'can be created with domain rule_type' do
      rule = create(:flag_rule, environment_feature_flag: env_flag, rule_type: :domain)
      expect(rule.rule_type).to eq('domain')
      expect(rule.domain?).to be true
    end

    it 'validates rule_type is one of the enum values' do
      rule = build(:flag_rule, environment_feature_flag: env_flag, rule_type: 'invalid_type')
      expect(rule).not_to be_valid
      expect(rule.errors[:rule_type]).to be_present
    end
  end

  describe 'enum :operator' do
    it 'has the correct operator values' do
      expect(FlagRule.operators.keys).to match_array(['equals', 'contains'])
    end

    it 'can be created with equals operator' do
      rule = create(:flag_rule, environment_feature_flag: env_flag, operator: :equals)
      expect(rule.operator).to eq('equals')
      expect(rule.equals?).to be true
    end

    it 'can be created with contains operator' do
      rule = create(:flag_rule, environment_feature_flag: env_flag, operator: :contains)
      expect(rule.operator).to eq('contains')
      expect(rule.contains?).to be true
    end

    it 'validates operator is one of the enum values' do
      rule = build(:flag_rule, environment_feature_flag: env_flag, operator: 'invalid_operator')
      expect(rule).not_to be_valid
      expect(rule.errors[:operator]).to be_present
    end
  end

  describe 'validations' do
    it 'requires an environment_feature_flag' do
      rule = build(:flag_rule, environment_feature_flag: nil)
      expect(rule).not_to be_valid
      expect(rule.errors[:environment_feature_flag]).to include("must exist")
    end

    it 'requires a value' do
      rule = build(:flag_rule, environment_feature_flag: env_flag, value: nil)
      expect(rule).not_to be_valid
      expect(rule.errors[:value]).to include("can't be blank")
    end

    it 'requires an empty string value to be invalid' do
      rule = build(:flag_rule, environment_feature_flag: env_flag, value: '')
      expect(rule).not_to be_valid
      expect(rule.errors[:value]).to include("can't be blank")
    end

    it 'validates priority is an integer' do
      rule = build(:flag_rule, environment_feature_flag: env_flag, priority: 0)
      expect(rule).to be_valid

      rule.priority = 1.5
      expect(rule).not_to be_valid
      expect(rule.errors[:priority]).to be_present
    end

    it 'accepts valid priority values' do
      [0, 1, 10, 100, -1].each do |priority|
        rule = build(:flag_rule, environment_feature_flag: env_flag, priority: priority)
        expect(rule).to be_valid, "Expected priority #{priority} to be valid"
      end
    end
  end

  describe 'default_scope' do
    it 'orders rules by priority ascending' do
      rule1 = create(:flag_rule, environment_feature_flag: env_flag, priority: 10)
      rule2 = create(:flag_rule, environment_feature_flag: env_flag, priority: 0)
      rule3 = create(:flag_rule, environment_feature_flag: env_flag, priority: 5)

      expect(env_flag.flag_rules.to_a).to eq([rule2, rule3, rule1])
    end
  end

  describe '#matches?' do
    context 'with equals operator' do
      it 'returns true when candidate equals value' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :user_id, 
                     operator: :equals, 
                     value: '123')
        
        context = { user_id: '123' }
        expect(rule.matches?(context)).to be true
      end

      it 'returns false when candidate does not equal value' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :user_id, 
                     operator: :equals, 
                     value: '123')
        
        context = { user_id: '456' }
        expect(rule.matches?(context)).to be false
      end

      it 'converts candidate to string for comparison' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :user_id, 
                     operator: :equals, 
                     value: '123')
        
        context = { user_id: 123 }
        expect(rule.matches?(context)).to be true
      end
    end

    context 'with contains operator' do
      it 'returns true when candidate contains value' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :email, 
                     operator: :contains, 
                     value: '@example.com')
        
        context = { email: 'user@example.com' }
        expect(rule.matches?(context)).to be true
      end

      it 'returns false when candidate does not contain value' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :email, 
                     operator: :contains, 
                     value: '@example.com')
        
        context = { email: 'user@other.com' }
        expect(rule.matches?(context)).to be false
      end

      it 'converts candidate to string for comparison' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :email, 
                     operator: :contains, 
                     value: '@example')
        
        context = { email: 'user@example.com' }
        expect(rule.matches?(context)).to be true
      end
    end

    context 'with missing context values' do
      it 'returns false when context key is missing' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :user_id, 
                     operator: :equals, 
                     value: '123')
        
        context = {}
        expect(rule.matches?(context)).to be false
      end

      it 'returns false when context value is nil' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :user_id, 
                     operator: :equals, 
                     value: '123')
        
        context = { user_id: nil }
        expect(rule.matches?(context)).to be false
      end

      it 'returns false when context value is blank' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :user_id, 
                     operator: :equals, 
                     value: '123')
        
        context = { user_id: '' }
        expect(rule.matches?(context)).to be false
      end
    end

    context 'with different rule types' do
      it 'matches user_id rule type' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :user_id, 
                     operator: :equals, 
                     value: '123')
        
        context = { user_id: '123', email: 'test@example.com' }
        expect(rule.matches?(context)).to be true
      end

      it 'matches email rule type' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :email, 
                     operator: :contains, 
                     value: '@example.com')
        
        context = { user_id: '123', email: 'test@example.com' }
        expect(rule.matches?(context)).to be true
      end

      it 'matches domain rule type' do
        rule = create(:flag_rule, 
                     environment_feature_flag: env_flag, 
                     rule_type: :domain, 
                     operator: :equals, 
                     value: 'example.com')
        
        context = { domain: 'example.com' }
        expect(rule.matches?(context)).to be true
      end
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:flag_rule, environment_feature_flag: env_flag)).to be_valid
    end

    it 'creates a valid flag rule' do
      rule = create(:flag_rule, environment_feature_flag: env_flag)
      
      expect(rule).to be_persisted
      expect(rule.environment_feature_flag).to eq(env_flag)
      expect(rule.rule_type).to eq('user_id')
      expect(rule.operator).to eq('equals')
      expect(rule.value).to eq('123')
      expect(rule.priority).to eq(0)
    end
  end

  describe 'default values' do
    it 'defaults priority to 0 when not specified' do
      # The database has a default value of 0, so when we don't specify priority,
      # it should be 0. However, we can't test with nil because validation requires
      # priority to be a number. Instead, we test that the factory default works.
      rule = create(:flag_rule, environment_feature_flag: env_flag)
      expect(rule.priority).to eq(0)
    end

    it 'uses database default of 0 when priority is not set' do
      # Test that the database column default is 0
      rule = FlagRule.new(environment_feature_flag: env_flag, rule_type: :user_id, operator: :equals, value: '123')
      rule.save!
      expect(rule.priority).to eq(0)
    end
  end
end
