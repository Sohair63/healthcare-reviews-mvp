FactoryBot.define do
  factory :unit do
    hospital
    sequence(:name) { |n| "Unit #{n}" }
  end
end
