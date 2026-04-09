class BankConnection < ApplicationRecord
  belongs_to :user
  belongs_to :budget

  encrypts :access_token_ciphertext

  validates :provider, presence: true
  validates :status, presence: true

  scope :active, -> { where(status: "active") }
  scope :due_for_sync, -> { active.where("last_synced_at < ? OR last_synced_at IS NULL", 1.hour.ago) }

  def token_expired?
    token_expires_at.blank? || token_expires_at < Time.current
  end
end
