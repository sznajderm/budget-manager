require "rails_helper"

RSpec.describe BankConnection, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:budget) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:provider) }
    it { is_expected.to validate_presence_of(:status) }
  end

  describe "scopes" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }

    describe ".active" do
      it "returns only active connections" do
        active = create(:bank_connection, user: user, budget: budget, status: "active")
        create(:bank_connection, user: user, budget: budget, status: "pending")

        expect(described_class.active).to eq([active])
      end
    end

    describe ".due_for_sync" do
      it "returns active connections that haven't synced recently" do
        due = create(:bank_connection, user: user, budget: budget, status: "active", last_synced_at: 2.hours.ago)
        create(:bank_connection, user: user, budget: budget, status: "active", last_synced_at: 30.minutes.ago)
        create(:bank_connection, user: user, budget: budget, status: "pending", last_synced_at: 2.hours.ago)

        expect(described_class.due_for_sync).to eq([due])
      end

      it "includes connections that have never synced" do
        never_synced = create(:bank_connection, user: user, budget: budget, status: "active", last_synced_at: nil)

        expect(described_class.due_for_sync).to eq([never_synced])
      end
    end
  end

  describe "#token_expired?" do
    it "returns true when token is past expiry" do
      connection = build(:bank_connection, token_expires_at: 1.hour.ago)
      expect(connection.token_expired?).to be true
    end

    it "returns false when token is still valid" do
      connection = build(:bank_connection, token_expires_at: 1.hour.from_now)
      expect(connection.token_expired?).to be false
    end

    it "returns true when token_expires_at is nil" do
      connection = build(:bank_connection, token_expires_at: nil)
      expect(connection.token_expired?).to be true
    end
  end
end
