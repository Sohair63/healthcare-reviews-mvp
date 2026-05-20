FactoryBot.define do
  factory :role do
    sequence(:code) { |n| "ROLE#{n}" }
    name { FFaker::Job.title }
  end
end
