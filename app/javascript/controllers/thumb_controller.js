import { Controller } from "@hotwired/stimulus"

// Handles fading in images once loaded and hiding a placeholder
export default class extends Controller {
  static targets = ["img", "placeholder"]

  connect() {
    try {
      if (this.hasImgTarget) {
        console.debug("[thumb] connect", { src: this.imgTarget?.currentSrc || this.imgTarget?.src, complete: this.imgTarget.complete, naturalWidth: this.imgTarget.naturalWidth, t: performance.now() })
      } else {
        console.debug("[thumb] connect (no img target)")
      }
    } catch {}
    // If image already cached and complete, apply immediately
    if (this.hasImgTarget) {
      this.imgTarget.addEventListener("load", () => this.imageLoaded(), { once: true })
      this.imgTarget.addEventListener("error", () => this.imageError(), { once: true })
      if (this.imgTarget.complete || this.imgTarget.naturalWidth > 0) {
        // Some browsers set complete without firing load again
        this.imageLoaded()
      }
    }
  }

  imageLoaded() {
    try {
      console.debug("[thumb] loaded", { src: this.hasImgTarget ? (this.imgTarget.currentSrc || this.imgTarget.src) : null, t: performance.now() })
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

  imageError() {
    // Keep placeholder visible; optionally log for debugging
    try {
      console.debug("[thumb] error", { src: this.hasImgTarget ? (this.imgTarget.currentSrc || this.imgTarget.src) : null, t: performance.now() })
      if (this.hasImgTarget) {
        this.imgTarget.classList.add("opacity-0")
        this.imgTarget.classList.remove("opacity-100")
      }
      if (this.hasPlaceholderTarget) {
        this.placeholderTarget.classList.remove("opacity-0")
        this.placeholderTarget.classList.remove("pointer-events-none")
      }
    } catch (e) {
      // no-op
    }
  }
}
