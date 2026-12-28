require "rails_helper"
RSpec.describe RecordCollectionContact do
  let(:company) { Company.create!(name: "A", tax_id: "DEMO-A") }
  let(:actor) { User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!") }
  let(:client) { company.clients.create!(name: "Cliente", tax_id: "DEMO-C") }
  let(:invoice) { company.invoices.create!(client: client, number: "F1", issued_on: Date.current - 10, due_on: Date.current + 20, total_clp: 100_000) }
  before { Membership.create!(company: company, user: actor, role: "analyst") }
  it "stores a payment promise with audit" do
    contact = described_class.call(invoice: invoice, actor: actor, attributes: { channel: "phone", outcome: "promise",
      notes: "Cliente confirma abono", promise_on: Date.current + 3, promise_clp: 50_000 })
    expect(contact.promise_clp).to eq(50_000)
    expect(company.audit_events.where(action: "collection.contact").count).to eq(1)
  end
  it "rejects promises for amounts larger than the balance" do
    expect { described_class.call(invoice: invoice, actor: actor, attributes: { channel: "phone", outcome: "promise",
      notes: "Cliente confirma abono", promise_on: Date.current + 3, promise_clp: 100_001 }) }.to raise_error(ActiveRecord::RecordInvalid)
  end
end
