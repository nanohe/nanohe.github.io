/**
 * Comments API server using lowdb
 * Serves comments for Hexo blog articles. Run alongside hexo server.
 *
 * Usage: npm run comments-api
 * Default: http://localhost:4001
 */

import express from 'express';
import cors from 'cors';
import fs from 'fs';
import { JSONFilePreset } from 'lowdb/node';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const DATA_DIR = path.join(__dirname, '..', 'data');
const DB_PATH = path.join(DATA_DIR, 'comments.json');

fs.mkdirSync(DATA_DIR, { recursive: true });

const defaultData = { comments: [] };
const db = await JSONFilePreset(DB_PATH, defaultData);

const app = express();
app.use(cors());
app.use(express.json());

// GET /api/comments/:articleId - get comments for an article
app.get('/api/comments/:articleId(*)', async (req, res) => {
  try {
    const articleId = decodeURIComponent(req.params.articleId);
    const { comments } = db.data;
    const articleComments = comments
      .filter((c) => c.articleId === articleId)
      .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
    res.json(articleComments);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/comments - add a new comment
app.post('/api/comments', async (req, res) => {
  try {
    const { articleId, author, content, email } = req.body;
    if (!articleId || !author || !content) {
      return res.status(400).json({
        error: 'Missing required fields: articleId, author, content',
      });
    }
    const comment = {
      id: `c_${Date.now()}_${Math.random().toString(36).slice(2, 9)}`,
      articleId: String(articleId).trim(),
      author: String(author).trim().slice(0, 100),
      content: String(content).trim().slice(0, 5000),
      email: email ? String(email).trim().slice(0, 254) : '',
      createdAt: new Date().toISOString(),
    };
    await db.update(({ comments }) => comments.push(comment));
    res.status(201).json(comment);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

const PORT = process.env.COMMENTS_API_PORT || 4001;
app.listen(PORT, () => {
  console.log(`Comments API running at http://localhost:${PORT}`);
});
