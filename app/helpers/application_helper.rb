module ApplicationHelper
  def money(value)
    number_to_currency(value, unit: "$", precision: 0, delimiter: ".", separator: ",", format: "%u%n")
  end
  def date_cl(value) = value&.strftime("%d/%m/%Y")
  def status_label(status)
    { "pending" => "Pendiente", "partial" => "Pago parcial", "overdue" => "Vencida",
      "paid" => "Pagada", "cancelled" => "Anulada" }.fetch(status, status)
  end
  def role_label(role) = { "admin" => "Administración", "analyst" => "Analista", "viewer" => "Consulta" }.fetch(role)
  def payment_method_label(method) = { "transfer" => "Transferencia", "cash" => "Efectivo", "other" => "Otro" }.fetch(method)
  def event_label(action)
    { "client.created" => "Cliente registrado", "client.updated" => "Cliente actualizado",
      "invoice.created" => "Factura registrada", "invoice.cancelled" => "Factura anulada",
      "payment.recorded" => "Pago registrado", "reminder.generated" => "Recordatorio generado" }.fetch(action, action)
  end
end
