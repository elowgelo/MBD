const playerService = require("../services/player.service");
const { successResponse, errorResponse } = require('../utils/response');

class playercontroller {
    static async topup(req, res, next) {
        try {
            const playerId = parseInt(req.body.playerId, 10);
            const amount = parseInt(req.body.amount, 10);

            if (!playerId || isNaN(playerId)) {
                return errorResponse(
                    res,
                    "Parameter 'id' harus",
                    400
                );
            }

            if (!amount || isNaN(amount)) {
                return errorResponse(
                    res, "harus di Isi", 400
                );
            }

            const cards = await playerService.topupGems(playerId, amount);

            return successResponse(
                res,
                "succes",
                cards
            );
        } catch (error) {
            next(error);
        }
    }

    static async getBalance(req, res, next) {
        try {
            const playerId = parseInt(req.params.playerId, 10);
            if (!playerId || isNaN(playerId)) {
                return errorResponse(res, "Parameter 'playerId' harus berupa angka yang valid!", 400);
            }

            const result = await playerService.getBalance(playerId);
            return successResponse(res, `Berhasil mengambil saldo Player ID: ${playerId}`, result);
        } catch (error) {
            next(error);
        }
    }

    static async getProfile(req, res, next) {
        try {
            const playerId = parseInt(req.params.playerId, 10);
            if (!playerId || isNaN(playerId)) {
                return errorResponse(res, "Parameter 'playerId' harus berupa angka yang valid!", 400);
            }

            const result = await playerService.getProfile(playerId);
            return successResponse(res, `Berhasil mengambil profil Player ID: ${playerId}`, result);
        } catch (error) {
            next(error);
        }
    }

    static async getLeaderboard(req, res, next) {
        try {
            const limit = req.query.limit !== undefined ? parseInt(req.query.limit, 10) : 10;
            if (isNaN(limit) || limit <= 0) {
                return errorResponse(res, "Parameter 'limit' harus berupa angka > 0!", 400);
            }

            const result = await playerService.getLeaderboard(limit);
            return successResponse(res, 'Berhasil mengambil leaderboard!', result);
        } catch (error) {
            next(error);
        }
    }

}

module.exports = playercontroller;
