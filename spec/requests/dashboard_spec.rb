require "rails_helper"

RSpec.describe "Dashboard", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:broker) { create(:user, :broker) }
  let(:viewer) { create(:user) }

  describe "GET /dashboard" do
    it "shows global statistics to administrators" do
      create_list(:property, 2)
      sign_in admin

      get admin_dashboard_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Total de imóveis: 2")
    end

    it "denies access to viewers" do
      sign_in viewer

      get admin_dashboard_path

      expect(response).to redirect_to(root_path)
    end
  end

  describe "GET /broker_dashboard" do
    it "shows only the broker's statistics" do
      create(:property, broker: broker, status: :available)
      create(:property, broker: broker, status: :sold)
      create(:property, status: :available)
      sign_in broker

      get broker_dashboard_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Meus imóveis: 2", "Disponíveis: 1")
    end

    it "denies access to viewers" do
      sign_in viewer

      get broker_dashboard_path

      expect(response).to redirect_to(root_path)
    end
  end
end
