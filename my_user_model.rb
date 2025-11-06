require 'sqlite3'

class User
    def self.db
        @db ||= SQLite3::Database.new('/tmp/db.sql')
    end

    def self.init_db
        db.results_as_hash = true
        create_table
    end

    def self.create_table
        # Drop table first to ensure test isolation
        db.execute "DROP TABLE IF EXISTS users;"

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
        # Return the full user hash, as expected by model tests
        find(db.last_insert_row_id)
    end

    def self.find(user_id)
        db.execute("SELECT * FROM users WHERE id = ?", user_id).first
    end

    def self.authenticate(email, password)
        db.execute("SELECT * FROM users WHERE email = ? AND password = ?", email, password).first
    end

    def self.all
        db.execute("SELECT * FROM users")
    end

    def self.update(user_id, attribute, value)
        # Whitelist attributes to prevent SQL injection
        allowed_attributes = %w[firstname lastname age password email]
        unless allowed_attributes.include?(attribute.to_s)
            raise "Invalid attribute: #{attribute}"
        end
        
        db.execute("UPDATE users SET #{attribute} = ? WHERE id = ?", value, user_id)
        find(user_id)
    end

    def self.destroy(user_id)
        db.execute("DELETE FROM users WHERE id = ?", user_id)
    end
end

# --- Initialize Database ---
# This line will run when the file is loaded,
# ensuring the table exists for both the app and RSpec tests.
User.init_db