import { Controller } from "@hotwired/stimulus"

// Controls inline video playback on media_objects/show
// Space toggles play/pause. Ignores when typing in inputs/textareas/contenteditable.
export default class extends Controller {
  static targets = ["video"]

  toggleWithSpace(event) {
    const t = event.target
    const tag = (t?.tagName || "").toLowerCase()
    if (tag === "input" || tag === "textarea" || t?.isContentEditable) return

    if (event.code === "Space" || event.key === " ") {
      event.preventDefault()
      const video = this.videoTarget || this.element.querySelector("video")
      if (!video) return
      if (video.paused) {
        video.play().catch(() => {})
      } else {
        video.pause()
      }
    }
  }
}
