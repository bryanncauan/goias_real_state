class PropertyStatisticsService < ApplicationService
  def initialize(user = nil)
    @user = user
  end

  def call
    scope = @user ? @user.properties : Property.all

    {
      total: scope.count,
      available: scope.available.count,
      by_status: scope.group(:status).count
    }
  end
end
