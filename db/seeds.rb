Rails.application.routes.draw { eval(File.read(Rails.root.join("config/routes.rb"))) }

puts "Seeding Switchboard..."

Account.destroy_all

account = Account.create!(
  name: "Acme Corp",
  slug: "acme"
)

user = User.create!(
  email: "admin@acme.test",
  password: "password",
  password_confirmation: "password",
  account: account
)

project = Project.create!(
  account: account,
  name: "Web App",
  key: "web_app"
)

prod = Environment.create!(
  project: project,
  name: "Production",
  key: "production",
  protected: true
)

staging = Environment.create!(
  project: project,
  name: "Staging",
  key: "staging",
  protected: false
)

flags = [
  { key: "new_checkout", description: "Enable new checkout flow" },
  { key: "dark_mode", description: "Enable dark mode UI" },
  { key: "beta_banner", description: "Show beta banner" }
]

flags.each do |attrs|
  flag = FeatureFlag.create!(
    project: project,
    key: attrs[:key],
    description: attrs[:description]
  )

  [ prod, staging ].each do |env|
    EnvironmentFeatureFlag.create!(
      environment: env,
      feature_flag: flag,
      enabled: env.key == "staging",
      rollout: env.key == "production" ? 25 : 100,
      updated_by: user
    )
  end
end

EnvironmentApiKey.create!(
  environment: prod
)

EnvironmentApiKey.create!(
  environment: staging
)

puts "Seed complete."
puts "Login: admin@acme.test / password"
