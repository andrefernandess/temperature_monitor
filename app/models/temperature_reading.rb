class TemperatureReading
  include Mongoid::Document
  include Mongoid::Timestamps

  field :sensor_id, type: Integer
  field :temperature, type: Float
  field :recorded_at, type: Time

  # Validations
  validates :sensor_id, presence: true
  validates :temperature, presence: true
  validates :recorded_at, presence: true
  validate :sensor_must_exist

  # Indexes
  index({ sensor_id: 1, recorded_at: -1 })

  # Search sensor on PostgreSQL
  def sensor
    @sensor ||= Sensor.find_by(id: sensor_id)
  end

  private

  def sensor_must_exist()
    unless Sensor.exists?(id: sensor_id)
      errors.add(:sensor_id, "must reference an existing sensor")
    end
  end

end
