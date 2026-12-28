require "csv"
class ImportBankMovements
  class InvalidFile < StandardError; end
  HEADERS = %w[fecha referencia monto_clp descripcion].freeze
  def self.call(company:, actor:, contents:)
    raise InvalidFile, "No tienes permiso para importar abonos." unless company.memberships.find_by(user: actor)&.can_write?
    contents = contents.dup.force_encoding(Encoding::UTF_8).delete_prefix("\uFEFF")
    raise InvalidFile, "El archivo debe usar UTF-8." unless contents.valid_encoding?
    table = CSV.parse(contents, headers: true)
    raise InvalidFile, "Columnas requeridas: #{HEADERS.join(', ')}." unless table.headers == HEADERS
    raise InvalidFile, "Se requieren entre 1 y 500 filas." unless table.size.between?(1, 500)
    imported = 0
    skipped = 0
    # Serialize imports per company to handle simultaneous uploads consistently.
    company.with_lock do
      table.each_with_index do |row, index|
        begin
          raise InvalidFile, "Cantidad de campos incorrecta." unless row.headers == HEADERS
          amount = row["monto_clp"].to_s
          raise InvalidFile, "Solo se aceptan abonos positivos en CLP." unless amount.match?(/\A[1-9]\d*\z/)
          attrs = {
            posted_on: Date.iso8601(row["fecha"].to_s),
            reference: row["referencia"].to_s.strip.upcase,
            amount_clp: amount.to_i, description: row["descripcion"].to_s.strip
          }
          previous = company.bank_movements.find_by(reference: attrs[:reference])
          if previous
            if attrs.all? { |key, value| previous.public_send(key) == value }
              skipped += 1
              next
            end
            raise InvalidFile, "La referencia ya existe con datos diferentes."
          end
          movement = company.bank_movements.create!(attrs)
          AuditEvent.record!(company: company, actor: actor, action: "bank.imported", subject: movement,
            metadata: { reference: movement.reference, amount_clp: movement.amount_clp })
          imported += 1
        rescue ArgumentError, ActiveRecord::RecordInvalid, InvalidFile => error
          raise InvalidFile, "Fila #{index + 2}: #{error.message}"
        end
      end
    end
    { imported: imported, skipped: skipped }
  rescue CSV::MalformedCSVError => error
    raise InvalidFile, "CSV inválido: #{error.message}"
  end
end
