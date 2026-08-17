require "rails_helper"

RSpec.describe Favorite, type: :model do
  subject(:favorite) { build(:favorite) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:property) }
  end

  describe "validations" do
    it "does not allow a user to favorite the same property twice" do
      existing_favorite = create(:favorite)
      duplicate = build(
        :favorite,
        user: existing_favorite.user,
        property: existing_favorite.property
      )

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:user_id]).to include("já favoritou este imóvel")
    end
  end
end
