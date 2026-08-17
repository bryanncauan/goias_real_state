import { Controller } from "@hotwired/stimulus"
import { Chart, registerables } from "chart.js"

Chart.register(...registerables)

export default class extends Controller {
  static targets = ["canvas"]

  connect() {
    this.abortController = new AbortController()
    this.loadChart()
  }

  disconnect() {
    this.abortController?.abort()
    this.chart?.destroy()
  }

  async loadChart() {
    try {
      const response = await fetch("/api/v1/properties/summary", {
        headers: { Accept: "application/json" },
        signal: this.abortController.signal
      })

      if (!response.ok) throw new Error(`API respondeu com status ${response.status}`)

      const summary = await response.json()
      const statuses = summary.by_status || {}

      this.renderChart(statuses)
    } catch (error) {
      if (error.name === "AbortError") return

      this.element.classList.add("has-error")
      this.canvasTarget.setAttribute("aria-label", "Não foi possível carregar o gráfico")
    }
  }

  renderChart(statuses) {
    const labels = Object.keys(statuses).map((status) => this.statusLabel(status))
    const values = Object.values(statuses)

    this.chart?.destroy()
    this.chart = new Chart(this.canvasTarget, {
      type: "doughnut",
      data: {
        labels,
        datasets: [{
          label: "Imóveis",
          data: values,
          backgroundColor: ["#2e7d32", "#ed6c02", "#1565c0", "#6a1b9a"]
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { position: "bottom" }
        }
      }
    })
  }

  statusLabel(status) {
    return {
      available: "Disponível",
      reserved: "Reservado",
      sold: "Vendido",
      rented: "Alugado"
    }[status] || status
  }
}
