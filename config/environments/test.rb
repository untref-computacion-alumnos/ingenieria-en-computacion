# frozen_string_literal: true

Rails.application.configure do
  config.action_controller.allow_forgery_protection = false
  config.action_controller.raise_on_missing_callback_actions = true
  config.action_dispatch.show_exceptions = :rescuable
  config.action_mailer.delivery_method = :test
  config.action_mailer.default_url_options = { host: "example.com" }
  config.active_storage.service = :test
  config.active_support.deprecation = :stderr
  config.after_initialize do
    Bullet.enable = true
    Bullet.raise = true
  end
  config.annotations.register_directories("features")
  config.annotations.register_extensions("feature") { |tag| /#\s*(#{tag}):?\s*(.*)$/ }
  config.cache_store = :null_store
  config.consider_all_requests_local = true
  config.eager_load = ENV["CI"].present?
  config.enable_reloading = false
  config.public_file_server.headers = { "cache-control" => "public, max-age=3600" }
  config.x.google_sign_in = true
end
