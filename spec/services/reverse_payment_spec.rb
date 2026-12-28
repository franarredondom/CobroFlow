require "rails_helper"
RSpec.describe ReversePayment do
  let(:company) { Company.create!(name: "A", tax_id: "DEMO-A") }
  let(:actor) { User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!") }
  let(:client) { company.clients.create!(name: "Cliente", tax_id: "DEMO-C") }
  let(:invoice) { company.invoices.create!(client: client, number: "F1", issued_on: Date.current - 10, due_on: Date.current + 20, total_clp: 100_000) }
  let!(:membership) { Membership.create!(company: company, user: actor, role: "admin") }
  let!(:payment) { RecordPayment.call(invoice: invoice, actor: actor, attributes: { amount_clp: 100_000, paid_on: Date.current, method: "transfer", reference: "REF1" }) }
  it "restores the balance without deleting the original payment" do
    expect { described_class.call(payment: payment, actor: actor, reason: "Pago duplicado") }.to change(PaymentReversal, :count).by(1)
    expect(invoice.reload.paid_clp).to eq(0)
    expect(invoice.balance_clp).to eq(100_000)
    expect(invoice.status).to eq("pending")
    expect(invoice.payments.count).to eq(1)
    expect(company.audit_events.where(action: "payment.reversed").count).to eq(1)
  end
  it "rejects a second reversal" do
    described_class.call(payment: payment, actor: actor, reason: "Pago duplicado")
    expect { described_class.call(payment: payment, actor: actor, reason: "Pago duplicado") }.to raise_error(ReversePayment::Rejected)
  end
  it "requires administrator permission" do
    membership.update!(role: "analyst")
    expect { described_class.call(payment: payment, actor: actor, reason: "Pago duplicado") }.to raise_error(ReversePayment::Rejected)
  end
end
