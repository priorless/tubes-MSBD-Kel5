# Folder `sql/` — Database db_sji

Database aplikasi PT Satu Jaya Indonesia memakai MySQL 8. Folder ini berisi tiga jenis file:

| Folder / file | Isi | Dipakai untuk |
|---|---|---|
| `schema_sji.sql` | Skema awal proyek (sebelum dipecah per komponen) | Sejarah; tidak perlu dijalankan lagi |
| `Komponen/` | **Riwayat perubahan** database, berurutan `01` … `24`. Tiap file yang punya pasangan `_rollback.sql` bisa dibatalkan | Dijalankan otomatis oleh **migration Laravel** (`php artisan migrate`) lewat `App\Support\SqlKomponen` |
| `final/` | **Kondisi akhir** database, satu file per jenis objek, tanpa `DEFINER` | Instalasi baru tanpa menjalankan riwayat, bahan laporan, dan rujukan cepat |

## `Komponen/` — riwayat perubahan

Setiap file mencatat perubahan pada satu tahap pengerjaan. Isinya menimpa atau melengkapi file sebelumnya, misalnya `sp_generate_payroll_bulanan` ditulis ulang di beberapa file. Karena itu, untuk melihat definisi yang **berlaku sekarang**, buka `final/`, bukan `Komponen/`.

- File diberi blok `-- [TAHAP n]` yang dibaca migration dengan `SqlKomponen::jalankanBlok()`.
- `10_hak_akses_database.sql` adalah satu-satunya sumber hak akses (role dan GRANT). File ini dijalankan ulang di akhir setiap migration yang menambah atau menghapus objek.
- `18_finalisasi_database.sql` berisi perubahan Finalisasi Tahap 1–8, dengan pasangan `18_finalisasi_database_rollback.sql`.
- `19_log_append_only.sql` membuat `tbl_log_aktivitas` append-only: trigger `BEFORE UPDATE`/`BEFORE DELETE` menolak perubahan log dengan `SIGNAL 45000`, sedangkan INSERT tetap normal. Pasangannya `19_log_append_only_rollback.sql`. Tidak ada event purge log; bila log lama perlu dibuang, pakai `ALTER TABLE tbl_log_aktivitas TRUNCATE PARTITION p<tahun>` (DDL partisi tidak memicu trigger). Trigger ini juga sudah ada di `sql/final/05_trigger.sql`.
- `20_perbaikan_jadwal_event_sertifikat.sql` mengembalikan jam mulai `ev_update_status_sertifikat` ke 00:05 (ekspor final sempat tercatat 06:05). Pasangannya `20_perbaikan_jadwal_event_sertifikat_rollback.sql`. Event ini kemudian dihapus oleh file 23.
- `21_arus_kas_dari_transaksi.sql` membuat `v_arus_kas_bulanan` dan `profit_bulan_berjalan` di `v_dashboard_eksekutif` menghitung pemasukan dari invoice `Lunas` (`tgl_pembayaran`) dan pengeluaran dari payroll `Sudah Lunas` (`total_gaji` pada `tgl_bayar`), ditambah baris lama `tbl_mutasi_keuangan`. Pasangannya `21_arus_kas_dari_transaksi_rollback.sql`.
- `22_backup_shift_integritas.sql` mengubah roker shift menjadi **backup shift satu arah** (`tbl_jadwal_kerja.id_karyawan_pengganti`, diisi hanya lewat pengajuan Disetujui), membuat `tbl_koreksi_check_out` (lupa check-out), dan menghapus `trg_cegah_absen_ganda` karena absensi ganda sudah dijaga `UNIQUE uq_absensi_karyawan_tgl`. Pasangannya `22_backup_shift_integritas_rollback.sql`.
- `23_sertifikat_ketidakhadiran_integritas.sql` (migration `2026_11_27_212431`), pasangannya `23_sertifikat_ketidakhadiran_integritas_rollback.sql`:
  - **Sertifikat.** Kolom `tbl_sertifikat.status` dan event `ev_update_status_sertifikat` dihapus. Status dan sisa hari dihitung view `v_sertifikat_karyawan` dari `tgl_kadaluarsa`, sehingga tidak pernah basi dan tidak bergantung pada `event_scheduler`. Ada `CHECK chk_sertifikat_tanggal (tgl_kadaluarsa > tgl_terbit)`. Berkas dipindah dari disk `public` ke disk privat `local` dan hanya bisa dibuka pemilik atau HRD.
  - **Pengajuan Izin/Sakit/Cuti oleh karyawan.** Tabel `tbl_pengajuan_ketidakhadiran` dijaga CHECK dan trigger (tanggal tidak boleh bertabrakan, isi pengajuan tidak bisa diubah). Persetujuan **hanya** lewat `sp_setujui_pengajuan_ketidakhadiran`, yang mencatat satu baris `tbl_absensi` per hari kerja. Hari Libur di roster dilewati, dan persetujuan ditolak bila ada tanggal yang sudah punya absensi atau payroll periodenya sudah dibuat. `status_kehadiran` mendapat nilai `Cuti` (cuti berbayar): dihitung hari masuk di payroll Lapangan dan tidak memotong gaji Internal.
  - **Koreksi check-out.** `sp_cek_koreksi_check_out` (dipanggil `trg_koreksi_check_out_insert`/`_update`) menolak jam keluar yang kurang dari 30 menit setelah check-in, atau lebih dari 4 jam setelah jadwal pulang (16 jam setelah check-in bila tanpa jadwal). Tanpa batas ini, check-in 08:00 dengan koreksi 07:00 akan dihitung hampir 23 jam kerja oleh putaran 24 jam di `trg_auto_hitung_lembur`.
  - **Konsistensi `id_karyawan`.** `tbl_laporan_aktivitas.id_karyawan` dan `tbl_p2h.id_karyawan` sebenarnya bisa diturunkan dari `id_absensi`. Kolom ini sengaja dipertahankan untuk indeks riwayat per karyawan (denormalisasi terkendali), lalu dikunci dengan FOREIGN KEY komposit `(id_absensi, id_karyawan) → tbl_absensi (id, id_karyawan)`, sehingga nilainya tidak mungkin berbeda dari pemilik absensi.
