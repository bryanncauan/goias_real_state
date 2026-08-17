require "rails_helper"

RSpec.describe SendWelcomeEmailJob, type: :job do
  before do
    ActiveJob::Base.queue_adapter = :test
  end

  it "is enqueued after a user is created" do
    expect { create(:user) }
      .to have_enqueued_job(described_class)
      .on_queue("default")
  end

  it "delivers the welcome email for an existing user" do
    user = create(:user)
    clear_enqueued_jobs

    expect { described_class.perform_now(user.id) }
      .to change(ActionMailer::Base.deliveries, :count).by(1)

    expect(ActionMailer::Base.deliveries.last.to).to eq([ user.email ])
  end

  it "does nothing when the user is not found" do
    expect { described_class.perform_now(-1) }
      .not_to change(ActionMailer::Base.deliveries, :count)
  end
end
