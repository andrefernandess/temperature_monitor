class TemperatureAlertsConsumer < Karafka::BaseConsumer
  def consume
    messages.each do |message|
      payload = message.payload

      alert = TemperatureAlert.create!(
        sensor_id: payload['sensor_id'],
        temperature: payload['temperature'],
        max_temperature: payload['max_temperature'],
        message: payload['message'],
        recorded_at: payload['recorded_at']
      )

      Rails.logger.warn("🔴 Alerta salvo: #{alert.message}")
    end
  end
end