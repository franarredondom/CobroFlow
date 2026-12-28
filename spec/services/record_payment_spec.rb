require "rails_helper"
RSpec.describe RecordPayment do
  let(:company) { Company.create!(name: "Demo", tax_id: "DEMO-1") }
  let(:actor) { User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!") }
  let(:client) { company.clients.create!(name: "Comercial", tax_id: "DEMO-CLI") }
  let(:invoice) { company.invoices.create!(client: client, number: "FE-1", issued_on: Date.current - 15, due_on: Date.current + 15, total_clp: 100_000) }
  before { Membership.create!(company: company, user: actor, role: "analyst") }
  def pay(amount, reference = "REF-1")
    described_class.call(invoice: invoice, actor: actor, attributes: { amount_clp: amount, paid_on: Date.current, method: "transfer", reference: reference })
  end
  it "records a partial payment and audit event" do
    expect { pay(40_000) }.to change(AuditEvent, :count).by(1)
    expect(invoice.reload.balance_clp).to eq(60_000)
    expect(invoice.status).to eq("partial")
  end
  it "reaches the paid state after the balance is covered" do
    pay(40_000)
    pay(60_000, "REF-2")
    expect(invoice.reload.status).to eq("paid")
  end
  it "rejects an overpayment atomically" do
    pay(40_000)
    expect { pay(60_001, "REF-2") }.to raise_error(ActiveRecord::RecordInvalid)
    expect(invoice.reload.balance_clp).to eq(60_000)
    expect(invoice.payments.count).to eq(1)
    expect(company.audit_events.count).to eq(1)
  end
  it "rejects duplicate references" do
    pay(10_000)
    expect { pay(10_000) }.to raise_error(ActiveRecord::RecordInvalid)
    expect(invoice.reload.paid_clp).to eq(10_000)
  end
  it "cannot record a payment after cancellation" do
    CancelInvoice.call(invoice: invoice, actor: actor)
    expect { pay(10_000) }.to raise_error(ActiveRecord::RecordInvalid)
  end
  it "cannot cancel an invoice with payments" do
    pay(1)
    expect { CancelInvoice.call(invoice: invoice, actor: actor) }.to raise_error(ActiveRecord::RecordInvalid)
  end
end
