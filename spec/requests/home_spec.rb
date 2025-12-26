require 'rails_helper'

RSpec.describe "Homes", type: :request do
  include Devise::Test::IntegrationHelpers

  describe "GET /" do
    it "returns http success" do
      get root_path
      expect(response).to have_http_status(:success)
    end

    context "when user is not signed in" do
      it "displays 'Get started' link" do
        get root_path
        expect(response.body).to include("Get started")
        expect(response.body).to include(new_user_registration_path)
      end

      it "displays 'Create your first project' link" do
        get root_path
        expect(response.body).to include("Create your first project")
      end

      it "does not display 'View projects' link" do
        get root_path
        expect(response.body).not_to include("View projects")
      end
    end

    context "when user is signed in" do
      let(:account) { create(:account) }
      let(:user) { create(:user, account: account, confirmed_at: Time.current) }

      before do
        sign_in user
      end

      it "displays 'View projects' link" do
        get root_path
        expect(response.body).to include("View projects")
        expect(response.body).to include(admin_projects_path)
      end

      it "does not display 'Get started' link" do
        get root_path
        expect(response.body).not_to include("Get started")
      end

      it "does not display 'Create your first project' link" do
        get root_path
        expect(response.body).not_to include("Create your first project")
      end
    end

    it "displays the hero section with title" do
      get root_path
      expect(response.body).to include("Control feature releases without redeploying")
    end

    it "displays the description" do
      get root_path
      expect(response.body).to include("Switchboard is a lightweight, self-hosted feature flag service")
    end

    it "displays 'Read the docs' link" do
      get root_path
      expect(response.body).to include("Read the docs")
    end

    it "displays value props section" do
      get root_path
      expect(response.body).to include("Environment-aware")
      expect(response.body).to include("Deterministic rollouts")
      expect(response.body).to include("Auditable by default")
    end

    it "displays 'How Switchboard works' section" do
      get root_path
      expect(response.body).to include("How Switchboard works")
    end

    it "displays example flag evaluation section" do
      get root_path
      expect(response.body).to include("Example flag evaluation")
    end

    it "displays API endpoint information" do
      get root_path
      expect(response.body).to include("/api/v1/flags/evaluate")
    end
  end
end
