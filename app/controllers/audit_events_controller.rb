class AuditEventsController < ApplicationController
  before_action :require_admin
  def index
    @events = current_company.audit_events.includes(:actor).order(created_at: :desc).limit(100)
  end
end
