function errorHandler(err, req, res, next) {
  console.error('[Error Details]:', err);

  if (err.sqlState === '45000') {
    const cleanMessage = err.message ? err.message.replace(/^.*?]\s*/, '') : err.message;
    return res.status(400).json({
      success: false,
      message: cleanMessage || 'Kesalahan validasi data transaksi',
    });
  }

  if (err.code === 'ECONNREFUSED') {
    return res.status(503).json({
      success: false,
      message: 'Layanan database MySQL tidak dapat dihubungi. Pastikan MySQL sudah dijalankan.',
    });
  }

  return res.status(500).json({
    success: false,
    message: err.message || 'Terjadi kesalahan internal pada server',
  });
}

module.exports = errorHandler;
