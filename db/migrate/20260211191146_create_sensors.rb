class CreateSensors < ActiveRecord::Migration[7.1]
  def change
    create_table :sensors do |t|
      t.string :name, null: false
      t.string :location, null: false
      t.integer :status, default: 0, null: false

      t.timestamps
    end
  end
end
