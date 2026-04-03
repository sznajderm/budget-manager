class Transaction < ApplicationRecord
  belongs_to :budget
  belongs_to :category

  enum :transaction_type, { income: 0, expense: 1 }

  validates :description, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :date, presence: true
  validates :transaction_type, presence: true
end
