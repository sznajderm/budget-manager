class SyncBankTransactionsJob < ApplicationJob
  queue_as :default

  def perform(bank_connection_id = nil)
    if bank_connection_id
      connection = BankConnection.find(bank_connection_id)
      TransactionSyncService.new(connection).sync
    else
      BankConnection.due_for_sync.find_each do |connection|
        SyncBankTransactionsJob.perform_later(connection.id)
      end
    end
  end
end
