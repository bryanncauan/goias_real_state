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
      expect(response.body).to include(
        "Dashboard Administrativo",
        "dashboard-cards",
        "Total de imóveis",
        "card-stat-value\">2",
        "adminPropertiesChart",
        "data-controller=\"dashboard\"",
        "data-dashboard-target=\"canvas\""
      )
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
      expect(response.body).to include(
        "Dashboard do Corretor",
        "Meus imóveis",
        "Imóveis disponíveis",
        "Cadastrar Novo Imóvel"
      )
      expect(response.body.scan("card-stat-value\">2").size).to eq(1)
      expect(response.body.scan("card-stat-value\">1").size).to eq(1)
    end

    it "denies access to viewers" do
      sign_in viewer

      get broker_dashboard_path

      expect(response).to redirect_to(root_path)
    end
  end
end
