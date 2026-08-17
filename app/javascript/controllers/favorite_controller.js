import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button"]
  static values = { propertyId: Number }

  async toggle(event) {
    event.preventDefault()

    const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content

    if (!csrfToken || !this.hasPropertyIdValue) {
      this.showError("Não foi possível atualizar o favorito.")
      return
    }

    this.buttonTarget.disabled = true

    try {
      const response = await fetch(`/properties/${this.propertyIdValue}/favorite`, {
        method: "POST",
        credentials: "same-origin",
        headers: {
          "X-CSRF-Token": csrfToken,
          Accept: "application/json"
        }
      })

      const result = await response.json()

      if (!response.ok) throw new Error(result.message || "Falha ao atualizar favorito")

      this.updateButton(result.status)
    } catch (_error) {
      this.showError("Não foi possível atualizar o favorito. Tente novamente.")
    } finally {
      this.buttonTarget.disabled = false
    }
  }

  updateButton(status) {
    const added = status === "added"

    this.buttonTarget.textContent = added ? "Remover dos favoritos" : "Favoritar"
    this.buttonTarget.classList.toggle("is-favorited", added)
    this.buttonTarget.classList.remove("has-error")
    this.buttonTarget.setAttribute("aria-pressed", String(added))
  }

  showError(message) {
    this.buttonTarget.textContent = message
    this.buttonTarget.classList.add("has-error")
  }
}
