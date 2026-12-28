require "rails_helper"
RSpec.describe ImportBankMovements do
  let(:company) { Company.create!(name: "A", tax_id: "DEMO-A") }
  let(:actor) { User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!") }
  let!(:membership) { Membership.create!(company: company, user: actor, role: "analyst") }
  let(:headers) { described_class::HEADERS.join(",") }
  it "imports an identical cartola only once" do
    data = [headers, "#{Date.current},REF-01,200000,Abono"].join("\n")
    expect(described_class.call(company: company, actor: actor, contents: data)).to eq(imported: 1, skipped: 0)
    expect(described_class.call(company: company, actor: actor, contents: data)).to eq(imported: 0, skipped: 1)
    expect(company.bank_movements.count).to eq(1)
  end
  it "rolls back valid rows on a conflicting reference" do
    company.bank_movements.create!(posted_on: Date.current, reference: "DUP", amount_clp: 100, description: "demo")
    data = [headers, "#{Date.current},NEW,200,Abono", "#{Date.current},DUP,999,Abono"].join("\n")
    expect { described_class.call(company: company, actor: actor, contents: data) }.to raise_error(ImportBankMovements::InvalidFile)
    expect(company.bank_movements.count).to eq(1)
  end
end
