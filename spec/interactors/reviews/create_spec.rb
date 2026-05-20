require "rails_helper"

RSpec.describe Reviews::Create do
  let(:user) { create(:user) }
  let(:hospital) { create(:hospital) }
  let(:role) { create(:role) }
  let(:unit) { create(:unit, hospital: hospital) }
  let(:attributes) { { hospital_id: hospital.id, role_id: role.id, unit_id: unit.id, rating: 5, body: "ok" } }

  it "creates a review owned by the user" do
    result = described_class.call(user: user, attributes: attributes)
    expect(result).to be_success
    expect(result.review).to be_persisted
    expect(result.review.user).to eq(user)
  end

  it "raises and rolls back when validation fails" do
    expect {
      expect {
        described_class.call(user: user, attributes: attributes.merge(rating: 9))
      }.to raise_error(ActiveRecord::RecordInvalid)
    }.not_to change(Review, :count)
  end
end
