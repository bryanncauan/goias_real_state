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

    it "shows a property without authentication" do
      get property_path(property)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Casa no Centro", property.broker.name)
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

    it "prevents a viewer from creating a property" do
      sign_in viewer

      expect do
        post properties_path, params: { property: valid_attributes }
      end.not_to change(Property, :count)

      expect(response).to redirect_to(root_path)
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
