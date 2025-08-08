import { Controller } from "@hotwired/stimulus"

// Handles fading in images once loaded and hiding a placeholder
export default class extends Controller {
  static targets = ["img", "placeholder"]

  connect() {
    // If image already cached and complete, apply immediately
    if (this.hasImgTarget) {
      this.imgTarget.addEventListener("load", () => this.imageLoaded(), { once: true })
      if (this.imgTarget.complete) {
        // Some browsers set complete without firing load again
        this.imageLoaded()
      }
    }
  }

  imageLoaded() {
    try {
      if (this.hasPlaceholderTarget) {
        this.placeholderTarget.classList.add("opacity-0")
        this.placeholderTarget.classList.add("pointer-events-none")
      }
      if (this.hasImgTarget) {
        this.imgTarget.classList.remove("opacity-0")
        this.imgTarget.classList.add("opacity-100")
      }
    } catch (e) {
      // no-op
    }
  }
}
