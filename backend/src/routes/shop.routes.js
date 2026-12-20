const express = require('express');
const router = express.Router();
const ShopController = require('../controllers/shop.controller');

router.get('/catalog', ShopController.getCatalog);
router.post('/buy', ShopController.buyItem);
router.put('/:shopId/status', ShopController.updateItemStatus);

module.exports = router;
