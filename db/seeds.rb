# Two distinct modes: read-only public portfolio or local writable development.
if PublicDemo.enabled?
  PublicDemo.seed!
  puts "Read-only public portfolio demo prepared."
elsif ENV["DEMO_SEED"] != "true" || Rails.env.production?
  puts "Demo seeds skipped. Set DEMO_SEED=true in development."
else
today = Date.current
main = Company.find_or_create_by!(tax_id: "DEMO-EMP-01") { |c| c.name = "Distribuidora Horizonte" }
second = Company.find_or_create_by!(tax_id: "DEMO-EMP-02") { |c| c.name = "Servicios Costa Sur" }
users = [
  ["admin@demo.cobroflow.test", "Camila Soto", "admin"],
  ["analista@demo.cobroflow.test", "Martín Rojas", "analyst"],
  ["consulta@demo.cobroflow.test", "Paula Díaz", "viewer"]
].to_h do |email, name, role|
  user = User.find_or_create_by!(email: email) { |u| u.name = name; u.password = "DemoCobroFlow!2026" }
  Membership.find_or_create_by!(company: main, user: user) { |m| m.role = role }
  [role, user]
end
Membership.find_or_create_by!(company: second, user: users.fetch("admin")) { |m| m.role = "admin" }
client_data = [
  ["Comercial Valle Norte", "DEMO-CLI-01", "Valentina Pérez", 30],
  ["Ferretería Los Alerces", "DEMO-CLI-02", "Rodrigo Díaz", 30],
  ["Abastecimiento Central", "DEMO-CLI-03", "Andrea Muñoz", 60],
  ["Transporte Cordillera", "DEMO-CLI-04", "Javier Silva", 30],
  ["Servicios Ñuble", "DEMO-CLI-05", "Marcela Torres", 15],
  ["Mercado Austral", "DEMO-CLI-06", "Carolina Vega", 45]
]
clients = client_data.map do |name, tax_id, contact, terms|
  main.clients.find_or_create_by!(tax_id: tax_id) { |c| c.name = name; c.contact_name = contact; c.payment_terms_days = terms; c.email = "#{tax_id.downcase}@example.test" }
end
# Invoice number, client, days since issuance, days after today of due date, CLP, partial/full payment.
data = [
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
data.each do |number, client_idx, issued_days, due_days, amount, paid|
  invoice = main.invoices.find_by(number: number)
  unless invoice
    invoice = main.invoices.create!(number: number, client: clients.fetch(client_idx), issued_on: today - issued_days,
                                   due_on: today + due_days, total_clp: amount, description: "Venta de insumos y materiales — escenario demostrativo.")
    AuditEvent.record!(company: main, actor: users.fetch("admin"), action: "invoice.created", subject: invoice, metadata: { number: number })
    if paid.positive?
      RecordPayment.call(invoice: invoice, actor: users.fetch("analyst"), attributes: {
        amount_clp: paid, paid_on: [invoice.issued_on + 5, today].min, method: "transfer", reference: "DEMO-TRX-#{number}"
      })
    end
  end
end
other_client = second.clients.find_or_create_by!(tax_id: "DEMO-CLI-OTHER") { |c| c.name = "Oficinas del Pacífico"; c.payment_terms_days = 30 }
second.invoices.find_or_create_by!(number: "SC-001") { |i| i.client = other_client; i.issued_on = today - 12; i.due_on = today + 18; i.total_clp = 840_000 }
GenerateRemindersJob.perform_now(main.id, users.fetch("admin").id)
puts "Demo ready. admin@demo.cobroflow.test / DemoCobroFlow!2026"

end
