class AddUniqueIndexToClients < ActiveRecord::Migration[8.1]
  def change
    add_index :clients, [:first_name, :last_name], unique: true, name: "index_clients_on_full_name"
  end
end
