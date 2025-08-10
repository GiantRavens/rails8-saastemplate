# Configure rack-mini-profiler in development
if Rails.env.development? && defined?(Rack::MiniProfiler)
  # Display in the top-right by default
  Rack::MiniProfiler.config.position = 'right'
  # Start visible; can be toggled via the control panel
  Rack::MiniProfiler.config.start_hidden = false
  # Skip assets requests
  Rack::MiniProfiler.config.skip_paths ||= []
  Rack::MiniProfiler.config.skip_paths += %w[/assets /packs]
end
