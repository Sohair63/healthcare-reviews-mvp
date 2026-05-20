FactoryBot.define do
  factory :review do
    user
    hospital { unit&.hospital || association(:hospital) }
    role
    unit { nil }
    rating { rand(1..5) }
    body { FFaker::Lorem.sentence }
  end
end
