const express = require('express');
const router = express.Router();
const InventoryController = require('../controllers/inventory.controller');

// 1. Method GET: http://localhost:3000/api/v1/inventory/:playerId?rarity=ALL
router.get('/:playerId', InventoryController.getInventory);
router.get('/', InventoryController.getInventory);
router.post('/', InventoryController.getInventory);

// 2. Detail kartu: GET http://localhost:3000/api/v1/inventory/:playerId/cards/:cardId
router.get('/:playerId/cards/:cardId', InventoryController.getCardDetail);

// 3. Dismantle kartu: POST http://localhost:3000/api/v1/inventory/dismantle
router.post('/dismantle', InventoryController.dismantleCard);

// 4. Hapus kartu: DELETE http://localhost:3000/api/v1/inventory/:playerId/cards/:cardId
router.delete('/:playerId/cards/:cardId', InventoryController.deleteCard);

module.exports = router;
