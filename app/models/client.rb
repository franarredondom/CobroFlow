class Client < ApplicationRecord
  belongs_to :company
  has_many :invoices, dependent: :restrict_with_exception
  normalizes :tax_id, with: ->(value) { ChileanRut.normalize(value) }
  validates :name, :tax_id, presence: true
  validates :tax_id, uniqueness: { scope: :company_id }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validate :tax_id_format
  validates :payment_terms_days, numericality: { only_integer: true, in: 0..180 }
  private
  def tax_id_format
    return if tax_id.blank?
    return if tax_id.match?(/\ADEMO-[A-Z0-9-]+\z/) && (!Rails.env.production? || (PublicDemo.enabled? && company&.tax_id == PublicDemo::COMPANY_TAX_ID))
    errors.add(:tax_id, "no tiene un dígito verificador válido") unless ChileanRut.valid?(tax_id)
  end
end
