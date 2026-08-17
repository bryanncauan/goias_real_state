require "rails_helper"

RSpec.describe PropertyStatisticsService do
  describe ".call" do
    it "returns global property statistics without a user context" do
      create_list(:property, 2, status: :available)
      create(:property, status: :sold)

      expect(described_class.call).to eq(
        total: 3,
        available: 2,
        by_status: { "available" => 2, "sold" => 1 }
      )
    end

    it "returns only the broker's property statistics" do
      broker = create(:user, :broker)
      create(:property, broker: broker, status: :available)
      create(:property, broker: broker, status: :reserved)
      create(:property, status: :available)

      expect(described_class.call(broker)).to eq(
        total: 2,
        available: 1,
        by_status: { "available" => 1, "reserved" => 1 }
      )
    end
  end
end
