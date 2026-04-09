require "rails_helper"

RSpec.describe SyncBankTransactionsJob, type: :job do
  let(:user) { create(:user) }
  let(:budget) { create(:budget, user: user) }

  describe "#perform" do
    context "with a specific bank_connection_id" do
      it "syncs the given connection" do
        connection = create(:bank_connection, user: user, budget: budget)
        service = instance_double(TransactionSyncService, sync: 5)
        allow(TransactionSyncService).to receive(:new).with(connection).and_return(service)

        described_class.perform_now(connection.id)

        expect(service).to have_received(:sync)
      end
    end

    context "without arguments" do
      it "enqueues jobs for all connections due for sync" do
        due = create(:bank_connection, user: user, budget: budget, status: "active", last_synced_at: 2.hours.ago)
        create(:bank_connection, user: user, budget: budget, status: "active", last_synced_at: 30.minutes.ago)

        expect {
          described_class.perform_now
        }.to have_enqueued_job(described_class).with(due.id)
      end
    end
  end
end
