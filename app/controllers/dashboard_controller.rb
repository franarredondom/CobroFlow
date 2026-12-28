class DashboardController < ApplicationController
  def index
    @report = ReceivablesReport.new(current_company)
    @priority = @report.overdue.sort_by { |invoice| [invoice.due_on, -invoice.balance_clp] }.first(6)
    @upcoming = @report.due_soon.sort_by(&:due_on).first(5)
  end
end
