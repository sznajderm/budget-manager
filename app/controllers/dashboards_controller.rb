class DashboardsController < ApplicationController
  def show
    @budgets = current_user.budgets.order(:name)
    @total_balance = @budgets.sum { |b| b.balance }

    start_date = 11.months.ago.beginning_of_month.to_date
    end_date = Date.current.end_of_month

    user_transactions = Transaction.unscoped
      .joins(:budget)
      .where(budgets: { user_id: current_user.id })
      .where(date: start_date..end_date)

    monthly_income = user_transactions.where(transaction_type: :income)
      .group("to_char(date, 'YYYY-MM')")
      .sum(:amount)

    monthly_expenses = user_transactions.where(transaction_type: :expense)
      .group("to_char(date, 'YYYY-MM')")
      .sum(:amount)

    @monthly_chart_data = (0..11).map do |i|
      month = (11 - i).months.ago.to_date
      key = month.strftime("%Y-%m")
      income = monthly_income[key] || 0
      expenses = monthly_expenses[key] || 0
      { label: month.strftime("%b %Y"), net: (income - expenses).to_f }
    end
  end
end
