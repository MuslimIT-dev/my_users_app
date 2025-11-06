require 'sqlite3'

class User
    def self.db
        @db ||= SQLite3::Database.new('db.sql')
    end
end