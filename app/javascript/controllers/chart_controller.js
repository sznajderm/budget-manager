import { Controller } from "@hotwired/stimulus"
import { Chart, BarController, BarElement, CategoryScale, LinearScale, Tooltip, Legend } from "chart.js"

Chart.register(BarController, BarElement, CategoryScale, LinearScale, Tooltip, Legend)

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    monthlyData: Array
  }

  connect() {
    const data = this.monthlyDataValue

    if (data.every(d => d.net === 0)) {
      this.canvasTarget.parentElement.innerHTML =
        '<p class="text-slate-400 text-center py-12">No transactions in the last 12 months.</p>'
      return
    }

    const labels = data.map(d => d.label)
    const values = data.map(d => d.net)
    const colors = values.map(v =>
      v >= 0 ? "rgba(34, 197, 94, 0.7)" : "rgba(239, 68, 68, 0.7)"
    )
    const borderColors = values.map(v =>
      v >= 0 ? "rgb(34, 197, 94)" : "rgb(239, 68, 68)"
    )

    new Chart(this.canvasTarget, {
      type: "bar",
      data: {
        labels,
        datasets: [{
          label: "Net (PLN)",
          data: values,
          backgroundColor: colors,
          borderColor: borderColors,
          borderWidth: 1
        }]
      },
      options: {
        responsive: true,
        scales: {
          y: {
            beginAtZero: true
          }
        }
      }
    })
  }
}
