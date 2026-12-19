const express = require('express');
const cors = require('cors');
require('dotenv').config();

const { testConnection } = require('./src/config/database');
const apiRoutes = require('./src/routes');
const errorHandler = require('./src/middlewares/error.middleware');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.get('/', (req, res) => {
  res.json({
    project: 'MMORPG Card Game REST API',
    status: 'Running',
    version: '1.0.0',
    documentation: {
      inventory: 'GET /inventory?id=:playerId',
      inventory_filter: 'GET /inventory?id=:playerId&rarity=R|SR|SSR',
      health: 'GET /api/v1/health'
    }
  });
});

app.use('/api/v1', apiRoutes);
app.use('/', apiRoutes);

app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: `Route [${req.method}] ${req.originalUrl} tidak ditemukan!`,
  });
});

app.use(errorHandler);

app.listen(PORT, '0.0.0.0', async () => {
  console.log(`Server running at http://127.0.0.1:${PORT}`);
  await testConnection();
});
