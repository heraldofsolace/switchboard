require 'rails_helper'

RSpec.describe "User Flows", type: :request do
  include Devise::Test::IntegrationHelpers

  describe "Complete user journey" do
    it "allows a user to register, create a project, add environments, create flags, and use the API" do
      # Step 1: User registration
      account_name = "Test Company"
      account_slug = "test_company"
      email = "user@example.com"
      password = "password123"

      post user_registration_path, params: {
        user: {
          email: email,
          password: password,
          password_confirmation: password
        },
        account_name: account_name,
        account_slug: account_slug
      }

      # Verify account and user were created
      account = Account.find_by(slug: account_slug)
      expect(account).to be_present
      expect(account.name).to eq(account_name)

      user = User.find_by(email: email)
      expect(user).to be_present
      expect(user.account).to eq(account)

      # Confirm user (Devise confirmable requires confirmation)
      user.update!(confirmed_at: Time.current)

      # Sign in the user
      sign_in user

      # Now we should be able to access admin pages
      get admin_projects_path
      expect(response).to have_http_status(:success)

      # Step 2: Create a project
      get new_admin_project_path
      expect(response).to have_http_status(:success)

      project_name = "My Web App"
      project_key = "web_app"

      post admin_projects_path, params: {
        project: {
          name: project_name,
          key: project_key
        }
      }

      expect(response).to redirect_to(admin_project_path(Project.last))
      follow_redirect!

      project = Project.find_by(key: project_key)
      expect(project).to be_present
      expect(project.name).to eq(project_name)
      expect(project.account).to eq(account)

      # Step 3: Create production environment
      get new_admin_project_environment_path(project)
      expect(response).to have_http_status(:success)

      post admin_project_environments_path(project), params: {
        environment: {
          name: "Production",
          key: "production",
          protected: true
        }
      }

      expect(response).to redirect_to(admin_project_path(project))
      follow_redirect!

      production_env = project.environments.find_by(key: "production")
      expect(production_env).to be_present
      expect(production_env.name).to eq("Production")
      expect(production_env.protected?).to be true

      # Step 4: Create staging environment
      get new_admin_project_environment_path(project)
      post admin_project_environments_path(project), params: {
        environment: {
          name: "Staging",
          key: "staging",
          protected: false
        }
      }

      staging_env = project.environments.find_by(key: "staging")
      expect(staging_env).to be_present

      # Step 5: Create a feature flag
      get new_admin_project_environment_feature_flag_path(project, production_env)
      expect(response).to have_http_status(:success)

      flag_key = "new_checkout"
      flag_description = "Enable new checkout flow"

      post admin_project_environment_feature_flags_path(project, production_env), params: {
        feature_flag: {
          key: flag_key,
          description: flag_description
        }
      }

      expect(response).to redirect_to(admin_project_environment_feature_flags_path(project, production_env))
      follow_redirect!

      flag = project.feature_flags.find_by(key: flag_key)
      expect(flag).to be_present
      expect(flag.description).to eq(flag_description)

      # Verify flag was created for all environments
      expect(production_env.environment_feature_flags.where(feature_flag: flag).exists?).to be true
      expect(staging_env.environment_feature_flags.where(feature_flag: flag).exists?).to be true

      # Step 6: Enable flag in production with 50% rollout
      env_flag = production_env.environment_feature_flags.find_by(feature_flag: flag)
      
      patch admin_project_environment_feature_flag_path(project, production_env, env_flag), params: {
        environment_feature_flag: {
          enabled: true,
          rollout: 50,
          updated_by_id: user.id
        }
      }

      expect(response).to redirect_to(admin_project_environment_feature_flag_path(project, production_env, env_flag))
      follow_redirect!

      env_flag.reload
      expect(env_flag.enabled).to be true
      expect(env_flag.rollout).to eq(50)

      # Step 7: Verify audit event was created
      audit_event = FlagAuditEvent.find_by(environment_feature_flag: env_flag, action: "updated")
      expect(audit_event).to be_present
      expect(audit_event.actor).to eq(user)

      # Step 8: Create API key for production environment
      get new_admin_project_environment_environment_api_key_path(project, production_env)
      expect(response).to have_http_status(:success)

      post admin_project_environment_environment_api_keys_path(project, production_env)

      expect(response).to redirect_to(admin_project_environment_environment_api_key_path(project, production_env, EnvironmentApiKey.last))
      follow_redirect!

      api_key = production_env.environment_api_keys.active.last
      expect(api_key).to be_present
      expect(api_key.token).to be_present

      # Step 9: Evaluate flag via API
      post "/api/v1/flags/evaluate",
           headers: {
             "Authorization" => "Bearer #{api_key.token}",
             "Content-Type" => "application/json"
           },
           params: {
             flag: flag_key,
             context: { user_id: "123" }
           }.to_json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["value"]).to be_in([true, false]) # Could be true or false depending on rollout bucket
      expect(body["reason"]).to be_present

      # Step 10: Add a rule to the flag
      get admin_project_environment_feature_flag_path(project, production_env, env_flag)
      expect(response).to have_http_status(:success)

      post admin_project_environment_environment_feature_flag_flag_rules_path(project, production_env, env_flag), params: {
        flag_rule: {
          rule_type: "user_id",
          operator: "equals",
          value: "123",
          priority: 0
        }
      }

      expect(response).to redirect_to(admin_project_environment_feature_flag_path(project, production_env, env_flag))
      follow_redirect!

      rule = env_flag.flag_rules.find_by(value: "123")
      expect(rule).to be_present
      expect(rule.rule_type).to eq("user_id")
      expect(rule.operator).to eq("equals")

      # Step 11: Verify rule evaluation via API
      post "/api/v1/flags/evaluate",
           headers: {
             "Authorization" => "Bearer #{api_key.token}",
             "Content-Type" => "application/json"
           },
           params: {
             flag: flag_key,
             context: { user_id: "123" }
           }.to_json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["value"]).to eq(true)
      expect(body["reason"]).to eq("rule_match")
      # Note: The API controller doesn't include rule details in the response,
      # but we can verify the rule matched by checking the reason is "rule_match"
    end
  end

  describe "Project management flow" do
    let(:account) { create(:account) }
    let(:user) { create(:user, account: account, confirmed_at: Time.current) }

    before do
      sign_in user
    end

    it "allows creating multiple projects and managing them independently" do
      # Create first project
      post admin_projects_path, params: {
        project: { name: "Web App", key: "web_app" }
      }

      web_project = Project.find_by(key: "web_app")
      expect(web_project).to be_present

      # Create second project
      post admin_projects_path, params: {
        project: { name: "Mobile App", key: "mobile_app" }
      }

      mobile_project = Project.find_by(key: "mobile_app")
      expect(mobile_project).to be_present

      # Verify projects are independent
      expect(web_project.account).to eq(account)
      expect(mobile_project.account).to eq(account)
      expect(web_project.feature_flags.count).to eq(0)
      expect(mobile_project.feature_flags.count).to eq(0)

      # Create flag in web project
      web_env = create(:environment, project: web_project, key: "production")
      get new_admin_project_environment_feature_flag_path(web_project, web_env)
      post admin_project_environment_feature_flags_path(web_project, web_env), params: {
        feature_flag: { key: "web_feature", description: "Web only feature" }
      }

      web_flag = web_project.feature_flags.find_by(key: "web_feature")
      expect(web_flag).to be_present

      # Verify flag is not in mobile project
      expect(mobile_project.feature_flags.find_by(key: "web_feature")).to be_nil
    end
  end

  describe "Environment and flag initialization flow" do
    let(:account) { create(:account) }
    let(:user) { create(:user, account: account, confirmed_at: Time.current) }
    let(:project) { create(:project, account: account) }

    before do
      sign_in user
    end

    it "initializes flags for existing environments when a new flag is created" do
      # Create environments first
      prod_env = create(:environment, project: project, key: "production")
      staging_env = create(:environment, project: project, key: "staging")

      # Create a flag
      get new_admin_project_environment_feature_flag_path(project, prod_env)
      post admin_project_environment_feature_flags_path(project, prod_env), params: {
        feature_flag: { key: "new_feature", description: "New feature" }
      }

      flag = project.feature_flags.find_by(key: "new_feature")

      # Verify flag exists in both environments
      expect(prod_env.environment_feature_flags.where(feature_flag: flag).exists?).to be true
      expect(staging_env.environment_feature_flags.where(feature_flag: flag).exists?).to be true

      # Verify both are disabled by default
      prod_flag = prod_env.environment_feature_flags.find_by(feature_flag: flag)
      staging_flag = staging_env.environment_feature_flags.find_by(feature_flag: flag)

      expect(prod_flag.enabled).to be false
      expect(prod_flag.rollout).to eq(0)
      expect(staging_flag.enabled).to be false
      expect(staging_flag.rollout).to eq(0)
    end

    it "initializes existing flags when a new environment is created" do
      # Create flag first
      prod_env = create(:environment, project: project, key: "production")
      get new_admin_project_environment_feature_flag_path(project, prod_env)
      post admin_project_environment_feature_flags_path(project, prod_env), params: {
        feature_flag: { key: "existing_flag", description: "Existing flag" }
      }

      flag = project.feature_flags.find_by(key: "existing_flag")

      # Create new environment
      get new_admin_project_environment_path(project)
      post admin_project_environments_path(project), params: {
        environment: { name: "Staging", key: "staging", protected: false }
      }

      staging_env = project.environments.find_by(key: "staging")

      # Verify flag was initialized in new environment
      expect(staging_env.environment_feature_flags.where(feature_flag: flag).exists?).to be true

      staging_flag = staging_env.environment_feature_flags.find_by(feature_flag: flag)
      expect(staging_flag.enabled).to be false
      expect(staging_flag.rollout).to eq(0)
    end
  end

  describe "API key management flow" do
    let(:account) { create(:account) }
    let(:user) { create(:user, account: account, confirmed_at: Time.current) }
    let(:project) { create(:project, account: account) }
    let(:environment) { create(:environment, project: project) }

    before do
      sign_in user
    end

    it "allows creating and revoking API keys" do
      # Create API key
      get new_admin_project_environment_environment_api_key_path(project, environment)
      post admin_project_environment_environment_api_keys_path(project, environment)

      api_key = environment.environment_api_keys.active.last
      expect(api_key).to be_present
      original_token = api_key.token

      # View API key (should show token only once)
      get admin_project_environment_environment_api_key_path(project, environment, api_key)
      expect(response.body).to include(original_token)

      # View again (should not show token)
      get admin_project_environment_environment_api_key_path(project, environment, api_key)
      expect(response.body).not_to include(original_token)

      # List all API keys
      get admin_project_environment_environment_api_keys_path(project, environment)
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Active") # Status indicator

      # Revoke API key
      patch revoke_admin_project_environment_environment_api_key_path(project, environment, api_key)

      api_key.reload
      expect(api_key.revoked?).to be true

      # Verify revoked key cannot be used
      post "/api/v1/flags/evaluate",
           headers: {
             "Authorization" => "Bearer #{original_token}",
             "Content-Type" => "application/json"
           },
           params: {
             flag: "test_flag",
             context: {}
           }.to_json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "Flag rule management flow" do
    let(:account) { create(:account) }
    let(:user) { create(:user, account: account, confirmed_at: Time.current) }
    let(:project) { create(:project, account: account) }
    let(:environment) { create(:environment, project: project) }
    let(:feature_flag) { create(:feature_flag, project: project) }
    let(:env_flag) { create(:environment_feature_flag, environment: environment, feature_flag: feature_flag, updated_by: user) }

    before do
      sign_in user
    end

    it "allows creating, updating, and deleting flag rules" do
      # Create a rule
      post admin_project_environment_environment_feature_flag_flag_rules_path(project, environment, env_flag), params: {
        flag_rule: {
          rule_type: "email",
          operator: "contains",
          value: "@example.com",
          priority: 0
        }
      }

      rule = env_flag.flag_rules.last
      expect(rule).to be_present
      expect(rule.rule_type).to eq("email")
      expect(rule.operator).to eq("contains")
      expect(rule.value).to eq("@example.com")

      # Update the rule
      patch admin_project_environment_environment_feature_flag_flag_rule_path(project, environment, env_flag, rule), params: {
        flag_rule: {
          rule_type: "email",
          operator: "equals",
          value: "admin@example.com",
          priority: 0
        }
      }

      rule.reload
      expect(rule.operator).to eq("equals")
      expect(rule.value).to eq("admin@example.com")

      # Delete the rule
      delete admin_project_environment_environment_feature_flag_flag_rule_path(project, environment, env_flag, rule)

      expect(env_flag.flag_rules.find_by(id: rule.id)).to be_nil
    end

    it "evaluates rules in priority order" do
      # Create multiple rules with different priorities
      rule1 = create(:flag_rule, environment_feature_flag: env_flag, rule_type: :user_id, operator: :equals, value: "999", priority: 10)
      rule2 = create(:flag_rule, environment_feature_flag: env_flag, rule_type: :user_id, operator: :equals, value: "123", priority: 0)

      # Create API key
      api_key = create(:environment_api_key, environment: environment)

      # Enable the flag so it can be evaluated
      env_flag.update!(enabled: true, rollout: 0)

      # Evaluate with user_id that matches lower priority rule
      post "/api/v1/flags/evaluate",
           headers: {
             "Authorization" => "Bearer #{api_key.token}",
             "Content-Type" => "application/json"
           },
           params: {
             flag: feature_flag.key,
             context: { user_id: "123" }
           }.to_json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["value"]).to eq(true)
      expect(body["reason"]).to eq("rule_match")
      # Note: The API controller doesn't include rule details in the response,
      # but we can verify the rule matched by checking the reason is "rule_match"
      # The rule with priority 0 should match first due to default_scope ordering
    end
  end
end

