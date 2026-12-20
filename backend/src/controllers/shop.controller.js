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
}

module.exports = ShopController;
