require "rails_helper"

RSpec.describe "Authentication and authorization", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:broker) { create(:user, :broker) }

  describe "Sidekiq web interface protection" do
    it "allows an administrator to access the dashboard" do
      sign_in admin

      get sidekiq_web_path

      expect(response).to have_http_status(:success)
    end

    it "returns not found to a broker" do
      sign_in broker

      get "/sidekiq"

      expect(response).to have_http_status(:not_found)
    end

    it "redirects an unauthenticated visitor to sign in" do
      sign_in_path = new_user_session_path

      get "/sidekiq"

      expect(response).to redirect_to(sign_in_path)
    end
  end

  describe "registration parameters" do
    it "accepts profile fields but never a privileged role" do
      expect do
        post user_registration_path, params: {
          user: {
            name: "Nova Cliente",
            phone: "(62) 99999-0000",
            email: "cliente@example.com",
            password: "password123",
            password_confirmation: "password123",
            role: "admin"
          }
        }
      end.to change(User, :count).by(1)

      registered_user = User.find_by!(email: "cliente@example.com")
      expect(registered_user).to have_attributes(
        name: "Nova Cliente",
        phone: "(62) 99999-0000",
        role: "viewer"
      )
    end

    it "updates profile fields without allowing role escalation" do
      user = create(:user, password: "password123")
      sign_in user

      put user_registration_path, params: {
        user: {
          name: "Nome Atualizado",
          phone: "(62) 98888-0000",
          role: "admin",
          current_password: "password123"
        }
      }

      expect(response).to have_http_status(:redirect)
      expect(user.reload).to have_attributes(
        name: "Nome Atualizado",
        phone: "(62) 98888-0000",
        role: "viewer"
      )
    end
  end
end
