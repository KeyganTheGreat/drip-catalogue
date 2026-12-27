# Lavora

Aplikasi manajemen laundry berbasis **Blood**, **SQLite**, dan antarmuka web sederhana (HTML/CSS/JavaScript). Lavora menyediakan antarmuka baris perintah (CLI), REST API HTTP, pengujian otomatis yang terisolasi per file SQLite, serta dashboard web untuk operasional harian.

---

## Fitur Utama

* **Manajemen Pelanggan** — lihat daftar pelanggan, tambah pelanggan baru, dan hapus pelanggan (dilengkapi proteksi jika pelanggan masih memiliki pesanan aktif).
* **Katalog Layanan** — tampilkan daftar layanan laundry beserta satuan dan tarif per unit.
* **Manajemen Pesanan** — buat pesanan baru, validasi jumlah pesanan, serta perbarui status pesanan sesuai alur yang valid (`diterima` → `diproses` → `selesai` → `diambil`).
* **Pencatatan Pembayaran** — catat pembayaran untuk pesanan dengan validasi nominal positif, metode pembayaran tidak kosong, dan pencegahan kelebihan bayar (*overpayment*).
* **Ringkasan Dashboard** — statistik total pelanggan, total pesanan, total nilai pesanan, total yang sudah dibayar, dan sisa tagihan.
* **Isolasi Database Test** — pengujian paralel aman dari bentrok kunci file SQLite (`SQLITE_BUSY`) melalui pemisahan `layer LavoraDb`.

---

## Struktur Proyek

```text
lavora-demo/
├── api.blood       # Service LavoraDb, LavoraApi, DTO, handler SQLite, dan test HTTP
├── main.blood      # Logika inti domain laundry, enum OrderStatus, dan entry point CLI
├── server.blood    # Entry point HTTP server (port 8090, memakai LavoraDb.Prod)
├── web/
│   └── index.html  # Dashboard web (pelanggan, layanan, pesanan, status, pembayaran)
├── data/
│   └── lavora.db   # Database SQLite utama (file test_api_*.db diabaikan di Git)
├── .gitignore      # Mengabaikan binary build dan database sementara
└── README.md       # Dokumentasi proyek
```

---

## Arsitektur Database (`LavoraDb`)

Akses path database diabstraksikan lewat `service LavoraDb` di `api.blood` agar lingkungan produksi dan pengujian tidak saling mencampuri data:

| Layer | Path Database | Penggunaan |
|---|---|---|
| `LavoraDb.Prod` | `data/lavora.db` | Server HTTP (`server.blood`) dan data utama |
| `LavoraDb.Test` | `data/test_lavora.db` | Referensi layer database pengujian |
| `LavoraDb.Test1` .. `TestN` | `data/test_api_*.db` | Isolasi per test case saat `blood test` berjalan paralel |

> **Catatan:** Mode `WAL` diaktifkan pada file database SQLite untuk membantu efisiensi baca/tulis, sementara pengujian tetap menggunakan file terpisah per tes agar tidak terjadi `SQLITE_BUSY`.

---

## Prasyarat

* **Blood** compiler & test runner (`blood`)
* **SQLite** (lewat pustaka `bsqlite` bawaan paket proyek)
* **Python 3** (opsional, untuk menjalankan reverse proxy UI di lingkungan lokal atau Google Colab)
* **curl** (opsional, untuk smoke test endpoint)

---

## Dokumentasi REST API

Base URL default saat dijalankan secara lokal:

```text
http://127.0.0.1:8090
```

### Daftar Endpoint

| Method | Path | Deskripsi | Status Code |
|---|---|---|---|
| `GET` | `/api/health` | Mengecek status dan versi layanan API | `200` |
| `GET` | `/api/dashboard` | Ringkasan statistik pelanggan, pesanan, dan pembayaran | `200`, `500` |
| `GET` | `/api/customers` | Mengambil seluruh daftar pelanggan | `200`, `500` |
| `POST` | `/api/customers` | Menambahkan pelanggan baru | `201`, `500` |
| `DELETE` | `/api/customers/{id}` | Menghapus pelanggan berdasarkan ID | `200`, `404`, `409`, `500` |
| `GET` | `/api/services` | Mengambil seluruh daftar layanan laundry | `200`, `500` |
| `GET` | `/api/orders` | Mengambil seluruh daftar pesanan | `200`, `500` |
| `POST` | `/api/orders` | Membuat pesanan baru | `201`, `400`, `404`, `500` |
| `PATCH` | `/api/orders/{id}/status` | Memperbarui status pesanan | `200`, `400`, `404`, `409`, `500` |
| `POST` | `/api/orders/{id}/payments` | Mencatat pembayaran untuk suatu pesanan | `201`, `400`, `404`, `409`, `500` |

### Contoh Request & Response

