import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="lightbox"
export default class extends Controller {
  static targets = ["modal", "content"]
  static values = { prevUrl: String, nextUrl: String }

  connect() {
    this.boundKeydown = this.handleKeydown.bind(this)
    document.addEventListener('keydown', this.boundKeydown)
  }

  disconnect() {
    document.removeEventListener('keydown', this.boundKeydown)
  }

  open(event) {
    event && event.preventDefault()
    // Show modal
    if (this.hasModalTarget) {
      this.modalTarget.classList.remove('hidden')
    }
  }

  close(event) {
    event && event.preventDefault()
    if (this.hasModalTarget) {
      this.modalTarget.classList.add('hidden')
      // If using dynamic content injection, clear here
      // this.contentTarget.innerHTML = ''
    }
  }

  handleKeydown(e) {
    // Space: open modal
    if (e.key === ' ' || e.code === 'Space') {
      e.preventDefault()
      if (this.hasModalTarget && !this.modalTarget.classList.contains('hidden')) {
        this.close()
      } else {
        this.open()
      }
      return
    }
    // Escape: close modal
    if (e.key === 'Escape') {
      this.close()
      return
    }
    // Left/Right navigation
    if (e.key === 'ArrowLeft') {
      if (this.hasPrevUrlValue && this.prevUrlValue) {
        e.preventDefault()
        window.location.href = this.prevUrlValue
      }
      return
    }
    if (e.key === 'ArrowRight') {
      if (this.hasNextUrlValue && this.nextUrlValue) {
        e.preventDefault()
        window.location.href = this.nextUrlValue
      }
      return
    }
  }
}
