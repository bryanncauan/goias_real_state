FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
    phone { Faker::PhoneNumber.cell_phone }
    password { "password123" }
    role { :viewer }

    trait :admin do
      role { :admin }
    end

    trait :broker do
      role { :broker }
    end
  end
end
