require "rails_helper"

RSpec.describe User do
  it { is_expected.to validate_presence_of(:email) }
  it { is_expected.to have_many(:reviews) }
  it { is_expected.to have_many(:verification_submissions) }

  it "defaults to pending verification" do
    expect(create(:user).verification_status).to eq("pending")
  end

  it "reports verified? based on enum" do
    expect(create(:user, :verified)).to be_verified
    expect(create(:user)).not_to be_verified
  end
end
