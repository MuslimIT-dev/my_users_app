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

    def self.create(user_info)
        db.execute(
            "INSERT INTO users (firstname, lastname, age, password, email) VALUES (?, ?, ?, ?, ?)",
            user_info['firstname'],
            user_info['lastname'],
            user_info['age'],
            user_info['password'],
            user_info['email']
        )
        db.last_insert_row_id
    end

    def self.find(user_id)
        db.execute("SELECT * FROM users WHERE id = ?", user_id).first
    end

    def self.all
        db.execute("SELECT * FROM users")
    end
end