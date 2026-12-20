const { pool } = require('../config/database');

class playerService {
    static async topupGems(PlayerId, amount) {
        const [result] = await pool.query(
            'call sp_topup_gems(?, ?)',
            [PlayerId, amount]
        );

        return result[0]?.[0] || null;
    }

    static async getBalance(playerId) {
        const [results] = await pool.query(
            'CALL sp_get_player_balance(?)',
            [playerId]
        );
        return results[0]?.[0] || null;
    }

    static async getProfile(playerId) {
        const [results] = await pool.query(
            'CALL sp_get_player_profile(?)',
            [playerId]
        );
        return results[0]?.[0] || null;
    }

    static async getLeaderboard(limit = 10) {
        const [results] = await pool.query(
            'CALL sp_get_leaderboard(?)',
            [limit]
        );
        return results[0] || [];
    }
}

module.exports = playerService;