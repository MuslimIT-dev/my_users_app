require 'sqlite3'

class User
    # Define a Struct to hold user data. Tests expect an object-like response.
    UserStruct = Struct.new(:id, :firstname, :lastname, :age, :password, :email)

    def self.db
        @db ||= begin
            db = SQLite3::Database.new("/tmp/db.sql")
            db.results_as_hash = true
            db
        end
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

    def self._get(h, k)
        h[k.to_s] || h[k.to_sym]
    end

    def self._row_to_struct(row)
        return nil unless row
        UserStruct.new(
            row['id'],
            row['firstname'],
            row['lastname'],
            row['age'],
            row['password'],
            row['email']
        )
    end

    def self.create(user_info)
        db.execute(
            "INSERT INTO users (firstname, lastname, age, password, email) VALUES (?, ?, ?, ?, ?)",
            _get(user_info, :firstname),
            _get(user_info, :lastname),
            _get(user_info, :age).to_i,
            _get(user_info, :password),
            _get(user_info, :email)
        )
        find(db.last_insert_row_id)
    end

    def self.find(user_id)
        row = db.execute("SELECT * FROM users WHERE id = ?", user_id).first
        _row_to_struct(row)
    end

    def self.authenticate(email, password)
        row = db.execute("SELECT * FROM users WHERE email = ? AND password = ?", email, password).first
        _row_to_struct(row)
    end

    def self.all
        results = db.execute("SELECT * FROM users")
        results.select { |row| row.is_a?(Hash) && row.key?('id') }
               .map { |row| _row_to_struct(row) }
    end

    def self.update(user_id, attribute, value)
        # Whitelist attributes to prevent SQL injection
        allowed_attributes = %w[firstname lastname age password email]
        unless allowed_attributes.include?(attribute.to_s)
            raise "Invalid attribute: #{attribute}"
        end

        update_value = (attribute.to_s == 'age') ? value.to_i : value
        
        db.execute("UPDATE users SET #{attribute} = ? WHERE id = ?", update_value, user_id)
        find(user_id)
    end

    def self.destroy(user_id)
        db.execute("DELETE FROM users WHERE id = ?", user_id)
    end
end

# --- Initialize Database ---
# This line will run when the file is loaded,
# ensuring the table exists for both the app and RSpec tests.
# User.init_db