require "rails_helper"

RSpec.describe Review do
  it { is_expected.to belong_to(:user) }
  it { is_expected.to belong_to(:hospital) }
  it { is_expected.to belong_to(:role) }
  it { is_expected.to belong_to(:unit).optional }

  it { is_expected.to validate_presence_of(:rating) }
  it { is_expected.to validate_numericality_of(:rating).only_integer.is_in(1..5) }

  describe "unit / hospital integrity" do
    let(:hospital) { create(:hospital) }
    let(:other_hospital) { create(:hospital) }

    it "is valid when the unit belongs to the hospital" do
      unit = create(:unit, hospital: hospital)
      review = build(:review, hospital: hospital, unit: unit)
      expect(review).to be_valid
    end

    it "is invalid when the unit belongs to a different hospital" do
      foreign_unit = create(:unit, hospital: other_hospital)
      review = build(:review, hospital: hospital, unit: foreign_unit)
      expect(review).not_to be_valid
      expect(review.errors[:unit]).to be_present
    end
  end
end
