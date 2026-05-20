FactoryBot.define do
  factory :user do
    email { FFaker::Internet.unique.email }
    name  { FFaker::Name.name }
    role
    hospital

    trait :verified do
      verification_status { :verified }
      verified_at { Time.current }
    end

    trait :rejected do
      verification_status { :rejected }
    end
  end
end
