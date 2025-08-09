import { Controller } from "@hotwired/stimulus"

// Opens the full PDF URL (new tab) when Space is pressed
export default class extends Controller {
  static values = { url: String }

  open(event) {
    // Prevent page scroll on spacebar
    event.preventDefault()
    const url = this.urlValue
    if (url) window.open(url, "_blank", "noopener")
  }
}
