class CreateTags < ActiveRecord::Migration[8.0]
  def change
    create_table :tags do |t|
      t.string :name, null: false
      t.boolean :system, null: false, default: false
      t.bigint :user_id

      t.timestamps
    end

    add_index :tags, [ :user_id, :name ], unique: true
  end
end
