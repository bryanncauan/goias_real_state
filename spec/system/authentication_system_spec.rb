require "rails_helper"

RSpec.describe "Authentication and navigation", type: :system do
  it "shows administrative navigation after an admin signs in" do
    admin = create(:user, :admin, password: "password123")

    sign_in_as(admin)

    expect(page).to have_content("Olá, #{admin.name}")
    expect(page).to have_link("Dashboard Admin", href: admin_dashboard_path)
    expect(page).to have_link("Painel Sidekiq", href: sidekiq_web_path)
    expect(page).to have_button("Sair")
  end

  it "shows property management navigation after a broker signs in" do
    broker = create(:user, :broker, password: "password123")

    sign_in_as(broker)

    expect(page).to have_content("Olá, #{broker.name}")
    expect(page).to have_link("Meu Painel", href: broker_dashboard_path)
    expect(page).to have_link("Meus Imóveis", href: my_properties_properties_path)
    expect(page).to have_link("Cadastrar Imóvel", href: new_property_path)
    expect(page).to have_button("Sair")
  end

  it "shows only regular navigation after a viewer signs in" do
    viewer = create(:user, password: "password123")

    sign_in_as(viewer)

    expect(page).to have_content("Olá, #{viewer.name}")
    expect(page).to have_button("Sair")
    expect(page).to have_no_link("Dashboard Admin")
    expect(page).to have_no_link("Painel Sidekiq")
    expect(page).to have_no_link("Meu Painel")
    expect(page).to have_no_link("Meus Imóveis")
    expect(page).to have_no_link("Cadastrar Imóvel")
  end
end
