FactoryBot.define do
  factory :property do
    title { "Lindo imóvel em #{Faker::Address.city}" }
    description { Faker::Lorem.paragraph(sentence_count: 3) }
    price { Faker::Commerce.price(range: 150_000.0..1_500_000.0) }
    bedrooms { Faker::Number.between(from: 1, to: 5) }
    bathrooms { Faker::Number.between(from: 1, to: 4) }
    area { Faker::Number.decimal(l_digits: 3, r_digits: 2) }
    address_street { Faker::Address.street_name }
    address_number { Faker::Address.building_number }
    address_neighborhood { Faker::Address.community }
    address_city { Faker::Address.city }
    address_state { Faker::Address.state_abbr }
    address_zip_code { Faker::Address.zip_code }
    status { :available }
    property_type { :apartment }
    association :broker, factory: %i[user broker]
  end
end
