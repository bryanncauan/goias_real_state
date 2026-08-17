require "rails_helper"

RSpec.describe "Application setup", type: :request do
  it "loads the application base classes" do
    expect(ApplicationController).to be < ActionController::Base
    expect(ApplicationHelper).to be_a(Module)
    expect(ApplicationJob).to be < ActiveJob::Base
    expect(ApplicationMailer).to be < ActionMailer::Base
    expect(ApplicationRecord).to be < ActiveRecord::Base
    expect(ApplicationCable::Channel).to be < ActionCable::Channel::Base
    expect(ApplicationCable::Connection).to be < ActionCable::Connection::Base
  end

  it "serves the temporary home page and health check" do
    get root_path
    expect(response).to have_http_status(:ok)

    get rails_health_check_path
    expect(response).to have_http_status(:ok)
  end

  it "mounts the Sidekiq web interface" do
    expect(sidekiq_web_path).to eq("/sidekiq")
  end
end
