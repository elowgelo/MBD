const { pool } = require('../config/database');

class AuthService {
  static async register(username, passwordHash, initialGems = 1000) {
    const [results] = await pool.query(
      'CALL sp_register_player(?, ?, ?)',
      [username, passwordHash, initialGems]
    );
    return results[0]?.[0] || null;
  }

  static async login(username, passwordHash) {
    const [results] = await pool.query(
      'CALL sp_login_player(?, ?)',
      [username, passwordHash]
    );
    return results[0]?.[0] || null;
  }

  static async logout(sessionToken) {
    const [results] = await pool.query(
      'CALL sp_logout_player(?)',
      [sessionToken]
    );
    return results[0]?.[0] || null;
  }

  static async checkSession(sessionToken) {
    const [results] = await pool.query(
      'CALL sp_check_session(?)',
      [sessionToken]
    );
    return results[0]?.[0] || null;
  }
}

module.exports = AuthService;
