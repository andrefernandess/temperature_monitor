class TemperatureAlertMailer < ApplicationMailer
  default from: 'alertas@temperature-monitor.com'

  def critical_temperature(alert_data)
    @alert = alert_data
    mail(
      to: 'admin@temperature-monitor.com',
      subject: "🚨 Alerta de Temperatura - Sensor #{@alert[:sensor_id]}"
    )
  end
end