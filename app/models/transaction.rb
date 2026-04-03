class Transaction < ApplicationRecord
  belongs_to :budget
  belongs_to :category

  enum :transaction_type, { income: 0, expense: 1 }

  validates :description, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :date, presence: true
  validates :transaction_type, presence: true

  scope :by_category, ->(category_id) { where(category_id: category_id) if category_id.present? }
  scope :by_type, ->(type) { where(transaction_type: type) if type.present? }
  scope :by_date_range, ->(start_date, end_date) {
    scope = all
    scope = scope.where("date >= ?", start_date) if start_date.present?
    scope = scope.where("date <= ?", end_date) if end_date.present?
    scope
  }

  default_scope { order(date: :desc, created_at: :desc) }
end
