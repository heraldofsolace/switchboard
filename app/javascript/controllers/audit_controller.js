import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel"]

  connect() {
    this.handleKeydown = (e) => {
      if (e.key === "Escape") this.close()
    }
    document.addEventListener("keydown", this.handleKeydown)
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleKeydown)
  }
  

  open() {
    this.panelTarget.classList.remove("translate-x-full")
  }

  close() {
    this.panelTarget.classList.add("translate-x-full")
  }
}
