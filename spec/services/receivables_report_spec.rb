require "rails_helper"
RSpec.describe ReceivablesReport do
  it "allocates outstanding balances to aging buckets" do
    company = Company.create!(name: "Demo", tax_id: "A")
    user = User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!")
    Membership.create!(company: company, user: user, role: "admin")
    client = company.clients.create!(name: "Cliente", tax_id: "DEMO-C")
    overdue = company.invoices.create!(client: client, number: "F1", issued_on: Date.current - 70, due_on: Date.current - 40, total_clp: 200)
    company.invoices.create!(client: client, number: "F2", issued_on: Date.current, due_on: Date.current + 7, total_clp: 300)
    RecordPayment.call(invoice: overdue, actor: user, attributes: { amount_clp: 50, paid_on: Date.current, method: "transfer", reference: "T1" })
    report = described_class.new(company)
    expect(report.outstanding).to eq(450)
    expect(report.overdue_total).to eq(150)
    expect(report.collected).to eq(50)
    expect(report.aging["31–60 días"]).to eq(150)
    expect(report.aging["Por vencer"]).to eq(300)
    expect(report.due_soon.length).to eq(1)
  end
end
