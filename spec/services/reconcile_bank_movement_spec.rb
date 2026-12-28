require "rails_helper"
RSpec.describe ReconcileBankMovement do
  let(:company) { Company.create!(name: "A", tax_id: "DEMO-A") }
  let(:actor) { User.create!(name: "Ana", email: "ana@example.test", password: "TestPassword123!") }
  let(:client) { company.clients.create!(name: "Cliente", tax_id: "DEMO-C") }
  let(:invoice) { company.invoices.create!(client: client, number: "F1", issued_on: Date.current - 10, due_on: Date.current + 20, total_clp: 100_000) }
  let!(:membership) { Membership.create!(company: company, user: actor, role: "admin") }
  let!(:movement) { company.bank_movements.create!(posted_on: Date.current, reference: "BANCO-001", amount_clp: 40_000, description: "Transferencia") }
  it "creates a payment and associates it atomically" do
    payment = described_class.call(movement: movement, actor: actor, invoice: invoice)
    expect(movement.reload.matched_payment).to eq(payment)
    expect(invoice.reload.balance_clp).to eq(60_000)
    expect(company.audit_events.where(action: "bank.reconciled").count).to eq(1)
    expect { described_class.call(movement: movement, actor: actor, invoice: invoice) }.to raise_error(ReconcileBankMovement::Rejected)
    expect(invoice.payments.count).to eq(1)
  end
  it "links an existing matching payment without duplicating it" do
    payment = RecordPayment.call(invoice: invoice, actor: actor, attributes: {
      amount_clp: 40_000, paid_on: Date.current, method: "transfer", reference: "BANCO-001" })
    expect { described_class.call(movement: movement, actor: actor, payment: payment) }.not_to change(Payment, :count)
    expect(invoice.reload.balance_clp).to eq(60_000)
  end
  it "rejects creating a new payment when a reference already exists" do
    RecordPayment.call(invoice: invoice, actor: actor, attributes: {
      amount_clp: 40_000, paid_on: Date.current, method: "transfer", reference: "BANCO-001" })
    expect { described_class.call(movement: movement, actor: actor, invoice: invoice) }.to raise_error(ReconcileBankMovement::Rejected)
  end
  it "rejects another company's invoice" do
    other = Company.create!(name: "Other", tax_id: "DEMO-OTHER")
    other_client = other.clients.create!(name: "Other client", tax_id: "DEMO-OTHER-CL")
    foreign = other.invoices.create!(client: other_client, number: "X", issued_on: Date.current, due_on: Date.current + 1, total_clp: 100_000)
    expect { described_class.call(movement: movement, actor: actor, invoice: foreign) }.to raise_error(ReconcileBankMovement::Rejected)
  end
  it "requires unlinking before reversing a matched payment" do
    payment = described_class.call(movement: movement, actor: actor, invoice: invoice)
    expect { ReversePayment.call(payment: payment, actor: actor, reason: "Registro erróneo") }.to raise_error(ReversePayment::Rejected)
    described_class.unlink(movement: movement, actor: actor, reason: "Asociación incorrecta")
    expect(movement.reload.matched_payment).to be_nil
    expect(invoice.reload.balance_clp).to eq(60_000)
    ReversePayment.call(payment: payment, actor: actor, reason: "Registro erróneo")
    expect(invoice.reload.balance_clp).to eq(100_000)
  end
  it "rejects a payment larger than available balance and leaves movement unmatched" do
    invoice.update!(total_clp: 10_000)
    expect { described_class.call(movement: movement, actor: actor, invoice: invoice) }.to raise_error(ActiveRecord::RecordInvalid)
    expect(movement.reload.matched_payment).to be_nil
    expect(invoice.payments.count).to eq(0)
  end
end
