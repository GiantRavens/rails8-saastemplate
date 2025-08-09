import { Controller } from "@hotwired/stimulus"

// Poll a turbo-frame to refresh a media card until a preview image is available
export default class extends Controller {
  static values = {
    url: String,
    interval: { type: Number, default: 2000 },
    maxTries: { type: Number, default: 15 },
  }

  connect() {
    this.tries = 0
    // If the card already has an <img> with a real src, stop.
    if (this.hasPreview()) return
    this.timer = setInterval(() => this.tick(), this.intervalValue)
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  tick() {
    if (this.hasPreview()) {
      this.stop()
      return
    }
    if (this.tries++ >= this.maxTriesValue) {
      this.stop()
      return
    }
    this.reloadFrame()
  }

  hasPreview() {
    const img = this.element.querySelector('img[data-thumb-target="img"]')
    // treat existence of img element as success; src will be the preview URL when ready
    return !!img && !!img.getAttribute('src')
  }

  reloadFrame() {
    // Reload the turbo-frame by resetting its src attribute
    const frame = this.element.closest('turbo-frame') || this.element
    if (!frame || !this.urlValue) return
    frame.src = this.urlValue
  }

  stop() {
    if (this.timer) clearInterval(this.timer)
    this.timer = null
  }
}
