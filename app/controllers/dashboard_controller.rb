class DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :authenticate_admin!, only: :index
  before_action :authenticate_broker_or_admin!, only: :broker

  def index
    @stats = PropertyStatisticsService.call
  end

  def broker
    @stats = PropertyStatisticsService.call(current_user)
  end
end
