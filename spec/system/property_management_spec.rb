require "rails_helper"

RSpec.describe "Property management", type: :system do
  it "allows a broker to register a property" do
    broker = create(:user, :broker, password: "password123")
    sign_in_as(broker)

    click_link "Cadastrar Imóvel"
    fill_in "Título", with: "Casa moderna no Setor Bueno"
    fill_in "Descrição", with: "Imóvel amplo, iluminado e próximo aos principais serviços."
    fill_in "Preço", with: "850000.00"
    fill_in "Área (m²)", with: "180.50"
    fill_in "Quartos", with: 3
    fill_in "Banheiros", with: 2
    select "Available", from: "Status"
    select "House", from: "Tipo do imóvel"
    fill_in "Rua", with: "Rua T-30"
    fill_in "Número", with: "100"
    fill_in "Bairro", with: "Setor Bueno"
    fill_in "Cidade", with: "Goiânia"
    fill_in "Estado (UF)", with: "GO"
    fill_in "CEP", with: "74210-060"

    click_button "Salvar Imóvel"

    property = Property.order(:created_at).last
    expect(page).to have_current_path(property_path(property))
    expect(page).to have_content("Imóvel cadastrado com sucesso.")
    expect(page).to have_content("Casa moderna no Setor Bueno")
    expect(property.broker).to eq(broker)
  end

  it "filters properties by city with Ransack" do
    goiania_property = create(
      :property,
      title: "Apartamento no Jardim Goiás",
      address_city: "Goiânia"
    )
    anapolis_property = create(
      :property,
      title: "Casa no Jundiaí",
      address_city: "Anápolis"
    )
    rio_verde_property = create(
      :property,
      title: "Sobrado em Rio Verde",
      address_city: "Rio Verde"
    )

    visit properties_path
    fill_in "Cidade", with: "Goiânia"
    click_button "Filtrar"

    expect(page).to have_content(goiania_property.title)
    expect(page).to have_no_content(anapolis_property.title)
    expect(page).to have_no_content(rio_verde_property.title)
  end

  it "paginates the property catalog with Kaminari" do
    create_list(:property, 13)

    visit properties_path

    expect(page).to have_css(".property-card", count: 12)
    find(".pagination-container .next a").click
    expect(page).to have_current_path(properties_path(page: 2))
    expect(page).to have_css(".property-card", count: 1)
  end
end
