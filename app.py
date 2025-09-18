from flask import Flask, render_template, request, redirect, url_for, g, session, flash
import sqlite3
import uuid
from functools import wraps

app = Flask(__name__)
app.config['SECRET_KEY'] = 'your-secret-key-di-sini'

DATABASE = 'database_sekolah.db'

def get_db_connection():
    db = getattr(g, '_database', None)
    if db is None:
        db = g._database = sqlite3.connect(DATABASE)
        db.row_factory = sqlite3.Row
    return db

def init_db():
    with app.app_context():
        db = get_db_connection()
        with open('schema.sql', 'r') as f:
            db.executescript(f.read())
        cursor = db.cursor()
        try:
            cursor.execute("INSERT INTO roles (roles_id, role) VALUES ('siswa', 'siswa')")
            cursor.execute("INSERT INTO roles (roles_id, role) VALUES ('admin', 'admin')")
            db.commit()
        except sqlite3.IntegrityError:
            pass
        finally:
            cursor.close()

@app.teardown_appcontext
def close_connection(exception):
    db = getattr(g, '_database', None)
    if db is not None:
        db.close()

with app.app_context():
    init_db()

def login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            return redirect(url_for('login_page'))
        return f(*args, **kwargs)
    return decorated_function

# --- RUTE AUTENTIKASI ---
@app.route('/')
@app.route('/login', methods=['GET', 'POST'])
def login_page():
    if request.method == 'POST':
        email = request.form.get('email')
        password = request.form.get('password')
        
        conn = get_db_connection()
        user = conn.execute("SELECT * FROM users WHERE email = ?", (email,)).fetchone()
        conn.close()

        if user and user['password'] == password:
            session['user_id'] = user['users_id']
            session['user_role'] = user['roles_id']
            return redirect(url_for('dashboard_page'))
        else:
            flash('Email atau password salah.', 'error')
            return render_template('index.html')
    
    return render_template('index.html')

@app.route('/signup', methods=['GET', 'POST'])
def signup_page():
    if request.method == 'POST':
        name = request.form.get('name')
        email = request.form.get('email')
        password = request.form.get('password')
        
        conn = get_db_connection()
        try:
            user_id = str(uuid.uuid4())
            conn.execute(
                "INSERT INTO users (users_id, nama, email, password, roles_id) VALUES (?, ?, ?, ?, ?)",
                (user_id, name, email, password, 'siswa')
            )
            conn.commit()
            flash('Pendaftaran berhasil! Silakan login.', 'success')
            return redirect(url_for('login_page'))
        except sqlite3.IntegrityError:
            flash('Email sudah terdaftar.', 'error')
            return render_template('signup.html')
        finally:
            conn.close()
    
    return render_template('signup.html')

@app.route('/logout')
def logout():
    session.pop('user_id', None)
    session.pop('user_role', None)
    flash('Anda telah logout.', 'info')
    return redirect(url_for('login_page'))

# --- RUTE APLIKASI UTAMA ---
@app.route('/dashboard')
@login_required
def dashboard_page():
    return render_template('dashboard.html')

@app.route('/articles')
@login_required
def articles_page():
    return render_template('articles.html')

@app.route('/test')
@login_required
def test_page():
    return render_template('test.html')

@app.route('/quiz_question')
@login_required
def quiz_question_page():
    return render_template('quiz_question.html')

if __name__ == '__main__':
    app.run(debug=True)