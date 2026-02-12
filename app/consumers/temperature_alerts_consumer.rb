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

      # Envia email de alerta
      TemperatureAlertMailer.critical_temperature(
        sensor_id: alert.sensor_id,
        temperature: alert.temperature,
        max_temperature: alert.max_temperature,
        message: alert.message,
        recorded_at: alert.recorded_at
      ).deliver_now

      Rails.logger.warn("🔴 Alerta salvo: #{alert.message}")
    end
  end
end