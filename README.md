# Proyek Basis Data & REST API - Card Game (carddb)

Repositori ini berisi rancangan sistem basis data lengkap dan implementasi REST API untuk permainan kartu MMORPG (*card collection game*). Proyek ini menerapkan arsitektur **Stored Procedure-first** di mana seluruh proses transaksi, logika bisnis, dan pembacaan data dienkapsulasi di dalam MySQL Database.

---

## 📁 Struktur Folder Proyek

```text
D:\Code\Mbd\carddb\
├── docs/                       # 📄 Tempat dokumentasi gambar & diagram
│   ├── ERD_Diagram.drawio.png  # Diagram ERD (6 tabel inti)
│   └── UseCase_Diagram.jpg     # Diagram Use Case (9 use case)
│
├── database/                   # 🗄️ Tempat skrip SQL MySQL
│   ├── query.sql               # DDL Schema, Indexing, & Data Seeding
│   └── Logic.sql               # View, Trigger, Function, & 17 Stored Procedure
│
├── backend/                    # 🚀 INDUK APLIKASI REST API (Node.js Express)
│   ├── .env                    # Konfigurasi database & port
│   ├── package.json            # Dependensi (express, mysql2, dotenv, cors)
│   ├── server.js               # Inisialisasi Express & routing API
│   ├── README.md               # Dokumentasi endpoint & laporan progres
│   └── src/
│       ├── config/             # Connection pool MySQL (mysql2/promise)
│       ├── controllers/        # Pengendali HTTP request (GET & POST)
│       ├── middlewares/        # Penanganan error (menangkap SIGNAL 45000)
│       ├── routes/             # Definisi rute URL (/api/v1)
│       ├── services/           # Menjalankan query SQL 'CALL sp_...'
│       └── utils/              # Helper format respon standar
│
└── README.md                   # 📖 Dokumentasi utama proyek
```

---

## 🚀 Panduan Menjalankan

### 1. Database Setup (MySQL)
1. Nyalakan service MySQL (melalui Laragon atau XAMPP).
2. Buka MySQL client (DataGrip / HeidiSQL / phpMyAdmin).
3. Jalankan `database/query.sql` untuk membuat database `mmorpg_db` dan tabel-tabelnya.
4. Jalankan `database/Logic.sql` untuk membuat View, Function, Trigger, dan 17 Stored Procedure.

### 2. Backend REST API Setup
1. Buka terminal di folder `backend`:
   ```bash
   cd D:\Code\Mbd\carddb\backend
   npm install
   ```
2. Jalankan server:
   ```bash
   npm run dev
   ```
3. Server akan berjalan di: **`http://localhost:3000`**

---

## 📦 Endpoint Progres Minggu Ini: Menampilkan Inventory Player

Endpoint ini mendukung format **`GET`** dan **`POST`** untuk memanggil Stored Procedure:

* **Opsi GET (Mudah dites di browser)**:
  `GET http://localhost:3000/api/v1/inventory/1` (atau filter `?rarity=SSR`)
* **Opsi POST (Dites via Postman dengan Body JSON)**:
  * URL: `POST http://localhost:3000/api/v1/inventory`
  * Body JSON:
    ```json
    {
      "playerId": 1,
      "rarity": "ALL"
    }
    ```
* **SQL yang Dijalankan Backend**:
  ```sql
  CALL sp_get_player_inventory(1, 'ALL');
  ```