- `24_alpha_otomatis.sql` (migration `2026_11_27_220209`), pasangannya `24_alpha_otomatis_rollback.sql`:
  - **Alpha otomatis.** Event `ev_tandai_alpha_otomatis` berjalan setiap 15 menit dan memanggil `sp_tandai_alpha_otomatis(NOW())`. Procedure ini mencatat satu baris `tbl_absensi` berstatus `Alpha` (tanpa jam masuk) untuk setiap pekerja yang punya jadwal **Kerja** di roster dan tidak check-in sampai shift berakhir. Pekerja adalah pemilik jadwal, atau rekan pengganti bila shift di-backup. Bila ada dua shift pada tanggal yang sama, Alpha baru dicatat setelah shift terakhir berakhir.
  - Yang dilewati: karyawan Nonaktif/Cuti, periode yang payroll-nya sudah dibuat, dan shift yang berakhir lebih dari 7 hari lalu (data lama tidak diisi mundur).
  - Alpha tanpa check-in tetap bisa diperbaiki. `sp_setujui_pengajuan_ketidakhadiran` dan `sp_input_ketidakhadiran` **mengganti** baris Alpha itu dengan Izin/Sakit/Cuti, bukan menolaknya karena "sudah ada absensi".
  - Butuh `event_scheduler=ON`. Migration memberi peringatan bila scheduler mati.
- `25_audit_db.sql` (migration `2026_11_29_051929`), pasangannya `25_audit_db_rollback.sql`, hasil audit database:
  - **Keamanan.** Trigger `trg_users_password_bcrypt_insert/update` menolak password `tbl_users` yang bukan hash bcrypt (`$2y$`, 60 karakter; saat UPDATE hanya bila password diganti). CHECK `chk_users_identitas`: `id_karyawan` atau `nama` wajib ada. `trg_auto_akun_karyawan` kini menyimpan hash bcrypt terkunci, lalu aplikasi (`App\Support\AkunKaryawan`) mengisi password awal `bcrypt(NIP)`.
  - **Penempatan & jadwal.** Event harian `ev_selesaikan_penempatan` (00:10) memanggil `sp_selesai_penempatan` untuk penempatan `Aktif` yang `tgl_selesai < CURDATE()`. `sp_rotasi_karyawan` menghapus jadwal penempatan lama setelah tanggal selesai barunya (beserta riwayatnya) bila belum ada absensi dan jadwal tidak dipakai tukar shift.
  - **Dihapus.** `v_pertukaran_shift_snapshot`, `fn_hari_tanpa_jadwal`, `fn_hari_kerja_roster`, `fn_hitung_lembur`, `fn_profit_klien`, `tbl_mutasi_keuangan` (arus kas & profit kini murni dari invoice `Lunas` dan payroll `Sudah Lunas`), kolom `tbl_jenis_layanan.tarif_tagihan_klien` dan `tbl_invoice.biaya_bpjs`, nilai enum `'Nominal'` pada `bpjs_metode` (klien, invoice, payroll), FK tunggal `fk_laporan_absensi`, `fk_laporan_karyawan`, `fk_p2h_absensi`, `fk_p2h_karyawan` (sudah tercakup FK komposit), dan `tbl_kontrak.status` (status mengikuti penempatan).
  - **Trigger.** `trg_mutasi_invoice_lunas` -> `trg_log_status_invoice`, `trg_mutasi_payroll_cair` -> `trg_log_status_payroll`; log INSERT/UPDATE `tbl_komponen_gaji` (`trg_komponen_gaji_log_tambah/ubah`).
  - **Tipe & CHECK.** `tbl_invoice.total_tagihan DECIMAL(14,2)`; CHECK periode 1-12 (payroll, invoice, komponen gaji), nominal >= 0, `hari_kerja_per_bulan` 1-31, `tgl_selesai >= tgl_mulai` penempatan, `jam_lembur >= 0`.
  - **PPh 21.** Bruto = gaji - potongan absen + tunjangan + upah back-up + lembur, untuk TER (Januari-November) maupun akumulasi setahun di Desember. `tbl_payroll.total_gaji` menjadi kolom `GENERATED STORED`.
