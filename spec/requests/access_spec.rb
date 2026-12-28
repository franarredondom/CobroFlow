require "rails_helper"
RSpec.describe "Tenant and role access", type: :request do
  let!(:company) { Company.create!(name: "A", tax_id: "A") }
  let!(:other) { Company.create!(name: "B", tax_id: "B") }
  let!(:user) { User.create!(name: "Viewer", email: "viewer@example.test", password: "PasswordDemo123!") }
  let!(:membership) { Membership.create!(company: company, user: user, role: "viewer") }
  let!(:client) { company.clients.create!(name: "Cliente propio", tax_id: "DEMO-1") }
  let!(:foreign_client) { other.clients.create!(name: "Cliente privado", tax_id: "DEMO-2") }
  let!(:invoice) { company.invoices.create!(client: client, number: "OWN-1", issued_on: Date.current - 1, due_on: Date.current + 30, total_clp: 100) }
  let!(:foreign_invoice) { other.invoices.create!(client: foreign_client, number: "PRIVATE-1", issued_on: Date.current - 1, due_on: Date.current + 30, total_clp: 999) }
  def login
    post login_path, params: { email: user.email, password: "PasswordDemo123!" }
  end
  it "redirects unauthenticated visitors" do
    get invoices_path
    expect(response).to redirect_to(login_path)
  end
  it "lists only invoices in the active tenant" do
    login
    get invoices_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("OWN-1")
    expect(response.body).not_to include("PRIVATE-1")
  end
  it "returns 404 on another tenant's invoice" do
    login
    get invoice_path(foreign_invoice)
    expect(response).to have_http_status(:not_found)
  end
  it "does not allow a viewer to create payments" do
    login
    expect {
      post invoice_payments_path(invoice), params: { payment: { amount_clp: 100, paid_on: Date.current, method: "transfer", reference: "X" } }
    }.not_to change(Payment, :count)
    expect(response).to redirect_to(root_path)
  end
  it "does not allow a viewer to read auditing" do
    login
    get audit_events_path
    expect(response).to redirect_to(root_path)
  end
  it "rejects switching to a company without membership" do
    login
    patch workspace_path, params: { company_id: other.id }
    expect(response).to have_http_status(:not_found)
  end
  it "blocks cross-tenant client injection by a writer" do
    membership.update!(role: "analyst")
    login
    expect {
      post invoices_path, params: { invoice: { client_id: foreign_client.id, number: "INJECTED", issued_on: Date.current, due_on: Date.current + 1, total_clp: 100 } }
    }.not_to change(Invoice, :count)
    expect(response).to have_http_status(:unprocessable_entity)
  end
end

RSpec.describe "V2 access", type: :request do
  let!(:company) { Company.create!(name: "A", tax_id: "DEMO-A") }
  let!(:other) { Company.create!(name: "B", tax_id: "DEMO-B") }
  let!(:user) { User.create!(name: "Analyst", email: "analyst@example.test", password: "PasswordDemo123!") }
  let!(:membership) { Membership.create!(company: company, user: user, role: "analyst") }
  let!(:movement) { company.bank_movements.create!(posted_on: Date.current, reference: "OWN", amount_clp: 100) }
  let!(:foreign_movement) { other.bank_movements.create!(posted_on: Date.current, reference: "PRIVATE", amount_clp: 100) }
  before { post login_path, params: { email: user.email, password: "PasswordDemo123!" } }
  it "lists only bank movements from the active tenant" do
    get bank_movements_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("OWN")
    expect(response.body).not_to include("PRIVATE")
  end
  it "returns 404 for another company's bank movement" do
    get bank_movement_path(foreign_movement)
    expect(response).to have_http_status(:not_found)
  end
  it "blocks a regular analyst from role management" do
    get memberships_path
    expect(response).to redirect_to(root_path)
  end
end
