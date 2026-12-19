const { pool } = require('../config/database');

class InventoryService {
  static async getPlayerInventory(playerId, rarityFilter = 'ALL') {
    const formattedRarity = rarityFilter ? rarityFilter.trim().toUpperCase() : 'ALL';

    const [results] = await pool.query(
      'CALL sp_get_player_inventory(?, ?)',
      [playerId, formattedRarity]
    );

    return results[0] || [];
  }
}

module.exports = InventoryService;
