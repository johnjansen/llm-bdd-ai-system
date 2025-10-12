class CreateConstraints < ActiveRecord::Migration[8.1]
  def change
    create_table :constraints do |t|
      t.string :title
      t.text :description
      t.references :constraint_type, null: false, foreign_key: true
      t.string :scope
      t.integer :scope_id

      t.timestamps
    end
  end
end
