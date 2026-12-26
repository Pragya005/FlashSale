import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["inputs", "template", "addButton"]
  static values = { max: Number, existing: Number }

  add() {
    if (this.existingValue + this.inputCount >= this.maxValue) return

    this.inputsTarget.append(this.templateTarget.content.cloneNode(true))
    this.addButtonTarget.disabled = this.existingValue + this.inputCount >= this.maxValue
  }

  get inputCount() {
    return this.inputsTarget.querySelectorAll('input[type="file"]').length
  }
}
