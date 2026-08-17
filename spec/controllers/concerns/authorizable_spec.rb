require "rails_helper"

RSpec.describe Authorizable, type: :controller do
  subject(:controller_instance) { HomeController.new }

  before do
    allow(controller_instance).to receive(:current_user).and_return(current_user)
    allow(controller_instance).to receive(:root_path).and_return("/")
  end

  describe "role predicates" do
    context "without an authenticated user" do
      let(:current_user) { nil }

      it "returns false for every role" do
        expect(controller_instance.send(:is_admin?)).to be(false)
        expect(controller_instance.send(:is_broker?)).to be(false)
        expect(controller_instance.send(:is_viewer?)).to be(false)
      end
    end

    context "with an administrator" do
      let(:current_user) { build(:user, :admin) }

      it "identifies the current role" do
        expect(controller_instance.send(:is_admin?)).to be(true)
        expect(controller_instance.send(:is_broker?)).to be(false)
        expect(controller_instance.send(:is_viewer?)).to be(false)
      end
    end

    context "with a broker" do
      let(:current_user) { build(:user, :broker) }

      it "identifies the current role" do
        expect(controller_instance.send(:is_admin?)).to be(false)
        expect(controller_instance.send(:is_broker?)).to be(true)
      end
    end

    context "with a viewer" do
      let(:current_user) { build(:user) }

      it "identifies the current role" do
        expect(controller_instance.send(:is_viewer?)).to be(true)
      end
    end
  end

  describe "authorization filters" do
    context "with an administrator" do
      let(:current_user) { build(:user, :admin) }

      it "allows both protected areas" do
        expect(controller_instance).not_to receive(:redirect_to)

        controller_instance.send(:authenticate_admin!)
        controller_instance.send(:authenticate_broker_or_admin!)
      end
    end

    context "with a broker" do
      let(:current_user) { build(:user, :broker) }

      it "allows the broker area" do
        expect(controller_instance).not_to receive(:redirect_to)

        controller_instance.send(:authenticate_broker_or_admin!)
      end
    end

    context "with a viewer" do
      let(:current_user) { build(:user) }

      it "redirects away from the admin area" do
        expect(controller_instance).to receive(:redirect_to).with(
          "/",
          alert: "Acesso negado. Apenas administradores podem acessar esta área."
        )

        controller_instance.send(:authenticate_admin!)
      end

      it "redirects away from the broker area" do
        expect(controller_instance).to receive(:redirect_to).with(
          "/",
          alert: "Acesso restrito a corretores e administradores."
        )

        controller_instance.send(:authenticate_broker_or_admin!)
      end
    end
  end
end
