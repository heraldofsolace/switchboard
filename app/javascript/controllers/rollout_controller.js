import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    this.update()
  }

  update() {
    document.getElementById("rollout-value").innerText = this.inputTarget.value
  }

  inputTargetConnected() {
    this.inputTarget.addEventListener("input", () => this.update())
  }
}
