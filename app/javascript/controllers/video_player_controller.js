import { Controller } from "@hotwired/stimulus"

// Controls inline media (video or audio) playback on media_objects/show
// Space toggles play/pause. Ignores when typing in inputs/textareas/contenteditable.
export default class extends Controller {
  static targets = ["media"]

  toggleWithSpace(event) {
    const t = event.target
    const tag = (t?.tagName || "").toLowerCase()
    if (tag === "input" || tag === "textarea" || t?.isContentEditable) return

    if (event.code === "Space" || event.key === " ") {
      event.preventDefault()
      const el = this.mediaTarget || this.element.querySelector("video, audio")
      if (!el) return
      if (el.paused) {
        el.play().catch(() => {})
      } else {
        el.pause()
      }
    }
  }
}
