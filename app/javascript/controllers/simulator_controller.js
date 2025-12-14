import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["output"]
  static values = { url: String }

  async run(event) {
    event.preventDefault()

    const form = event.target
    const data = new FormData(form)
    console.log("Sending to server:", this.urlValue, Array.from(data.entries()))

    const response = await fetch(this.urlValue, {
      method: "POST",
      headers: {
        "Accept": "application/json",
        "X-CSRF-Token": document.querySelector("meta[name=csrf-token]").content
      },
      body: data
    })

    const json = await response.json()

    this.outputTarget.textContent = JSON.stringify(json, null, 2)
    this.outputTarget.classList.remove("hidden")
  }
}
