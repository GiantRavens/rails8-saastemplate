class CreateMediaObjects < ActiveRecord::Migration[8.0]
  def change
    create_table :media_objects, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :title
      t.text :description
      t.string :filename
      t.bigint :filesize
      t.string :filetype
      t.integer :width
      t.integer :height
      t.datetime :creation_date
      t.boolean :is_private
      t.datetime :deleted_at

      t.timestamps
    end
  end
end
