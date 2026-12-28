require "rails_helper"
RSpec.describe "Public portfolio demo", type: :request do
  before do
    allow(PublicDemo).to receive(:enabled?).and_return(true)
    PublicDemo.seed!
  end
  it "allows guests to enter a read-only workspace" do
    post demo_login_path
    expect(response).to redirect_to(root_path)
    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Distribuidora Horizonte")
    expect(response.body).not_to include("demo-system@cobroflow.example")
    expect(PublicDemo.membership.role).to eq("viewer")
  end
  it "rejects writing from a demo session" do
    post demo_login_path
    invoice = PublicDemo.membership.company.invoices.first
    expect {
      post invoice_payments_path(invoice), params: { payment: { amount_clp: 1, paid_on: Date.current, method: "transfer", reference: "X" } }
    }.not_to change(Payment, :count)
    expect(response).to redirect_to(root_path)
  end
  it "does not permit password login in public demo mode" do
    post login_path, params: { email: PublicDemo::VIEWER_EMAIL, password: "irrelevant" }
    expect(response).to redirect_to(login_path)
  end
  it "seeds only one copy of the demonstration portfolio" do
    expect { PublicDemo.seed! }.not_to change(Invoice, :count)
    expect(PublicDemo.membership.company.invoices.count).to eq(13)
    expect(PublicDemo.membership.company.bank_movements.count).to eq(2)
  end
end
