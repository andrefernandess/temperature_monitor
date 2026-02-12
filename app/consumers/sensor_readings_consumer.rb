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
    end
  end
end
