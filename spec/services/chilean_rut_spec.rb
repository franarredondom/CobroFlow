require "rails_helper"
RSpec.describe ChileanRut do
  it "accepts a correct checksum and normalizes dots" do
    expect(described_class.valid?("12.345.678-5")).to be(true)
  end
  it "rejects an incorrect checksum" do
    expect(described_class.valid?("12.345.678-9")).to be(false)
  end
end
