class AuditEvent < ApplicationRecord
  belongs_to :company
  belongs_to :actor, class_name: "User", optional: true
  validates :action, :subject_type, :subject_id, presence: true
  def self.record!(company:, actor:, action:, subject:, metadata: {})
    create!(company: company, actor: actor, action: action,
            subject_type: subject.class.name, subject_id: subject.id, metadata: metadata)
  end
end
