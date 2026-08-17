require "rails_helper"

RSpec.describe FavoriteToggleService do
  describe ".call" do
    let(:user) { create(:user) }
    let(:property) { create(:property) }

    it "adds a favorite when it does not exist" do
      result = nil

      expect { result = described_class.call(user, property) }
        .to change(user.favorites, :count).by(1)

      expect(result).to eq(
        status: "added",
        message: "Adicionado"
      )
    end

    it "removes an existing favorite" do
      create(:favorite, user: user, property: property)
      result = nil

      expect { result = described_class.call(user, property) }
        .to change(user.favorites, :count).by(-1)

      expect(result).to eq(
        status: "removed",
        message: "Removido"
      )
    end
  end
end
