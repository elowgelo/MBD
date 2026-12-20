const express = require('express');
const router = express.Router();
const playercontroller = require('../controllers/player.controller');

router.post('/topup', playercontroller.topup);
router.get('/leaderboard', playercontroller.getLeaderboard);
router.get('/:playerId/balance', playercontroller.getBalance);
router.get('/:playerId/profile', playercontroller.getProfile);

module.exports = router;