- `26_kode_klien_otomatis.sql` (migration `2026_11_29_060937`), pasangannya `26_kode_klien_otomatis_rollback.sql`: kode klien dibuat database, formatnya `KL` + nomor urut minimal 3 digit (`KL001` … `KL999`, lalu `KL1000`, dst.; kolom `VARCHAR(10)` cukup sampai 8 digit). Trigger `trg_klien_kode_otomatis` (BEFORE INSERT) selalu mengisi kode = nomor kode terbesar + 1, karena BEFORE INSERT belum tahu `id` AUTO_INCREMENT baris baru. Trigger `trg_klien_kode_tetap` (BEFORE UPDATE) menolak perubahan kode, dan CHECK `chk_klien_kode` menjaga formatnya. Kode klien lama dirapikan berurutan menurut `id`, dan rollback tidak mengembalikan kode lama itu.
- `27_selesai_penempatan_jadwal.sql` (migration `2026_11_29_063052`), pasangannya `27_selesai_penempatan_jadwal_rollback.sql`: `sp_selesai_penempatan` (tombol Akhiri Penempatan dan event `ev_selesaikan_penempatan`) kini menghapus `tbl_jadwal_kerja` beserta `tbl_jadwal_kerja_riwayat`-nya dengan `tanggal_kerja > p_tgl_selesai`, hanya bila belum ada absensi pada tanggal itu dan jadwal tidak dipakai `tbl_pertukaran_shift` (logika sama dengan `sp_rotasi_karyawan`). Komentar `fn_hari_tanpa_jadwal_klien` dirapikan (logikanya tetap). Hak akses dipasang ulang karena `DROP PROCEDURE` ikut menghapus GRANT-nya. Jadwal yang sudah terhapus tidak kembali saat rollback.
- **Ada dua file bernomor 14** (`14_bpjs_klien.sql` dan `14_komponen_gaji.sql`). Keduanya sudah dipanggil migration dengan nama itu. Ini riwayat dan **tidak perlu di-rename**, karena mengganti nama akan memutus migration yang merujuknya.
- File lama tidak boleh diubah. Perubahan baru selalu ditambahkan sebagai file atau blok baru.

## `final/` — kondisi akhir

| File | Isi |
|---|---|
| `01_tabel.sql` | Struktur 37 tabel (termasuk tabel internal Laravel), lengkap dengan PRIMARY/FOREIGN KEY, indeks, FULLTEXT, CHECK constraint, kolom generated, dan partisi `tbl_log_aktivitas` |
| `02_view.sql` | 10 view (tidak ada view yang memakai view lain) |
| `03_function.sql` | Function |
| `04_procedure.sql` | Stored procedure |
| `05_trigger.sql` | Trigger, per tabel sesuai urutan eksekusinya (`BEFORE` lalu `AFTER`, mengikuti urutan `FOLLOWS`) |
| `06_event.sql` | Event `ev_tandai_alpha_otomatis` (setiap 15 menit) dan `ev_selesaikan_penempatan` (harian 00:10), dibuat dengan `time_zone '+07:00'` supaya `NOW()` di dalamnya WIB seperti aplikasi |
| `07_hak_akses.sql` | Salinan `Komponen/10_hak_akses_database.sql` (role per bagian + `sji_role_app`) |
| `08_data_awal.sql` | Data wajib: `tbl_roles`, `tbl_jenis_layanan`, dan isi tabel `migrations` |

