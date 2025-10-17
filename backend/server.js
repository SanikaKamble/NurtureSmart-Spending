const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// MySQL connection configuration
const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'nurture_app',
  port: process.env.DB_PORT || 3306,
};

// Create MySQL connection pool
const pool = mysql.createPool({
  ...dbConfig,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

// Test database connection
async function testConnection() {
  try {
    const connection = await pool.getConnection();
    console.log('✅ MySQL database connected successfully');
    connection.release();
  } catch (error) {
    console.error('❌ MySQL connection failed:', error.message);
  }
}

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'Nurture API is running' });
});

// User routes
app.get('/api/users', async (req, res) => {
  try {
    const [rows] = await pool.execute(
      'SELECT id, email, name, ecoscore, created_at FROM users ORDER BY created_at DESC'
    );
    res.json(rows);
  } catch (error) {
    console.error('Error fetching users:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.post('/api/users', async (req, res) => {
  try {
    const { email, password_hash, name } = req.body;
    
    if (!email || !password_hash || !name) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    // Check if user already exists
    const [existingUsers] = await pool.execute(
      'SELECT id FROM users WHERE email = ?',
      [email]
    );

    if (existingUsers.length > 0) {
      return res.status(409).json({ error: 'Email already exists' });
    }

    const id = uuidv4();
    const now = new Date().toISOString().slice(0, 19).replace('T', ' ');
    
    const [result] = await pool.execute(
      'INSERT INTO users (id, email, password_hash, name, ecoscore, created_at, updated_at) VALUES (?, ?, ?, ?, 0, ?, ?)',
      [id, email, password_hash, name, now, now]
    );

    console.log(`✅ User created: ${name} (${email})`);

    res.status(201).json({ 
      id, 
      email, 
      name, 
      ecoscore: 0,
      created_at: now,
      updated_at: now
    });
  } catch (error) {
    console.error('Error creating user:', error);
    res.status(500).json({ error: 'Internal server error: ' + error.message });
  }
});

app.get('/api/users/email/:email', async (req, res) => {
  try {
    const { email } = req.params;
    const [rows] = await pool.execute(
      'SELECT id, email, password_hash, name, ecoscore, created_at, updated_at FROM users WHERE email = ?',
      [email]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Error fetching user:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.get('/api/users/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const [rows] = await pool.execute(
      'SELECT id, email, name, ecoscore, created_at, updated_at FROM users WHERE id = ?',
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Error fetching user:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.put('/api/users/:id/ecoscore', async (req, res) => {
  try {
    const { id } = req.params;
    const { ecoscore } = req.body;

    const [result] = await pool.execute(
      'UPDATE users SET ecoscore = ? WHERE id = ?',
      [ecoscore, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json({ success: true });
  } catch (error) {
    console.error('Error updating ecoscore:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Challenge routes
app.get('/api/challenges', async (req, res) => {
  try {
    const [rows] = await pool.execute(`
      SELECT c.*, cat.name as category_name, cat.display_name, cat.icon, cat.color
      FROM challenges c
      JOIN categories cat ON c.category_id = cat.id
      WHERE c.is_active = 1
      ORDER BY cat.name, c.points DESC
    `);

    // Transform the data to match Flutter model
    const challenges = rows.map(row => ({
      id: row.id,
      title: row.title,
      description: row.description,
      points: row.points,
      duration_days: row.duration_days,
      category: row.category_name,
      created_at: row.created_at,
      target_value: row.target_value
    }));

    res.json(challenges);
  } catch (error) {
    console.error('Error fetching challenges:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.get('/api/challenges/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const [rows] = await pool.execute(`
      SELECT c.*, cat.name as category_name, cat.display_name, cat.icon, cat.color
      FROM challenges c
      JOIN categories cat ON c.category_id = cat.id
      WHERE c.id = ? AND c.is_active = 1
    `, [id]);

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Challenge not found' });
    }

    const challenge = rows[0];
    res.json({
      id: challenge.id,
      title: challenge.title,
      description: challenge.description,
      points: challenge.points,
      duration_days: challenge.duration_days,
      category: challenge.category_name,
      created_at: challenge.created_at,
      target_value: challenge.target_value
    });
  } catch (error) {
    console.error('Error fetching challenge:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.get('/api/challenges/category/:category', async (req, res) => {
  try {
    const { category } = req.params;
    const [rows] = await pool.execute(`
      SELECT c.*, cat.name as category_name, cat.display_name, cat.icon, cat.color
      FROM challenges c
      JOIN categories cat ON c.category_id = cat.id
      WHERE cat.name = ? AND c.is_active = 1
      ORDER BY c.points DESC
    `, [category]);

    const challenges = rows.map(row => ({
      id: row.id,
      title: row.title,
      description: row.description,
      points: row.points,
      duration_days: row.duration_days,
      category: row.category_name,
      created_at: row.created_at,
      target_value: row.target_value
    }));

    res.json(challenges);
  } catch (error) {
    console.error('Error fetching challenges by category:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// User Challenge routes
app.get('/api/user-challenges/user/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const [rows] = await pool.execute(`
      SELECT uc.*, c.title, c.description, c.points, c.duration_days, 
             cat.name as category_name, cat.display_name, cat.icon, cat.color
      FROM user_challenges uc
      JOIN challenges c ON uc.challenge_id = c.id
      JOIN categories cat ON c.category_id = cat.id
      WHERE uc.user_id = ?
      ORDER BY uc.started_at DESC
    `, [userId]);

    const userChallenges = rows.map(row => ({
      id: row.id,
      user_id: row.user_id,
      challenge_id: row.challenge_id,
      status: row.status,
      progress: row.progress,
      target: row.target,
      started_at: row.started_at,
      completed_at: row.completed_at,
      challenges: {
        id: row.challenge_id,
        title: row.title,
        description: row.description,
        points: row.points,
        duration_days: row.duration_days,
        category: row.category_name,
        created_at: row.created_at
      }
    }));

    res.json(userChallenges);
  } catch (error) {
    console.error('Error fetching user challenges:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.post('/api/user-challenges', async (req, res) => {
  try {
    const { user_id, challenge_id, target } = req.body;

    if (!user_id || !challenge_id || !target) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    // Check if user already has this challenge active
    const [existing] = await pool.execute(
      'SELECT id FROM user_challenges WHERE user_id = ? AND challenge_id = ? AND status = "active"',
      [user_id, challenge_id]
    );

    if (existing.length > 0) {
      return res.status(409).json({ error: 'Challenge already started' });
    }

    const id = uuidv4();
    const [result] = await pool.execute(
      'INSERT INTO user_challenges (id, user_id, challenge_id, target) VALUES (?, ?, ?, ?)',
      [id, user_id, challenge_id, target]
    );

    res.status(201).json({ 
      id, 
      user_id, 
      challenge_id, 
      target,
      status: 'active',
      progress: 0,
      started_at: new Date().toISOString()
    });
  } catch (error) {
    console.error('Error starting challenge:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.put('/api/user-challenges/:id/progress', async (req, res) => {
  try {
    const { id } = req.params;
    const { progress } = req.body;

    const [result] = await pool.execute(
      'UPDATE user_challenges SET progress = ? WHERE id = ?',
      [progress, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'User challenge not found' });
    }

    // Log progress update
    const logId = uuidv4();
    await pool.execute(
      'INSERT INTO challenge_progress_log (id, user_challenge_id, old_progress, new_progress) VALUES (?, ?, ?, ?)',
      [logId, id, 0, progress] // TODO: Get actual old progress
    );

    res.json({ success: true });
  } catch (error) {
    console.error('Error updating progress:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.put('/api/user-challenges/:id/complete', async (req, res) => {
  try {
    const { id } = req.params;

    // Get user challenge details
    const [userChallenge] = await pool.execute(
      'SELECT uc.*, c.points FROM user_challenges uc JOIN challenges c ON uc.challenge_id = c.id WHERE uc.id = ?',
      [id]
    );

    if (userChallenge.length === 0) {
      return res.status(404).json({ error: 'User challenge not found' });
    }

    const uc = userChallenge[0];

    // Complete the challenge
    const [result] = await pool.execute(
      'UPDATE user_challenges SET status = "completed", progress = target, completed_at = NOW() WHERE id = ?',
      [id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'User challenge not found' });
    }

    // Update user's ecoscore
    await pool.execute(
      'UPDATE users SET ecoscore = ecoscore + ? WHERE id = ?',
      [uc.points, uc.user_id]
    );

    res.json({ success: true, points_earned: uc.points });
  } catch (error) {
    console.error('Error completing challenge:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Category routes
app.get('/api/categories', async (req, res) => {
  try {
    const [rows] = await pool.execute('SELECT * FROM categories ORDER BY name');
    res.json(rows);
  } catch (error) {
    console.error('Error fetching categories:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Transaction routes (for future use)
app.post('/api/transactions', async (req, res) => {
  try {
    const { user_id, amount, type, category, description, date, eco_impact } = req.body;

    // Convert ISO8601 date to MySQL DATE format (YYYY-MM-DD)
    const mysqlDate = new Date(date).toISOString().split('T')[0];

    const id = uuidv4();
    const [result] = await pool.execute(
      'INSERT INTO transactions (id, user_id, amount, type, category, description, date, eco_impact) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [id, user_id, amount, type, category, description, mysqlDate, eco_impact]
    );

    res.status(201).json({ id, user_id, amount, type, category, description, date: mysqlDate, eco_impact });
  } catch (error) {
    console.error('Error creating transaction:', error);
    console.error('Transaction data:', { user_id, amount, type, category, description, date, eco_impact });
    res.status(500).json({ error: 'Internal server error: ' + error.message });
  }
});

app.get('/api/transactions/user/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const [rows] = await pool.execute(
      'SELECT * FROM transactions WHERE user_id = ? ORDER BY date DESC',
      [userId]
    );
    res.json(rows);
  } catch (error) {
    console.error('Error fetching transactions:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Start server
app.listen(PORT, async () => {
  console.log(`🚀 Server running on port ${PORT}`);
  await testConnection();
});

module.exports = app;
