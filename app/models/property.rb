class Property < ApplicationRecord
  enum :status, { available: 0, reserved: 1, sold: 2, rented: 3 }
  enum :property_type, { house: 0, apartment: 1, commercial: 2, land: 3 }

  belongs_to :broker, class_name: "User", inverse_of: :properties
  has_many :favorites, dependent: :destroy
  has_many_attached :photos

  validates :title, :description, :price, :area, presence: true
  validates :address_street,
            :address_neighborhood,
            :address_city,
            :address_state,
            :address_zip_code,
            presence: true
  validates :price, numericality: { greater_than: 0 }
  validates :area, numericality: { greater_than: 0 }
  validates :bedrooms, :bathrooms,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :by_city, lambda { |city|
    pattern = "%#{sanitize_sql_like(city.to_s)}%"
    where("address_city ILIKE ?", pattern)
  }
  scope :by_price_range, ->(minimum, maximum) { where(price: minimum..maximum) }
  scope :by_type, ->(type) { where(property_type: type) }

  def self.ransackable_attributes(_auth_object = nil)
    %w[
      address_city address_neighborhood address_state area bathrooms bedrooms
      created_at id price property_type status title
    ]
  end

  def self.ransackable_associations(_auth_object = nil)
    []
  end

  def full_address
    "#{address_street}, #{address_number} - #{address_neighborhood}, #{address_city} - #{address_state}, #{address_zip_code}"
  end

  def formatted_price
    ActionController::Base.helpers.number_to_currency(
      price,
      unit: "R$",
      separator: ",",
      delimiter: ".",
      format: "%u %n"
    )
  end
end
