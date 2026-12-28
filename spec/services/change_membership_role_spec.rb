require "rails_helper"
RSpec.describe ChangeMembershipRole do
  let(:company) { Company.create!(name: "A", tax_id: "DEMO-A") }
  let(:admin) { User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!") }
  let(:analyst) { User.create!(name: "Leo", email: "leo@example.test", password: "TestPassword123!") }
  let!(:admin_membership) { Membership.create!(company: company, user: admin, role: "admin") }
  let!(:analyst_membership) { Membership.create!(company: company, user: analyst, role: "analyst") }
  it "updates another member and records it" do
    described_class.call(membership: analyst_membership, actor: admin, role: "viewer")
    expect(analyst_membership.reload.role).to eq("viewer")
    expect(company.audit_events.where(action: "membership.updated").count).to eq(1)
  end
  it "prevents self-demotion" do
    expect { described_class.call(membership: admin_membership, actor: admin, role: "viewer") }.to raise_error(ChangeMembershipRole::Rejected)
  end
  it "denies changes by an analyst" do
    expect { described_class.call(membership: admin_membership, actor: analyst, role: "viewer") }.to raise_error(ChangeMembershipRole::Rejected)
  end
end
