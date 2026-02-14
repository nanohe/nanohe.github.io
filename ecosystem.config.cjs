/**
 * PM2 ecosystem config for nano-blog production
 * Usage: pm2 start ecosystem.config.cjs
 *
 * - Hexo server: port 4000 (static blog)
 * - Comments API: port 4001
 */

const path = require('path');

module.exports = {
  apps: [
    {
      name: 'hexo-blog',
      cwd: path.resolve(__dirname),
      script: 'npx',
      args: 'hexo server -p 4000',
      env: { NODE_ENV: 'production' },
      watch: false,
    },
    {
      name: 'comments-api',
      cwd: path.resolve(__dirname),
      script: 'server/comments-api.mjs',
      interpreter: 'node',
      env: { COMMENTS_API_PORT: 4001 },
      watch: false,
    },
  ],
};
