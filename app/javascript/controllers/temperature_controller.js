import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["degree", "btnF", "btnC"]

  connect() {
    this.unit = localStorage.getItem("tempUnit") || "F"
    this.render()
  }

  toggle(event) {
    this.unit = event.currentTarget.dataset.unit
    localStorage.setItem("tempUnit", this.unit)
    this.render()
  }

  render() {
    this.degreeTargets.forEach((el) => {
      const f = parseFloat(el.dataset.fahrenheit)
      el.textContent = this.unit === "C" ? Math.round((f - 32) * 5 / 9) : Math.round(f)
    })

    this.btnFTarget.classList.toggle("active", this.unit === "F")
    this.btnCTarget.classList.toggle("active", this.unit === "C")
  }
}
