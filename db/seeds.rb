puts "Limpando o banco de dados..."
Favorite.destroy_all
Property.destroy_all
User.destroy_all

puts "Criando Admin..."
User.create!(
  name: "Administrador Geral",
  email: "admin@goiasrealestate.com.br",
  password: "password123",
  role: :admin
)

puts "Criando 5 Corretores (Brokers)..."
brokers = 5.times.map do |index|
  User.create!(
    name: Faker::Name.name,
    email: "corretor#{index + 1}@goiasrealestate.com.br",
    password: "password123",
    phone: Faker::PhoneNumber.cell_phone,
    role: :broker
  )
end

puts "Criando 10 Clientes (Viewers)..."
viewers = 10.times.map do
  User.create!(
    name: Faker::Name.name,
    email: Faker::Internet.unique.email,
    password: "password123",
    role: :viewer
  )
end

puts "Criando 50 Imóveis..."
property_types = Property.property_types.keys
statuses = Property.statuses.keys

50.times do
  Property.create!(
    title: [ "Apartamento de Luxo", "Casa em Condomínio", "Sobrado Espaçoso", "Lote Comercial", "Cobertura Duplex" ].sample,
    description: Faker::Lorem.paragraph(sentence_count: 5),
    price: Faker::Number.between(from: 200_000, to: 3_000_000),
    bedrooms: Faker::Number.between(from: 1, to: 5),
    bathrooms: Faker::Number.between(from: 1, to: 4),
    area: Faker::Number.between(from: 40, to: 500).to_f,
    address_street: Faker::Address.street_name,
    address_number: Faker::Address.building_number,
    address_neighborhood: [ "Setor Jaó", "Setor Bueno", "Jardim Goiás", "Alto da Glória", "Setor Marista" ].sample,
    address_city: "Goiânia",
    address_state: "GO",
    address_zip_code: Faker::Address.zip_code,
    status: statuses.sample,
    property_type: property_types.sample,
    broker: brokers.sample
  )
end

puts "Gerando alguns Favoritos aleatórios..."
viewers.each do |viewer|
  Property.order(Arel.sql("RANDOM()"))
          .limit(3)
          .each { |property| Favorite.create!(user: viewer, property: property) }
end

puts "✅ Banco de dados populado com sucesso!"
puts "E-mail do Admin: admin@goiasrealestate.com.br | Senha: password123"
