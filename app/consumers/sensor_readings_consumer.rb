class SensorReadingsConsumer < Karafka::BaseConsumer
  def consume
    messages.each do |message|
      payload = message.payload

      Rails.logger.info("📥 Kafka Consumer: Recebendo leitura do Sensor #{payload['sensor_id']}")

      reading = TemperatureReading.create!(
        sensor_id: payload['sensor_id'],
        temperature: payload['temperature'],
        recorded_at: payload['recorded_at']
      )

      Rails.logger.info("✅ Leitura salva no MongoDB: #{reading.temperature}°C (Sensor #{reading.sensor_id})")

      check_temperature_alert(payload)
    end
  end

  private
  def check_temperature_alert(payload)
    sensor = Sensor.find_by(id: payload["sensor_id"])
    return unless sensor&.max_temperature

    if(payload["temperature"] > sensor.max_temperature)
      TemperatureAlertsProducer.publish(
        sensor_id: payload['sensor_id'],
        temperature: payload['temperature'].to_f,
        max_temperature: sensor.max_temperature.to_f,
        recorded_at: payload['recorded_at']
      )
    end
  end
end
