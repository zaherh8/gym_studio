# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :gym_studio, :scopes,
  user: [
    default: true,
    module: GymStudio.Accounts.Scope,
    assign_key: :current_scope,
    access_path: [:user, :id],
    schema_key: :user_id,
    schema_type: :binary_id,
    schema_table: :users,
    test_data_fixture: GymStudio.AccountsFixtures,
    test_setup_helper: :register_and_log_in_user
  ]

config :gym_studio,
  ecto_repos: [GymStudio.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure timezone database for DateTime.now/1 with named timezones
config :elixir, :time_zone_database, Tzdata.TimeZoneDatabase

# Configure the endpoint
# Community page (#148). Off until there are photos to show: when off,
# /community returns 404 and nothing on the site links to it. Read at
# request time, so tests can flip it.
config :gym_studio, :community_enabled, false

config :gym_studio, GymStudioWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: GymStudioWeb.ErrorHTML, json: GymStudioWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: GymStudio.PubSub,
  live_view: [signing_salt: "hYajE8/z"]

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  gym_studio: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.1.12",
  gym_studio: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__)
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Configure Swoosh for email
config :gym_studio, GymStudio.Mailer, adapter: Swoosh.Adapters.Local

# Configure Oban for background jobs
config :gym_studio, Oban,
  repo: GymStudio.Repo,
  plugins: [Oban.Plugins.Pruner],
  queues: [default: 10, notifications: 5, scheduled: 5]

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
