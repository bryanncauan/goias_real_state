module Api
  module V1
    class PropertiesController < ApplicationController
      protect_from_forgery with: :null_session

      def index
        properties = Property.order(created_at: :desc)
                             .page(params[:page])
                             .per(12)

        render json: properties.as_json(only: response_fields)
      end

      def summary
        render json: {
          total: Property.count,
          by_status: Property.group(:status).count,
          by_type: Property.group(:property_type).count
        }
      end

      def search
        properties = Property.ransack(params[:q])
                             .result(distinct: true)
                             .order(created_at: :desc)
                             .limit(10)

        render json: properties.as_json(only: response_fields)
      end

      private

      def response_fields
        %i[id title price address_city address_state]
      end
    end
  end
end
