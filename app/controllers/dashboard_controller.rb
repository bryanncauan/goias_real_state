class DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :authenticate_admin!, only: :index
  before_action :authenticate_broker_or_admin!, only: :broker

  def index
    @total_properties = Property.count
    @properties_by_status = Property.group(:status).count
  end

  def broker
    @my_total_properties = current_user.properties.count
    @my_available_properties = current_user.properties.available.count
  end
end