#### 1. Health Check — `GET /api/health`
```bash
curl http://127.0.0.1:8090/api/health
```
Response (`200 OK`):
```json
{"status":"ok","service":"lavora","version":"0.1.0"}
```

#### 2. Tambah Pelanggan — `POST /api/customers`
```bash
curl -X POST http://127.0.0.1:8090/api/customers \
  -H "Content-Type: application/json" \
  -d '{"name":"Budi Santoso","phone":"081234567890"}'
```
Response (`201 Created`):
```json
{"id":14,"name":"Budi Santoso","phone":"081234567890"}
```

#### 3. Hapus Pelanggan — `DELETE /api/customers/{id}`
```bash
curl -X DELETE http://127.0.0.1:8090/api/customers/14
```
Response (`200 OK`):
```json
{"id":14,"deleted":true}
```
* `404 Not Found`: ID pelanggan tidak ditemukan (`CustomerNotFound`).
* `409 Conflict`: pelanggan masih memiliki pesanan (`CustomerInUse`).

#### 4. Buat Pesanan — `POST /api/orders`
```bash
curl -X POST http://127.0.0.1:8090/api/orders \
  -H "Content-Type: application/json" \
  -d '{"customer_id":1,"service_id":1,"quantity":3}'
```
Response (`201 Created`):
```json
{"id":10,"customer_id":1,"service_id":1,"quantity":3}
```
* `400 Bad Request`: jumlah pesanan tidak valid (`InvalidQuantity`).
* `404 Not Found`: pelanggan (`CustomerNotFound`) atau layanan (`ServiceNotFound`) tidak ditemukan.

#### 5. Ubah Status Pesanan — `PATCH /api/orders/{id}/status`
Nilai status yang valid: `"diterima"`, `"diproses"`, `"selesai"`, `"diambil"`.

```bash
curl -X PATCH http://127.0.0.1:8090/api/orders/1/status \
  -H "Content-Type: application/json" \
  -d '{"status":"diproses"}'
```
Response (`200 OK`):
```json
{"id":1,"status":"diproses"}
```
* `400 Bad Request`: string status tidak dikenali.
* `404 Not Found`: pesanan tidak ditemukan (`OrderNotFound`).
* `409 Conflict`: transisi status tidak sesuai alur (`InvalidStatusTransition`).

#### 6. Catat Pembayaran — `POST /api/orders/{id}/payments`
```bash
curl -X POST http://127.0.0.1:8090/api/orders/1/payments \
  -H "Content-Type: application/json" \
  -d '{"amount":15000,"method":"cash"}'
```
Response (`201 Created`):
```json
{"id":5,"order_id":1,"amount":15000,"method":"cash"}
```
* `400 Bad Request`: nominal `<= 0` (`InvalidAmount`) atau metode kosong (`InvalidPaymentMethod`).
* `404 Not Found`: pesanan tidak ditemukan (`OrderNotFound`).
* `409 Conflict`: total pembayaran melebihi nilai pesanan (`Overpayment`).

---

## Pengujian

Jalankan pemeriksaan tipe/kompilasi dan seluruh rangkaian test:

```bash
blood check
blood test
```

Untuk menjalankan satu tes tertentu secara spesifik (misalnya saat debugging):

```bash
blood test 'lavora.Lavora HTTP API rejects invalid order quantity with 400' --engine native
```

Status verifikasi terakhir: **21 passed** (`blood check` clean).

---

## Build & Menjalankan Server

1. Kompilasi binary HTTP server:
   ```bash
   blood build lavora.server.main -o ./lavora-server
   ```
2. Jalankan server:
   ```bash
   ./lavora-server
   ```
3. Server akan menampilkan:
   ```text
   Lavora API listening on http://127.0.0.1:8090
   ```

---

## Dashboard Web

Antarmuka web berada di `web/index.html` dan mencakup:
* Kartu ringkasan statistik dari `/api/dashboard`
* Form tambah pelanggan & tombol hapus pelanggan
* Tabel daftar layanan laundry
* Form buat pesanan baru & tabel pesanan
* Dropdown ubah status pesanan langsung (`PATCH /api/orders/{id}/status`)
* Tombol `+ Bayar` untuk mencatat pembayaran (`POST /api/orders/{id}/payments`)

Agar bebas kendala CORS (terutama saat dijalankan di Google Colab), sajikan `web/` lewat reverse proxy lokal pada port `8091` yang meneruskan semua request `/api/*` ke `http://127.0.0.1:8090`.

---

## Rencana Pengembangan Selanjutnya

* Endpoint CRUD layanan (`POST /api/services`, `PATCH /api/services/{id}`).
* Endpoint riwayat pembayaran per pesanan (`GET /api/orders/{id}/payments`).
* Pengelolaan pesan error JSON yang lebih detail di respons HTTP.
