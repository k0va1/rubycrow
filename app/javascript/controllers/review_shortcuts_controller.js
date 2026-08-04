import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item"]

  connect() {
    this.index = 0
    this.highlight()
  }

  itemTargetDisconnected() {
    if (this.index >= this.itemTargets.length) {
      this.index = Math.max(0, this.itemTargets.length - 1)
    }
    this.highlight()
  }

  keydown(event) {
    if (event.target.matches("input, textarea, select")) return
    if (event.metaKey || event.ctrlKey || event.altKey) return

    const handler = this.#keyHandlers[event.key]
    if (!handler) return

    handler.call(this)
    event.preventDefault()
  }

  #keyHandlers = {
    j() { this.move(1) },
    k() { this.move(-1) },
    s() { this.trigger("shortlist") || this.trigger("restore") },
    x() { this.trigger("skip") },
    o() { this.openLink() }
  }

  move(delta) {
    if (this.itemTargets.length === 0) return

    this.index = Math.min(Math.max(this.index + delta, 0), this.itemTargets.length - 1)
    this.highlight()
    this.currentItem().scrollIntoView({ block: "nearest", behavior: "smooth" })
  }

  trigger(action) {
    const button = this.currentItem()?.querySelector(`[data-review-action="${action}"]`)
    if (!button) return false

    button.closest("form").requestSubmit()
    return true
  }

  openLink() {
    const link = this.currentItem()?.querySelector("[data-review-link]")
    if (link) window.open(link.href, "_blank", "noopener")
  }

  currentItem() {
    return this.itemTargets[this.index]
  }

  highlight() {
    this.itemTargets.forEach((item, i) => {
      item.classList.toggle("review-item-selected", i === this.index)
    })
  }
}
