require "rails_helper"
RSpec.describe ImportInvoices do
  let(:company) { Company.create!(name: "A", tax_id: "A") }
  let(:user) { User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!") }
  let!(:client) { company.clients.create!(name: "Cliente", tax_id: "DEMO-C") }
  let(:headers) { ImportInvoices::HEADERS.join(",") }
  before { Membership.create!(company: company, user: user, role: "analyst") }
  it "imports and audits existing invoices" do
    data = [headers, "F1,DEMO-C,#{Date.current},#{Date.current + 30},100000,Materiales"].join("\n")
    expect(described_class.call(company: company, actor: user, contents: data)).to eq(1)
    expect(company.invoices.count).to eq(1)
    expect(company.audit_events.count).to eq(1)
  end
  it "rolls back all rows if a client does not exist" do
    data = [headers, "F1,DEMO-C,#{Date.current},#{Date.current + 30},100,Materiales",
      "F2,NOPE,#{Date.current},#{Date.current + 30},1000,Materiales"].join("\n")
    expect { described_class.call(company: company, actor: user, contents: data) }.to raise_error(ImportInvoices::InvalidFile)
    expect(company.invoices.count).to eq(0)
    expect(company.audit_events.count).to eq(0)
  end
end
