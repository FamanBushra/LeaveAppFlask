import mysql.connector

try:
    conn = mysql.connector.connect(
        host="localhost",
        user="root",
        password="",      # Leave blank if you have no password
        database="leave_app",
        port=3307         # <-- Use 3307 here
    )
    cursor = conn.cursor()
    cursor.execute("SHOW TABLES;")
    print("Tables:", cursor.fetchall())

    cursor.execute("SELECT * FROM users1;")
    print("Users:", cursor.fetchall())

    conn.close()
except mysql.connector.Error as err:
    print(f"Error: {err}")
