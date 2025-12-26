require "rails_helper"

RSpec.describe Switchboard::FeatureFlags::Evaluator do
  let(:account) { create(:account) }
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
      updated_by: create(:user, email: "test@example.com", password: "password", account:)
    )
  end

  it "enables flag via rollout" do
    result = described_class.call(
      project_key: "web",
      environment_key: "production",
      flag_key: "new_checkout",
      context: { user_id: 1 }
    )
    puts env_flag.feature_flag.archived_at
    puts result.inspect

    expect(result.value).to eq(true)
    expect(result.reason).to eq(:rollout_included)
  end
end
