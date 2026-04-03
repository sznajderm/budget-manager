import { Controller } from "@hotwired/stimulus"
import { Chart, BarController, BarElement, CategoryScale, LinearScale, Tooltip, Legend } from "chart.js"

Chart.register(BarController, BarElement, CategoryScale, LinearScale, Tooltip, Legend)

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    income: Number,
    expenses: Number
  }

  connect() {
    if (this.incomeValue === 0 && this.expensesValue === 0) {
      this.canvasTarget.parentElement.innerHTML =
        '<p class="text-slate-400 text-center py-12">No transactions this month.</p>'
      return
    }

    new Chart(this.canvasTarget, {
      type: "bar",
      data: {
        labels: ["Income", "Expenses"],
        datasets: [{
          label: "Amount (PLN)",
          data: [this.incomeValue, this.expensesValue],
          backgroundColor: [
            "rgba(34, 197, 94, 0.7)",
            "rgba(239, 68, 68, 0.7)"
          ],
          borderColor: [
            "rgb(34, 197, 94)",
            "rgb(239, 68, 68)"
          ],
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
