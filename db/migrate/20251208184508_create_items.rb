class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :name
      t.boolean :available
      t.references :category, null: false, foreign_key: true
      t.integer :default_amount

      t.timestamps
    end
  end
end
