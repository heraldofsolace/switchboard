import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["overlay"]

  connect() {
    if(this.hasOverlayTarget) this.overlayTarget.classList.add("hidden")

    this.form = this.element.querySelector("form")
    this.baselineValues = this.captureValues(this.form)
  }

  open(event) {
    event.preventDefault()
    if (this.hasOverlayTarget) this.overlayTarget.classList.remove("hidden")
  }

  cancel() {
    this.restoreValues(this.form, this.baselineValues)
    this.close()
  }

  confirm() {
    this.close()
    this.form.requestSubmit()
  }

  // --------------------
  // Internals
  // --------------------

  close() {
    if (this.hasOverlayTarget)  this.overlayTarget.classList.add("hidden")
  }

  captureValues(form) {
    const values = {}

    Array.from(form.elements).forEach((el) => {
      if (!el.name) return

      if (el.type === "checkbox" || el.type === "radio") {
        values[el.name] = el.checked
      } else {
        values[el.name] = el.value
      }
    })

    return values
  }

  restoreValues(form, values) {
    console.log("Restoring values:", values)
    Array.from(form.elements).forEach((el) => {
      console.log("Restoring element:", el)
      if (!el.name || values[el.name] === undefined) return

      if (el.type === "checkbox" || el.type === "radio") {
        el.checked = values[el.name]
      } else {
        el.value = values[el.name]
      }

      // Ensure UI stays in sync (sliders, peers, etc.)
      el.dispatchEvent(new Event("input", { bubbles: true }))
      el.dispatchEvent(new Event("change", { bubbles: true }))
    })
  }
}
