class ChangeMembershipRole
  class Rejected < StandardError; end
  def self.call(membership:, actor:, role:)
    company = membership.company
    company.with_lock do
      actor_membership = company.memberships.find_by(user: actor)
      raise Rejected, "Solo administración puede cambiar roles." unless actor_membership&.admin?
      membership.reload
      raise Rejected, "No puedes modificar tu propio rol." if membership.user_id == actor.id
      raise Rejected, "Rol no válido." unless %w[admin analyst viewer].include?(role)
      previous = membership.role
      if membership.role != role
        membership.update!(role: role)
        AuditEvent.record!(company: company, actor: actor, action: "membership.updated", subject: membership,
          metadata: { previous_role: previous, new_role: role })
      end
      membership
    end
  end
end
