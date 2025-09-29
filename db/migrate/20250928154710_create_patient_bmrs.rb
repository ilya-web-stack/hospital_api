class CreatePatientBmrs < ActiveRecord::Migration[6.0]
  def change
    create_table :patient_bmrs do |t|
      t.references :patient, null: false, foreign_key: true
      t.decimal :bmr, null: false

      t.timestamps
    end
  end
end