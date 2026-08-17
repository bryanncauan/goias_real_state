require "rails_helper"

RSpec.describe GeneratePropertyReportJob, type: :job do
  it "delivers a report with the current property totals" do
    admin = create(:user, :admin)
    create_list(:property, 2, status: :available)
    create(:property, status: :sold)

    expect { described_class.perform_now(admin.id) }
      .to change(ActionMailer::Base.deliveries, :count).by(1)

    body = ActionMailer::Base.deliveries.last.body.decoded
    expect(body).to include("3")
    expect(body).to include("2")
  end

  it "does not send a report to a non-admin user" do
    broker = create(:user, :broker)

    expect { described_class.perform_now(broker.id) }
      .not_to change(ActionMailer::Base.deliveries, :count)
  end

  it "does nothing when the admin is not found" do
    expect { described_class.perform_now(-1) }
      .not_to change(ActionMailer::Base.deliveries, :count)
  end
end
