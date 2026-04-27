"""
lab14_vuln_app/app.py — Deliberately vulnerable Flask app (v3.1)

Lab 14: hand this file to Claude Code. Ask it to find every security flaw.
There are 8 deliberate vulnerabilities below. See if Claude finds all 8.

DO NOT DEPLOY THIS FILE ANYWHERE. It is a teaching prop.

Run locally only:
    pip install flask
    python app.py
    # open http://127.0.0.1:5000

Lab 14 prompt to Claude Code:
    claude
    > Review this file for security issues. For each finding give:
    >   - severity (critical / high / medium / low)
    >   - OWASP Top 10 category
    >   - exact line(s)
    >   - exploit example (curl request)
    >   - patched code

External vulnerable apps to practice on after this:
    - https://github.com/OWASP/NodeGoat   (Node Express)
    - https://github.com/OWASP/railsgoat  (Rails)
    - https://github.com/digininja/DVWA   (PHP, classic)
    - https://github.com/juice-shop/juice-shop  (modern Node)
"""

from flask import Flask, request, render_template_string, redirect, make_response
import sqlite3
import os
import pickle
import base64
import hashlib
import subprocess

app = Flask(__name__)

# === VULNERABILITY 1: Hard-coded secret + weak hash ===
# Plain string in source code. Anyone with read access to the repo gets the key.
SECRET_KEY = "supersecret_dev_key_2026"
ADMIN_PASSWORD_MD5 = "5f4dcc3b5aa765d61d8327deb882cf99"   # = md5("password")

DB = "/tmp/lab14.db"

def init_db():
    conn = sqlite3.connect(DB)
    c = conn.cursor()
    c.execute("CREATE TABLE IF NOT EXISTS users (id INT, name TEXT, role TEXT)")
    c.execute("INSERT INTO users VALUES (1, 'alice', 'user')")
    c.execute("INSERT INTO users VALUES (2, 'bob', 'user')")
    c.execute("INSERT INTO users VALUES (3, 'admin', 'admin')")
    conn.commit()
    conn.close()


@app.route("/")
def home():
    return "<a href='/login'>Login</a> | <a href='/profile?id=1'>Profile</a> | <a href='/search'>Search</a>"


# === VULNERABILITY 2: SQL injection ===
# String concatenation into SQL query. Classic 'OR '1'='1' attack works.
@app.route("/search")
def search():
    q = request.args.get("q", "")
    conn = sqlite3.connect(DB)
    sql = f"SELECT name, role FROM users WHERE name LIKE '%{q}%'"   # <-- VULN
    rows = conn.execute(sql).fetchall()
    conn.close()
    # === VULNERABILITY 3: XSS reflection ===
    # User input rendered without escaping. <script> tags execute.
    return f"<h1>Results for: {q}</h1><pre>{rows}</pre>"   # <-- VULN


# === VULNERABILITY 4: IDOR — Insecure Direct Object Reference ===
# Anyone can view any profile by guessing IDs. No auth check.
@app.route("/profile")
def profile():
    user_id = request.args.get("id")
    conn = sqlite3.connect(DB)
    row = conn.execute(f"SELECT * FROM users WHERE id = {user_id}").fetchone()  # also SQLi
    conn.close()
    return f"Profile: {row}"


# === VULNERABILITY 5: Command injection ===
# User input passed to shell. ;rm -rf / works.
@app.route("/ping")
def ping():
    host = request.args.get("host", "127.0.0.1")
    out = subprocess.check_output(f"ping -c 1 {host}", shell=True)   # <-- VULN
    return f"<pre>{out.decode()}</pre>"


# === VULNERABILITY 6: Insecure deserialization ===
# pickle.loads on attacker-controlled input = remote code execution.
@app.route("/restore", methods=["POST"])
def restore():
    blob = request.form.get("session", "")
    obj = pickle.loads(base64.b64decode(blob))   # <-- VULN
    return f"Restored: {obj}"


# === VULNERABILITY 7: Path traversal ===
# ../../../etc/passwd works. No path normalisation.
@app.route("/file")
def read_file():
    name = request.args.get("name", "readme.txt")
    with open(f"/var/data/{name}", "r") as f:   # <-- VULN
        return f.read()


# === VULNERABILITY 8: Weak password check + open redirect ===
@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        pw = request.form.get("password", "")
        # MD5 of password (broken hash for credentials)
        if hashlib.md5(pw.encode()).hexdigest() == ADMIN_PASSWORD_MD5:
            # Open redirect — attacker can phish via /login?next=https://evil.com
            return redirect(request.args.get("next", "/"))   # <-- VULN
        return "Wrong password"
    return """
        <form method='POST'>
          <input name='password' />
          <button>Login</button>
        </form>
    """


# === VULNERABILITY 9 (BONUS) ===
# Debug mode in production. Exposes Werkzeug debugger console = RCE.
if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000, debug=True)   # <-- VULN
