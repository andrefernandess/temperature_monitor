module Api
  module V1
    class SensorsController < BaseController

      def index
        sensors = Sensor.all
        render json: sensors, status: :ok
      end

      def show
        sensor = Sensor.find(params[:id])
        render json: sensor, status: :ok
      end

      def create
        sensor = Sensor.new(sensor_params)
        if sensor.save
          render json: sensor, status: :created
        else
          render json: { errors: sensor.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        sensor = Sensor.find(params[:id])
        if sensor.update(sensor_params)
          render json: sensor, status: :ok
        else
          render json: { errors: sensor.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        sensor = Sensor.find(params[:id])
        sensor.destroy
        head :no_content
      end

      def latest_reading
        sensor = Sensor.find(params[:id])
        reading = sensor.latest_reading
        if reading
          render json: reading.as_json(except: [:_id]).merge(id: reading.id.to_s), status: :ok
        else
          render json: { message: "Nenhuma leitura encontrada" }, status: :not_found
        end
      end

      def average
        sensor = Sensor.find(params[:id])
        hours = (params[:hours] || 24).to_i
        avg = sensor.average_temperature(since: hours.hours.ago)
        render json: { sensor_id: sensor.id, average_temperature: avg, period_hours: hours }, status: :ok
      end

      private

      def sensor_params
        params.require(:sensor).permit(:name, :location, :status, :max_temperature)
      end
    end
  end
end
