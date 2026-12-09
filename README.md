# Sistem Informasi Tenaga Kerja Alih Daya PT Satu Jaya Indonesia

Tugas Besar Manajemen Sistem Basis Data (MSBD) Kelompok 5, Program Studi S1 Teknologi Informasi, Universitas Sumatera Utara.

| Nama | NIM | Modul |
| --- | --- | --- |
| Indah Ayu Gemilang | 251402087 | CEO, Database Administrator |
| Jihan Fadhilah | 251402098 | HRD |
| Quinsha Ilmi Azzahra | 251402137 | Operasional, UI/UX |
| Keizya Azalea Azka | 251402131 | Keuangan |
| Dian Indriani | 251402040 | Tenaga Kerja |

## Teknologi

Laravel 13 (PHP 8.4), MySQL 8.0 (database `db_sji`), Vite dan Tailwind CSS.

## Struktur basis data

Seluruh skrip ada di `sql/final/`, dijalankan berurutan:

1. `01_tabel.sql` tabel, foreign key, CHECK, indeks, partisi
2. `02_view.sql` view
3. `03_function.sql` stored function
4. `04_procedure.sql` stored procedure
5. `05_trigger.sql` trigger
6. `06_event.sql` event scheduler
7. `07_hak_akses.sql` role dan GRANT
8. `08_data_awal.sql` data awal

Untuk instalasi baru cukup impor `sql/db_sji_kosong.sql`.

## Menjalankan aplikasi

```bash
composer install
npm install && npm run build
cp .env.example .env
php artisan key:generate
php artisan serve
```

Atur koneksi database di `.env`, lalu aktifkan event scheduler MySQL dengan `SET GLOBAL event_scheduler = ON;`. Panduan lengkap ada di Lampiran A laporan.
