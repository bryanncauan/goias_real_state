require "rails_helper"

RSpec.describe "database constraints", type: :model do
  it "rejects duplicate favorites even when validations are bypassed" do
    favorite = create(:favorite)
    timestamp = Time.current

    expect do
      Favorite.insert_all!([
        {
          user_id: favorite.user_id,
          property_id: favorite.property_id,
          created_at: timestamp,
          updated_at: timestamp
        }
      ])
    end.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "rejects a property whose broker does not exist" do
    property = create(:property)

    expect { property.update_column(:broker_id, -1) }
      .to raise_error(ActiveRecord::InvalidForeignKey)
  end

  it "rejects a user without a name when validations are bypassed" do
    user = create(:user)

    expect { user.update_column(:name, nil) }
      .to raise_error(ActiveRecord::NotNullViolation)
  end
end
