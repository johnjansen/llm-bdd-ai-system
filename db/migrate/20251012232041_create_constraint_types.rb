class CreateConstraintTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :constraint_types do |t|
      t.string :name
      t.text :description

      t.timestamps
    end
  end
end
