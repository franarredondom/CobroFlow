require "rails_helper"
RSpec.describe Invoice do
  let(:company) { Company.create!(name: "A", tax_id: "A") }
  let(:client) { company.clients.create!(name: "Cliente", tax_id: "DEMO-C") }
  let(:invoice) { company.invoices.new(client: client, number: "F-1", issued_on: Date.current - 10, due_on: Date.current - 1, total_clp: 100) }
  it "detects overdue invoices" do
    invoice.save!
    expect(invoice.status).to eq("overdue")
  end
  it "does not mark an invoice overdue on its due date" do
    invoice.due_on = Date.current
    invoice.save!
    expect(invoice.status).to eq("pending")
  end
  it "requires a positive integer amount" do
    invoice.total_clp = 0
    expect(invoice).not_to be_valid
  end
  it "rejects inconsistent dates" do
    invoice.due_on = invoice.issued_on - 1
    expect(invoice).not_to be_valid
  end
  it "rejects a client from another tenant" do
    other = Company.create!(name: "B", tax_id: "B")
    invoice.client = other.clients.create!(name: "Cliente B", tax_id: "DEMO-C")
    expect(invoice).not_to be_valid
  end
end
