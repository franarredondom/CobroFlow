class RemindersController < ApplicationController
  before_action :require_write, only: :generate
  def index
    @reminders = current_company.reminders.includes(invoice: [:client, { payments: :reversal }]).order(scheduled_on: :desc)
  end
  def generate
    GenerateRemindersJob.perform_now(current_company.id, current_user.id)
    redirect_to reminders_path, notice: "Tareas de cobranza actualizadas para hoy.", status: :see_other
  end
end
