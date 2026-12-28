class PaymentReversal < ApplicationRecord
  belongs_to :payment
  belongs_to :recorded_by, class_name: "User"
  validates :payment_id, uniqueness: true
  validates :reason, presence: true, length: { minimum: 5, maximum: 1000 }
end
