class RecordCollectionContact
  def self.call(invoice:, actor:, attributes:)
    invoice.with_lock do
      contact = invoice.collection_contacts.build(attributes.merge(recorded_by: actor))
      unless invoice.company.memberships.find_by(user: actor)&.can_write? && invoice.balance_clp.positive?
        contact.errors.add(:base, "Solo se puede gestionar una factura pendiente con permisos de escritura.")
        raise ActiveRecord::RecordInvalid.new(contact)
      end
      contact.save!
      AuditEvent.record!(company: invoice.company, actor: actor, action: "collection.contact", subject: contact,
        metadata: { invoice: invoice.number, outcome: contact.outcome })
      contact
    end
  end
end
