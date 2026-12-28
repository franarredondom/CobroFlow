class ReceivablesReport
  attr_reader :invoices, :today
  def initialize(company, today: Date.current)
    @invoices = company.invoices.includes(:client, payments: :reversal).active.to_a
    @today = today
  end
  def collected = invoices.sum(&:paid_clp)
  def outstanding = invoices.sum(&:balance_clp)
  def overdue = invoices.select { |invoice| invoice.status(today: today) == "overdue" }
  def overdue_total = overdue.sum(&:balance_clp)
  def due_soon
    invoices.select { |invoice| invoice.balance_clp.positive? && invoice.due_on.between?(today, today + 7) }
  end
  def aging
    buckets = { "Por vencer" => 0, "1–30 días" => 0, "31–60 días" => 0, "61–90 días" => 0, "91+ días" => 0 }
    invoices.each do |invoice|
      next unless invoice.balance_clp.positive?
      days = (today - invoice.due_on).to_i
      key = if days <= 0 then "Por vencer"
            elsif days <= 30 then "1–30 días"
            elsif days <= 60 then "31–60 días"
            elsif days <= 90 then "61–90 días"
            else "91+ días"
            end
      buckets[key] += invoice.balance_clp
    end
    buckets
  end
end
