const { pool } = require('../config/database');

class GachaService {
  static async getActiveBanners() {
    const [results] = await pool.query('CALL sp_get_active_banners()');
    return results[0] || [];
  }

  static async pullGacha(playerId, bannerId, isMulti = false) {
    const [results] = await pool.query(
      'CALL sp_gacha(?, ?, ?)',
      [playerId, bannerId, Boolean(isMulti)]
    );
    return results[0] || [];
  }

  static async getGachaHistory(playerId, limit = 20) {
    const [results] = await pool.query(
      'CALL sp_get_gacha_history(?, ?)',
      [playerId, limit]
    );
    return results[0] || [];
  }
}

module.exports = GachaService;
