class AddExternalIdToTransactions < ActiveRecord::Migration[8.0]
  def change
    add_column :transactions, :external_id, :string
    add_index :transactions, [:budget_id, :external_id], unique: true, where: "external_id IS NOT NULL"
  end
end
