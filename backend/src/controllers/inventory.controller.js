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

  static parsePlayerAndCardIds(req) {
    const playerId = parseInt(req.params.playerId || req.body.playerId || req.query.playerId, 10);
    const cardId = parseInt(req.params.cardId || req.body.cardId || req.query.cardId, 10);

    if (!playerId || isNaN(playerId) || !cardId || isNaN(cardId)) {
      return null;
    }
    return { playerId, cardId };
  }

  static async getCardDetail(req, res, next) {
    try {
      const ids = InventoryController.parsePlayerAndCardIds(req);
      if (!ids) {
        return errorResponse(res, "Parameter 'playerId' dan 'cardId' harus berupa angka yang valid!", 400);
      }

      const detail = await InventoryService.getCardDetail(ids.playerId, ids.cardId);
      return successResponse(res, `Berhasil mengambil detail kartu ID: ${ids.cardId}`, detail);
    } catch (error) {
      next(error);
    }
  }

  static async dismantleCard(req, res, next) {
    try {
      const ids = InventoryController.parsePlayerAndCardIds(req);
      if (!ids) {
        return errorResponse(res, "Parameter 'playerId' dan 'cardId' harus berupa angka yang valid!", 400);
      }

      const result = await InventoryService.dismantleCard(ids.playerId, ids.cardId);
      return successResponse(res, 'Kartu berhasil di-dismantle!', result);
    } catch (error) {
      next(error);
    }
  }

  static async deleteCard(req, res, next) {
    try {
      const ids = InventoryController.parsePlayerAndCardIds(req);
      if (!ids) {
        return errorResponse(res, "Parameter 'playerId' dan 'cardId' harus berupa angka yang valid!", 400);
      }

      const result = await InventoryService.deleteCard(ids.playerId, ids.cardId);
      return successResponse(res, 'Kartu berhasil dihapus dari inventory!', result);
    } catch (error) {
      next(error);
    }
  }
}

module.exports = InventoryController;
