import os
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
from dotenv import load_dotenv
from flask import Flask, render_template, request, redirect, session, flash
import mysql.connector
from mysql.connector import Error
from werkzeug.security import generate_password_hash, check_password_hash

# ---------------- Load environment variables ----------------
load_dotenv()

DB_HOST = os.getenv('DB_HOST', '127.0.0.1')
DB_USER = os.getenv('DB_USER', 'root')
DB_PASS = os.getenv('DB_PASS', 'root')
DB_NAME = os.getenv('DB_NAME', 'leave_app')
DB_PORT = int(os.getenv('DB_PORT', '3306'))

EMAIL_ADDRESS = os.getenv('EMAIL_ADDRESS')
EMAIL_PASSWORD = os.getenv('EMAIL_PASSWORD')

app = Flask(__name__)
app.secret_key = os.getenv('SECRET_KEY', 'mysecretkey')


# ---------------- Database Connection ----------------
def get_db_connection():
    return mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        port=DB_PORT,
        auth_plugin='mysql_native_password'
    )


# ---------------- Ensure tables exist ----------------
def create_tables():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
        CREATE TABLE IF NOT EXISTS users1 (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            email VARCHAR(100) UNIQUE NOT NULL,
            password VARCHAR(255) NOT NULL,
            department VARCHAR(50),
            register_number VARCHAR(50)
        )
        """)
        cursor.execute("""
        CREATE TABLE IF NOT EXISTS leave_requests (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            register_number VARCHAR(50) NOT NULL,
            branch VARCHAR(50) NOT NULL,
            email VARCHAR(100) NOT NULL,
            semester VARCHAR(10),
            year VARCHAR(20),
            from_date DATE NOT NULL,
            to_date DATE NOT NULL,
            to_class_teacher VARCHAR(100),
            to_director VARCHAR(100),
            reason TEXT NOT NULL,
            status ENUM('pending','approved','rejected') DEFAULT 'pending',
            submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
        """)
        conn.commit()
    except Error as err:
        print(f"Error creating tables: {err}")
    finally:
        try: cursor.close(); conn.close()
        except: pass

create_tables()


# ---------------- Helper: Send HTML Email ----------------
def send_leave_email_html(leave_id, teacher_email, student_name, start_date, end_date, reason):
    base_url = request.url_root.rstrip('/')
    approve_url = f"{base_url}/leave/approve/{leave_id}"
    reject_url = f"{base_url}/leave/reject/{leave_id}"

    html = f"""
    <html>
      <body>
        <p>Leave request from <b>{student_name}</b></p>
        <p>From: {start_date}<br>To: {end_date}<br>Reason: {reason}</p>
        <p>Take action:</p>
        <a href="{approve_url}" style="padding:10px 20px; background-color:green; color:white; text-decoration:none;">Accept</a>
        &nbsp;
        <a href="{reject_url}" style="padding:10px 20px; background-color:red; color:white; text-decoration:none;">Reject</a>
      </body>
    </html>
    """
    msg = MIMEMultipart()
    msg['From'] = EMAIL_ADDRESS
    msg['To'] = teacher_email
    msg['Subject'] = "Leave Request Approval Needed"
    msg.attach(MIMEText(html, 'html'))

    with smtplib.SMTP_SSL('smtp.gmail.com', 465) as server:
        server.login(EMAIL_ADDRESS, EMAIL_PASSWORD)
        server.send_message(msg)


# ---------------- Routes ----------------
@app.route('/')
def home():
    return render_template('login.html')


@app.route('/signup', methods=['GET','POST'])
def signup():
    if request.method == 'POST':
        name = request.form.get('name','').strip()
        email = request.form.get('email','').strip()
        password = request.form.get('password','')
        register_number = request.form.get('register_number','')
        department = request.form.get('department','')

        if not (name and email and password):
            flash("Fill all required fields", "danger")
            return redirect('/signup')

        hashed_pw = generate_password_hash(password)
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                INSERT INTO users1 (name,email,password,department,register_number)
                VALUES (%s,%s,%s,%s,%s)
            """, (name,email,hashed_pw,department,register_number))
            conn.commit()
            flash("Signup successful! Login now.", "success")
            return redirect('/')
        except mysql.connector.IntegrityError:
            flash("Email already registered.", "danger")
            return redirect('/signup')
        except Error as err:
            flash(f"Database error: {err}", "danger")
            return redirect('/signup')
        finally:
            try: cursor.close(); conn.close()
            except: pass
    return render_template('signup.html')


@app.route('/login', methods=['POST'])
def login():
    email = request.form.get('email','').strip()
    password = request.form.get('password','')

    if not (email and password):
        flash("Provide email and password", "danger")
        return redirect('/')

    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM users1 WHERE email=%s", (email,))
        user = cursor.fetchone()
    except Error as err:
        flash(f"Database error: {err}", "danger")
        return redirect('/')
    finally:
        try: cursor.close(); conn.close()
        except: pass

    if user and check_password_hash(user['password'], password):
        session['user_id'] = user['id']
        session['name'] = user['name']
        session['email'] = user['email']
        session['department'] = user.get('department','')
        session['register_number'] = user.get('register_number','')
        flash("Logged in successfully!", "success")
        return redirect('/leave_form')
    else:
        flash("Invalid credentials", "danger")
        return redirect('/')


@app.route('/leave_form', methods=['GET','POST'])
def leave_form():
    if 'user_id' not in session:
        flash("Please login first", "danger")
        return redirect('/')

    if request.method == 'POST':
        # Get form data
        name = request.form['name']
        register_number = request.form['register_number']
        email = request.form['email']
        branch = request.form['branch']
        year = request.form['year']
        semester = request.form['semester']
        from_date = request.form['from_date']
        to_date = request.form['to_date']
        to_class_teacher = request.form.get('to_class_teacher','')
        to_director = request.form.get('to_director','')
        reason = request.form['reason']

        # Save to DB
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                INSERT INTO leave_requests 
                (name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
            """, (name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason))
            conn.commit()
            leave_id = cursor.lastrowid

            # Send email to class teacher if provided
            if to_class_teacher:
                send_leave_email_html(leave_id, to_class_teacher, name, from_date, to_date, reason)
            # Send email to director if provided
            if to_director:
                send_leave_email_html(leave_id, to_director, name, from_date, to_date, reason)

            flash("Leave request sent successfully!", "success")
            return redirect('/leave_form')
        except Error as err:
            flash(f"Database error: {err}", "danger")
        finally:
            try: cursor.close(); conn.close()
            except: pass

    return render_template('leave_form.html', session=session)


@app.route('/students')
def student_list():
    if 'user_id' not in session:
        flash("Please login first", "danger")
        return redirect('/')

    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("""
            SELECT id, name, register_number
            FROM users1
            WHERE name IS NOT NULL AND name <> ''
              AND register_number NOT IN ('REG123')
            ORDER BY id
        """)
        students = cursor.fetchall()
    except Error as err:
        flash(f"Database error: {err}", "danger")
        students = []
    finally:
        try: cursor.close(); conn.close()
        except: pass

    return render_template('students.html', students=students)


@app.route('/logout')
def logout():
    session.clear()
    flash("Logged out successfully!", "success")
    return redirect('/')


# ---------------- Run Flask safely ----------------
if __name__ == '__main__':
    try:
        print("Starting Flask app... visit http://127.0.0.1:5000")
        app.run(debug=True)
    except Exception as e:
        print("Error running Flask app:", e)
        input("Press Enter to exit CMD safely...")
