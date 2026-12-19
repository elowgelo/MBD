const express = require('express');
const router = express.Router();
const inventoryRoutes = require('./inventory.routes');

router.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'MMORPG REST API Server is running properly!',
    timestamp: new Date().toISOString(),
  });
});

router.use('/inventory', inventoryRoutes);

module.exports = router;
