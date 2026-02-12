class TemperatureAlertsProducer
  TOPIC = 'temperature_alerts'

  def self.publish(sensor_id:, temperature:, max_temperature:, recorded_at:)
    message = {
      sensor_id: sensor_id,
      temperature: temperature,
      max_temperature: max_temperature,
      message: "🚨 ALERTA: Sensor #{sensor_id} registrou #{temperature}°C (limite: #{max_temperature}°C)",
      recorded_at: recorded_at
    }

    Karafka.producer.produce_sync(
      topic: TOPIC,
      payload: message.to_json,
      key: sensor_id.to_s
    )

    Rails.logger.warn("🚨 Kafka Alert Producer: #{message[:message]}")
    message
  end
end
