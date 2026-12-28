class GenerateRemindersJob < ApplicationJob
  queue_as :default
  def perform(company_id, actor_id = nil, date = Date.current.iso8601)
    company = Company.find(company_id)
    actor = company.users.find_by(id: actor_id)
    day = Date.iso8601(date)
    company.invoices.active.where("due_on < ?", day).find_each do |invoice|
      invoice.with_lock do
        next if invoice.balance_clp <= 0
        reminder = invoice.reminders.find_or_create_by!(scheduled_on: day, kind: "overdue")
        # A reminder marks a collection task; no external mail is sent.
        if reminder.previously_new_record?
          AuditEvent.record!(company: company, actor: actor, action: "reminder.generated", subject: reminder,
                             metadata: { invoice: invoice.number })
        end
      end
    end
  end
end
