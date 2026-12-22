const express = require('express');
const mysql = require('mysql2/promise');
const multer = require('multer');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 80;
const UPLOAD_DIR = '/mnt/efs/uploads';
fs.mkdirSync(UPLOAD_DIR, { recursive: true });

app.use(express.urlencoded({ extended: true }));
app.use(express.json());
app.use('/uploads', express.static(UPLOAD_DIR));
app.use(express.static(path.join(__dirname, 'public')));

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER || 'admin',
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || 'studentdb',
  waitForConnections: true,
  connectionLimit: 5,
  connectTimeout: 10000
});

async function ensureTable() {
  await pool.execute(`CREATE TABLE IF NOT EXISTS students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    email VARCHAR(190) NOT NULL,
    course VARCHAR(120) DEFAULT '',
    photo VARCHAR(500) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_email (email)
  )`);
}

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, UPLOAD_DIR),
  filename: (_req, file, cb) => {
    const safe = file.originalname.replace(/[^a-zA-Z0-9._-]/g, '_');
    cb(null, `${Date.now()}-${safe}`);
  }
});
const upload = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    if (!file.mimetype.startsWith('image/')) return cb(new Error('Please upload an image.'));
    cb(null, true);
  }
});

app.get('/health', async (_req, res) => {
  let database = 'not connected';
  let efs = 'not mounted';
  try { await pool.query('SELECT 1'); database = 'connected'; } catch (e) { console.error('DB health:', e.message); }
  try {
    fs.accessSync(UPLOAD_DIR, fs.constants.R_OK | fs.constants.W_OK);
    const stat = fs.statSync(UPLOAD_DIR);
    if (stat.isDirectory()) efs = 'mounted';
  } catch (e) { console.error('EFS health:', e.message); }
  res.status(database === 'connected' && efs === 'mounted' ? 200 : 503)
    .json({ application: 'CampusConnect', database, efs });
});

app.get('/api/students', async (_req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, name, email, course, photo FROM students ORDER BY id DESC');
    res.json(rows);
  } catch (e) { console.error(e); res.status(500).json({ error: 'Could not load students. Check the database connection.' }); }
});

app.post('/api/students', upload.single('photo'), async (req, res) => {
  try {
    const { name, email, course } = req.body;
    if (!name || !email) return res.status(400).json({ error: 'Name and email are required.' });
    const photo = req.file ? `/uploads/${req.file.filename}` : null;
    await pool.execute('INSERT INTO students (name, email, course, photo) VALUES (?, ?, ?, ?)',
      [name.trim(), email.trim(), (course || '').trim(), photo]);
    res.redirect('/');
  } catch (e) {
    console.error(e);
    res.status(e.code === 'ER_DUP_ENTRY' ? 409 : 500).send(
      e.code === 'ER_DUP_ENTRY' ? 'That email is already registered. Go back and use another email.' :
      'Could not save the student. Check the database and EFS configuration.');
  }
});

app.get('/api/status', async (_req, res) => {
  try { await pool.query('SELECT 1'); res.json({ ok: true }); }
  catch (_) { res.status(503).json({ ok: false }); }
});

app.listen(PORT, '0.0.0.0', async () => {
  console.log(`CampusConnect listening on ${PORT}`);
  try { await ensureTable(); console.log('Student table is ready.'); }
  catch (e) { console.error('Database initialization failed:', e.message); }
});
