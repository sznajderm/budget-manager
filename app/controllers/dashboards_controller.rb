class DashboardsController < ApplicationController
  def show
    @budgets = current_user.budgets.order(:name)
    @total_balance = @budgets.sum { |b| b.balance }

    current_month_start = Date.current.beginning_of_month
    current_month_end = Date.current.end_of_month

    current_month_transactions = Transaction
      .joins(:budget)
      .where(budgets: { user_id: current_user.id })
      .where(date: current_month_start..current_month_end)

    @monthly_income = current_month_transactions.income.sum(:amount)
    @monthly_expenses = current_month_transactions.expense.sum(:amount)
  end
end
