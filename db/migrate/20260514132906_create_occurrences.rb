class CreateOccurrences < ActiveRecord::Migration[8.0]
  def change
    create_table :occurrences do |t|
      t.references :task, null: false, foreign_key: true
      t.date :date, null: false
      t.string :status, null: false, default: "pending"
      t.time :start_time
      t.time :end_time

      t.timestamps
    end

    add_index :occurrences, [ :task_id, :date ], unique: true
    add_index :occurrences, :date
    add_index :occurrences, :status
  end
end
