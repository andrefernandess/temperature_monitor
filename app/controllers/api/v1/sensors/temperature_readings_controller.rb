module Api
  module V1
    module Sensors
      class TemperatureReadingsController < ApplicationController
        before_action :set_sensor

        # GET /api/v1/sensors/:sensor_id/temperature_readings
        def index
          limit = (params[:limit] || 20).to_i
          readings = TemperatureReading.where(sensor_id: @sensor.id)
                                       .order(recorded_at: :desc)
                                       .limit(limit)
          render json: readings
        end

        # POST /api/v1/sensors/:sensor_id/temperature_readings
        def create
          message = SensorReadingsProducer.publish(
            sensor_id: @sensor.id,
            temperature: reading_params[:temperature].to_f,
            recorded_at: reading_params[:recorded_at] || Time.current
          )

          render json: {
            status: 'queued',
            message: 'Leitura enviada para processamento via Kafka',
            data: message
          }, status: :accepted
        end

        private

        def set_sensor
          @sensor = Sensor.find(params[:sensor_id])
        end

        def reading_params
          params.require(:reading).permit(:temperature, :recorded_at)
        end
      end
    end
  end
end
