class Favorite < ApplicationRecord
  belongs_to :user
  belongs_to :property

  validates :user_id,
            uniqueness: { scope: :property_id, message: "já favoritou este imóvel" }
end
