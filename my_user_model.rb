require 'sqlite3'

class User
    def self.db
        @db ||= SQLite3::Database.new('db.sql')
    end

    def self.init_db
        db.results_as_hash = true
        create_table
    end

    def self.create_table
        db.execute <<-SQL
            CREATE TABLE IF NOT EXISTS users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                firstname VARCHAR(255),
                lastname VARCHAR(255),
                age INTEGER,
                password VARCHAR(255),
                email VARCHAR(255)
            );
        SQL
    end
end