threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads threads_count, threads_count

environment ENV.fetch("RAILS_ENV", "development")

if ENV.fetch("RAILS_ENV", "development") == "development"
  bind "tcp://0.0.0.0:#{ENV.fetch("PORT", 3000)}"
else
  port ENV.fetch("PORT", 3000)
end

plugin :tmp_restart
