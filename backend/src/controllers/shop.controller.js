const ShopService = require('../services/shop.service');
const { successResponse, errorResponse } = require('../utils/response');

class ShopController {
  static async getCatalog(req, res, next) {
    try {
      const catalog = await ShopService.getCatalog();
      return successResponse(res, 'Berhasil mengambil katalog toko!', catalog);
    } catch (error) {
      next(error);
    }
  }

  static async buyItem(req, res, next) {
    try {
      const playerId = parseInt(req.body.playerId, 10);
      const shopId = parseInt(req.body.shopId, 10);

      if (!playerId || isNaN(playerId) || !shopId || isNaN(shopId)) {
        return errorResponse(res, "Parameter 'playerId' dan 'shopId' harus berupa angka yang valid!", 400);
      }

      const result = await ShopService.buyItem(playerId, shopId);
      return successResponse(res, 'Pembelian di toko berhasil!', result);
    } catch (error) {
      next(error);
    }
  }

  static async updateItemStatus(req, res, next) {
    try {
      const shopId = parseInt(req.params.shopId, 10);
      const isActiveRaw = req.body.isActive;

      if (!shopId || isNaN(shopId)) {
        return errorResponse(res, "Parameter 'shopId' harus berupa angka yang valid!", 400);
      }

      if (typeof isActiveRaw !== 'boolean') {
        return errorResponse(res, "Parameter 'isActive' wajib berupa boolean (true/false)!", 400);
      }

      const result = await ShopService.updateItemStatus(shopId, isActiveRaw);
      return successResponse(res, 'Status item toko berhasil diperbarui!', result);
    } catch (error) {
      next(error);
    }
  }
}

module.exports = ShopController;
