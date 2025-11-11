# Welcome to My Users App
***

## Task
The problem is to create a web application that can manage a user database with full CRUD (Create, Read, Update, Destroy) functionality.

The challenge lies in correctly implementing the **MVC (Model-View-Controller)** architecture. This requires separating the application's concerns:
* **Model:** A `User` class that communicates directly with an SQLite database (`db.sql`) to handle all data logic.
* **Controller:** A set of API endpoints to handle web requests, process user input, and manage user sessions (login/logout).
* **View:** An HTML page to render and display the user data in a user-friendly format.

## Description
I have solved this problem by building the application in three distinct parts, following the MVC pattern:

1.  **Model (Part I):** A `User` class was created to serve as the interface to the `sqlite3` database. This class contains methods for `create`, `find`, `all`, `update`, and `destroy` users, encapsulating all SQL interactions.

2.  **Controller (Part II):** A web controller routes HTTP requests to the correct actions. It provides JSON API endpoints for:
    * Creating a new user (`POST /users`)
    * Retrieving all users (`GET /users`)
    * Signing in and out (`POST /sign_in`, `DELETE /sign_out`), which uses sessions/cookies to manage authentication.
    * Updating a user's password (`PUT /users`)
    * Deleting a user's account (`DELETE /users`)

3.  **View (Part III):** A simple HTML view (`views/index.html`) is rendered for the root route (`GET /`). This page displays a table of all users in the database, providing a non-API-based view of the data.

## Installation
1.  Ensure you have **Ruby** installed.
2.  Install the required gems, especially `sqlite3` for the database and a web server gem (like `sinatra`):
    ```bash
    gem install sqlite3 sinatra
    ```
3.  `Gemfile` is provided, you can alternatively run `bundle install` to install all dependencies.
4.  Before starting, you must create the `db.sql` database file and initialize the `users` table with the following schema:
    ```sql
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      firstname VARCHAR(255),
      lastname VARCHAR(255),
      age INTEGER,
      password VARCHAR(255),
      email VARCHAR(255)
    );
    ```

## Usage
1.  Run the web server from your terminal. To run it locally on port 8080 and make it accessible, use the binding address `0.0.0.0`:
    ```bash
    ruby app.rb
    ```
2.  You can interact with the app in two ways:
    * **Browser:** Visit `http://localhost:8080/` to see the HTML view of all users.
    * **cURL (API):** Use `curl` to test the JSON API endpoints.

**API Endpoints:**

* `GET /`: Shows an HTML table of all users.
* `GET /users`: Returns a JSON list of all users (passwords omitted).
* `POST /users`: Creates a new user.
    ```bash
    curl -X POST http://localhost:8080/users \
         -d "firstname=John" \
         -d "lastname=Doe" \
         -d "age=30" \
         -d "email=john.doe@example.com" \
         -d "password=secret"
    ```
* `POST /sign_in`: Logs in a user and creates a session cookie.
    ```bash
    # Use -c cookie.txt to save the session cookie
    curl -X POST http://localhost:8080/sign_in \
         -d "email=john.doe@example.com" \
         -d "password=secret" \
         -c cookie.txt
    ```
* `PUT /users`: Updates the logged-in user's password.
    ```bash
    # Use -b cookie.txt to send the saved session cookie
    curl -X PUT http://localhost:8080/users \
         -d "password=new_secret" \
         -b cookie.txt
    ```
* `DELETE /sign_out`: Logs out the current user.
    ```bash
    curl -X DELETE http://localhost:8080/sign_out -b cookie.txt
    ```
* `DELETE /users`: Deletes the currently logged-in user's account.
    ```bash
    curl -X DELETE http://localhost:8080/users -b cookie.txt
    ```

### The Core Team


<span><i>Made at <a href='https://qwasar.io'>Qwasar SV -- Software Engineering School</a></i></span>
<span><img alt='Qwasar SV -- Software Engineering School's Logo' src='https://storage.googleapis.com/qwasar-public/qwasar-logo_50x50.png' width='20px' /></span>
