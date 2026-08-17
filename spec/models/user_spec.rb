require "rails_helper"

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  describe "associations" do
    it { is_expected.to have_many(:properties).dependent(:destroy) }
    it { is_expected.to have_many(:favorites).dependent(:destroy) }
    it { is_expected.to have_many(:favorited_properties).through(:favorites) }

    it "uses the broker foreign key for properties" do
      association = described_class.reflect_on_association(:properties)

      expect(association.foreign_key).to eq("broker_id")
      expect(association.options[:inverse_of]).to eq(:broker)
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:role) }
  end

  describe "roles" do
    it do
      expect(user).to define_enum_for(:role)
        .with_values(viewer: 0, broker: 1, admin: 2)
        .backed_by_column_of_type(:integer)
    end

    it "builds valid users for every role trait" do
      expect(build(:user)).to be_valid
      expect(build(:user, :broker)).to be_broker
      expect(build(:user, :admin)).to be_admin
    end
  end

  describe "Devise" do
    it "enables the required authentication modules" do
      expect(described_class.devise_modules).to include(
        :database_authenticatable,
        :registerable,
        :recoverable,
        :rememberable,
        :validatable
      )
    end
  end
end
