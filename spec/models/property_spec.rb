require "rails_helper"

RSpec.describe Property, type: :model do
  subject(:property) { build(:property) }

  describe "associations" do
    it { is_expected.to belong_to(:broker).class_name("User") }
    it { is_expected.to have_many(:favorites).dependent(:destroy) }
    it { is_expected.to have_many_attached(:photos) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:price) }
    it { is_expected.to validate_presence_of(:area) }
    it { is_expected.to validate_presence_of(:address_street) }
    it { is_expected.to validate_presence_of(:address_neighborhood) }
    it { is_expected.to validate_presence_of(:address_city) }
    it { is_expected.to validate_presence_of(:address_state) }
    it { is_expected.to validate_presence_of(:address_zip_code) }
    it { is_expected.to validate_numericality_of(:price).is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:area).is_greater_than(0) }

    it do
      expect(property).to validate_numericality_of(:bedrooms)
        .only_integer
        .is_greater_than_or_equal_to(0)
    end

    it do
      expect(property).to validate_numericality_of(:bathrooms)
        .only_integer
        .is_greater_than_or_equal_to(0)
    end
  end

  describe "enums" do
    it do
      expect(property).to define_enum_for(:status)
        .with_values(available: 0, reserved: 1, sold: 2, rented: 3)
        .backed_by_column_of_type(:integer)
    end

    it do
      expect(property).to define_enum_for(:property_type)
        .with_values(house: 0, apartment: 1, commercial: 2, land: 3)
        .backed_by_column_of_type(:integer)
    end
  end

  describe "scopes" do
    let!(:goiania_apartment) do
      create(:property, address_city: "Goiânia", price: 500_000, property_type: :apartment)
    end
    let!(:anapolis_house) do
      create(:property, address_city: "Anápolis", price: 900_000, property_type: :house)
    end

    it "filters available properties" do
      sold_property = create(:property, status: :sold)

      expect(described_class.available).to contain_exactly(goiania_apartment, anapolis_house)
      expect(described_class.available).not_to include(sold_property)
    end

    it "filters city names case-insensitively" do
      expect(described_class.by_city("goiâ")).to contain_exactly(goiania_apartment)
    end

    it "escapes SQL wildcard characters in city searches" do
      create(:property, address_city: "Cidade 100% Legal")

      expect(described_class.by_city("100%").pluck(:address_city)).to eq([ "Cidade 100% Legal" ])
    end

    it "filters a price range" do
      expect(described_class.by_price_range(450_000, 550_000)).to contain_exactly(goiania_apartment)
    end

    it "filters the property type" do
      expect(described_class.by_type(:house)).to contain_exactly(anapolis_house)
    end
  end

  describe "formatting" do
    subject(:property) do
      build(
        :property,
        price: 500_000,
        address_street: "Rua 10",
        address_number: "123",
        address_neighborhood: "Setor Bueno",
        address_city: "Goiânia",
        address_state: "GO",
        address_zip_code: "74230-010"
      )
    end

    it "returns the complete address" do
      expect(property.full_address).to eq(
        "Rua 10, 123 - Setor Bueno, Goiânia - GO, 74230-010"
      )
    end

    it "formats the price in Brazilian currency" do
      expect(property.formatted_price).to eq("R$ 500.000,00")
    end
  end
end
