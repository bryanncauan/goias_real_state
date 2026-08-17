require "rails_helper"

RSpec.describe "Properties", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:broker) { create(:user, :broker) }
  let(:other_broker) { create(:user, :broker) }
  let(:viewer) { create(:user) }
  let(:property) { create(:property, broker: broker, title: "Casa no Centro") }
  let(:valid_attributes) { attributes_for(:property, title: "Apartamento novo") }

  describe "public pages" do
    it "lists and searches properties without authentication" do
      property
      create(:property, broker: other_broker, title: "Sítio afastado")

      get properties_path, params: { q: { title_cont: "Centro" } }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Casa no Centro")
      expect(response.body).not_to include("Sítio afastado")
    end

    it "renders the public navigation and all search filters" do
      get properties_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Entrar", "Criar conta")
      expect(response.body).to include(
        "q_title_cont",
        "q_address_city_cont",
        "q_status_eq",
        "properties-grid"
      )
    end

    it "shows a property without authentication" do
      get property_path(property)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Casa no Centro", property.broker.name)
      expect(response.body).to include("property-details-grid", "property-media")
      expect(response.body).to include("Favoritar", "data-turbo=\"false\"")
      expect(response.body).not_to include("data-controller=\"favorite\"")
      expect(response.body).not_to include("Editar", "Excluir")
    end
  end

  describe "conditional navigation" do
    it "shows broker links but hides administrator links" do
      sign_in broker

      get properties_path

      expect(response.body).to include("Meu Painel", "Cadastrar Imóvel", "Meus Imóveis")
      expect(response.body).not_to include("Dashboard Admin", "Painel Sidekiq")
    end

    it "shows administrator links but hides broker links" do
      sign_in admin

      get properties_path

      expect(response.body).to include("Dashboard Admin", "Painel Sidekiq")
      expect(response.body).not_to include("Meu Painel", "Cadastrar Imóvel")
    end
  end

  describe "conditional management actions" do
    it "shows edit and delete actions to the property's broker" do
      sign_in broker

      get property_path(property)

      expect(response.body).to include("Editar", "Excluir")
      expect(response.body).to include(
        "data-controller=\"favorite\"",
        "data-favorite-property-id-value=\"#{property.id}\"",
        "favorite#toggle",
        "data-favorite-target=\"button\""
      )
    end

    it "hides edit and delete actions from another broker" do
      sign_in other_broker

      get property_path(property)

      expect(response.body).not_to include("Editar", "Excluir")
    end

    it "shows edit and delete actions to an administrator" do
      sign_in admin

      get property_path(property)

      expect(response.body).to include("Editar", "Excluir")
    end
  end

  describe "POST /properties" do
    it "lets a broker create a property associated with their account" do
      sign_in broker

      expect do
        post properties_path, params: { property: valid_attributes.merge(broker_id: admin.id) }
      end.to change(Property, :count).by(1)

      expect(Property.last.broker).to eq(broker)
      expect(response).to redirect_to(property_url(Property.last))
    end

    it "renders validation errors without creating an invalid property" do
      sign_in broker

      expect do
        post properties_path, params: { property: valid_attributes.merge(title: "") }
      end.not_to change(Property, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "attaches and displays uploaded property photos" do
      sign_in broker
      photo = fixture_file_upload("property.svg", "image/svg+xml")

      post properties_path,
           params: { property: valid_attributes.merge(photos: [ photo ]) }

      created_property = Property.last
      expect(created_property.photos.count).to eq(1)

      follow_redirect!
      expect(response.body).to include(
        "property-photos-grid",
        "property-photo-image",
        "property.svg"
      )
    end

    it "prevents a viewer from creating a property" do
      sign_in viewer

      expect do
        post properties_path, params: { property: valid_attributes }
      end.not_to change(Property, :count)

      expect(response).to redirect_to(root_path)

      follow_redirect!
      expect(response.body).to include(
        "flash-alert",
        "Acesso restrito a corretores e administradores."
      )
    end
  end

  describe "property forms" do
    before { sign_in broker }

    it "renders the new form with grouped fields and native HTML validation" do
      get new_property_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(
        "Cadastrar Novo Imóvel",
        "property-form",
        "Informações básicas",
        "Detalhes e valores",
        "Endereço",
        "Fotos do imóvel",
        "zipcode-input",
        "data-direct-upload-url",
        "data-controller=\"address\"",
        "data-address-target=\"zipCode\"",
        "blur-&gt;address#fetchAddress",
        "Salvar Imóvel"
      )
      expect(response.body).to include("required=\"required\"", "step=\"0.01\"")
    end

    it "reuses the form when editing an owned property" do
      get edit_property_path(property)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Editar Imóvel", "property-form", property.title)
    end
  end

  describe "management authorization" do
    it "lets a broker update their own property" do
      sign_in broker

      patch property_path(property), params: { property: { title: "Título alterado" } }

      expect(property.reload.title).to eq("Título alterado")
      expect(response).to redirect_to(property_url(property))
    end

    it "prevents a broker from updating another broker's property" do
      sign_in other_broker

      patch property_path(property), params: { property: { title: "Invasão" } }

      expect(property.reload.title).to eq("Casa no Centro")
      expect(response).to redirect_to(properties_path)
    end

    it "prevents a broker from deleting another broker's property" do
      property
      sign_in other_broker

      expect { delete property_path(property) }.not_to change(Property, :count)
      expect(response).to redirect_to(properties_path)
    end

    it "lets an administrator delete any property" do
      property
      sign_in admin

      expect { delete property_path(property) }.to change(Property, :count).by(-1)
      expect(response).to redirect_to(properties_path)
    end
  end

  describe "GET /properties/my_properties" do
    it "lists only the authenticated broker's properties" do
      property
      other_property = create(:property, broker: other_broker, title: "Imóvel alheio")
      sign_in broker

      get my_properties_properties_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(property.title)
      expect(response.body).not_to include(other_property.title)
      expect(response.body).to include(
        "properties-table",
        "Tipo",
        "Preço",
        "Status",
        "Ver",
        "Editar",
        "Excluir"
      )
    end
  end

  describe "POST /properties/:id/favorite" do
    it "requires authentication" do
      post favorite_property_path(property), as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it "adds and then removes a viewer's favorite" do
      sign_in viewer

      post favorite_property_path(property), as: :json
      expect(response).to have_http_status(:created)
      expect(response.parsed_body["status"]).to eq("added")
      expect(viewer.favorites.count).to eq(1)

      post favorite_property_path(property), as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["status"]).to eq("removed")
      expect(viewer.favorites.count).to eq(0)
    end
  end
end
