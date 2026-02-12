class Sensor < ApplicationRecord
  enum status: { active: 0, inactive: 1 }

  validates :name, presence: true
  validates :location, presence: true
  validates :status, presence: true

  def temperature_readings
    TemperatureReading.where(sensor_id: id)
  end

  def latest_reading
    temperature_readings.order(recorded_at: :desc).first
  end

  def average_temperature(since: 24.hours.ago)
    readings = temperature_readings.where(:recorded_at.gte => since)
    return nil if readings.empty?
    readings.avg(:temperature)
  end
end
