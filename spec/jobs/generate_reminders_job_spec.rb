require "rails_helper"
RSpec.describe GenerateRemindersJob, type: :job do
  it "creates at most one task per invoice and date, excluding future invoices" do
    company = Company.create!(name: "Demo", tax_id: "A")
    client = company.clients.create!(name: "Cliente", tax_id: "DEMO-C")
    company.invoices.create!(client: client, number: "F1", issued_on: Date.current - 10, due_on: Date.current - 1, total_clp: 100)
    company.invoices.create!(client: client, number: "F2", issued_on: Date.current - 10, due_on: Date.current + 1, total_clp: 100)
    2.times { described_class.perform_now(company.id) }
    expect(company.reminders.count).to eq(1)
    expect(company.audit_events.where(action: "reminder.generated").count).to eq(1)
  end
end
