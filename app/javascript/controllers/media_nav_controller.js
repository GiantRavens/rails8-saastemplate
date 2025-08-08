import { Controller } from "@hotwired/stimulus"

// Navigates to prev/next media using ArrowLeft / ArrowRight regardless of lightbox presence.
export default class extends Controller {
  static values = {
    prevUrl: String,
    nextUrl: String
  }

  handle(event) {
    // Ignore when user is typing
    const t = event.target
    const tag = (t?.tagName || '').toLowerCase()
    if (tag === 'input' || tag === 'textarea' || t?.isContentEditable) return

    // If a lightbox modal is open, let it handle navigation
    const modal = document.querySelector('[data-lightbox-target="modal"]')
    if (modal && !modal.classList.contains('hidden')) return

    // Ignore when modifier keys are pressed
    if (event.ctrlKey || event.metaKey || event.altKey) return

    if (event.key === 'ArrowLeft' && this.prevUrlValue) {
      event.preventDefault()
      window.location.assign(this.prevUrlValue)
    } else if (event.key === 'ArrowRight' && this.nextUrlValue) {
      event.preventDefault()
      window.location.assign(this.nextUrlValue)
    }
  }
}
