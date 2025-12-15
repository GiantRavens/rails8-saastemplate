import { Controller } from "@hotwired/stimulus"
import * as ActiveStorage from "@rails/activestorage"

// Connects to data-controller="uploader"
export default class extends Controller {
  static targets = ["input", "zone", "list", "form", "signedIds", "summary", "overall", "submit"]

  connect() {
    this.activeUploads = 0
    this.completed = 0
    this.totalBytes = 0
    this.loadedBytes = 0
    this.errors = []
    this._dragDepth = 0
    this._busy = false
    // Prevent browser opening files on drop
    this.zoneTarget.addEventListener("dragover", (e) => {
      e.preventDefault()
      e.stopPropagation()
      this._applyDragHover(true)
    })
    this.zoneTarget.addEventListener("dragenter", (e) => {
      e.preventDefault()
      e.stopPropagation()
      this._dragDepth++
      this._applyDragHover(true)
    })
    this.zoneTarget.addEventListener("dragleave", (e) => {
      e.preventDefault()
      e.stopPropagation()
      this._dragDepth = Math.max(0, this._dragDepth - 1)
      if (this._dragDepth === 0) this._applyDragHover(false)
    })
    this.zoneTarget.addEventListener("drop", (e) => {
      e.preventDefault()
      e.stopPropagation()
      this._dragDepth = 0
      this._applyDragHover(false)
      const files = Array.from(e.dataTransfer.files || [])
      if (files.length) this.startUploads(files)
    })
  }

  getForm() {
    try {
      if (this.hasFormTarget) return this.formTarget
    } catch (e) {
      // Stimulus throws if missing; fall through to querySelector
    }
    return this.element.querySelector('form')
  }

  pick() {
    this.inputTarget.click()
  }

  filesChanged(event) {
    if (this._busy) {
      // Ignore additional selections while we're uploading/finalizing
      this.inputTarget.value = ""
      return
    }
    const files = Array.from(event.target.files || [])
    if (files.length) this.startUploads(files)
    // reset the input so selecting the same files again will trigger change
    this.inputTarget.value = ""
  }

  startUploads(files) {
    if (this._busy) return
    this._busy = true
    this.resetState()
    this.totalBytes = files.reduce((sum, f) => sum + (f.size || 0), 0)
    this.loadedBytes = 0
    this.summaryTarget.classList.remove("hidden")
    this.summaryTarget.textContent = `Uploading ${files.length} file(s)...`
    this.toggleDisabled(true)
    files.forEach((file) => this.directUploadFile(file))
  }

  directUploadFile(file) {
    this.activeUploads++
    const li = document.createElement("li")
    li.className = "flex items-center justify-between py-1 text-sm"
    const nameEl = document.createElement("span")
    nameEl.className = "truncate mr-2"
    nameEl.textContent = file.name
    const statusEl = document.createElement("span")
    statusEl.className = "text-gray-500"
    statusEl.textContent = "0%"
    li.appendChild(nameEl)
    li.appendChild(statusEl)
    this.listTarget.appendChild(li)

    const upload = new ActiveStorage.DirectUpload(file, this.directUploadUrl(), {
      directUploadWillStoreFileWithXHR: (xhr) => {
        xhr.upload.addEventListener("progress", (event) => {
          if (event.lengthComputable) {
            const percent = Math.round((event.loaded / event.total) * 100)
            statusEl.textContent = `${percent}%`
            // overall progress
            this.loadedBytes = Math.min(this.totalBytes, this.loadedBytes + (event.loaded - (statusEl._lastLoaded || 0)))
            statusEl._lastLoaded = event.loaded
            this.updateOverall()
          }
        })
      }
    })

    upload.create((error, blob) => {
      this.activeUploads--
      if (error) {
        statusEl.textContent = "Error"
        li.classList.add("text-red-600")
        this.errors.push(`${file.name}: ${error}`)
      } else {
        statusEl.textContent = "Uploaded"
        // Append hidden input signed_ids[] so normal form submit works
        const input = document.createElement("input")
        input.type = "hidden"
        input.name = "signed_ids[]"
        input.value = blob.signed_id
        this.signedIdsTarget.appendChild(input)
        this.completed++
        this.loadedBytes = Math.min(this.totalBytes, this.loadedBytes + (file.size - (statusEl._lastLoaded || 0)))
        this.updateOverall()
      }

      if (this.activeUploads === 0) {
        this.finish()
      }
    })
  }

