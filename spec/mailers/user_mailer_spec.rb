require "rails_helper"

RSpec.describe UserMailer, type: :mailer do
  let(:user) { create(:user, name: "Bryann", email: "bryann@example.com") }

  describe "welcome_email" do
    subject(:mail) { described_class.welcome_email(user) }

    it "builds the welcome message" do
      expect(mail.subject).to eq("Bem-vindo ao Goiás Real Estate!")
      expect(mail.to).to eq([ user.email ])
      expect(mail.from).to eq([ "nao-responda@goiasrealestate.com.br" ])
      expect(mail.body.decoded).to include(user.name)
      expect(mail.body.decoded).to include("Sua conta foi criada com sucesso")
    end
  end

  describe "property_report" do
    subject(:mail) { described_class.property_report(user, 12, 7) }

    it "builds the property summary" do
      expect(mail.subject).to eq("Relatório de imóveis - Goiás Real Estate")
      expect(mail.to).to eq([ user.email ])
      expect(mail.from).to eq([ "nao-responda@goiasrealestate.com.br" ])
      expect(mail.body.decoded).to include(user.name)
      expect(mail.body.decoded).to include("12")
      expect(mail.body.decoded).to include("7")
    end
  end
end
