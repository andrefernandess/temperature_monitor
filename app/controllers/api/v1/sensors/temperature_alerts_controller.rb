module Api
  module V1
    module Sensors
      class TemperatureAlertsController < ApplicationController
        before_action :set_sensor

        # GET /api/v1/sensors/:sensor_id/temperature_alerts
        def index
          limit = (params[:limit] || 20).to_i
          alerts = TemperatureAlert.where(sensor_id: @sensor.id)
                                   .order(created_at: :desc)
                                   .limit(limit)
          render json: alerts
        end

        private

        def set_sensor
          @sensor = Sensor.find(params[:sensor_id])
        end
      end
    end
  end
end
