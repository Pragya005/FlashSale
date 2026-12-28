import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["image"]
  static values = { interval: { type: Number, default: 5000 } }

  connect() {
    this.index = 0
    this.showCurrentImage()

    if (this.imageTargets.length > 1) {
      this.timer = window.setInterval(() => this.next(), this.intervalValue)
    }
  }

  disconnect() {
    window.clearInterval(this.timer)
  }

  previous() {
    this.index = (this.index - 1 + this.imageTargets.length) % this.imageTargets.length
    this.showCurrentImage()
  }

  next() {
    this.index = (this.index + 1) % this.imageTargets.length
    this.showCurrentImage()
  }

  showCurrentImage() {
    this.imageTargets.forEach((image, index) => {
      image.hidden = index !== this.index
    })
  }
}
