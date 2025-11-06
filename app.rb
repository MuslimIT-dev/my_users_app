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

# POST /users - Create a new user
post '/users' do
    content_type :json
    user_id = User.create(params)
    user = User.find(user_id)
    user_without_password(user).to_json
end

# POST /sign_in - Log a user in
post '/sign_in' do
    content_type :json
    user = User.authenticate(params['email'], params['password'])
    
    if user
        session[:user_id] = user['id']
        user_without_password(user).to_json
    else
        status 401 # Unauthorized
        { error: 'Invalid email or password' }.to_json
    end
end

# PUT /users - Update current user's password
put '/users' do
    content_type :json
    
    # Require login
    unless session[:user_id]
        status 401 # Unauthorized
        return { error: 'You must be logged in' }.to_json
    end
    
    # Check for new password
    unless params['password']
        status 400 # Bad Request
        return { error: 'New password is required' }.to_json
    end
    
    user_id = session[:user_id]
    user = User.update(user_id, 'password', params['password'])
    user_without_password(user).to_json
end

# DELETE /sign_out - Log the current user out
delete '/sign_out' do
    # Require login
    unless session[:user_id]
        status 401 # Unauthorized
        return
    end
    
    session.clear
    status 204 # No Content
end

# DELETE /users - Delete the current user's account
delete '/users' do
    # Require login
    unless session[:user_id]
        status 401 # Unauthorized
        return
    end
    
    user_id = session[:user_id]
    session.clear
    User.destroy(user_id)
    
    status 204 # No Content
end

# --- HTML View Route (Part III) ---

# GET / - Render the HTML index page
get '/' do
    # This route responds with HTML
    @users = User.all
    
    # Read the .html file and render it through ERB
    template = File.read(File.join(settings.views, 'index.html'))
    erb template
end