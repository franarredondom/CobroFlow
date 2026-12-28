import "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import InvoiceFormController from "controllers/invoice_form_controller"
const application = Application.start()
application.register("invoice-form", InvoiceFormController)
