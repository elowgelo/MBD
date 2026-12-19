# MMORPG Card Game - Backend REST API (carddb)

Backend REST API berbasis **Node.js (Express)** yang dirancang dengan pola **Stored Procedure-first Architecture**. Setiap fitur aplikasi memanggil Stored Procedure di MySQL (`CALL sp_...`), membaca data secara aman melalui View, dan dilindungi transaksi ACID.

---

## 📁 Struktur Folder Proyek

```text
D:\Code\Mbd\carddb\backend\
├── .env                        # Konfigurasi database & port
├── package.json                # Dependensi Express, MySQL2, dotenv, cors
├── server.js                   # Inisialisasi Express & routing API
├── README.md                   # Dokumentasi API & panduan laporan progres
└── src/
    ├── config/
    │   └── database.js         # Connection Pool MySQL (mysql2/promise)
    ├── controllers/
    │   └── inventory.controller.js # Menangani request GET & POST serta validasi
    ├── middlewares/
    │   └── error.middleware.js # Menangkap error SIGNAL 45000 dari Stored Procedure
    ├── routes/
    │   ├── index.js            # Router utama (/api/v1)
    │   └── inventory.routes.js # Routing endpoint inventory (GET & POST)
    ├── services/
    │   └── inventory.service.js# Menjalankan query SQL 'CALL sp_get_player_inventory'
    └── utils/
        └── response.js          # Standar format JSON response
```

---

## 🚀 Panduan Menjalankan

1. **Pastikan MySQL Aktif** (di Laragon atau XAMPP).
2. **Jalankan database**:
   - Eksekusi `database/query.sql` (membuat database `mmorpg_db` & tabel).
   - Eksekusi `database/Logic.sql` (membuat View, Function, Trigger, & Stored Procedure).
3. **Buka terminal di folder backend**:
   ```bash
   cd D:\Code\Mbd\carddb\backend
   npm run dev
   ```
4. Server akan aktif di: **`http://localhost:3000`**

---

## 📦 Endpoint Progres Minggu Ini: Menampilkan Inventory Player

Endpoint ini mendukung dua bentuk HTTP Method (**`GET`** dan **`POST`**) untuk memanggil Stored Procedure `CALL sp_get_player_inventory`:

### Opsi A: Menggunakan Method `GET` (Bisa langsung dibuka di Browser)
* **Method**: `GET`
* **URL**: `http://localhost:3000/api/v1/inventory/1`
* **Filter Rarity**: `http://localhost:3000/api/v1/inventory/1?rarity=SSR`

---

### Opsi B: Menggunakan Method `POST` (Diuji lewat Postman / Frontend Form)
* **Method**: `POST`
* **URL**: `http://localhost:3000/api/v1/inventory`
* **Headers**: `Content-Type: application/json`
* **Body (raw JSON)**:
  ```json
  {
    "playerId": 1,
    "rarity": "ALL"
  }
  ```

---

### Hasil Respon JSON yang Dikeluarkan (HTTP 200)

```json
{
  "success": true,
  "message": "Berhasil mengambil inventory kartu untuk Player ID: 1",
  "data": [
    {
      "collection_id": 1,
      "card_id": 17,
      "card_name": "Dragon Slayer",
      "rarity": "SSR",
      "power": 850,
      "obtained_at": "2026-11-09 20:00:00"
    },
    {
      "collection_id": 2,
      "card_id": 11,
      "card_name": "Wind Knight",
      "rarity": "SR",
      "power": 250,
      "obtained_at": "2026-11-09 20:00:00"
    }
  ]
}
```
