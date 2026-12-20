const AuthService = require('../services/auth.service');
const { successResponse, errorResponse } = require('../utils/response');

function extractSessionToken(req) {
  const authHeader = req.headers.authorization;
  if (authHeader && authHeader.startsWith('Bearer ')) {
    return authHeader.slice(7).trim();
  }
  return (req.body?.sessionToken || req.query?.sessionToken || '').trim();
}

class AuthController {
  static async register(req, res, next) {
    try {
      const username = (req.body.username || '').trim();
      const passwordHash = (req.body.passwordHash || req.body.password || '').trim();
      const initialGems = req.body.initialGems !== undefined ? parseInt(req.body.initialGems, 10) : 1000;

      if (!username || !passwordHash) {
        return errorResponse(res, "Parameter 'username' dan 'passwordHash' wajib diisi!", 400);
      }

      if (isNaN(initialGems) || initialGems < 0) {
        return errorResponse(res, "Parameter 'initialGems' harus berupa angka >= 0!", 400);
      }

      const result = await AuthService.register(username, passwordHash, initialGems);
      return successResponse(res, 'Registrasi player berhasil!', result, 201);
    } catch (error) {
      next(error);
    }
  }

  static async login(req, res, next) {
    try {
      const username = (req.body.username || '').trim();
      const passwordHash = (req.body.passwordHash || req.body.password || '').trim();

      if (!username || !passwordHash) {
        return errorResponse(res, "Parameter 'username' dan 'passwordHash' wajib diisi!", 400);
      }

      const result = await AuthService.login(username, passwordHash);
      return successResponse(res, 'Login berhasil!', result);
    } catch (error) {
      next(error);
    }
  }

  static async logout(req, res, next) {
    try {
      const sessionToken = extractSessionToken(req);
      if (!sessionToken) {
        return errorResponse(res, "Parameter 'sessionToken' wajib diisi!", 400);
      }

      const result = await AuthService.logout(sessionToken);
      return successResponse(res, 'Logout berhasil!', result);
    } catch (error) {
      next(error);
    }
  }

  static async checkSession(req, res, next) {
    try {
      const sessionToken = extractSessionToken(req);
      if (!sessionToken) {
        return errorResponse(res, "Parameter 'sessionToken' wajib diisi!", 400);
      }

      const result = await AuthService.checkSession(sessionToken);
      return successResponse(res, 'Sesi valid!', result);
    } catch (error) {
      next(error);
    }
  }
}

module.exports = AuthController;
