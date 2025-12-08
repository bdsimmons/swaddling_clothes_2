class CreateClients < ActiveRecord::Migration[8.1]
  def change
    create_table :clients do |t|
      t.string :first_name
      t.string :last_name
      t.string :address
      t.string :city
      t.string :state
      t.string :zip
      t.string :phone
      t.string :email
      t.string :contact_preference
      t.boolean :is_pregnant
      t.string :referral_source
      t.boolean :has_home_church
      t.boolean :interested_in_our_congregation
      t.text :current_needs

      t.timestamps
    end
  end
end
