# frozen_string_literal: true

class KarafkaApp < Karafka::App
  setup do |config|
    config.kafka = { 'bootstrap.servers': '127.0.0.1:9092' }
    config.client_id = "temperature_monitor-#{Process.pid}-#{Socket.gethostname}"
    config.group_id = 'temperature_monitor_consumer'
    config.consumer_persistence = !Rails.env.development?
  end

  Karafka.monitor.subscribe(
    Karafka::Instrumentation::LoggerListener.new(log_polling: false)
  )

  Karafka.producer.monitor.subscribe(
    WaterDrop::Instrumentation::LoggerListener.new(
      Karafka.logger,
      log_messages: false
    )
  )

  routes.draw do
    topic :sensor_readings do
      consumer SensorReadingsConsumer
    end

    topic :temperature_alerts do
      consumer TemperatureAlertsConsumer
    end
  end
end

Karafka::Web.setup do |config|
  # You may want to set it per ENV. This value was randomly generated.
  config.ui.sessions.secret = 'f29731bafd227b0d8acf88d9d3bd08d056c05e5b0eb81d0e82515a9d7128907f'
end

Karafka::Web.enable!

