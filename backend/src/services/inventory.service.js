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

  static async getCardDetail(playerId, cardId) {
    const [results] = await pool.query(
      'CALL sp_get_card_detail(?, ?)',
      [playerId, cardId]
    );

    return results[0] || [];
  }

  static async dismantleCard(playerId, cardId) {
    const [results] = await pool.query(
      'CALL sp_dismantle_card(?, ?)',
      [playerId, cardId]
    );

    return results[0]?.[0] || null;
  }

  static async deleteCard(playerId, cardId) {
    const [results] = await pool.query(
      'CALL sp_hapus_kartu(?, ?)',
      [playerId, cardId]
    );

    return results[0]?.[0] || null;
  }
}

module.exports = InventoryService;
