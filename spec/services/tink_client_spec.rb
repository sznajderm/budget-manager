require "rails_helper"

RSpec.describe TinkClient do
  let(:client) { described_class.new }

  before do
    ENV["TINK_CLIENT_ID"] = "test-client-id"
    ENV["TINK_CLIENT_SECRET"] = "test-client-secret"
    ENV["TINK_REDIRECT_URI"] = "http://localhost:3000/bank_connections/callback"
  end

  describe "#tink_link_url" do
    it "builds a Tink Link URL with correct parameters" do
      url = client.tink_link_url

      expect(url).to start_with("https://link.tink.com/1.0/transactions/connect-accounts?")
      expect(url).to include("client_id=test-client-id")
      expect(url).to include("redirect_uri=http")
      expect(url).to include("market=PL")
      expect(url).to include("scope=accounts%3Aread%2Ctransactions%3Aread%2Cbalances%3Aread")
    end
  end

  describe "#exchange_code" do
    it "exchanges authorization code for access token" do
      stub_request(:post, "https://api.tink.com/api/v1/oauth/token")
        .with(body: hash_including("grant_type" => "authorization_code", "code" => "test-code"))
        .to_return(
          status: 200,
          body: { access_token: "user-token", expires_in: 7200, token_type: "bearer" }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = client.exchange_code("test-code")

      expect(result["access_token"]).to eq("user-token")
      expect(result["expires_in"]).to eq(7200)
    end
  end

  describe "#list_accounts" do
    it "fetches accounts from Tink API" do
      stub_request(:get, "https://api.tink.com/data/v2/accounts")
        .with(headers: { "Authorization" => "Bearer test-token" })
        .to_return(
          status: 200,
          body: { accounts: [{ id: "acc-1", name: "Current Account", type: "CHECKING" }] }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = client.list_accounts("test-token")

      expect(result["accounts"].length).to eq(1)
      expect(result["accounts"].first["id"]).to eq("acc-1")
    end
  end

  describe "#list_transactions" do
    it "fetches transactions with pagination parameters" do
      stub_request(:get, "https://api.tink.com/data/v2/transactions")
        .with(
          headers: { "Authorization" => "Bearer test-token" },
          query: hash_including("pageSize" => "100")
        )
        .to_return(
          status: 200,
          body: { transactions: [], nextPageToken: nil }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = client.list_transactions("test-token")

      expect(result["transactions"]).to eq([])
    end

    it "passes optional filters" do
      stub_request(:get, "https://api.tink.com/data/v2/transactions")
        .with(query: hash_including("accountIdIn" => "acc-1", "bookedDateGte" => "2026-01-01"))
        .to_return(
          status: 200,
          body: { transactions: [] }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = client.list_transactions("test-token", account_id: "acc-1", booked_date_gte: "2026-01-01")

      expect(result["transactions"]).to eq([])
    end
  end

  describe "#fetch_all_transactions" do
    it "paginates through all transactions" do
      stub_request(:get, "https://api.tink.com/data/v2/transactions")
        .with(query: hash_including("pageSize" => "100"))
        .to_return(
          status: 200,
          body: {
            transactions: [{ id: "t1" }],
            nextPageToken: "page2"
          }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      stub_request(:get, "https://api.tink.com/data/v2/transactions")
        .with(query: hash_including("pageToken" => "page2"))
        .to_return(
          status: 200,
          body: {
            transactions: [{ id: "t2" }],
            nextPageToken: nil
          }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = client.fetch_all_transactions("test-token")

      expect(result.length).to eq(2)
      expect(result.map { |t| t["id"] }).to eq(%w[t1 t2])
    end
  end
end
