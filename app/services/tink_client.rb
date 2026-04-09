class TinkClient
  BASE_URL = "https://api.tink.com"
  TINK_LINK_URL = "https://link.tink.com/1.0/transactions/connect-accounts"

  class Error < StandardError; end

  def initialize
    @client_id = ENV.fetch("TINK_CLIENT_ID")
    @client_secret = ENV.fetch("TINK_CLIENT_SECRET")
    @redirect_uri = ENV.fetch("TINK_REDIRECT_URI")
    @connection = Faraday.new(url: BASE_URL) do |f|
      f.request :url_encoded
      f.response :json
      f.response :raise_error
    end
  end

  def tink_link_url(market: "PL", locale: "en_US")
    params = {
      client_id: @client_id,
      redirect_uri: @redirect_uri,
      scope: "accounts:read,transactions:read,balances:read",
      market: market,
      locale: locale
    }
    "#{TINK_LINK_URL}?#{URI.encode_www_form(params)}"
  end

  def exchange_code(authorization_code)
    response = @connection.post("/api/v1/oauth/token") do |req|
      req.body = {
        code: authorization_code,
        client_id: @client_id,
        client_secret: @client_secret,
        grant_type: "authorization_code"
      }
    end
    response.body
  end

  def list_accounts(access_token)
    response = @connection.get("/data/v2/accounts") do |req|
      req.headers["Authorization"] = "Bearer #{access_token}"
    end
    response.body
  end

  def list_transactions(access_token, account_id: nil, booked_date_gte: nil, page_token: nil, page_size: 100)
    params = { pageSize: page_size }
    params[:accountIdIn] = account_id if account_id
    params[:bookedDateGte] = booked_date_gte if booked_date_gte
    params[:pageToken] = page_token if page_token

    response = @connection.get("/data/v2/transactions") do |req|
      req.headers["Authorization"] = "Bearer #{access_token}"
      req.params = params
    end
    response.body
  end

  def fetch_all_transactions(access_token, account_id: nil, booked_date_gte: nil)
    all_transactions = []
    page_token = nil

    loop do
      result = list_transactions(
        access_token,
        account_id: account_id,
        booked_date_gte: booked_date_gte,
        page_token: page_token
      )

      all_transactions.concat(result["transactions"] || [])
      page_token = result["nextPageToken"]
      break if page_token.blank?
    end

    all_transactions
  end
end
