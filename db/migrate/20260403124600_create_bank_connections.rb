class CreateBankConnections < ActiveRecord::Migration[8.0]
  def change
    create_table :bank_connections do |t|
      t.references :user, null: false, foreign_key: true
      t.references :budget, null: false, foreign_key: true
      t.string :provider, null: false, default: "tink"
      t.string :tink_user_id
      t.string :tink_credentials_id
      t.text :access_token_ciphertext
      t.datetime :token_expires_at
      t.datetime :last_synced_at
      t.string :status, default: "pending", null: false
      t.string :bank_name
      t.string :account_id
      t.timestamps
    end
  end
end
