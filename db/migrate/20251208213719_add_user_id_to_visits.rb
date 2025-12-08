class AddUserIdToVisits < ActiveRecord::Migration[8.1]
  def change
    add_reference :visits, :user, null: true, foreign_key: true
  end
end
