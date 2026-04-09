class BankConnectionsController < ApplicationController
  before_action :set_budget, only: :new

  def new
    client = TinkClient.new
    redirect_to client.tink_link_url, allow_other_host: true
  end

  def callback
    if params[:error].present?
      redirect_to root_path, alert: "Bank connection failed: #{params[:error]}"
      return
    end

    client = TinkClient.new
    token_data = client.exchange_code(params[:code])
    access_token = token_data["access_token"]
    expires_in = token_data["expires_in"].to_i

    accounts_data = client.list_accounts(access_token)
    account = accounts_data["accounts"]&.first

    unless account
      redirect_to root_path, alert: "No bank accounts found."
      return
    end

    budget = find_or_create_budget_for_account(account)

    bank_connection = current_user.bank_connections.create!(
      budget: budget,
      provider: "tink",
      tink_credentials_id: account["credentialsId"],
      access_token_ciphertext: access_token,
      token_expires_at: Time.current + expires_in.seconds,
      status: "active",
      bank_name: account["name"] || "Alior Bank",
      account_id: account["id"]
    )

    SyncBankTransactionsJob.perform_later(bank_connection.id)

    redirect_to budget_path(budget), notice: "Bank account connected! Transactions are being synced."
  end

  def destroy
    bank_connection = current_user.bank_connections.find(params[:id])
    budget = bank_connection.budget
    bank_connection.destroy!

    redirect_to budget_path(budget), notice: "Bank connection removed."
  end

  private

  def set_budget
    @budget = current_user.budgets.find(params[:budget_id])
  end

  def find_or_create_budget_for_account(account)
    budget_name = account["name"] || "Bank Account"
    current_user.budgets.find_or_create_by!(name: budget_name)
  end
end
