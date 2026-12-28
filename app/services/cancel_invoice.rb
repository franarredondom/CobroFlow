class CancelInvoice
  def self.call(invoice:, actor:)
    invoice.with_lock do
      if invoice.cancelled_at? || invoice.payments.exists?
        invoice.errors.add(:base, "Solo se puede anular una factura activa sin pagos registrados.")
        raise ActiveRecord::RecordInvalid.new(invoice)
      end
      invoice.update!(cancelled_at: Time.current)
      AuditEvent.record!(company: invoice.company, actor: actor, action: "invoice.cancelled", subject: invoice)
    end
  end
end
