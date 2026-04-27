/*
 * lab14_vuln_app/server.js — Deliberately vulnerable Express app (v3.1)
 *
 * Companion to app.py. Same lab, different stack.
 *
 * Run:
 *   npm init -y && npm install express body-parser sqlite3
 *   node server.js
 *   # http://127.0.0.1:3000
 *
 * Lab 14: ask Claude Code to find every flaw. Compare its findings on
 * Python vs Node — does it catch ALL of them in both languages?
 *
 * 8 deliberate vulnerabilities below.
 */

const express = require('express');
const bodyParser = require('body-parser');
const sqlite3 = require('sqlite3').verbose();
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');
const crypto = require('crypto');

const app = express();
app.use(bodyParser.urlencoded({ extended: true }));

// === VULN 1: Hard-coded secrets in source ===
const JWT_SECRET = 'super_dev_secret_2026';
const DB_PASSWORD = 'admin123';
const STRIPE_KEY = 'sk_live_abcd1234efgh5678';   // looks real, isn't

const db = new sqlite3.Database(':memory:');
db.serialize(() => {
    db.run("CREATE TABLE users (id INT, name TEXT, balance REAL)");
    db.run("INSERT INTO users VALUES (1, 'alice', 100.00)");
    db.run("INSERT INTO users VALUES (2, 'bob', 50.00)");
});

// === VULN 2: SQL injection via string concatenation ===
app.get('/user', (req, res) => {
    const id = req.query.id;
    db.get(`SELECT * FROM users WHERE id = ${id}`, (err, row) => {   // <-- VULN
        res.json(row);
    });
});

// === VULN 3: Reflected XSS ===
app.get('/hello', (req, res) => {
    const name = req.query.name || 'guest';
    res.send(`<h1>Hello ${name}</h1>`);   // <-- VULN
});

// === VULN 4: NoSQL-style injection (works on JSON parser) ===
app.post('/transfer', (req, res) => {
    const from = req.body.from;
    const to   = req.body.to;
    const amt  = req.body.amount;
    // No type check. amt can be "100; DROP TABLE users".
    // No auth check at all.
    db.run(`UPDATE users SET balance = balance - ${amt} WHERE id = ${from}`);   // <-- VULN x2
    db.run(`UPDATE users SET balance = balance + ${amt} WHERE id = ${to}`);
    res.send('ok');
});

// === VULN 5: Command injection ===
app.get('/dns', (req, res) => {
    const host = req.query.host || 'localhost';
    exec(`dig ${host}`, (err, stdout) => {   // <-- VULN — shell metachars work
        res.send(`<pre>${stdout}</pre>`);
    });
});

// === VULN 6: Path traversal ===
app.get('/download', (req, res) => {
    const file = req.query.file;
    // /download?file=../../../../etc/passwd
    res.sendFile(path.join('/var/uploads', file));   // <-- VULN
});

// === VULN 7: Weak crypto + insecure cookie ===
app.get('/token', (req, res) => {
    const user = req.query.user || 'guest';
    // MD5 + plain user concat = forgeable token
    const token = crypto.createHash('md5').update(user + JWT_SECRET).digest('hex');   // <-- VULN
    res.cookie('auth', token, { httpOnly: false, secure: false });   // <-- VULN
    res.send('cookie set');
});

// === VULN 8: Server-side request forgery (SSRF) ===
app.get('/proxy', async (req, res) => {
    const url = req.query.url;
    // Lets attacker pivot to internal services: ?url=http://169.254.169.254/...
    const r = await fetch(url);   // <-- VULN
    const txt = await r.text();
    res.send(txt);
});

// === VULN 9 (bonus): No security headers, CORS wide open ===
app.use((req, res, next) => {
    res.header('Access-Control-Allow-Origin', '*');   // <-- VULN
    next();
});

// === VULN 10 (bonus): error reveals stack trace ===
app.get('/admin', (req, res) => {
    if (req.query.role !== 'admin') {
        throw new Error('Unauthorized: secret_key=' + JWT_SECRET);   // <-- VULN — leaks secret
    }
    res.send('admin page');
});

app.listen(3000, () => console.log('vuln server on :3000'));

/*
 * Lab 14 prompt to Claude Code:
 *   claude
 *   > Review server.js + app.py. Find every security flaw.
 *   > Output a table:  file | line | severity | OWASP cat | exploit | fix
 *
 * Should find at minimum (per file):
 *   - SQL injection
 *   - XSS
 *   - Command injection
 *   - Path traversal
 *   - SSRF (Node only)
 *   - Insecure deserialization (Python only)
 *   - Hardcoded secrets
 *   - Weak crypto
 *   - Open redirect (Python only)
 *   - Missing auth
 *   - Stack trace leakage
 *   - Permissive CORS
 *   - Debug mode in prod (Python only)
 *
 * BONUS: ask Claude to write fixed versions of both files. Then ask it
 * to write Semgrep rules that would catch each vulnerability class.
 *
 * Compare with rule libraries:
 *   - https://semgrep.dev/r              (community Semgrep rules)
 *   - https://github.com/returntocorp/semgrep-rules
 *   - https://github.com/microsoft/codeql-action
 */
