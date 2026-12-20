const GachaService = require('../services/gacha.service');
const { successResponse, errorResponse } = require('../utils/response');

class GachaController {
  static async getActiveBanners(req, res, next) {
    try {
      const banners = await GachaService.getActiveBanners();
      return successResponse(res, 'Berhasil mengambil daftar banner aktif!', banners);
    } catch (error) {
      next(error);
    }
  }

  static async pullGacha(req, res, next) {
    try {
      const playerId = parseInt(req.body.playerId, 10);
      const bannerId = parseInt(req.body.bannerId, 10);
      const isMulti = req.body.isMulti === true || req.body.isMulti === 'true';

      if (!playerId || isNaN(playerId) || !bannerId || isNaN(bannerId)) {
        return errorResponse(res, "Parameter 'playerId' dan 'bannerId' harus berupa angka yang valid!", 400);
      }

      const results = await GachaService.pullGacha(playerId, bannerId, isMulti);
      return successResponse(res, 'Gacha berhasil dilakukan!', results);
    } catch (error) {
      next(error);
    }
  }

  static async getGachaHistory(req, res, next) {
    try {
      const playerId = parseInt(req.params.playerId, 10);
      const limit = req.query.limit !== undefined ? parseInt(req.query.limit, 10) : 20;

      if (!playerId || isNaN(playerId)) {
        return errorResponse(res, "Parameter 'playerId' harus berupa angka yang valid!", 400);
      }

      if (isNaN(limit) || limit <= 0) {
        return errorResponse(res, "Parameter 'limit' harus berupa angka > 0!", 400);
      }

      const history = await GachaService.getGachaHistory(playerId, limit);
      return successResponse(res, `Berhasil mengambil riwayat gacha Player ID: ${playerId}`, history);
    } catch (error) {
      next(error);
    }
  }
}

module.exports = GachaController;
