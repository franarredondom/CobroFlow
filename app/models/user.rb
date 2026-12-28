class User < ApplicationRecord
  has_secure_password
  has_many :memberships, dependent: :restrict_with_exception
  has_many :companies, through: :memberships
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :name, :email, presence: true
  validates :email, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 12 }, allow_nil: true
end
