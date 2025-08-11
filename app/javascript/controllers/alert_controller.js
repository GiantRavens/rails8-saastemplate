import { Controller } from '@hotwired/stimulus'

// Connects to data-controller="alert"
export default class extends Controller {
  static values = {
    delay: { type: Number, default: 3000 }
  }

  connect() {
    this.startTimer()
  }

  disconnect() {
    this.clearTimer()
  }

  startTimer() {
    this.clearTimer()
    this.timeout = setTimeout(() => this.close(), this.delayValue)
  }

  clearTimer() {
    if (this.timeout) {
      clearTimeout(this.timeout)
      this.timeout = null
    }
  }

  pause() {
    this.clearTimer()
  }

  resume() {
    this.startTimer()
  }

  close() {
    this.element.remove()
  }
}
