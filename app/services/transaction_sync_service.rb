class TransactionSyncService
  def initialize(bank_connection)
    @connection = bank_connection
    @client = TinkClient.new
  end

  def sync
    transactions = fetch_all_transactions
    imported = import_transactions(transactions)
    @connection.update!(last_synced_at: Time.current)
    imported
  end

  private

  def fetch_all_transactions
    since_date = if @connection.last_synced_at
      @connection.last_synced_at.to_date.to_s
    else
      90.days.ago.to_date.to_s
    end

    @client.fetch_all_transactions(
      @connection.access_token_ciphertext,
      account_id: @connection.account_id,
      booked_date_gte: since_date
    )
  end

  def import_transactions(tink_transactions)
    category = find_or_create_uncategorized_category
    count = 0

    tink_transactions.each do |t|
      external_id = t["id"]
      next if @connection.budget.transactions.exists?(external_id: external_id)

      amount = parse_amount(t["amount"])
      transaction_type = amount >= 0 ? :income : :expense

      @connection.budget.transactions.create!(
        description: t.dig("descriptions", "display") || t.dig("descriptions", "original") || "Bank transaction",
        amount: amount.abs,
        date: Date.parse(t.dig("dates", "booked")),
        transaction_type: transaction_type,
        category: category,
        external_id: external_id
      )
      count += 1
    end

    count
  end

  def parse_amount(amount_obj)
    unscaled = amount_obj.dig("value", "unscaledValue").to_i
    scale = amount_obj.dig("value", "scale").to_i
    BigDecimal(unscaled) / (10**scale)
  end

  def find_or_create_uncategorized_category
    @connection.user.categories.find_or_create_by!(name: "Uncategorized")
  end
end
