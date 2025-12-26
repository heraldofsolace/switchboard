require "rails_helper"

RSpec.describe "Flag evaluation API", type: :request do
  let(:account) { create(:account) }
  let(:user)    { create(:user, account:) }
  let(:project) { create(:project, account:, key: "web") }
  let(:env)     { create(:environment, project:, key: "production") }
  let(:flag)    { create(:feature_flag, project:, key: "new_checkout") }

  let!(:env_flag) do
    create(
      :environment_feature_flag,
      environment: env,
      feature_flag: flag,
      enabled: false,
      rollout: 100,
      updated_by: user
    )
  end

  let!(:api_key) { create(:environment_api_key, environment: env) }

  it "evaluates a flag successfully" do
    post "/api/v1/flags/evaluate",
         headers: {
           "Authorization" => "Bearer #{api_key.token}",
           "Content-Type" => "application/json"
         },
         params: {
           flag: "new_checkout",
           context: { user_id: 1 }
         }.to_json

    expect(response).to have_http_status(:ok)

    body = JSON.parse(response.body)
    expect(body["value"]).to eq(true)
    expect(body["reason"]).to eq("rollout_included")
  end

  it "rejects invalid API keys" do
    post "/api/v1/flags/evaluate",
         headers: { "Authorization" => "Bearer invalid" }

    expect(response).to have_http_status(:unauthorized)
  end
end
