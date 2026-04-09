class Budget < ApplicationRecord
  belongs_to :user
  has_many :transactions, dependent: :destroy
  has_many :bank_connections, dependent: :destroy

  validates :name, presence: true

  def total_income
    transactions.income.sum(:amount)
  end

  def total_expenses
    transactions.expense.sum(:amount)
  end

  def balance
    total_income - total_expenses
  end
end