Semua file diekspor dari database setelah migration terakhir (`sql/Komponen/27`) dengan `SHOW CREATE ...`. Klausa `DEFINER=` dan nilai `AUTO_INCREMENT=` dihapus supaya bisa diimpor oleh user MySQL mana pun di komputer lain. Teks `SQL SECURITY DEFINER` pada view dan routine tetap ada. Itu mode keamanan, bukan nama user. Setiap file diawali `SET NAMES utf8mb4`, karena klien `mysql` di Windows memakai charset `cp850` bila tidak diatur.

> **Setiap kali ada migration baru, ekspor ulang `final/`.** Ekspor sebelumnya sempat tertinggal dari database (masih berisi `trg_cegah_absen_ganda`, belum berisi `tbl_koreksi_check_out`, kolom backup shift, dan `fn_gaji_pokok_berlaku`), sehingga instalasi lewat Cara A menghasilkan skema lama.

> **Perhatian untuk `07_hak_akses.sql`:** role MySQL berlaku untuk seluruh server, dan file ini diawali `REVOKE ALL PRIVILEGES FROM` setiap role. Jalankan file ini **hanya pada database yang dipakai aplikasi**. Kalau dijalankan pada database lain di server yang sama, misalnya database uji, hak role atas `db_sji` ikut tercabut. Untuk memulihkannya, jalankan ulang file ini pada `db_sji`, atau `php artisan tinker --execute 'App\Support\SqlKomponen::pasangHakAkses();'`.

`08_data_awal.sql` sengaja menyertakan isi tabel `migrations`. Dengan begitu `php artisan migrate` setelah impor tidak menjalankan ulang migration yang perubahannya sudah ada di `final/`.

## Instalasi baru

### Cara termudah — satu file `sql/db_sji_kosong.sql`

`sql/db_sji_kosong.sql` berisi seluruh `final/` dengan urutan impor yang benar (01, 03, 02, 04, 05, 06, 07, 08): skema lengkap dengan CHECK constraint, view, function, procedure, trigger, event, hak akses, data awal (`tbl_roles`, `tbl_jenis_layanan`, `migrations`), dan **satu akun CEO awal**. Tidak ada data transaksi dan tidak ada `DEFINER`. File ini juga memasang `sql_mode` yang sama dengan koneksi Laravel, supaya routine dan trigger yang dibuat berperilaku sama dengan hasil `php artisan migrate`.

```bash
mysql -u root -e "CREATE DATABASE db_sji CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql -u root --comments db_sji < sql/db_sji_kosong.sql
```

Di phpMyAdmin: buat database baru (collation `utf8mb4_unicode_ci`), pilih database itu, buka tab **Import**, lalu pilih `sql/db_sji_kosong.sql`.

Akun awal untuk login pertama:

| Username | Password awal | Role |
|---|---|---|
| `ceo` | `CeoSji#Awal2026` | CEO |

Password ini hanya password awal untuk instalasi baru, bukan password asli siapa pun. Aplikasi **wajib** meminta password diganti saat login pertama (`must_change_password = 1`). Akun HRD, Operasional, dan Keuangan dibuat CEO lewat Manajemen User.

Diuji 29-11-2026: diimpor ke database baru `db_sji_cek` dan hasilnya 37 tabel, 54 FK, 29 CHECK (`SELECT COUNT(*) FROM information_schema.CHECK_CONSTRAINTS WHERE CONSTRAINT_SCHEMA='db_sji_cek'`), 10 view, 20 function, 13 procedure, 35 trigger, dan 2 event. `mysqldump --no-data --routines --triggers --events` dari database itu identik dengan `db_sji` (di luar jam mulai event). Semua view bisa dijalankan dan password akun CEO cocok.

> **Peringatan bagian 07 tetap berlaku** (lihat di atas): impor file ini ke database **selain** database aplikasi akan mencabut hak role atas database aplikasi. Setelah menguji di database lain, pulihkan dengan `php artisan tinker --execute 'App\Support\SqlKomponen::pasangHakAkses();'`.

> **File ini dibuat ulang dari `final/`, jangan diedit manual.** Setiap kali `final/` diekspor ulang, gabungkan lagi file ini supaya isinya sama.

