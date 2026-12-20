const { pool } = require('../config/database');

class ShopService {
  static async getCatalog() {
    const [results] = await pool.query('CALL sp_get_shop_catalog()');
    return results[0] || [];
  }

  static async buyItem(playerId, shopId) {
    const [results] = await pool.query(
      'CALL sp_beli_di_toko(?, ?)',
      [playerId, shopId]
    );
    return results[0]?.[0] || null;
  }

  static async updateItemStatus(shopId, isActive) {
    const [results] = await pool.query(
      'CALL sp_active_shop(?, ?)',
      [shopId, Boolean(isActive)]
    );
    return results[0]?.[0] || null;
  }
}

module.exports = ShopService;
