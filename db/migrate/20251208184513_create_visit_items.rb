class CreateVisitItems < ActiveRecord::Migration[8.1]
  def change
    create_table :visit_items do |t|
      t.references :visit, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.integer :amount

      t.timestamps
    end
  end
end
