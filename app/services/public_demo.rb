require "securerandom"

# Public portfolio mode. Never uses local demo administrator credentials.
class PublicDemo
  COMPANY_TAX_ID = "DEMO-PUBLIC"
  VIEWER_EMAIL = "public-viewer@cobroflow.example"
  ACTOR_EMAIL = "demo-system@cobroflow.example"

  def self.enabled?
    Rails.env.production? && ENV["DEMO_PUBLIC"] == "true"
  end

  def self.membership
    viewer = User.find_by(email: VIEWER_EMAIL)
    return unless viewer && viewer.memberships.count == 1
    member = viewer.memberships.includes(:company).first
    member if member.role == "viewer" && member.company.tax_id == COMPANY_TAX_ID
  end

  def self.seed!
    raise "Public demo mode must be explicitly enabled" unless enabled?
    Company.transaction do
      company = Company.find_or_create_by!(tax_id: COMPANY_TAX_ID) { |record| record.name = "Distribuidora Horizonte (demo)" }
      viewer = User.find_or_create_by!(email: VIEWER_EMAIL) do |record|
        record.name = "Visitante demo"
        record.password = SecureRandom.hex(32)
      end
      actor = User.find_or_create_by!(email: ACTOR_EMAIL) do |record|
        record.name = "Equipo de cobranzas (demo)"
        record.password = SecureRandom.hex(32)
      end
      raise "Demo actor must not have workspace access" if actor.memberships.exists?
      company.memberships.find_or_create_by!(user: viewer) { |record| record.role = "viewer" }
      raise "Unsafe public demo membership" unless membership&.company_id == company.id
      raise "Demo company must not have additional members" if company.memberships.where.not(user_id: viewer.id).exists?

      today = Date.current
      clients = [
        ["Comercial Valle Norte", "DEMO-WEB-01", 30],
        ["Ferretería Los Alerces", "DEMO-WEB-02", 30],
        ["Abastecimiento Central", "DEMO-WEB-03", 60],
        ["Transporte Cordillera", "DEMO-WEB-04", 30],
        ["Servicios Ñuble", "DEMO-WEB-05", 15],
        ["Mercado Austral", "DEMO-WEB-06", 45]
      ].map do |name, tax_id, terms|
        company.clients.find_or_create_by!(tax_id: tax_id) do |record|
          record.name = name
          record.payment_terms_days = terms
          record.contact_name = "Equipo de compras (demo)"
        end
      end
      examples = [
        ["FE-1041", 0, 125, -95, 1_850_000, 500_000],
        ["FE-1042", 1, 92, -62, 2_460_000, 0],
        ["FE-1043", 2, 99, -39, 3_780_000, 1_000_000],
        ["FE-1044", 3, 48, -18, 985_000, 0],
        ["FE-1045", 4, 24, -9, 1_240_000, 300_000],
        ["FE-1046", 0, 32, -2, 650_000, 0],
        ["FE-1047", 5, 43, 2, 1_950_000, 0],
        ["FE-1048", 1, 25, 5, 1_480_000, 400_000],
        ["FE-1049", 2, 53, 7, 2_160_000, 0],
        ["FE-1050", 3, 12, 18, 780_000, 0],
        ["FE-1051", 4, 4, 11, 420_000, 0],
        ["FE-1052", 5, 26, 19, 1_200_000, 1_200_000],
        ["FE-1053", 1, 41, -11, 525_000, 525_000]
      ]
      examples.each do |number, index, issued_days, due_days, total, paid|
        next if company.invoices.exists?(number: number)
        invoice = company.invoices.create!(number: number, client: clients.fetch(index), issued_on: today - issued_days,
          due_on: today + due_days, total_clp: total, description: "Venta de insumos — datos de demostración.")
        AuditEvent.record!(company: company, actor: actor, action: "invoice.created", subject: invoice,
          metadata: { number: number, source: "demo" })
        if paid.positive?
          RecordPayment.call(invoice: invoice, actor: actor, attributes: {
            amount_clp: paid, paid_on: [invoice.issued_on + 5, today].min, method: "transfer", reference: "WEB-TRX-#{number}"
          })
        end
      end
      paid_invoice = company.invoices.find_by!(number: "FE-1041")
      payment = paid_invoice.payments.find_by!(reference: "WEB-TRX-FE-1041")
      company.bank_movements.find_or_create_by!(reference: payment.reference) do |record|
        record.posted_on = payment.paid_on
        record.amount_clp = payment.amount_clp
        record.matched_payment = payment
        record.description = "Abono conciliado (demo)"
      end
      company.bank_movements.find_or_create_by!(reference: "WEB-BANK-01") do |record|
        record.posted_on = today - 1
        record.amount_clp = 350_000
        record.description = "Transferencia por conciliar (demo)"
      end
      contact_invoice = company.invoices.find_by!(number: "FE-1044")
      unless contact_invoice.collection_contacts.exists?
        contact_invoice.collection_contacts.create!(recorded_by: actor, channel: "phone", outcome: "promise",
          notes: "El cliente confirma una transferencia parcial durante la semana (demo).", promise_on: today + 3, promise_clp: 350_000)
      end
      GenerateRemindersJob.perform_now(company.id)
      company
    end
  end
end
