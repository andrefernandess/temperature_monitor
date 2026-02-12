class TemperatureAlert
  include Mongoid::Document
  include Mongoid::Timestamps

  field :sensor_id, type: Integer
  field :temperature, type: Float
  field :max_temperature, type: Float
  field :message, type: String
  field :recorded_at, type: Time

  index({ sensor_id: 1, created_at: -1 })

  validates :sensor_id, :temperature, :max_temperature, :message, presence: true
end
