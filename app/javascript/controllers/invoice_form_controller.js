import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["client", "issued", "due"]
  updateDue() {
    const option = this.clientTarget.selectedOptions[0]
    if (!option || !this.issuedTarget.value) return
    const terms = Number(option.dataset.terms)
    if (!Number.isFinite(terms)) return
    const date = new Date(this.issuedTarget.value + "T12:00:00Z")
    date.setUTCDate(date.getUTCDate() + terms)
    this.dueTarget.value = date.toISOString().slice(0, 10)
  }
}
