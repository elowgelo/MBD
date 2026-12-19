const express = require('express');
const router = express.Router();
const InventoryController = require('../controllers/inventory.controller');

// 1. Method GET: http://localhost:3000/api/v1/inventory/:playerId?rarity=ALL
router.get('/:playerId', InventoryController.getInventory);
router.get('/', InventoryController.getInventory);

router.post('/', InventoryController.getInventory);

module.exports = router;
