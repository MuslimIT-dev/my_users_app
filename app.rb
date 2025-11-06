require 'sinatra'
require 'json'
require 'erb'
require_relative 'my_user_model'

# --- Configuration ---
# Set server binding and port
set :bind, '0.0.0.0'
set :port, 8080

# Enable sessions for user login
enable :sessions

# Set view directory
set :views, File.dirname(__FILE__) + '/views'

# --- Database Initialization ---
# Initialize the database and create table on startup
User.init_db

# --- Helper Methods ---
# Helper to strip password from a user hash
def user_without_password(user)
    user.tap { |u| u.delete('password') }
end

# --- JSON API Routes (Part II) ---

# GET /users - Return all users
get '/users' do
    content_type :json
    users = User.all.map { |user| user_without_password(user) }
    users.to_json
end