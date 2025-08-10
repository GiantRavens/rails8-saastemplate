class AddPerfExtensionsAndIndexes < ActiveRecord::Migration[7.1]
  def up
    # Enable pg_trgm for trigram index (safe to run if already enabled)
    enable_extension "pg_trgm" unless extension_enabled?("pg_trgm")

    # MediaObjects indexes
    add_index :media_objects, :user_id unless index_exists?(:media_objects, :user_id)
    add_index :media_objects, :created_at unless index_exists?(:media_objects, :created_at)
    add_index :media_objects, :deleted_at unless index_exists?(:media_objects, :deleted_at)
    add_index :media_objects, :is_private unless index_exists?(:media_objects, :is_private)

    # Users email indexes
    add_index :users, :email unless index_exists?(:users, :email)
    # Trigram index to speed up LIKE '%@domain' queries; requires pg_trgm
    unless index_exists?(:users, :email, name: "index_users_on_email_trgm")
      execute <<~SQL
        CREATE INDEX index_users_on_email_trgm ON users USING gin (email gin_trgm_ops);
      SQL
    end
  end

  def down
    # Remove trigram index if present
    if index_exists?(:users, :email, name: "index_users_on_email_trgm")
      execute "DROP INDEX index_users_on_email_trgm"
    end

    remove_index :users, :email if index_exists?(:users, :email)

    remove_index :media_objects, :is_private if index_exists?(:media_objects, :is_private)
    remove_index :media_objects, :deleted_at if index_exists?(:media_objects, :deleted_at)
    remove_index :media_objects, :created_at if index_exists?(:media_objects, :created_at)
    remove_index :media_objects, :user_id if index_exists?(:media_objects, :user_id)

    disable_extension "pg_trgm" if extension_enabled?("pg_trgm")
  end
end
