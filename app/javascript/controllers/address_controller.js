import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["zipCode", "street", "neighborhood", "city", "state"]

  async fetchAddress() {
    const zipCode = this.zipCodeTarget.value.replace(/\D/g, "")

    this.clearValidationError()

    if (zipCode.length !== 8) {
      this.showValidationError("Informe um CEP válido com oito números.")
      return
    }

    try {
      const response = await fetch(`https://viacep.com.br/ws/${zipCode}/json/`, {
        headers: { Accept: "application/json" }
      })

      if (!response.ok) throw new Error(`ViaCEP respondeu com status ${response.status}`)

      const address = await response.json()

      if (address.erro) throw new Error("CEP não encontrado")

      this.streetTarget.value = address.logradouro || ""
      this.neighborhoodTarget.value = address.bairro || ""
      this.cityTarget.value = address.localidade || ""
      this.stateTarget.value = address.uf || ""
    } catch (_error) {
      this.showValidationError("Não foi possível encontrar este CEP. Tente novamente.")
    }
  }

  clearValidationError() {
    this.zipCodeTarget.setCustomValidity("")
    this.zipCodeTarget.removeAttribute("aria-invalid")
  }

  showValidationError(message) {
    this.zipCodeTarget.setCustomValidity(message)
    this.zipCodeTarget.setAttribute("aria-invalid", "true")
    this.zipCodeTarget.reportValidity()
  }
}
