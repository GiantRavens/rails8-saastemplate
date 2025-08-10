# Logs slow SQL queries and slow view/template renders in development.
# Adjust thresholds as needed.

if Rails.env.development?
  SLOW_SQL_THRESHOLD_MS = ENV.fetch("SLOW_SQL_MS", 100).to_i
  SLOW_RENDER_THRESHOLD_MS = ENV.fetch("SLOW_RENDER_MS", 100).to_i

  ActiveSupport::Notifications.subscribe("sql.active_record") do |name, started, finished, _id, payload|
    duration_ms = ((finished - started) * 1000).round(1)
    next if duration_ms < SLOW_SQL_THRESHOLD_MS
    next if payload[:name] == "SCHEMA"

    sql = payload[:sql]
    binds = payload[:binds]
    Rails.logger.warn("[SLOW SQL #{duration_ms}ms] #{sql} | binds=#{binds.inspect}")
  end

  ActiveSupport::Notifications.subscribe("render_template.action_view") do |name, started, finished, _id, payload|
    duration_ms = ((finished - started) * 1000).round(1)
    next if duration_ms < SLOW_RENDER_THRESHOLD_MS

    identifier = payload[:identifier].to_s.sub(Rails.root.to_s, "")
    layout = payload[:layout]
    Rails.logger.warn("[SLOW RENDER #{duration_ms}ms] template=#{identifier} layout=#{layout}")
  end

  ActiveSupport::Notifications.subscribe("render_partial.action_view") do |name, started, finished, _id, payload|
    duration_ms = ((finished - started) * 1000).round(1)
    next if duration_ms < SLOW_RENDER_THRESHOLD_MS

    identifier = payload[:identifier].to_s.sub(Rails.root.to_s, "")
    Rails.logger.warn("[SLOW PARTIAL #{duration_ms}ms] partial=#{identifier}")
  end
end
