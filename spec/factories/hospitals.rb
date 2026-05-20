FactoryBot.define do
  factory :hospital do
    name  { "#{FFaker::Name.last_name} Medical Center" }
    city  { FFaker::Address.city }
    state { FFaker::AddressUS.state_abbr }
  end
end
