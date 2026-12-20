const express = require('express');
const router = express.Router();
const GachaController = require('../controllers/gacha.controller');

router.get('/banners', GachaController.getActiveBanners);
router.post('/', GachaController.pullGacha);
router.get('/history/:playerId', GachaController.getGachaHistory);

module.exports = router;
