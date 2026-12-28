require "csv"
class ImportInvoices
  class InvalidFile < StandardError; end
  HEADERS = %w[folio rut_cliente emision vencimiento total_clp descripcion].freeze
  def self.call(company:, actor:, contents:)
    contents = contents.dup.force_encoding(Encoding::UTF_8).delete_prefix("\uFEFF")
    raise InvalidFile, "El archivo debe usar UTF-8." unless contents.valid_encoding?
    table = CSV.parse(contents, headers: true)
    raise InvalidFile, "Las columnas deben ser: #{HEADERS.join(', ')}." unless table.headers == HEADERS
    raise InvalidFile, "El archivo debe tener entre 1 y 500 facturas." unless table.size.between?(1, 500)
    Invoice.transaction do
      table.each_with_index do |row, index|
        begin
          raise InvalidFile, "Cantidad de campos incorrecta." unless row.headers == HEADERS
          client = company.clients.find_by(tax_id: row["rut_cliente"].to_s.strip.upcase.delete("."))
          raise InvalidFile, "El cliente no existe en esta empresa." unless client
          amount = row["total_clp"].to_s
          raise InvalidFile, "El monto debe contener solo dígitos." unless amount.match?(/\A[1-9]\d*\z/)
          invoice = company.invoices.create!(client: client, number: row["folio"],
            issued_on: Date.iso8601(row["emision"].to_s), due_on: Date.iso8601(row["vencimiento"].to_s),
            total_clp: amount.to_i, description: row["descripcion"])
          AuditEvent.record!(company: company, actor: actor, action: "invoice.created", subject: invoice,
            metadata: { number: invoice.number, source: "csv" })
        rescue ArgumentError, ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique, InvalidFile => error
          raise InvalidFile, "Fila #{index + 2}: #{error.is_a?(ActiveRecord::RecordNotUnique) ? 'Folio duplicado.' : error.message}"
        end
      end
    end
    table.size
  rescue CSV::MalformedCSVError => error
    raise InvalidFile, "CSV inválido: #{error.message}"
  end
end