#### Pengumpulan tugas: jangan pakai export phpMyAdmin

Export bawaan phpMyAdmin **tidak membawa CHECK constraint**, sehingga hasilnya kehilangan 29 CHECK yang menjaga data. Untuk pengumpulan, pakai `sql/db_sji_kosong.sql`, atau ekspor dengan `mysqldump`:

```bash
mysqldump -u root --routines --events --triggers db_sji > db_sji.sql
```

### Cara A — dari `final/` (cepat)

**Perhatikan urutannya:** `03_function` harus dijalankan **sebelum** `02_view`, karena view memanggil function seperti `fn_hitung_jam_kerja` dan MySQL memeriksa function itu saat view dibuat.

Opsi `--comments` membuat komentar di dalam body procedure, function, dan trigger ikut tersimpan. Tanpa opsi ini klien `mysql` membuang komentar tersebut, meskipun logikanya tetap sama.

```bash
mysql -u root -e "CREATE DATABASE db_sji CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql -u root --comments db_sji < sql/final/01_tabel.sql
mysql -u root --comments db_sji < sql/final/03_function.sql
mysql -u root --comments db_sji < sql/final/02_view.sql
mysql -u root --comments db_sji < sql/final/04_procedure.sql
mysql -u root --comments db_sji < sql/final/05_trigger.sql
mysql -u root --comments db_sji < sql/final/06_event.sql
mysql -u root --comments db_sji < sql/final/07_hak_akses.sql
mysql -u root --comments db_sji < sql/final/08_data_awal.sql
```

Kalau memakai phpMyAdmin, impor file satu per satu dengan urutan yang sama.

Langkah berikutnya:

1. Salin `.env`, isi `DB_DATABASE=db_sji`, lalu jalankan `php artisan key:generate`.
2. Jalankan `php artisan migrate`. Hasilnya harus *Nothing to migrate*, atau hanya migration yang lebih baru dari ekspor ini.
3. Buat akun login pertama lewat seeder atau perintah aplikasi.
4. Opsional, user MySQL per bagian: `php artisan sji:buat-user-db`. User aplikasi dengan hak terbatas: `php artisan sji:buat-user-db app`.

Aktifkan event scheduler supaya Alpha otomatis tercatat: `SET GLOBAL event_scheduler = ON;`, atau tambahkan `event_scheduler=ON` di `my.ini` agar tetap aktif setelah restart. Status sertifikat tidak butuh event karena dihitung saat dibaca oleh view `v_sertifikat_karyawan`.

Isi Cara A sama dengan `sql/db_sji_kosong.sql` (file gabungan dari 01–08 yang sama, ditambah akun CEO awal); hasil ujinya pada 29-11-2026 tertulis di bagian sebelumnya: 37 tabel, 54 FK, 29 CHECK, 10 view, 20 function, 13 procedure, 35 trigger, 2 event, identik dengan db_sji. Kalau mengimpor per file seperti di atas, tidak ada akun login; buat akun pertama sendiri.

### Cara B — dari migration (riwayat lengkap)

```bash
mysql -u root -e "CREATE DATABASE db_sji CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
php artisan migrate
```

Migration menjalankan seluruh riwayat `Komponen/` secara berurutan. Hasil akhirnya sama dengan `final/`.

## Database test (`db_sji_uji`)

Test yang memakai MySQL (`tests/Concerns/MemakaiDatabaseSji`) membaca nama database dari `DB_SJI_TEST_DATABASE` di `.env`. Bila kosong, test memakai `db_sji` sehingga data uji ikut tertulis ke database utama. Siapkan salinan terpisah:

```bash
mysql -u root -p -e "CREATE DATABASE db_sji_uji CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
# impor sql/final/01 ... 08 ke db_sji_uji dengan urutan seperti bagian Instalasi baru
```

Lalu isi `.env`: `DB_SJI_TEST_DATABASE=db_sji_uji` (contohnya ada di `.env.example`). Setiap ada migration baru, jalankan juga pada database uji: `php artisan migrate --database=mysql` dengan `DB_DATABASE=db_sji_uji`.

## Dokumentasi terkait

- `docs/optimasi-database.md`: indeks dan hasil EXPLAIN sebelum dan sesudah.
- `docs/backup-recovery.md`: `php artisan sji:backup-db` / `sji:restore-db`.
- `docs/teknologi-lanjutan.md`: JSON, partisi, FULLTEXT.
- `docs/keamanan-database.md`: role, GRANT, SQL SECURITY DEFINER, uji SQL injection.
