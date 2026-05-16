class CreateRecurrences < ActiveRecord::Migration[8.0]
  def change
    create_table :recurrences do |t|
      t.references :task, null: false, foreign_key: true
      t.string :recurrence_, null: false
      t.jsonb :config, null: false, default: {}

      t.timestamps
    end

    add_index :recurrences, :recurrence_type
  end
end
