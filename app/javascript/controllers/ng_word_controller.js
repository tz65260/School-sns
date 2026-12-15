import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    words: Array
  }

  connect() {
    this.check()
  }

  check() {
    const input = this.element.querySelector(".comment-input")
    const warning = this.element.querySelector(".ng-word-warning")
    const button = this.element.querySelector("button")

    if (!input || !warning || !button) {
      return
    }

    const hasNgWord = this.wordsValue.some(word =>
      input.value.includes(word)
    )

    if (hasNgWord) {
      warning.textContent = "⚠️ 不適切な言葉が含まれています"
      warning.style.display = "block"

      button.disabled = true
    } else {
      warning.textContent = ""
      warning.style.display = "none"

      button.disabled = false
    }
  }
}