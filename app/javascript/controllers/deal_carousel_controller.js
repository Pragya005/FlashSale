import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["track"]

  previous() {
    this.shift(-1)
  }

  next() {
    this.shift(1)
  }

  shift(direction) {
    const firstCard = this.trackTarget.firstElementChild
    const gap = Number.parseFloat(getComputedStyle(this.trackTarget).columnGap) || 0
    const distance = firstCard ? firstCard.getBoundingClientRect().width + gap : this.trackTarget.clientWidth

    this.trackTarget.scrollBy({
      left: direction * distance,
      behavior: "smooth"
    })
  }
}