  finish() {
    if (this.completed > 0) {
      this.summaryTarget.textContent = "Finalizing..."
      // Submit via AJAX, then refresh the library section
      this.submitViaAjax()
    } else {
      this.summaryTarget.textContent = this.errors.join("\n") || "No files uploaded"
      this.toggleDisabled(false)
      this._busy = false
    }
  }

  resetState() {
    this.listTarget.innerHTML = ""
    this.signedIdsTarget.innerHTML = ""
    this.completed = 0
    this.errors = []
    this.summaryTarget.classList.add("hidden")
    this.updateOverall(0)
  }

  directUploadUrl() {
    // Rails Active Storage direct upload endpoint
    return this.element.dataset.directUploadUrl || "/rails/active_storage/direct_uploads"
  }

  updateOverall() {
    const pct = this.totalBytes > 0 ? Math.round((this.loadedBytes / this.totalBytes) * 100) : 0
    if (this.hasOverallTarget) {
      this.overallTarget.style.width = `${pct}%`
    }
  }

  toggleDisabled(disabled) {
    if (this.hasInputTarget) this.inputTarget.disabled = disabled
    if (this.hasSubmitTarget) this.submitTarget.disabled = disabled
    if (this.hasZoneTarget) {
      this.zoneTarget.classList.toggle("opacity-60", disabled)
      this.zoneTarget.classList.toggle("pointer-events-none", disabled)
    }
  }

  _applyDragHover(hover) {
    if (!this.hasZoneTarget) return
    // Emphasize the drop zone when dragging files over it
    this.zoneTarget.classList.toggle("border-blue-500", hover)
    this.zoneTarget.classList.toggle("bg-blue-50", hover)
    this.zoneTarget.classList.toggle("border-gray-300", !hover)
  }

  csrfToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta && meta.content
  }

  async submitViaAjax() {
    try {
      const form = this.getForm()
      const action = form ? form.action : '/media_objects'
      if (form) {
        // Prevent the normal form submit from racing the direct-upload finalize
        form.dataset.turbo = "false"
      }
      const formData = form ? new FormData(form) : new FormData()
      // Ensure signed_ids are included even if building FormData manually
      if (!form) {
        // Copy hidden signed_ids from the target container
        if (this.hasSignedIdsTarget) {
          this.signedIdsTarget.querySelectorAll('input[name="signed_ids[]"]').forEach((inp) => {
            formData.append('signed_ids[]', inp.value)
          })
        }
        // Optional fields from plain inputs
        const title = document.querySelector('input[name="title"]')
        const description = document.querySelector('input[name="description"]')
        const isPrivate = document.querySelector('input[name="is_private"]')
        if (title && title.value) formData.append('title', title.value)
        if (description && description.value) formData.append('description', description.value)
        if (isPrivate) formData.append('is_private', isPrivate.checked ? 'true' : '')
      }
      const resp = await fetch(action, {
        method: 'POST',
        headers: {
          'Accept': 'application/json',
          'X-CSRF-Token': this.csrfToken() || ''
        },
        body: formData,
        credentials: 'same-origin'
      })
      if (!resp.ok) throw new Error(`Upload finalize failed (${resp.status})`)
      const result = await resp.json().catch(() => ({}))
      // Refresh library grid
      await this.refreshLibrary()
      this.summaryTarget.textContent = result && result.created && result.created.length
        ? `Uploaded ${result.created.length} file(s)`
        : 'Upload complete'
      this.resetAfterSubmit()
    } catch (err) {
      this.summaryTarget.textContent = `Error: ${err.message}`
    } finally {
      this.toggleDisabled(false)
      this._busy = false
    }
  }

  async refreshLibrary() {
    const container = document.querySelector('#media-library')
    if (!container) return
    const url = '/media_objects/library'
    const html = await fetch(url, { credentials: 'same-origin' }).then(r => r.text())
    container.innerHTML = html
  }

  resetAfterSubmit() {
    // Clear signed ids and selected files, keep titles/descriptions as-is
    this.listTarget.innerHTML = ''
    this.signedIdsTarget.innerHTML = ''
    this.overallTarget && (this.overallTarget.style.width = '0%')
  }
}
