class AddMaxTemperatureToSensors < ActiveRecord::Migration[7.1]
  def change
    add_column :sensors, :max_temperature, :float, default: 30.0
  end
end
