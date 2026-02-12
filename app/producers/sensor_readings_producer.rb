class SensorReadingsProducer
  TOPIC = 'sensor_readings'

  def self.publish(sensor_id:, temperature:, recorded_at: Time.current)
    message = {
      sensor_id: sensor_id,
      temperature: temperature,
      recorded_at: recorded_at.iso8601
    }

    Karafka.producer.produce_sync(
      topic: TOPIC,
      payload: message.to_json,
      key: sensor_id.to_s
    )

    Rails.logger.info("📤 Kafka Producer: Sensor #{sensor_id} → #{temperature}°C")
    message
  end
end
