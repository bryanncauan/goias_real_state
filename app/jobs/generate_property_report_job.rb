class GeneratePropertyReportJob < ApplicationJob
  queue_as :default

  def perform(admin_id)
    admin = User.admin.find_by(id: admin_id)
    return unless admin

    UserMailer.property_report(
      admin,
      Property.count,
      Property.available.count
    ).deliver_now
  end
end
