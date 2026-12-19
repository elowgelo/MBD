const InventoryService = require('../services/inventory.service');
const { successResponse, errorResponse } = require('../utils/response');

class InventoryController {
  static async getInventory(req, res, next) {
    try {
      // Terima Parameter
      const playerIdRaw =
        req.query.id ||
        req.query.playerId ||
        req.params.playerId ||
        req.body.id ||
        req.body.playerId;

      // Filter Rarity
      const rarityRaw = req.query.rarity || req.body.rarity || 'ALL';

      const playerId = parseInt(playerIdRaw, 10);
      const rarity = (rarityRaw || 'ALL').toString().trim().toUpperCase();

      if (!playerId || isNaN(playerId)) {
        return errorResponse(
          res,
          "Parameter 'id' harus diisi angka yang valid! (Contoh: /inventory?id=1 atau /inventory/1)",
          400
        );
      }

      const validRarities = ['ALL', 'R', 'SR', 'SSR'];
      if (!validRarities.includes(rarity)) {
        return errorResponse(res, "Filter rarity tidak valid! Pilihan: 'ALL', 'R', 'SR', 'SSR'", 400);
      }

      // Call SP
      const cards = await InventoryService.getPlayerInventory(playerId, rarity);

      // jSON
      return successResponse(
        res,
        `Berhasil mengambil inventory kartu untuk Player ID: ${playerId}`,
        cards
      );
    } catch (error) {
      next(error);
    }
  }
}

module.exports = InventoryController;
