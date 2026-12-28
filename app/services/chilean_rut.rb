class ChileanRut
  # Local checksum only. Does not verify existence or tax status at SII.
  def self.normalize(value)
    value.to_s.strip.upcase.delete(". ")
  end
  def self.valid?(value)
    normalized = normalize(value)
    return false unless normalized.match?(/\A[1-9]\d{0,7}-[0-9K]\z/)
    body, digit = normalized.split("-")
    total = body.reverse.chars.each_with_index.sum { |char, index| char.to_i * (2 + index % 6) }
    expected = 11 - total % 11
    digit == (expected == 11 ? "0" : expected == 10 ? "K" : expected.to_s)
  end
end
