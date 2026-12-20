const express = require('express');
const router = express.Router();
const inventoryRoutes = require('./inventory.routes');
const playerRoutes = require('./player.routes');
const authRoutes = require('./auth.routes');
const gachaRoutes = require('./gacha.routes');
const shopRoutes = require('./shop.routes');

router.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'MMORPG REST API Server is running properly!',
    timestamp: new Date().toISOString(),
  });
});

router.use('/auth', authRoutes);
router.use('/players', playerRoutes);
router.use('/inventory', inventoryRoutes);
router.use('/gacha', gachaRoutes);
router.use('/shop', shopRoutes);

module.exports = router;
