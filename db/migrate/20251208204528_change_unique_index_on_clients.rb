class ChangeUniqueIndexOnClients < ActiveRecord::Migration[8.1]
  def change
    remove_index :clients, name: "index_clients_on_full_name"
    add_index :clients, [:first_name, :last_name, :phone], unique: true, name: "index_clients_on_name_and_phone"
  end
end
