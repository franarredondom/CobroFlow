class Membership < ApplicationRecord
  belongs_to :company
  belongs_to :user
  validates :role, inclusion: { in: %w[admin analyst viewer] }
  validates :user_id, uniqueness: { scope: :company_id }
  def can_write? = %w[admin analyst].include?(role)
  def admin? = role == "admin"
end
