class CreateTasks < ActiveRecord::Migration[8.0]
  def change
    create_table :tasks do |t|
      t.string :title, null: false
      t.text :description
      t.date :date, null: false
      t.time :start_time
      t.time :end_time
      t.bigint :user_id, null: false

      t.timestamps
    end

    add_index :tasks, :user_id
    add_index :tasks, :date
  end
end
