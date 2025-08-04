import { Controller } from '@hotwired/stimulus'

// Connects to data-controller="toggle"
export default class extends Controller {
  static targets = [ "togglable" ]

  toggle() {
    this.togglableTarget.classList.toggle('hidden')
  }
}
