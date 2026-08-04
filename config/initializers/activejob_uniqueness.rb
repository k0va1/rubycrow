ActiveJob::Uniqueness.configure do |config|
  config.redlock_servers = [ENV.fetch("REDIS_URL", Rails.application.credentials.dig(:redis_url))]
end

ActiveJob::Uniqueness.test_mode! if Rails.env.test?
