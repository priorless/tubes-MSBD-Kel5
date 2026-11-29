-- ============================================================
-- sql/db_sji_kosong.sql — Database SJI kosong yang lengkap dalam satu file.
--
-- Isi: seluruh sql/final dengan urutan impor yang benar (01 tabel, 03 function, 02 view, 04 procedure, 05 trigger,
-- 06 event, 07 hak akses, 08 data awal) ditambah satu akun CEO awal. Skema lengkap dengan PRIMARY/FOREIGN KEY,
-- CHECK constraint, indeks, kolom generated, dan partisi; tanpa data transaksi dan tanpa DEFINER.
-- File ini DIBUAT ULANG dari sql/final, jangan diedit manual (lihat sql/README.md).
--
-- Cara impor (database harus baru dan kosong):
--   mysql:      mysql -u root -e "CREATE DATABASE db_sji CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
--               mysql -u root --comments db_sji < sql/db_sji_kosong.sql
--   phpMyAdmin: buat database baru (utf8mb4_unicode_ci), pilih database itu, tab Import, pilih file ini.
--
-- PERHATIAN bagian 07 (hak akses): role MySQL berlaku untuk seluruh server dan bagian ini diawali REVOKE ALL.
-- Impor ke database selain yang dipakai aplikasi akan mencabut hak role atas database aplikasi; pulihkan dengan
-- php artisan tinker --execute 'App\Support\SqlKomponen::pasangHakAkses();'
--
-- Akun CEO awal: username ceo, password awal tertulis di sql/README.md, wajib diganti saat login pertama.
-- Aktifkan event scheduler agar event berjalan: SET GLOBAL event_scheduler = ON;
-- ============================================================

-- sql_mode sama dengan koneksi Laravel (config/database.php strict), agar procedure/function/trigger/event yang
-- dibuat di sini berperilaku sama persis dengan hasil php artisan migrate.
SET SESSION sql_mode = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- ############################################################
-- sql/final/01_tabel.sql
-- ############################################################

-- ============================================================
-- sql/final/01_tabel.sql — Struktur tabel
-- Diekspor dari database db_sji (MySQL 8) setelah migration terakhir (sql/Komponen/27). DEFINER dihapus agar bisa
-- diimpor di komputer lain. Urutan impor: lihat sql/README.md.
-- ============================================================

-- Charset koneksi saat impor: klien mysql di Windows memakai cp850 bila tidak diatur.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 0;

/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_absensi` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_karyawan` int NOT NULL,
  `id_penempatan` int DEFAULT NULL,
  `tgl` date NOT NULL,
  `jam_masuk` time DEFAULT NULL,
  `jam_keluar` time DEFAULT NULL,
  `status_kehadiran` enum('Hadir','Terlambat','Izin','Sakit','Cuti','Alpha') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Hadir',
  `menit_terlambat` smallint unsigned NOT NULL DEFAULT '0',
  `jam_lembur` int NOT NULL DEFAULT '0',
  `keterangan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `foto_masuk` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `foto_keluar` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_absensi_karyawan_tgl` (`id_karyawan`,`tgl`),
  UNIQUE KEY `uq_absensi_id_karyawan` (`id`,`id_karyawan`),
  KEY `idx_absensi_tgl` (`tgl`),
  KEY `fk_absensi_penempatan` (`id_penempatan`),
  CONSTRAINT `fk_absensi_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`),
  CONSTRAINT `fk_absensi_penempatan` FOREIGN KEY (`id_penempatan`) REFERENCES `tbl_penempatan` (`id`),
  CONSTRAINT `chk_absensi_jam_lembur` CHECK ((`jam_lembur` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_invoice` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nomor_invoice` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_klien` int NOT NULL,
  `periode_bulan` int NOT NULL,
  `periode_tahun` int NOT NULL,
  `jumlah_tenaga` int NOT NULL,
  `bpjs_metode` enum('Persentase') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bpjs_nilai` decimal(12,2) DEFAULT NULL,
  `sub_total` decimal(14,2) NOT NULL DEFAULT '0.00',
  `persen_fee` decimal(5,2) NOT NULL DEFAULT '0.00',
  `management_fee` decimal(14,2) NOT NULL DEFAULT '0.00',
  `ppn` decimal(14,2) NOT NULL DEFAULT '0.00',
  `total_tagihan` decimal(14,2) NOT NULL,
  `status` enum('Belum Lunas','Lunas') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Belum Lunas',
  `tgl_pembayaran` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_invoice_nomor` (`nomor_invoice`),
  UNIQUE KEY `uq_invoice_periode` (`id_klien`,`periode_bulan`,`periode_tahun`),
  KEY `idx_invoice_status` (`status`),
  CONSTRAINT `fk_invoice_klien` FOREIGN KEY (`id_klien`) REFERENCES `tbl_klien` (`id`),
  CONSTRAINT `chk_invoice_nominal` CHECK (((`sub_total` >= 0) and (`management_fee` >= 0) and (`ppn` >= 0) and (`total_tagihan` >= 0))),
  CONSTRAINT `chk_invoice_periode` CHECK ((`periode_bulan` between 1 and 12))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_invoice_catatan` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_invoice` int NOT NULL,
  `isi` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dibuat_oleh` int NOT NULL,
  `dibuat_pada` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `diubah_oleh` int DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_invoice_catatan_invoice` (`id_invoice`),
  KEY `fk_invoice_catatan_dibuat_oleh` (`dibuat_oleh`),
  KEY `fk_invoice_catatan_diubah_oleh` (`diubah_oleh`),
  CONSTRAINT `fk_invoice_catatan_dibuat_oleh` FOREIGN KEY (`dibuat_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_invoice_catatan_diubah_oleh` FOREIGN KEY (`diubah_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_invoice_catatan_invoice` FOREIGN KEY (`id_invoice`) REFERENCES `tbl_invoice` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_invoice_detail` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_invoice` int NOT NULL,
  `id_payroll` int NOT NULL,
  `id_karyawan` int NOT NULL,
  `nip` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nama` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jabatan` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `hari_klien` smallint unsigned NOT NULL,
  `hari_total` smallint unsigned NOT NULL,
  `gaji_pokok` decimal(14,2) NOT NULL DEFAULT '0.00',
  `tunjangan` decimal(14,2) NOT NULL DEFAULT '0.00',
  `upah_backup` decimal(14,2) NOT NULL DEFAULT '0.00',
  `upah_lembur` decimal(14,2) NOT NULL DEFAULT '0.00',
  `potongan_absen` decimal(14,2) NOT NULL DEFAULT '0.00',
  `biaya_tenaga_kerja` decimal(14,2) NOT NULL DEFAULT '0.00',
  `potongan_pinjaman` decimal(14,2) NOT NULL DEFAULT '0.00',
  `potongan_bpjs` decimal(14,2) NOT NULL DEFAULT '0.00',
  `pph21` decimal(14,2) NOT NULL DEFAULT '0.00',
  `total_penerimaan` decimal(14,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_invoice_detail_payroll` (`id_invoice`,`id_payroll`),
  KEY `idx_invoice_detail_payroll` (`id_payroll`),
  CONSTRAINT `fk_invoice_detail_invoice` FOREIGN KEY (`id_invoice`) REFERENCES `tbl_invoice` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_invoice_dokumen` (
  `id_invoice` int NOT NULL,
  `penerima` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hal` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `paragraf_pembuka` text COLLATE utf8mb4_unicode_ci,
  `paragraf_penutup` text COLLATE utf8mb4_unicode_ci,
  `salam_penutup` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `versi` int unsigned NOT NULL DEFAULT '0',
  `diubah_oleh` int DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id_invoice`),
  KEY `fk_invoice_dokumen_diubah_oleh` (`diubah_oleh`),
  CONSTRAINT `fk_invoice_dokumen_diubah_oleh` FOREIGN KEY (`diubah_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_invoice_dokumen_invoice` FOREIGN KEY (`id_invoice`) REFERENCES `tbl_invoice` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_invoice_dokumen_riwayat` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_invoice` int NOT NULL,
  `versi` int unsigned NOT NULL,
  `data_sebelum` json NOT NULL,
  `data_sesudah` json NOT NULL,
  `diubah_oleh` int NOT NULL,
  `waktu` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_invoice_riwayat_versi` (`id_invoice`,`versi`),
  KEY `fk_invoice_dokumen_riwayat_diubah_oleh` (`diubah_oleh`),
  CONSTRAINT `fk_invoice_dokumen_riwayat_diubah_oleh` FOREIGN KEY (`diubah_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_invoice_riwayat_invoice` FOREIGN KEY (`id_invoice`) REFERENCES `tbl_invoice` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_jadwal_kerja` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_penempatan` int NOT NULL,
  `tanggal_kerja` date NOT NULL,
  `status` enum('Kerja','Libur') COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_template_shift` int unsigned DEFAULT NULL,
  `nama_shift_snapshot` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `jam_masuk` time DEFAULT NULL,
  `jam_pulang` time DEFAULT NULL,
  `durasi_menit` smallint unsigned DEFAULT NULL,
  `id_karyawan_pengganti` int DEFAULT NULL,
  `dibuat_oleh` int DEFAULT NULL,
  `diubah_oleh` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_jadwal_penempatan_tanggal` (`id_penempatan`,`tanggal_kerja`),
  KEY `idx_jadwal_tanggal_penempatan` (`tanggal_kerja`,`id_penempatan`),
  KEY `fk_jadwal_template_shift` (`id_template_shift`),
  KEY `fk_jadwal_kerja_dibuat_oleh` (`dibuat_oleh`),
  KEY `fk_jadwal_kerja_diubah_oleh` (`diubah_oleh`),
  KEY `idx_jadwal_pengganti_tanggal` (`id_karyawan_pengganti`,`tanggal_kerja`),
  CONSTRAINT `fk_jadwal_kerja_dibuat_oleh` FOREIGN KEY (`dibuat_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_jadwal_kerja_diubah_oleh` FOREIGN KEY (`diubah_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_jadwal_penempatan` FOREIGN KEY (`id_penempatan`) REFERENCES `tbl_penempatan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_jadwal_pengganti` FOREIGN KEY (`id_karyawan_pengganti`) REFERENCES `tbl_karyawan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_jadwal_template_shift` FOREIGN KEY (`id_template_shift`) REFERENCES `tbl_template_shift` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_jadwal_pengganti_kerja` CHECK (((`id_karyawan_pengganti` is null) or (`status` = _utf8mb4'Kerja')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_jadwal_kerja_riwayat` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_jadwal_kerja` int unsigned NOT NULL,
  `aksi` enum('Dibuat','Diubah','Disalin') COLLATE utf8mb4_unicode_ci NOT NULL,
  `data_sebelum` json DEFAULT NULL,
  `data_sesudah` json NOT NULL,
  `status_sesudah` varchar(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS (json_unquote(json_extract(`data_sesudah`,_utf8mb4'$.status'))) STORED,
  `diubah_oleh` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_jadwal_riwayat_tanggal` (`id_jadwal_kerja`,`created_at`),
  KEY `fk_jadwal_kerja_riwayat_diubah_oleh` (`diubah_oleh`),
  KEY `idx_riwayat_status_sesudah` (`status_sesudah`,`created_at`),
  CONSTRAINT `fk_jadwal_kerja_riwayat_diubah_oleh` FOREIGN KEY (`diubah_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_jadwal_riwayat_jadwal` FOREIGN KEY (`id_jadwal_kerja`) REFERENCES `tbl_jadwal_kerja` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_jenis_layanan` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nama_layanan` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tarif_dasar` decimal(12,2) NOT NULL,
  `deskripsi` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_layanan_nama` (`nama_layanan`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_karyawan` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nip` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nama` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kategori` enum('Lapangan','Internal') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Lapangan',
  `id_jenis_layanan` int DEFAULT NULL,
  `gaji_pokok` decimal(12,2) DEFAULT NULL,
  `no_ktp` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tempat_lahir` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tgl_lahir` date NOT NULL,
  `jenis_kelamin` enum('L','P') COLLATE utf8mb4_unicode_ci NOT NULL,
  `status_pernikahan` enum('Belum Menikah','Menikah') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nama_ibu_kandung` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `jenis_jaminan_kesehatan` enum('BPJS','Asuransi Kesehatan Swasta') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `alamat` text COLLATE utf8mb4_unicode_ci,
  `no_telp` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `foto` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('Tersedia','Ditempatkan','Aktif','Cuti','Nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Tersedia',
  `tgl_masuk` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_karyawan_nip` (`nip`),
  UNIQUE KEY `uq_karyawan_ktp` (`no_ktp`),
  UNIQUE KEY `uq_karyawan_email` (`email`),
  KEY `idx_karyawan_nama` (`nama`),
  KEY `idx_karyawan_status` (`status`),
  KEY `idx_karyawan_kategori` (`kategori`),
  KEY `fk_karyawan_layanan` (`id_jenis_layanan`),
  FULLTEXT KEY `ft_karyawan_nama` (`nama`),
  CONSTRAINT `fk_karyawan_layanan` FOREIGN KEY (`id_jenis_layanan`) REFERENCES `tbl_jenis_layanan` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_klien` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kode_klien` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nama_perusahaan` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alamat` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `pic_nama` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pic_jabatan` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pic_telp` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pic_email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `management_fee` decimal(5,2) DEFAULT NULL COMMENT 'Persentase management fee; NULL = belum ditentukan',
  `bpjs_metode` enum('Persentase') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Metode BPJS default; NULL = belum ditentukan / tanpa BPJS',
  `bpjs_nilai` decimal(12,2) DEFAULT NULL COMMENT 'Persen (0-100) atau nominal rupiah per tenaga',
  `status` enum('Aktif','Nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Aktif',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_klien_kode` (`kode_klien`),
  FULLTEXT KEY `ft_klien_nama_perusahaan` (`nama_perusahaan`),
  CONSTRAINT `chk_klien_bpjs` CHECK (((((`bpjs_metode` is null) and (`bpjs_nilai` is null)) or ((`bpjs_metode` = _utf8mb4'Persentase') and (`bpjs_nilai` > 0) and (`bpjs_nilai` <= 100))) is true)),
  CONSTRAINT `chk_klien_kode` CHECK (regexp_like(`kode_klien`,_utf8mb4'^KL[0-9]{3,8}$',_utf8mb4'c')),
  CONSTRAINT `chk_klien_management_fee` CHECK (((`management_fee` is null) or (`management_fee` between 0 and 100)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_komponen_gaji` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_karyawan` int NOT NULL,
  `periode_bulan` tinyint unsigned NOT NULL,
  `periode_tahun` smallint unsigned NOT NULL,
  `gaji_pokok` decimal(12,2) DEFAULT NULL,
  `tunjangan` decimal(12,2) NOT NULL DEFAULT '0.00',
  `potongan_pinjaman` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_komponen_gaji_karyawan_periode` (`id_karyawan`,`periode_bulan`,`periode_tahun`),
  KEY `idx_komponen_gaji_periode` (`periode_tahun`,`periode_bulan`),
  CONSTRAINT `fk_komponen_gaji_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_komponen_gaji_nominal` CHECK ((((`gaji_pokok` is null) or (`gaji_pokok` >= 0)) and (`tunjangan` >= 0) and (`potongan_pinjaman` >= 0))),
  CONSTRAINT `chk_komponen_gaji_periode` CHECK ((`periode_bulan` between 1 and 12))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_kontrak` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_penempatan` int NOT NULL,
  `gaji_pokok` decimal(12,2) NOT NULL,
  `hari_kerja_per_bulan` int NOT NULL DEFAULT '25',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_kontrak_penempatan` (`id_penempatan`),
  CONSTRAINT `fk_kontrak_pen` FOREIGN KEY (`id_penempatan`) REFERENCES `tbl_penempatan` (`id`),
  CONSTRAINT `chk_kontrak_gaji` CHECK ((`gaji_pokok` >= 0)),
  CONSTRAINT `chk_kontrak_hari_kerja` CHECK ((`hari_kerja_per_bulan` between 1 and 31))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_koreksi_check_out` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_absensi` int NOT NULL,
  `id_absensi_menunggu` int unsigned GENERATED ALWAYS AS ((case when (`status` = _utf8mb4'Menunggu') then `id_absensi` end)) VIRTUAL,
  `jam_keluar` time NOT NULL,
  `alasan` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('Menunggu','Disetujui','Ditolak') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Menunggu',
  `catatan_keputusan` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `diajukan_oleh` int NOT NULL,
  `diproses_oleh` int DEFAULT NULL,
  `diproses_pada` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_koreksi_check_out_menunggu` (`id_absensi_menunggu`),
  KEY `idx_koreksi_check_out_status` (`status`,`created_at`),
  KEY `fk_koreksi_check_out_absensi` (`id_absensi`),
  KEY `fk_koreksi_check_out_pengaju` (`diajukan_oleh`),
  KEY `fk_koreksi_check_out_pemroses` (`diproses_oleh`),
  CONSTRAINT `fk_koreksi_check_out_absensi` FOREIGN KEY (`id_absensi`) REFERENCES `tbl_absensi` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_koreksi_check_out_pemroses` FOREIGN KEY (`diproses_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_koreksi_check_out_pengaju` FOREIGN KEY (`diajukan_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_koreksi_check_out_diproses` CHECK ((((`status` = _utf8mb4'Menunggu') and (`diproses_oleh` is null) and (`diproses_pada` is null)) or ((`status` <> _utf8mb4'Menunggu') and (`diproses_oleh` is not null) and (`diproses_pada` is not null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_laporan_aktivitas` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_absensi` int NOT NULL,
  `id_karyawan` int NOT NULL,
  `jenis` enum('Berkala','Perjalanan') COLLATE utf8mb4_unicode_ci NOT NULL,
  `periode_ke` smallint unsigned DEFAULT NULL,
  `periode_mulai` datetime DEFAULT NULL,
  `periode_selesai` datetime DEFAULT NULL,
  `tahapan` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `keterangan` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `foto_utama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `foto_koreksi` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `jumlah_upload` tinyint unsigned NOT NULL DEFAULT '1',
  `waktu_lapor` datetime NOT NULL,
  `waktu_koreksi` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_laporan_absensi_periode` (`id_absensi`,`periode_ke`),
  KEY `idx_laporan_karyawan_waktu` (`id_karyawan`,`waktu_lapor`),
  KEY `idx_laporan_absensi_karyawan` (`id_absensi`,`id_karyawan`),
  CONSTRAINT `fk_laporan_absensi_karyawan` FOREIGN KEY (`id_absensi`, `id_karyawan`) REFERENCES `tbl_absensi` (`id`, `id_karyawan`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_laporan_jenis` CHECK ((((`jenis` = _utf8mb4'Berkala') and (`periode_ke` is not null) and (`tahapan` is null)) or ((`jenis` = _utf8mb4'Perjalanan') and (`periode_ke` is null) and (`periode_mulai` is null) and (`periode_selesai` is null)))),
  CONSTRAINT `chk_laporan_jumlah_upload` CHECK ((`jumlah_upload` between 1 and 2)),
  CONSTRAINT `chk_laporan_koreksi` CHECK (((`jumlah_upload` = 2) = (`foto_koreksi` is not null)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_log_aktivitas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `waktu` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `id_user` int DEFAULT NULL,
  `nama_tabel` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `aksi` enum('INSERT','UPDATE','DELETE') COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_data` int DEFAULT NULL,
  `keterangan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`,`waktu`),
  KEY `idx_log_tabel_waktu` (`nama_tabel`,`waktu`),
  KEY `idx_log_user` (`id_user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100 PARTITION BY RANGE (unix_timestamp(`waktu`))
(PARTITION p2025 VALUES LESS THAN (1767200400) ENGINE = InnoDB,
 PARTITION p2026 VALUES LESS THAN (1798736400) ENGINE = InnoDB,
 PARTITION p2027 VALUES LESS THAN (1830272400) ENGINE = InnoDB,
 PARTITION p2028 VALUES LESS THAN (1861894800) ENGINE = InnoDB,
 PARTITION pmax VALUES LESS THAN MAXVALUE ENGINE = InnoDB) */;
CREATE TABLE `tbl_p2h` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_absensi` int NOT NULL,
  `id_karyawan` int NOT NULL,
  `foto_kendaraan_awal` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `waktu_pemeriksaan` datetime DEFAULT NULL,
  `kondisi_akhir` enum('Baik','Perlu Perhatian','Rusak') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `catatan_akhir` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `foto_kendaraan_akhir` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `waktu_selesai` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_p2h_absensi` (`id_absensi`),
  KEY `idx_p2h_absensi_karyawan` (`id_absensi`,`id_karyawan`),
  KEY `fk_p2h_karyawan` (`id_karyawan`),
  CONSTRAINT `fk_p2h_absensi_karyawan` FOREIGN KEY (`id_absensi`, `id_karyawan`) REFERENCES `tbl_absensi` (`id`, `id_karyawan`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_p2h_item` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_p2h` int unsigned NOT NULL,
  `komponen` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kondisi` enum('Baik','Perlu Perhatian','Rusak') COLLATE utf8mb4_unicode_ci NOT NULL,
  `keterangan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_p2h_item_komponen` (`id_p2h`,`komponen`),
  CONSTRAINT `fk_p2h_item_p2h` FOREIGN KEY (`id_p2h`) REFERENCES `tbl_p2h` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_payroll` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_karyawan` int NOT NULL,
  `periode_bulan` int NOT NULL,
  `periode_tahun` int NOT NULL,
  `gaji_pokok` decimal(12,2) NOT NULL,
  `total_lembur` decimal(12,2) NOT NULL DEFAULT '0.00',
  `potongan_absen` decimal(12,2) NOT NULL DEFAULT '0.00',
  `hari_wajib` smallint unsigned DEFAULT NULL,
  `hari_masuk` smallint unsigned DEFAULT NULL,
  `hari_absen` smallint unsigned DEFAULT NULL,
  `id_klien_bpjs` int DEFAULT NULL,
  `bpjs_metode` enum('Persentase') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bpjs_nilai` decimal(12,2) DEFAULT NULL,
  `potongan_bpjs` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_gaji` decimal(12,2) GENERATED ALWAYS AS (((((`gaji_pokok` + `komponen_tunjangan`) + `upah_backup`) + `total_lembur`) - (((`potongan_absen` + `potongan_bpjs`) + `potongan_pinjaman`) + `pph21`))) STORED NOT NULL,
  `status_bayar` enum('Belum Dibayar','Sudah Lunas') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Belum Dibayar',
  `tgl_bayar` date DEFAULT NULL,
  `komponen_tunjangan` decimal(12,2) NOT NULL DEFAULT '0.00',
  `upah_backup` decimal(12,2) NOT NULL DEFAULT '0.00',
  `potongan_pinjaman` decimal(12,2) NOT NULL DEFAULT '0.00',
  `pph21` decimal(12,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_payroll_periode` (`id_karyawan`,`periode_bulan`,`periode_tahun`),
  KEY `idx_payroll_periode` (`periode_bulan`,`periode_tahun`),
  KEY `idx_payroll_klien_bpjs_periode` (`id_klien_bpjs`,`periode_tahun`,`periode_bulan`),
  CONSTRAINT `fk_payroll_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`),
  CONSTRAINT `fk_payroll_klien_bpjs` FOREIGN KEY (`id_klien_bpjs`) REFERENCES `tbl_klien` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `chk_payroll_nominal` CHECK (((`gaji_pokok` >= 0) and (`total_lembur` >= 0) and (`potongan_absen` >= 0) and (`komponen_tunjangan` >= 0) and (`upah_backup` >= 0) and (`potongan_pinjaman` >= 0) and (`potongan_bpjs` >= 0))),
  CONSTRAINT `chk_payroll_periode` CHECK ((`periode_bulan` between 1 and 12))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_penempatan` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_karyawan` int NOT NULL,
  `id_klien` int NOT NULL,
  `lokasi_kerja` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jam_datang` time DEFAULT NULL,
  `jam_pulang` time DEFAULT NULL,
  `tgl_mulai` date NOT NULL,
  `tgl_selesai` date DEFAULT NULL,
  `status` enum('Aktif','Selesai','Rotasi') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Aktif',
  `dibuat_oleh` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_penempatan_status` (`status`),
  KEY `fk_pen_user` (`dibuat_oleh`),
  KEY `fk_pen_karyawan` (`id_karyawan`),
  KEY `fk_pen_klien` (`id_klien`),
  KEY `idx_penempatan_karyawan_status` (`id_karyawan`,`status`),
  KEY `idx_penempatan_klien_status_mulai` (`id_klien`,`status`,`tgl_mulai`),
  CONSTRAINT `fk_pen_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`),
  CONSTRAINT `fk_pen_klien` FOREIGN KEY (`id_klien`) REFERENCES `tbl_klien` (`id`),
  CONSTRAINT `fk_pen_user` FOREIGN KEY (`dibuat_oleh`) REFERENCES `tbl_users` (`id`),
  CONSTRAINT `chk_penempatan_tanggal` CHECK (((`tgl_selesai` is null) or (`tgl_selesai` >= `tgl_mulai`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_pengajuan_ketidakhadiran` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_karyawan` int NOT NULL,
  `jenis` enum('Izin','Sakit','Cuti') COLLATE utf8mb4_unicode_ci NOT NULL,
  `tgl_mulai` date NOT NULL,
  `tgl_selesai` date NOT NULL,
  `alasan` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_bukti` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('Menunggu','Disetujui','Ditolak','Dibatalkan') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Menunggu',
  `catatan_keputusan` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `diproses_oleh` int DEFAULT NULL,
  `diproses_pada` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pengajuan_ketidakhadiran_karyawan` (`id_karyawan`,`tgl_mulai`),
  KEY `idx_pengajuan_ketidakhadiran_status` (`status`,`created_at`),
  KEY `fk_pengajuan_ketidakhadiran_pemroses` (`diproses_oleh`),
  CONSTRAINT `fk_pengajuan_ketidakhadiran_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_pengajuan_ketidakhadiran_pemroses` FOREIGN KEY (`diproses_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_pengajuan_ketidakhadiran_diproses` CHECK ((((`status` = _utf8mb4'Menunggu') and (`diproses_oleh` is null) and (`diproses_pada` is null)) or ((`status` = _utf8mb4'Disetujui') and (`diproses_oleh` is not null) and (`diproses_pada` is not null)) or ((`status` = _utf8mb4'Ditolak') and (`diproses_oleh` is not null) and (`diproses_pada` is not null) and (`catatan_keputusan` is not null)) or ((`status` = _utf8mb4'Dibatalkan') and (`diproses_oleh` is null) and (`diproses_pada` is not null)))),
  CONSTRAINT `chk_pengajuan_ketidakhadiran_tanggal` CHECK (((`tgl_selesai` >= `tgl_mulai`) and ((to_days(`tgl_selesai`) - to_days(`tgl_mulai`)) < 31)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_pertukaran_shift` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_karyawan_pengaju` int NOT NULL,
  `id_karyawan_rekan` int NOT NULL,
  `id_jadwal_pengaju` int unsigned NOT NULL,
  `id_jadwal_aktif` int unsigned GENERATED ALWAYS AS ((case when (`status` in (_utf8mb4'Menunggu',_utf8mb4'Disetujui')) then `id_jadwal_pengaju` end)) VIRTUAL,
  `tanggal_kerja` date NOT NULL,
  `snapshot_pengaju` json NOT NULL,
  `alasan` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('Menunggu','Disetujui','Ditolak','Dibatalkan','Kedaluwarsa') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Menunggu',
  `status_rekan` enum('Menunggu','Diterima','Ditolak') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Menunggu',
  `catatan_rekan` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ditanggapi_rekan_pada` timestamp NULL DEFAULT NULL,
  `catatan_keputusan` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `diproses_oleh` int DEFAULT NULL,
  `diproses_pada` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pertukaran_jadwal_aktif` (`id_jadwal_aktif`),
  KEY `idx_pertukaran_status_tanggal` (`status`,`tanggal_kerja`),
  KEY `idx_pertukaran_pengaju` (`id_karyawan_pengaju`,`created_at`),
  KEY `fk_pertukaran_jadwal_pengaju` (`id_jadwal_pengaju`),
  KEY `fk_pertukaran_shift_diproses_oleh` (`diproses_oleh`),
  KEY `idx_pertukaran_rekan` (`id_karyawan_rekan`,`created_at`),
  CONSTRAINT `fk_pertukaran_jadwal_pengaju` FOREIGN KEY (`id_jadwal_pengaju`) REFERENCES `tbl_jadwal_kerja` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_pertukaran_pengaju` FOREIGN KEY (`id_karyawan_pengaju`) REFERENCES `tbl_karyawan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_pertukaran_rekan` FOREIGN KEY (`id_karyawan_rekan`) REFERENCES `tbl_karyawan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_pertukaran_shift_diproses_oleh` FOREIGN KEY (`diproses_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_pertukaran_beda_karyawan` CHECK ((`id_karyawan_pengaju` <> `id_karyawan_rekan`)),
  CONSTRAINT `chk_pertukaran_diproses` CHECK ((((`status` = _utf8mb4'Menunggu') and (`diproses_oleh` is null) and (`diproses_pada` is null)) or ((`status` = _utf8mb4'Disetujui') and (`diproses_oleh` is not null) and (`diproses_pada` is not null)) or ((`status` = _utf8mb4'Dibatalkan') and (`diproses_pada` is not null)) or ((`status` = _utf8mb4'Ditolak') and (`diproses_pada` is not null) and ((`diproses_oleh` is not null) or (`status_rekan` = _utf8mb4'Ditolak'))) or ((`status` = _utf8mb4'Kedaluwarsa') and (`diproses_oleh` is null) and (`diproses_pada` is not null)))),
  CONSTRAINT `chk_pertukaran_rekan` CHECK ((((`status_rekan` = _utf8mb4'Menunggu') = (`ditanggapi_rekan_pada` is null)) and ((`status_rekan` <> _utf8mb4'Ditolak') or (`status` = _utf8mb4'Ditolak')) and ((`status` <> _utf8mb4'Disetujui') or (`status_rekan` = _utf8mb4'Diterima'))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_roles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nama_role` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `deskripsi` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_roles_nama` (`nama_role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_sertifikat` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_karyawan` int NOT NULL,
  `nama_dokumen` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nomor_dokumen` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tgl_terbit` date NOT NULL,
  `tgl_kadaluarsa` date NOT NULL,
  `file_upload` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_sert_karyawan` (`id_karyawan`),
  KEY `idx_sertifikat_kadaluarsa` (`tgl_kadaluarsa`),
  CONSTRAINT `fk_sert_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`),
  CONSTRAINT `chk_sertifikat_tanggal` CHECK ((`tgl_kadaluarsa` > `tgl_terbit`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_template_jadwal` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `nama_template` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jenis` enum('Pribadi','Bersama') COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_karyawan` int DEFAULT NULL,
  `id_klien` int DEFAULT NULL,
  `id_jenis_layanan` int DEFAULT NULL,
  `keterangan` text COLLATE utf8mb4_unicode_ci,
  `status` enum('Aktif','Nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Aktif',
  `dibuat_oleh` int DEFAULT NULL,
  `diubah_oleh` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_template_jadwal_nama` (`nama_template`),
  KEY `idx_template_jadwal_jenis_status` (`jenis`,`status`),
  KEY `idx_template_jadwal_karyawan` (`id_karyawan`,`status`),
  KEY `idx_template_jadwal_klien` (`id_klien`,`status`),
  KEY `fk_template_jadwal_layanan` (`id_jenis_layanan`),
  KEY `fk_template_jadwal_dibuat_oleh` (`dibuat_oleh`),
  KEY `fk_template_jadwal_diubah_oleh` (`diubah_oleh`),
  CONSTRAINT `fk_template_jadwal_dibuat_oleh` FOREIGN KEY (`dibuat_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_template_jadwal_diubah_oleh` FOREIGN KEY (`diubah_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_template_jadwal_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_template_jadwal_klien` FOREIGN KEY (`id_klien`) REFERENCES `tbl_klien` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_template_jadwal_layanan` FOREIGN KEY (`id_jenis_layanan`) REFERENCES `tbl_jenis_layanan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_template_jadwal_pemilik` CHECK ((((`jenis` = _utf8mb4'Pribadi') and (`id_karyawan` is not null) and (`id_klien` is null) and (`id_jenis_layanan` is null)) or ((`jenis` = _utf8mb4'Bersama') and (`id_karyawan` is null) and (`id_klien` is not null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_template_jadwal_detail` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_template_jadwal` int unsigned NOT NULL,
  `hari_ke` tinyint unsigned NOT NULL,
  `status` enum('Kerja','Libur') COLLATE utf8mb4_unicode_ci NOT NULL,
  `jam_masuk` time DEFAULT NULL,
  `jam_pulang` time DEFAULT NULL,
  `durasi_menit` smallint unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_template_jadwal_detail_hari` (`id_template_jadwal`,`hari_ke`),
  CONSTRAINT `fk_template_jadwal_detail_template` FOREIGN KEY (`id_template_jadwal`) REFERENCES `tbl_template_jadwal` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_template_jadwal_detail_hari` CHECK ((`hari_ke` between 1 and 31)),
  CONSTRAINT `chk_template_jadwal_detail_jam` CHECK ((((`status` = _utf8mb4'Libur') and (`jam_masuk` is null) and (`jam_pulang` is null) and (`durasi_menit` is null)) or ((`status` = _utf8mb4'Kerja') and (`jam_masuk` is not null) and (`jam_pulang` is not null) and (`durasi_menit` between 1 and 1439))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_template_jadwal_penerapan` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_template_jadwal` int unsigned NOT NULL,
  `id_karyawan` int NOT NULL,
  `id_penempatan` int NOT NULL,
  `bulan_tujuan` date NOT NULL,
  `mode_konflik` enum('Lewati','Timpa') COLLATE utf8mb4_unicode_ci NOT NULL,
  `jumlah_dibuat` smallint unsigned NOT NULL DEFAULT '0',
  `jumlah_ditimpa` smallint unsigned NOT NULL DEFAULT '0',
  `jumlah_dilewati` smallint unsigned NOT NULL DEFAULT '0',
  `diterapkan_oleh` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_penerapan_template` (`id_template_jadwal`,`created_at`),
  KEY `idx_penerapan_karyawan_bulan` (`id_karyawan`,`bulan_tujuan`),
  KEY `fk_penerapan_penempatan` (`id_penempatan`),
  KEY `fk_template_jadwal_penerapan_diterapkan_oleh` (`diterapkan_oleh`),
  CONSTRAINT `fk_penerapan_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_penerapan_penempatan` FOREIGN KEY (`id_penempatan`) REFERENCES `tbl_penempatan` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_penerapan_template` FOREIGN KEY (`id_template_jadwal`) REFERENCES `tbl_template_jadwal` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_template_jadwal_penerapan_diterapkan_oleh` FOREIGN KEY (`diterapkan_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `chk_penerapan_bulan` CHECK ((dayofmonth(`bulan_tujuan`) = 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_template_shift` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_klien` int NOT NULL,
  `nama_shift` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jam_masuk` time NOT NULL,
  `jam_pulang` time NOT NULL,
  `durasi_menit` smallint unsigned NOT NULL,
  `status` enum('Aktif','Nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Aktif',
  `dibuat_oleh` int DEFAULT NULL,
  `diubah_oleh` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_template_shift_klien_nama` (`id_klien`,`nama_shift`),
  KEY `idx_template_shift_klien_status` (`id_klien`,`status`),
  KEY `fk_template_shift_dibuat_oleh` (`dibuat_oleh`),
  KEY `fk_template_shift_diubah_oleh` (`diubah_oleh`),
  CONSTRAINT `fk_template_shift_dibuat_oleh` FOREIGN KEY (`dibuat_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_template_shift_diubah_oleh` FOREIGN KEY (`diubah_oleh`) REFERENCES `tbl_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_template_shift_klien` FOREIGN KEY (`id_klien`) REFERENCES `tbl_klien` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `tbl_users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_karyawan` int DEFAULT NULL,
  `nama` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_role` int NOT NULL,
  `status` enum('Aktif','Nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Aktif',
  `must_change_password` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`),
  UNIQUE KEY `uq_users_karyawan` (`id_karyawan`),
  KEY `fk_users_role` (`id_role`),
  CONSTRAINT `fk_users_karyawan` FOREIGN KEY (`id_karyawan`) REFERENCES `tbl_karyawan` (`id`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`id_role`) REFERENCES `tbl_roles` (`id`),
  CONSTRAINT `chk_users_identitas` CHECK (((`id_karyawan` is not null) or (`nama` is not null)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;

SET FOREIGN_KEY_CHECKS = 1;

-- ############################################################
-- sql/final/03_function.sql
-- ############################################################

-- ============================================================
-- sql/final/03_function.sql — Function
-- Diekspor dari database db_sji (MySQL 8) setelah migration terakhir (sql/Komponen/27). DEFINER dihapus agar bisa
-- diimpor di komputer lain. Urutan impor: lihat sql/README.md.
-- ============================================================

-- Charset koneksi saat impor: klien mysql di Windows memakai cp850 bila tidak diatur.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

DELIMITER //

DROP FUNCTION IF EXISTS `fn_gaji_pokok_berlaku` //
CREATE FUNCTION `fn_gaji_pokok_berlaku`(p_id_karyawan INT, p_bulan INT, p_tahun INT) RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
  RETURN (
    SELECT gaji_pokok FROM tbl_komponen_gaji
    WHERE id_karyawan = p_id_karyawan
      AND gaji_pokok IS NOT NULL
      AND periode_tahun * 12 + periode_bulan <= p_tahun * 12 + p_bulan
    ORDER BY periode_tahun DESC, periode_bulan DESC
    LIMIT 1
  );
END //

DROP FUNCTION IF EXISTS `fn_hari_kerja_kontrak` //
CREATE FUNCTION `fn_hari_kerja_kontrak`(p_id_karyawan INT, p_awal DATE, p_akhir DATE) RETURNS int
    READS SQL DATA
BEGIN
  -- Hari kerja per bulan dari kontrak penempatan terbaru dalam periode (sama dengan sp_generate_payroll_bulanan).
  RETURN (
    SELECT c.hari_kerja_per_bulan
    FROM tbl_kontrak c JOIN tbl_penempatan p ON c.id_penempatan = p.id
    WHERE p.id_karyawan = p_id_karyawan
      AND p.tgl_mulai <= p_akhir
      AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= p_awal)
    ORDER BY p.tgl_mulai DESC, p.id DESC, c.id DESC
    LIMIT 1
  );
END //

DROP FUNCTION IF EXISTS `fn_hari_kerja_roster_klien` //
CREATE FUNCTION `fn_hari_kerja_roster_klien`(p_id_karyawan INT, p_id_klien INT, p_awal DATE, p_akhir DATE) RETURNS int
    READS SQL DATA
BEGIN
  -- Tanggal berstatus Kerja di roster, lintas penempatan; satu tanggal dihitung sekali.
  -- Jadwal yang digantikan rekan (backup shift) bukan hari wajib pemilik jadwal.
  RETURN (
    SELECT COUNT(DISTINCT j.tanggal_kerja)
    FROM tbl_jadwal_kerja j
    JOIN tbl_penempatan p ON p.id = j.id_penempatan
    WHERE p.id_karyawan = p_id_karyawan
      AND (p_id_klien IS NULL OR p.id_klien = p_id_klien)
      AND j.status = 'Kerja'
      AND j.id_karyawan_pengganti IS NULL
      AND j.tanggal_kerja BETWEEN p_awal AND p_akhir
      AND j.tanggal_kerja >= p.tgl_mulai
      AND (p.tgl_selesai IS NULL OR j.tanggal_kerja <= p.tgl_selesai)
  );
END //

DROP FUNCTION IF EXISTS `fn_hari_penempatan` //
CREATE FUNCTION `fn_hari_penempatan`(p_id_karyawan INT, p_id_klien INT, p_awal DATE, p_akhir DATE) RETURNS int
    READS SQL DATA
BEGIN
  RETURN (
    WITH RECURSIVE hari AS (
      SELECT p_awal AS tgl
      UNION ALL
      SELECT DATE_ADD(tgl, INTERVAL 1 DAY) FROM hari WHERE tgl < p_akhir
    )
    SELECT COUNT(*) FROM hari h
    WHERE EXISTS (
      SELECT 1 FROM tbl_penempatan p
      WHERE p.id_karyawan = p_id_karyawan
        AND (p_id_klien IS NULL OR p.id_klien = p_id_klien)
        AND p.tgl_mulai <= h.tgl
        AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= h.tgl)
    )
  );
END //

DROP FUNCTION IF EXISTS `fn_hari_tanpa_jadwal_klien` //
CREATE FUNCTION `fn_hari_tanpa_jadwal_klien`(p_id_karyawan INT, p_id_klien INT, p_awal DATE, p_akhir DATE) RETURNS int
    READS SQL DATA
BEGIN
  -- Hari dalam masa penempatan yang belum punya baris jadwal (Kerja maupun Libur). Baris jadwal di luar masa
  -- penempatannya (sisa sebelum penempatan diperpendek oleh rotasi) tidak dihitung, sama dengan fn_hari_kerja_roster_klien.
  -- Hari ketika karyawan bertugas sebagai pengganti (backup shift) juga tidak dihitung: hari itu dibayar upah_backup.
  RETURN (
    WITH RECURSIVE hari AS (
      SELECT p_awal AS tgl
      UNION ALL
      SELECT DATE_ADD(tgl, INTERVAL 1 DAY) FROM hari WHERE tgl < p_akhir
    )
    SELECT COUNT(*) FROM hari h
    WHERE EXISTS (
      SELECT 1 FROM tbl_penempatan p
      WHERE p.id_karyawan = p_id_karyawan
        AND (p_id_klien IS NULL OR p.id_klien = p_id_klien)
        AND p.tgl_mulai <= h.tgl
        AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= h.tgl)
    )
    AND NOT EXISTS (
      SELECT 1 FROM tbl_jadwal_kerja j
      JOIN tbl_penempatan p ON p.id = j.id_penempatan
      WHERE p.id_karyawan = p_id_karyawan
        AND (p_id_klien IS NULL OR p.id_klien = p_id_klien)
        AND j.tanggal_kerja = h.tgl
        AND j.tanggal_kerja >= p.tgl_mulai
        AND (p.tgl_selesai IS NULL OR j.tanggal_kerja <= p.tgl_selesai)
    )
    AND NOT EXISTS (
      SELECT 1 FROM tbl_jadwal_kerja jb
      WHERE jb.id_karyawan_pengganti = p_id_karyawan AND jb.tanggal_kerja = h.tgl
    )
  );
END //

DROP FUNCTION IF EXISTS `fn_hari_wajib_roster` //
CREATE FUNCTION `fn_hari_wajib_roster`(p_id_karyawan INT, p_id_klien INT, p_awal DATE, p_akhir DATE, p_hari_kerja INT) RETURNS int
    READS SQL DATA
BEGIN
  -- Hari Kerja di roster + hari tanpa jadwal yang diprorata dengan hari kerja kontrak (rumus lama).
  RETURN fn_hari_kerja_roster_klien(p_id_karyawan, p_id_klien, p_awal, p_akhir)
       + ROUND(COALESCE(p_hari_kerja, 0) * fn_hari_tanpa_jadwal_klien(p_id_karyawan, p_id_klien, p_awal, p_akhir) / DAY(LAST_DAY(p_awal)));
END //

DROP FUNCTION IF EXISTS `fn_hitung_jam_kerja` //
CREATE FUNCTION `fn_hitung_jam_kerja`(p_jam_masuk TIME, p_jam_keluar TIME) RETURNS int
    DETERMINISTIC
BEGIN
  RETURN FLOOR(MOD(TIME_TO_SEC(p_jam_keluar) - TIME_TO_SEC(p_jam_masuk) + 86400, 86400) / 3600);
END //

DROP FUNCTION IF EXISTS `fn_hitung_potongan_absen` //
CREATE FUNCTION `fn_hitung_potongan_absen`(
  p_gaji_pokok DECIMAL(12,2), p_hari_kerja INT, p_jumlah_absen INT) RETURNS decimal(12,2)
    DETERMINISTIC
BEGIN
  RETURN ROUND((p_gaji_pokok / p_hari_kerja) * p_jumlah_absen, 2);
END //

DROP FUNCTION IF EXISTS `fn_id_absensi_aktif` //
CREATE FUNCTION `fn_id_absensi_aktif`(p_id_karyawan INT) RETURNS int
    READS SQL DATA
BEGIN
  RETURN (
    SELECT id FROM tbl_absensi
    WHERE id_karyawan = p_id_karyawan
      AND (tgl = CURDATE()
           OR (tgl = CURDATE() - INTERVAL 1 DAY
               AND jam_masuk IS NOT NULL AND jam_keluar IS NULL
               AND TIMESTAMP(tgl, jam_masuk) >= NOW() - INTERVAL 16 HOUR))
    ORDER BY tgl DESC
    LIMIT 1
  );
END //

DROP FUNCTION IF EXISTS `fn_jadwal_absensi` //
CREATE FUNCTION `fn_jadwal_absensi`(p_id_penempatan INT, p_tgl DATE, p_jenis VARCHAR(6)) RETURNS time
    READS SQL DATA
BEGIN
  DECLARE v_status VARCHAR(10) DEFAULT NULL;

  IF p_id_penempatan IS NULL THEN
    RETURN NULL;
  END IF;

  -- Subquery skalar (bukan SELECT ... INTO) agar tanggal tanpa jadwal tidak memicu kondisi NOT FOUND.
  -- (id_penempatan, tanggal_kerja) unik, jadwal paling banyak satu baris.
  IF p_tgl IS NOT NULL THEN
    SET v_status = (SELECT j.status FROM tbl_jadwal_kerja j
                    WHERE j.id_penempatan = p_id_penempatan AND j.tanggal_kerja = p_tgl);
  END IF;

  IF v_status = 'Kerja' THEN
    RETURN (SELECT IF(p_jenis = 'pulang', j.jam_pulang, j.jam_masuk) FROM tbl_jadwal_kerja j
            WHERE j.id_penempatan = p_id_penempatan AND j.tanggal_kerja = p_tgl);
  END IF;

  IF v_status = 'Libur' THEN
    RETURN NULL;
  END IF;

  RETURN (
    SELECT IF(p_jenis = 'pulang', jam_pulang, jam_datang)
    FROM tbl_penempatan WHERE id = p_id_penempatan
  );
END //

DROP FUNCTION IF EXISTS `fn_menit_terlambat` //
CREATE FUNCTION `fn_menit_terlambat`(p_jadwal TIME, p_jam_masuk TIME) RETURNS int
    DETERMINISTIC
BEGIN
  IF p_jadwal IS NULL OR p_jam_masuk IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN FLOOR((MOD(TIME_TO_SEC(p_jam_masuk) - TIME_TO_SEC(p_jadwal) + 86400 + 43200, 86400) - 43200) / 60);
END //

DROP FUNCTION IF EXISTS `fn_pph21_pasal17` //
CREATE FUNCTION `fn_pph21_pasal17`(p_pkp DECIMAL(15,2)) RETURNS decimal(15,2)
    DETERMINISTIC
BEGIN
  DECLARE v_pkp DECIMAL(15,2) DEFAULT GREATEST(0, p_pkp);
  RETURN ROUND(
      LEAST(v_pkp, 60000000) * 0.05
    + GREATEST(LEAST(v_pkp, 250000000) - 60000000, 0) * 0.15
    + GREATEST(LEAST(v_pkp, 500000000) - 250000000, 0) * 0.25
    + GREATEST(LEAST(v_pkp, 5000000000) - 500000000, 0) * 0.30
    + GREATEST(v_pkp - 5000000000, 0) * 0.35, 0);
END //

DROP FUNCTION IF EXISTS `fn_ptkp_tahunan` //
CREATE FUNCTION `fn_ptkp_tahunan`(p_id_karyawan INT) RETURNS decimal(15,2)
    READS SQL DATA
BEGIN
  RETURN IF(
    (SELECT status_pernikahan = 'Menikah' AND jenis_kelamin = 'L' FROM tbl_karyawan WHERE id = p_id_karyawan) = 1,
    58500000, 54000000);
END //

DROP FUNCTION IF EXISTS `fn_sisa_hari_dokumen` //
CREATE FUNCTION `fn_sisa_hari_dokumen`(p_tgl_kadaluarsa DATE) RETURNS int
    DETERMINISTIC
BEGIN
  RETURN GREATEST(0, DATEDIFF(p_tgl_kadaluarsa, CURDATE()));
END //

DROP FUNCTION IF EXISTS `fn_status_roster` //
CREATE FUNCTION `fn_status_roster`(p_id_karyawan INT, p_tgl DATE) RETURNS varchar(5) CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci
    READS SQL DATA
BEGIN
  -- 'Kerja' bila ada jadwal Kerja miliknya sendiri (tidak digantikan) di penempatan mana pun pada tanggal itu.
  -- 'Libur' bila hanya Libur, jadwalnya digantikan rekan, atau ia bertugas sebagai pengganti (backup shift),
  -- sehingga absensi backup dibayar sebagai upah_backup. NULL bila belum dijadwalkan.
  RETURN (
    SELECT CASE WHEN SUM(j.status = 'Kerja' AND j.id_karyawan_pengganti IS NULL AND p.id_karyawan = p_id_karyawan) > 0 THEN 'Kerja'
                WHEN COUNT(*) > 0 THEN 'Libur' END
    FROM tbl_jadwal_kerja j
    JOIN tbl_penempatan p ON p.id = j.id_penempatan
    WHERE (p.id_karyawan = p_id_karyawan OR j.id_karyawan_pengganti = p_id_karyawan) AND j.tanggal_kerja = p_tgl
  );
END //

DROP FUNCTION IF EXISTS `fn_sumber_jadwal_absensi` //
CREATE FUNCTION `fn_sumber_jadwal_absensi`(p_id_penempatan INT, p_tgl DATE) RETURNS varchar(15) CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci
    READS SQL DATA
BEGIN
  DECLARE v_status VARCHAR(10) DEFAULT NULL;

  IF p_id_penempatan IS NULL THEN
    RETURN NULL;
  END IF;

  SET v_status = (SELECT j.status FROM tbl_jadwal_kerja j
                  WHERE j.id_penempatan = p_id_penempatan AND j.tanggal_kerja = p_tgl);

  RETURN CASE v_status WHEN 'Kerja' THEN 'Jadwal Harian' WHEN 'Libur' THEN 'Libur' ELSE 'Penempatan' END;
END //

DROP FUNCTION IF EXISTS `fn_tarif_ter_a` //
CREATE FUNCTION `fn_tarif_ter_a`(p_bruto DECIMAL(15,2)) RETURNS decimal(5,2)
    DETERMINISTIC
BEGIN
  RETURN CASE
    WHEN p_bruto <= 5400000 THEN 0
    WHEN p_bruto <= 5650000 THEN 0.25
    WHEN p_bruto <= 5950000 THEN 0.5
    WHEN p_bruto <= 6300000 THEN 0.75
    WHEN p_bruto <= 6750000 THEN 1
    WHEN p_bruto <= 7500000 THEN 1.25
    WHEN p_bruto <= 8550000 THEN 1.5
    WHEN p_bruto <= 9650000 THEN 1.75
    WHEN p_bruto <= 10050000 THEN 2
    WHEN p_bruto <= 10350000 THEN 2.25
    WHEN p_bruto <= 10700000 THEN 2.5
    WHEN p_bruto <= 11050000 THEN 3
    WHEN p_bruto <= 11600000 THEN 3.5
    WHEN p_bruto <= 12500000 THEN 4
    WHEN p_bruto <= 13750000 THEN 5
    WHEN p_bruto <= 15100000 THEN 6
    WHEN p_bruto <= 16950000 THEN 7
    WHEN p_bruto <= 19750000 THEN 8
    WHEN p_bruto <= 24150000 THEN 9
    WHEN p_bruto <= 26450000 THEN 10
    WHEN p_bruto <= 28000000 THEN 11
    WHEN p_bruto <= 30050000 THEN 12
    WHEN p_bruto <= 32400000 THEN 13
    WHEN p_bruto <= 35400000 THEN 14
    WHEN p_bruto <= 39100000 THEN 15
    WHEN p_bruto <= 43850000 THEN 16
    WHEN p_bruto <= 47800000 THEN 17
    WHEN p_bruto <= 51400000 THEN 18
    WHEN p_bruto <= 56300000 THEN 19
    WHEN p_bruto <= 62200000 THEN 20
    WHEN p_bruto <= 68600000 THEN 21
    WHEN p_bruto <= 77500000 THEN 22
    WHEN p_bruto <= 89000000 THEN 23
    WHEN p_bruto <= 103000000 THEN 24
    WHEN p_bruto <= 125000000 THEN 25
    WHEN p_bruto <= 157000000 THEN 26
    WHEN p_bruto <= 206000000 THEN 27
    WHEN p_bruto <= 337000000 THEN 28
    WHEN p_bruto <= 454000000 THEN 29
    WHEN p_bruto <= 550000000 THEN 30
    WHEN p_bruto <= 695000000 THEN 31
    WHEN p_bruto <= 910000000 THEN 32
    WHEN p_bruto <= 1400000000 THEN 33
    ELSE 34
  END;
END //

DROP FUNCTION IF EXISTS `fn_total_hari_klien` //
CREATE FUNCTION `fn_total_hari_klien`(p_id_karyawan INT, p_awal DATE, p_akhir DATE) RETURNS int
    READS SQL DATA
BEGIN
  RETURN (
    SELECT COALESCE(SUM(fn_hari_penempatan(p_id_karyawan, x.id_klien, p_awal, p_akhir)), 0)
    FROM (SELECT DISTINCT id_klien FROM tbl_penempatan
          WHERE id_karyawan = p_id_karyawan
            AND tgl_mulai <= p_akhir
            AND (tgl_selesai IS NULL OR tgl_selesai >= p_awal)) x
  );
END //

DROP FUNCTION IF EXISTS `fn_total_hari_wajib_roster` //
CREATE FUNCTION `fn_total_hari_wajib_roster`(p_id_karyawan INT, p_awal DATE, p_akhir DATE, p_hari_kerja INT) RETURNS int
    READS SQL DATA
BEGIN
  -- Jumlah hari wajib roster per klien (pembagi porsi invoice; jumlah porsi semua klien = 1).
  RETURN (
    SELECT COALESCE(SUM(fn_hari_wajib_roster(p_id_karyawan, x.id_klien, p_awal, p_akhir, p_hari_kerja)), 0)
    FROM (SELECT DISTINCT id_klien FROM tbl_penempatan
          WHERE id_karyawan = p_id_karyawan
            AND tgl_mulai <= p_akhir
            AND (tgl_selesai IS NULL OR tgl_selesai >= p_awal)) x
  );
END //

DROP FUNCTION IF EXISTS `fn_total_piutang` //
CREATE FUNCTION `fn_total_piutang`() RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
  RETURN (SELECT COALESCE(SUM(total_tagihan), 0) FROM tbl_invoice WHERE status = 'Belum Lunas');
END //

DELIMITER ;

-- ############################################################
-- sql/final/02_view.sql
-- ############################################################

-- ============================================================
-- sql/final/02_view.sql — View (butuh 03_function.sql lebih dulu)
-- Diekspor dari database db_sji (MySQL 8) setelah migration terakhir (sql/Komponen/27). DEFINER dihapus agar bisa
-- diimpor di komputer lain. Urutan impor: lihat sql/README.md.
-- ============================================================

-- Charset koneksi saat impor: klien mysql di Windows memakai cp850 bila tidak diatur.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

DROP VIEW IF EXISTS `v_absensi_harian`;
CREATE SQL SECURITY DEFINER VIEW `v_absensi_harian` AS select `a`.`id` AS `id_absensi`,`a`.`id_karyawan` AS `id_karyawan`,`k`.`nip` AS `nip`,`k`.`nama` AS `nama`,`jl`.`nama_layanan` AS `nama_layanan`,`a`.`tgl` AS `tgl`,month(`a`.`tgl`) AS `bulan`,year(`a`.`tgl`) AS `tahun`,`a`.`jam_masuk` AS `jam_masuk`,`a`.`jam_keluar` AS `jam_keluar`,`a`.`status_kehadiran` AS `status_kehadiran`,`a`.`menit_terlambat` AS `menit_terlambat`,`fn_hitung_jam_kerja`(`a`.`jam_masuk`,`a`.`jam_keluar`) AS `jam_kerja`,`a`.`jam_lembur` AS `jam_lembur`,`a`.`id_penempatan` AS `id_penempatan`,`kl`.`nama_perusahaan` AS `nama_klien`,`p`.`lokasi_kerja` AS `lokasi_kerja`,`fn_jadwal_absensi`(`a`.`id_penempatan`,`a`.`tgl`,'datang') AS `jadwal_datang`,`fn_jadwal_absensi`(`a`.`id_penempatan`,`a`.`tgl`,'pulang') AS `jadwal_pulang`,`a`.`foto_masuk` AS `foto_masuk`,`a`.`foto_keluar` AS `foto_keluar`,((`a`.`jam_masuk` is not null) and (`a`.`jam_keluar` is null) and (timestamp(`a`.`tgl`,`a`.`jam_masuk`) < (now() - interval 16 hour))) AS `lupa_check_out`,`a`.`keterangan` AS `keterangan`,`fn_sumber_jadwal_absensi`(`a`.`id_penempatan`,`a`.`tgl`) AS `sumber_jadwal` from ((((`tbl_absensi` `a` join `tbl_karyawan` `k` on((`k`.`id` = `a`.`id_karyawan`))) left join `tbl_jenis_layanan` `jl` on((`jl`.`id` = `k`.`id_jenis_layanan`))) left join `tbl_penempatan` `p` on((`p`.`id` = `a`.`id_penempatan`))) left join `tbl_klien` `kl` on((`kl`.`id` = `p`.`id_klien`)));

DROP VIEW IF EXISTS `v_arus_kas_bulanan`;
CREATE SQL SECURITY DEFINER VIEW `v_arus_kas_bulanan` AS select year(`kas`.`tgl`) AS `tahun`,month(`kas`.`tgl`) AS `bulan`,sum(`kas`.`masuk`) AS `total_masuk`,sum(`kas`.`keluar`) AS `total_keluar`,sum((`kas`.`masuk` - `kas`.`keluar`)) AS `selisih` from (select `i`.`tgl_pembayaran` AS `tgl`,`i`.`total_tagihan` AS `masuk`,0 AS `keluar` from `tbl_invoice` `i` where ((`i`.`status` = 'Lunas') and (`i`.`tgl_pembayaran` is not null)) union all select `p`.`tgl_bayar` AS `tgl_bayar`,0 AS `0`,`p`.`total_gaji` AS `total_gaji` from `tbl_payroll` `p` where ((`p`.`status_bayar` = 'Sudah Lunas') and (`p`.`tgl_bayar` is not null))) `kas` group by year(`kas`.`tgl`),month(`kas`.`tgl`);

DROP VIEW IF EXISTS `v_dashboard_eksekutif`;
CREATE SQL SECURITY DEFINER VIEW `v_dashboard_eksekutif` AS select (select count(0) from `tbl_karyawan` where ((`tbl_karyawan`.`kategori` = 'Lapangan') and (`tbl_karyawan`.`status` = 'Ditempatkan'))) AS `lapangan_bertugas`,(select count(0) from `tbl_karyawan` where ((`tbl_karyawan`.`kategori` = 'Lapangan') and (`tbl_karyawan`.`status` = 'Tersedia'))) AS `lapangan_siap`,(select count(0) from `tbl_karyawan` where ((`tbl_karyawan`.`kategori` = 'Internal') and (`tbl_karyawan`.`status` = 'Aktif'))) AS `internal_aktif`,`fn_total_piutang`() AS `total_piutang`,((select coalesce(sum(`tbl_invoice`.`total_tagihan`),0) from `tbl_invoice` where ((`tbl_invoice`.`status` = 'Lunas') and (`tbl_invoice`.`tgl_pembayaran` between date_format(curdate(),'%Y-%m-01') and last_day(curdate())))) - (select coalesce(sum(`tbl_payroll`.`total_gaji`),0) from `tbl_payroll` where ((`tbl_payroll`.`status_bayar` = 'Sudah Lunas') and (`tbl_payroll`.`tgl_bayar` between date_format(curdate(),'%Y-%m-01') and last_day(curdate()))))) AS `profit_bulan_berjalan`;

DROP VIEW IF EXISTS `v_monitoring_sebaran_operasional`;
CREATE SQL SECURITY DEFINER VIEW `v_monitoring_sebaran_operasional` AS select `p`.`id` AS `id_penempatan`,`k`.`nip` AS `nip`,`k`.`nama` AS `nama`,`jl`.`nama_layanan` AS `nama_layanan`,`kl`.`nama_perusahaan` AS `nama_perusahaan`,`p`.`lokasi_kerja` AS `lokasi_kerja`,`p`.`jam_datang` AS `jam_datang`,`p`.`jam_pulang` AS `jam_pulang`,`p`.`tgl_mulai` AS `tgl_mulai`,`p`.`tgl_selesai` AS `tgl_selesai`,ifnull((to_days(`p`.`tgl_selesai`) - to_days(curdate())),9999) AS `sisa_hari_kontrak`,`p`.`id_klien` AS `id_klien`,`k`.`id_jenis_layanan` AS `id_jenis_layanan` from (((`tbl_penempatan` `p` join `tbl_karyawan` `k` on((`p`.`id_karyawan` = `k`.`id`))) left join `tbl_jenis_layanan` `jl` on((`k`.`id_jenis_layanan` = `jl`.`id`))) join `tbl_klien` `kl` on((`p`.`id_klien` = `kl`.`id`))) where (`p`.`status` = 'Aktif');

DROP VIEW IF EXISTS `v_penugasan_aktif`;
CREATE SQL SECURITY DEFINER VIEW `v_penugasan_aktif` AS select `p`.`id` AS `id_penempatan`,`p`.`id_karyawan` AS `id_karyawan`,`kl`.`nama_perusahaan` AS `nama_klien`,`p`.`lokasi_kerja` AS `lokasi_kerja`,`p`.`tgl_mulai` AS `tgl_mulai`,`p`.`tgl_selesai` AS `tgl_selesai`,`jl`.`nama_layanan` AS `nama_layanan`,`fn_jadwal_absensi`(`p`.`id`,curdate(),'datang') AS `jadwal_datang`,`fn_jadwal_absensi`(`p`.`id`,curdate(),'pulang') AS `jadwal_pulang`,`fn_sumber_jadwal_absensi`(`p`.`id`,curdate()) AS `sumber_jadwal` from (((`tbl_penempatan` `p` join `tbl_klien` `kl` on((`kl`.`id` = `p`.`id_klien`))) join `tbl_karyawan` `k` on((`k`.`id` = `p`.`id_karyawan`))) left join `tbl_jenis_layanan` `jl` on((`jl`.`id` = `k`.`id_jenis_layanan`))) where ((`p`.`status` = 'Aktif') and (`p`.`tgl_mulai` <= curdate()) and ((`p`.`tgl_selesai` is null) or (`p`.`tgl_selesai` >= curdate())));

DROP VIEW IF EXISTS `v_pool_karyawan_hrd`;
CREATE SQL SECURITY DEFINER VIEW `v_pool_karyawan_hrd` AS select `k`.`id` AS `id`,`k`.`nip` AS `nip`,`k`.`nama` AS `nama`,`jl`.`nama_layanan` AS `nama_layanan`,`k`.`status` AS `status`,`k`.`tgl_masuk` AS `tgl_masuk` from (`tbl_karyawan` `k` join `tbl_jenis_layanan` `jl` on((`k`.`id_jenis_layanan` = `jl`.`id`))) where ((`k`.`kategori` = 'Lapangan') and (`k`.`status` = 'Tersedia'));

DROP VIEW IF EXISTS `v_rekap_absensi_pribadi`;
CREATE SQL SECURITY DEFINER VIEW `v_rekap_absensi_pribadi` AS select `k`.`id` AS `id_karyawan`,`k`.`nama` AS `nama`,month(`a`.`tgl`) AS `bulan`,year(`a`.`tgl`) AS `tahun`,count(0) AS `total_baris`,sum((`a`.`status_kehadiran` = 'Hadir')) AS `hari_hadir`,sum((`a`.`status_kehadiran` = 'Terlambat')) AS `hari_terlambat`,sum((`a`.`status_kehadiran` in ('Izin','Sakit','Cuti','Alpha'))) AS `hari_tidak_hadir`,sum(`a`.`menit_terlambat`) AS `total_menit_terlambat`,sum(`a`.`jam_lembur`) AS `total_jam_lembur` from (`tbl_absensi` `a` join `tbl_karyawan` `k` on((`a`.`id_karyawan` = `k`.`id`))) group by `k`.`id`,`k`.`nama`,month(`a`.`tgl`),year(`a`.`tgl`);

DROP VIEW IF EXISTS `v_riwayat_jadwal_kerja`;
CREATE SQL SECURITY DEFINER VIEW `v_riwayat_jadwal_kerja` AS select `r`.`id` AS `id`,`r`.`id_jadwal_kerja` AS `id_jadwal_kerja`,`j`.`id_penempatan` AS `id_penempatan`,`p`.`id_karyawan` AS `id_karyawan`,`k`.`nip` AS `nip`,`k`.`nama` AS `nama`,`kl`.`nama_perusahaan` AS `nama_klien`,`j`.`tanggal_kerja` AS `tanggal_kerja`,`r`.`aksi` AS `aksi`,nullif(json_unquote(json_extract(`r`.`data_sebelum`,'$.status')),'null') AS `status_sebelum`,nullif(json_unquote(json_extract(`r`.`data_sebelum`,'$.jam_masuk')),'null') AS `jam_masuk_sebelum`,nullif(json_unquote(json_extract(`r`.`data_sebelum`,'$.jam_pulang')),'null') AS `jam_pulang_sebelum`,nullif(json_unquote(json_extract(`r`.`data_sebelum`,'$.nama_shift_snapshot')),'null') AS `shift_sebelum`,`r`.`status_sesudah` AS `status_sesudah`,nullif(json_unquote(json_extract(`r`.`data_sesudah`,'$.jam_masuk')),'null') AS `jam_masuk_sesudah`,nullif(json_unquote(json_extract(`r`.`data_sesudah`,'$.jam_pulang')),'null') AS `jam_pulang_sesudah`,nullif(json_unquote(json_extract(`r`.`data_sesudah`,'$.nama_shift_snapshot')),'null') AS `shift_sesudah`,`r`.`diubah_oleh` AS `diubah_oleh`,`u`.`nama` AS `nama_pengubah`,`r`.`created_at` AS `created_at` from (((((`tbl_jadwal_kerja_riwayat` `r` join `tbl_jadwal_kerja` `j` on((`j`.`id` = `r`.`id_jadwal_kerja`))) join `tbl_penempatan` `p` on((`p`.`id` = `j`.`id_penempatan`))) join `tbl_karyawan` `k` on((`k`.`id` = `p`.`id_karyawan`))) join `tbl_klien` `kl` on((`kl`.`id` = `p`.`id_klien`))) left join `tbl_users` `u` on((`u`.`id` = `r`.`diubah_oleh`)));

DROP VIEW IF EXISTS `v_sertifikat_karyawan`;
CREATE SQL SECURITY DEFINER VIEW `v_sertifikat_karyawan` AS select `s`.`id` AS `id`,`s`.`id_karyawan` AS `id_karyawan`,`k`.`nip` AS `nip`,`k`.`nama` AS `nama`,`s`.`nama_dokumen` AS `nama_dokumen`,`s`.`nomor_dokumen` AS `nomor_dokumen`,`s`.`tgl_terbit` AS `tgl_terbit`,`s`.`tgl_kadaluarsa` AS `tgl_kadaluarsa`,`s`.`file_upload` AS `file_upload`,(case when (`s`.`tgl_kadaluarsa` < curdate()) then 'Kadaluarsa' else 'Aktif' end) AS `status`,`fn_sisa_hari_dokumen`(`s`.`tgl_kadaluarsa`) AS `sisa_hari` from (`tbl_sertifikat` `s` join `tbl_karyawan` `k` on((`k`.`id` = `s`.`id_karyawan`)));

DROP VIEW IF EXISTS `v_slip_gaji_detail`;
CREATE SQL SECURITY DEFINER VIEW `v_slip_gaji_detail` AS select `p`.`id` AS `id`,`k`.`nip` AS `nip`,`k`.`nama` AS `nama`,`k`.`kategori` AS `kategori`,`p`.`periode_bulan` AS `periode_bulan`,`p`.`periode_tahun` AS `periode_tahun`,`p`.`gaji_pokok` AS `gaji_pokok`,`p`.`total_lembur` AS `total_lembur`,`p`.`potongan_absen` AS `potongan_absen`,`p`.`komponen_tunjangan` AS `komponen_tunjangan`,`p`.`potongan_pinjaman` AS `potongan_pinjaman`,`p`.`total_gaji` AS `total_gaji`,`p`.`status_bayar` AS `status_bayar`,`p`.`tgl_bayar` AS `tgl_bayar`,`p`.`hari_wajib` AS `hari_wajib`,`p`.`hari_masuk` AS `hari_masuk`,`p`.`hari_absen` AS `hari_absen`,`p`.`potongan_bpjs` AS `potongan_bpjs`,`p`.`bpjs_metode` AS `bpjs_metode`,`p`.`bpjs_nilai` AS `bpjs_nilai`,`p`.`id_klien_bpjs` AS `id_klien_bpjs`,`kl`.`nama_perusahaan` AS `nama_klien_bpjs`,`p`.`upah_backup` AS `upah_backup`,`p`.`pph21` AS `pph21`,`jl`.`nama_layanan` AS `jenis_pekerjaan`,if(((`k`.`status_pernikahan` = 'Menikah') and (`k`.`jenis_kelamin` = 'L')),'K/0','TK/0') AS `status_ptkp` from (((`tbl_payroll` `p` join `tbl_karyawan` `k` on((`p`.`id_karyawan` = `k`.`id`))) left join `tbl_jenis_layanan` `jl` on((`jl`.`id` = `k`.`id_jenis_layanan`))) left join `tbl_klien` `kl` on((`kl`.`id` = `p`.`id_klien_bpjs`)));

-- ############################################################
-- sql/final/04_procedure.sql
-- ############################################################

-- ============================================================
-- sql/final/04_procedure.sql — Stored procedure
-- Diekspor dari database db_sji (MySQL 8) setelah migration terakhir (sql/Komponen/27). DEFINER dihapus agar bisa
-- diimpor di komputer lain. Urutan impor: lihat sql/README.md.
-- ============================================================

-- Charset koneksi saat impor: klien mysql di Windows memakai cp850 bila tidak diatur.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

DELIMITER //

DROP PROCEDURE IF EXISTS `sp_assign_penempatan` //
CREATE PROCEDURE `sp_assign_penempatan`(
  IN p_id_karyawan INT, IN p_id_klien INT, IN p_tgl_mulai DATE,
  IN p_tgl_selesai DATE, IN p_lokasi VARCHAR(255), IN p_jam_datang TIME,
  IN p_jam_pulang TIME, IN p_dibuat_oleh INT)
BEGIN
  DECLARE v_kategori VARCHAR(10);
  DECLARE v_status VARCHAR(20);
  DECLARE v_status_klien VARCHAR(10);
  DECLARE v_tarif DECIMAL(12,2);
  DECLARE v_pen_id INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  SET v_kategori = (SELECT kategori FROM tbl_karyawan WHERE id = p_id_karyawan);
  SET v_status = (SELECT status FROM tbl_karyawan WHERE id = p_id_karyawan);
  SET v_status_klien = (SELECT status FROM tbl_klien WHERE id = p_id_klien);

  IF v_kategori IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Karyawan tidak ditemukan';
  END IF;
  IF v_kategori = 'Internal' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Staf internal tidak dapat ditempatkan ke klien';
  END IF;
  IF v_status <> 'Tersedia' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Karyawan tidak berstatus Tersedia';
  END IF;
  IF v_status_klien IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Klien tidak ditemukan';
  END IF;
  IF v_status_klien <> 'Aktif' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Klien berstatus Nonaktif tidak dapat menerima penempatan';
  END IF;
  IF p_tgl_selesai IS NOT NULL AND p_tgl_selesai < p_tgl_mulai THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal selesai tidak boleh sebelum tanggal mulai';
  END IF;

  SELECT jl.tarif_dasar INTO v_tarif
  FROM tbl_karyawan k JOIN tbl_jenis_layanan jl ON k.id_jenis_layanan = jl.id
  WHERE k.id = p_id_karyawan;

  START TRANSACTION;
    INSERT INTO tbl_penempatan
      (id_karyawan, id_klien, lokasi_kerja, jam_datang, jam_pulang, tgl_mulai, tgl_selesai, status, dibuat_oleh)
    VALUES
      (p_id_karyawan, p_id_klien, p_lokasi, p_jam_datang, p_jam_pulang, p_tgl_mulai, p_tgl_selesai, 'Aktif', p_dibuat_oleh);
    SET v_pen_id = LAST_INSERT_ID();
    INSERT INTO tbl_kontrak (id_penempatan, gaji_pokok)
    VALUES (v_pen_id, v_tarif);
    UPDATE tbl_karyawan SET status = 'Ditempatkan' WHERE id = p_id_karyawan;
  COMMIT;
END //

DROP PROCEDURE IF EXISTS `sp_cek_jadwal_kerja` //
CREATE PROCEDURE `sp_cek_jadwal_kerja`(IN p_id INT, IN p_id_penempatan INT, IN p_tanggal DATE, IN p_status VARCHAR(5),
                                     IN p_jam_masuk TIME, IN p_jam_pulang TIME, IN p_id_pengganti INT)
BEGIN
  DECLARE v_id_karyawan INT;
  DECLARE v_mulai DATE;
  DECLARE v_selesai DATE;
  DECLARE v_layanan INT;
  DECLARE v_pekerja INT;
  DECLARE v_awal DATETIME;
  DECLARE v_akhir DATETIME;
  DECLARE v_bentrok DATE;
  DECLARE v_pesan VARCHAR(255);

  SELECT p.id_karyawan, p.tgl_mulai, p.tgl_selesai, k.id_jenis_layanan INTO v_id_karyawan, v_mulai, v_selesai, v_layanan
  FROM tbl_penempatan p JOIN tbl_karyawan k ON k.id = p.id_karyawan
  WHERE p.id = p_id_penempatan;

  IF v_id_karyawan IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penempatan tidak ditemukan.';
  END IF;
  IF p_tanggal < v_mulai OR (v_selesai IS NOT NULL AND p_tanggal > v_selesai) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal jadwal harus berada dalam masa penempatan.';
  END IF;

  -- Pengganti (backup shift): jenis layanan sama, penempatan aktif pada tanggal itu, dan tidak sedang bekerja
  -- di shift lain pada tanggal yang sama (satu karyawan hanya punya satu absensi per tanggal).
  IF p_id_pengganti IS NOT NULL THEN
    IF p_id_pengganti = v_id_karyawan THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengganti shift tidak boleh karyawan pemilik jadwal.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM tbl_karyawan WHERE id = p_id_pengganti AND id_jenis_layanan = v_layanan) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengganti shift harus memiliki jabatan/jenis layanan yang sama.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM tbl_penempatan p
                   WHERE p.id_karyawan = p_id_pengganti AND p.status = 'Aktif'
                     AND p.tgl_mulai <= p_tanggal AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= p_tanggal)) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengganti shift tidak memiliki penempatan aktif pada tanggal tersebut.';
    END IF;
  END IF;

  SET v_pekerja = COALESCE(p_id_pengganti, v_id_karyawan);

  IF p_status = 'Kerja' THEN
    IF p_jam_masuk IS NULL OR p_jam_pulang IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pilih jam tersimpan atau isi jam masuk dan jam pulang terlebih dahulu.';
    END IF;

    -- Shift backup tidak boleh berbagi tanggal dengan shift Kerja lain milik pekerja yang sama.
    IF EXISTS (SELECT 1 FROM tbl_jadwal_kerja j JOIN tbl_penempatan p ON p.id = j.id_penempatan
               WHERE COALESCE(j.id_karyawan_pengganti, p.id_karyawan) = v_pekerja
                 AND (p_id IS NULL OR j.id <> p_id)
                 AND j.status = 'Kerja' AND j.tanggal_kerja = p_tanggal
                 AND (j.id_karyawan_pengganti IS NOT NULL OR p_id_pengganti IS NOT NULL)) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Karyawan sudah memiliki shift Kerja (termasuk backup shift) pada tanggal tersebut.';
    END IF;

    -- Shift lewat tengah malam (jam pulang <= jam masuk) berakhir keesokan harinya, jadi jadwal H-1 dan H+1 ikut diperiksa.
    SET v_awal = TIMESTAMP(p_tanggal, p_jam_masuk);
    SET v_akhir = TIMESTAMP(IF(p_jam_pulang <= p_jam_masuk, p_tanggal + INTERVAL 1 DAY, p_tanggal), p_jam_pulang);

    SELECT j.tanggal_kerja INTO v_bentrok
    FROM tbl_jadwal_kerja j
    JOIN tbl_penempatan p ON p.id = j.id_penempatan
    WHERE COALESCE(j.id_karyawan_pengganti, p.id_karyawan) = v_pekerja
      AND NOT (j.id_penempatan = p_id_penempatan AND j.id_karyawan_pengganti IS NULL AND p_id_pengganti IS NULL)
      AND (p_id IS NULL OR j.id <> p_id)
      AND j.status = 'Kerja'
      AND j.jam_masuk IS NOT NULL AND j.jam_pulang IS NOT NULL
      AND j.tanggal_kerja BETWEEN p_tanggal - INTERVAL 1 DAY AND p_tanggal + INTERVAL 1 DAY
      AND TIMESTAMP(j.tanggal_kerja, j.jam_masuk) < v_akhir
      AND TIMESTAMP(IF(j.jam_pulang <= j.jam_masuk, j.tanggal_kerja + INTERVAL 1 DAY, j.tanggal_kerja), j.jam_pulang) > v_awal
    ORDER BY j.tanggal_kerja
    LIMIT 1;

    IF v_bentrok IS NOT NULL THEN
      SET v_pesan = CONCAT('Jam kerja bertabrakan dengan jadwal Kerja karyawan ini di penempatan lain pada ',
                           DATE_FORMAT(v_bentrok, '%d-%m-%Y'), '.');
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_pesan;
    END IF;
  END IF;
END //

DROP PROCEDURE IF EXISTS `sp_cek_koreksi_check_out` //
CREATE PROCEDURE `sp_cek_koreksi_check_out`(IN p_id_absensi INT, IN p_jam_keluar TIME)
BEGIN
  DECLARE v_masuk TIME;
  DECLARE v_pulang TIME;
  DECLARE v_durasi INT;
  DECLARE v_sampai_pulang INT;
  DECLARE v_batas INT;
  DECLARE v_pesan VARCHAR(255);

  SET v_masuk = (SELECT jam_masuk FROM tbl_absensi WHERE id = p_id_absensi);
  IF v_masuk IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Absensi ini tidak memiliki jam check-in sehingga jam keluarnya tidak dapat dikoreksi.';
  END IF;
  IF p_jam_keluar IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jam keluar koreksi wajib diisi.';
  END IF;

  -- Durasi kerja memakai putaran 24 jam yang sama dengan trg_auto_hitung_lembur (shift lewat tengah malam).
  SET v_durasi = FLOOR(MOD(TIME_TO_SEC(p_jam_keluar) - TIME_TO_SEC(v_masuk) + 86400, 86400) / 60);
  SET v_pulang = (SELECT fn_jadwal_absensi(id_penempatan, tgl, 'pulang') FROM tbl_absensi WHERE id = p_id_absensi);

  IF v_pulang IS NULL THEN
    -- Tanpa jadwal: sama dengan jendela sesi aktif fn_id_absensi_aktif (16 jam).
    SET v_batas = 960;
  ELSE
    SET v_sampai_pulang = FLOOR(MOD(TIME_TO_SEC(v_pulang) - TIME_TO_SEC(v_masuk) + 86400, 86400) / 60);
    -- Check-in setelah jadwal pulang (data lama) tidak dianggap punya sisa jam kerja.
    IF v_sampai_pulang > 960 THEN
      SET v_sampai_pulang = 0;
    END IF;
    -- Maksimal 4 jam lembur per hari setelah jadwal pulang.
    SET v_batas = v_sampai_pulang + 240;
  END IF;

  IF v_durasi < 30 OR v_durasi > v_batas THEN
    SET v_pesan = CONCAT('Jam keluar harus antara ',
                         TIME_FORMAT(SEC_TO_TIME(MOD(TIME_TO_SEC(v_masuk) + 1800, 86400)), '%H:%i'), ' dan ',
                         TIME_FORMAT(SEC_TO_TIME(MOD(TIME_TO_SEC(v_masuk) + v_batas * 60, 86400)), '%H:%i'),
                         IF(v_pulang IS NULL,
                            ' (minimal 30 menit, maksimal 16 jam setelah check-in).',
                            CONCAT(' (minimal 30 menit setelah check-in, maksimal 4 jam setelah jadwal pulang ',
                                   TIME_FORMAT(v_pulang, '%H:%i'), ').')));
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_pesan;
  END IF;
END //

DROP PROCEDURE IF EXISTS `sp_cek_penempatan_absensi` //
CREATE PROCEDURE `sp_cek_penempatan_absensi`(IN p_id_karyawan INT, IN p_id_penempatan INT, IN p_tgl DATE)
BEGIN
  DECLARE v_pemilik INT DEFAULT NULL;

  IF p_id_penempatan IS NOT NULL THEN
    SET v_pemilik = (SELECT id_karyawan FROM tbl_penempatan WHERE id = p_id_penempatan);

    IF v_pemilik = p_id_karyawan THEN
      IF EXISTS (SELECT 1 FROM tbl_jadwal_kerja
                 WHERE id_penempatan = p_id_penempatan AND tanggal_kerja = p_tgl AND id_karyawan_pengganti IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Shift pada tanggal ini sudah digantikan rekan (backup shift), absensi tidak dapat dicatat.';
      END IF;
    ELSEIF NOT EXISTS (SELECT 1 FROM tbl_jadwal_kerja
                       WHERE id_penempatan = p_id_penempatan AND tanggal_kerja = p_tgl AND id_karyawan_pengganti = p_id_karyawan) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penempatan pada absensi bukan milik karyawan ini dan bukan shift backup yang ditugaskan kepadanya.';
    END IF;
  END IF;
END //

DROP PROCEDURE IF EXISTS `sp_cek_pertukaran_shift` //
CREATE PROCEDURE `sp_cek_pertukaran_shift`(IN p_id_jadwal INT, IN p_id_pengaju INT, IN p_id_rekan INT, IN p_tanggal DATE)
BEGIN
  DECLARE v_pemilik INT DEFAULT NULL;
  DECLARE v_tanggal DATE DEFAULT NULL;
  DECLARE v_layanan INT DEFAULT NULL;

  SELECT p.id_karyawan, j.tanggal_kerja INTO v_pemilik, v_tanggal
  FROM tbl_jadwal_kerja j JOIN tbl_penempatan p ON p.id = j.id_penempatan
  WHERE j.id = p_id_jadwal;

  IF v_pemilik IS NULL OR v_pemilik <> p_id_pengaju THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jadwal yang diajukan bukan milik karyawan pengaju.';
  END IF;
  IF v_tanggal <> p_tanggal THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal kerja pengajuan tidak sesuai dengan tanggal jadwal.';
  END IF;

  SET v_layanan = (SELECT id_jenis_layanan FROM tbl_karyawan WHERE id = p_id_pengaju);
  IF v_layanan IS NULL OR NOT EXISTS (SELECT 1 FROM tbl_karyawan WHERE id = p_id_rekan AND id_jenis_layanan = v_layanan) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rekan pengganti harus memiliki jabatan/jenis layanan yang sama dengan pengaju.';
  END IF;
END //

DROP PROCEDURE IF EXISTS `sp_generate_invoice_klien` //
CREATE PROCEDURE `sp_generate_invoice_klien`(IN p_id_klien INT, IN p_bulan INT, IN p_tahun INT)
BEGIN
  DECLARE v_awal DATE;
  DECLARE v_akhir DATE;
  DECLARE v_persen DECIMAL(5,2);
  DECLARE v_bpjs_metode VARCHAR(10);
  DECLARE v_bpjs_nilai DECIMAL(12,2);
  DECLARE v_id_invoice INT;
  DECLARE v_jumlah INT;
  DECLARE v_sub_total DECIMAL(14,2);
  DECLARE v_fee DECIMAL(14,2);
  DECLARE v_ppn DECIMAL(14,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF p_bulan IS NULL OR p_bulan NOT BETWEEN 1 AND 12 OR p_tahun IS NULL OR p_tahun NOT BETWEEN 2000 AND 2100 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Periode invoice tidak valid';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM tbl_klien WHERE id = p_id_klien) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Klien tidak ditemukan';
  END IF;
  IF EXISTS (SELECT 1 FROM tbl_invoice
             WHERE id_klien = p_id_klien AND periode_bulan = p_bulan AND periode_tahun = p_tahun) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invoice periode ini sudah ada';
  END IF;

  SELECT management_fee, bpjs_metode, bpjs_nilai INTO v_persen, v_bpjs_metode, v_bpjs_nilai
  FROM tbl_klien WHERE id = p_id_klien;

  IF v_persen IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Management fee klien belum diatur pada data klien (Operasional). Isi terlebih dahulu, 0% pun boleh';
  END IF;
  IF NOT (v_bpjs_metode <=> 'Persentase') THEN
    SET v_bpjs_metode = NULL;
    SET v_bpjs_nilai = NULL;
  END IF;

  SET v_awal = CONCAT(p_tahun, '-', LPAD(p_bulan, 2, '0'), '-01');
  SET v_akhir = LAST_DAY(v_awal);

  IF NOT EXISTS (SELECT 1 FROM tbl_penempatan
                 WHERE id_klien = p_id_klien AND tgl_mulai <= v_akhir
                   AND (tgl_selesai IS NULL OR tgl_selesai >= v_awal)) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Tidak ada tenaga yang ditempatkan di klien ini pada periode tersebut';
  END IF;

  START TRANSACTION;

  INSERT INTO tbl_invoice
    (nomor_invoice, id_klien, periode_bulan, periode_tahun, jumlah_tenaga,
     bpjs_metode, bpjs_nilai, sub_total, persen_fee, management_fee, ppn, total_tagihan)
  VALUES
    -- LPAD minimal 3 digit tanpa memotong id klien >= 1000 (LPAD(1101, 3) = '110' akan bentrok dengan klien 1102).
    (CONCAT('INV-', p_tahun, '-', LPAD(p_bulan, 2, '0'), '-', LPAD(p_id_klien, GREATEST(3, CHAR_LENGTH(p_id_klien)), '0')),
     p_id_klien, p_bulan, p_tahun, 0, v_bpjs_metode, v_bpjs_nilai, 0, v_persen, 0, 0, 0);
  SET v_id_invoice = LAST_INSERT_ID();

  INSERT INTO tbl_invoice_detail
    (id_invoice, id_payroll, id_karyawan, nip, nama, jabatan, hari_klien, hari_total,
     gaji_pokok, tunjangan, upah_backup, upah_lembur, potongan_absen, biaya_tenaga_kerja,
     potongan_pinjaman, potongan_bpjs, pph21, total_penerimaan)
  SELECT v_id_invoice, d.id_payroll, d.id_karyawan, d.nip, d.nama, d.jabatan, d.hari_klien, d.hari_total,
         d.gaji_pokok, d.tunjangan, d.upah_backup, d.upah_lembur, d.potongan_absen,
         d.gaji_pokok + d.tunjangan + d.upah_backup + d.upah_lembur - d.potongan_absen,
         d.potongan_pinjaman, d.potongan_bpjs, d.pph21,
         d.gaji_pokok + d.tunjangan + d.upah_backup + d.upah_lembur - d.potongan_absen
           - d.potongan_pinjaman - d.potongan_bpjs - d.pph21
  FROM (
    SELECT py.id AS id_payroll, py.id_karyawan, k.nip, k.nama,
           COALESCE(jl.nama_layanan, k.kategori) AS jabatan,
           h.hari_klien, h.hari_total,
           ROUND(py.gaji_pokok * h.hari_klien / h.hari_total, 0) AS gaji_pokok,
           ROUND(py.komponen_tunjangan * h.hari_klien / h.hari_total, 0) AS tunjangan,
           ROUND(py.upah_backup * h.hari_klien / h.hari_total, 0) AS upah_backup,
           ROUND(py.total_lembur * h.hari_klien / h.hari_total, 0) AS upah_lembur,
           ROUND(py.potongan_absen * h.hari_klien / h.hari_total, 0) AS potongan_absen,
           ROUND(py.potongan_pinjaman * h.hari_klien / h.hari_total, 0) AS potongan_pinjaman,
           ROUND(py.potongan_bpjs * h.hari_klien / h.hari_total, 0) AS potongan_bpjs,
           ROUND(py.pph21 * h.hari_klien / h.hari_total, 0) AS pph21
    FROM (
      -- Porsi klien = hari wajib roster di klien / total hari wajib roster (sama dengan payroll).
      -- Karyawan tanpa roster sama sekali di periode ini, atau roster sebulan penuh Libur (total 0),
      -- tetap memakai porsi hari kalender penempatan (rumus lama) agar tidak terdistorsi pembulatan.
      SELECT r.id_karyawan,
             IF(r.ada_jadwal AND r.roster_total > 0, r.roster_klien, fn_hari_penempatan(r.id_karyawan, p_id_klien, v_awal, v_akhir)) AS hari_klien,
             IF(r.ada_jadwal AND r.roster_total > 0, r.roster_total, fn_total_hari_klien(r.id_karyawan, v_awal, v_akhir)) AS hari_total
      FROM (
        SELECT t.id_karyawan,
               EXISTS (SELECT 1 FROM tbl_jadwal_kerja j JOIN tbl_penempatan p ON p.id = j.id_penempatan
                       WHERE p.id_karyawan = t.id_karyawan AND j.tanggal_kerja BETWEEN v_awal AND v_akhir) AS ada_jadwal,
               fn_hari_wajib_roster(t.id_karyawan, p_id_klien, v_awal, v_akhir, fn_hari_kerja_kontrak(t.id_karyawan, v_awal, v_akhir)) AS roster_klien,
               fn_total_hari_wajib_roster(t.id_karyawan, v_awal, v_akhir, fn_hari_kerja_kontrak(t.id_karyawan, v_awal, v_akhir)) AS roster_total
        FROM (SELECT DISTINCT id_karyawan FROM tbl_penempatan
            WHERE id_klien = p_id_klien AND tgl_mulai <= v_akhir
              AND (tgl_selesai IS NULL OR tgl_selesai >= v_awal)) t
      ) r
    ) h
    JOIN tbl_payroll py ON py.id_karyawan = h.id_karyawan
                       AND py.periode_bulan = p_bulan AND py.periode_tahun = p_tahun
    JOIN tbl_karyawan k ON k.id = py.id_karyawan
    LEFT JOIN tbl_jenis_layanan jl ON jl.id = k.id_jenis_layanan
    WHERE h.hari_klien > 0 AND h.hari_total > 0
  ) d;

  SELECT COUNT(*), COALESCE(SUM(biaya_tenaga_kerja), 0) INTO v_jumlah, v_sub_total
  FROM tbl_invoice_detail WHERE id_invoice = v_id_invoice;

  IF v_jumlah = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Generate payroll periode ini terlebih dahulu: invoice dihitung dari data payroll karyawan klien';
  END IF;

  SET v_fee = ROUND(v_sub_total * v_persen / 100, 0);
  SET v_ppn = ROUND(v_fee * 11 / 100, 0);

  UPDATE tbl_invoice
  SET jumlah_tenaga = v_jumlah, sub_total = v_sub_total, management_fee = v_fee, ppn = v_ppn,
      total_tagihan = v_sub_total + v_fee + v_ppn
  WHERE id = v_id_invoice;

  COMMIT;
END //

DROP PROCEDURE IF EXISTS `sp_generate_payroll_bulanan` //
CREATE PROCEDURE `sp_generate_payroll_bulanan`(IN p_bulan INT, IN p_tahun INT)
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_id INT;
  DECLARE v_kategori VARCHAR(10);
  DECLARE v_awal DATE;
  DECLARE v_akhir DATE;
  DECLARE v_hari_bulan INT;
  DECLARE v_gaji_kontrak DECIMAL(12,2);
  DECLARE v_hari_kerja INT;
  DECLARE v_hari_libur_kerja INT;
  DECLARE v_tarif DECIMAL(16,6);
  DECLARE v_hari_wajib INT;
  DECLARE v_hari_masuk INT;
  DECLARE v_hari_absen INT;
  DECLARE v_gaji DECIMAL(12,2);
  DECLARE v_potongan DECIMAL(12,2);
  DECLARE v_kelipatan_lembur DECIMAL(10,2);
  DECLARE v_lembur DECIMAL(12,2);
  DECLARE v_backup DECIMAL(12,2);
  DECLARE v_tunjangan DECIMAL(12,2);
  DECLARE v_pinjaman DECIMAL(12,2);
  DECLARE v_ada INT;
  DECLARE v_id_klien INT;
  DECLARE v_bpjs_metode VARCHAR(10);
  DECLARE v_bpjs_nilai DECIMAL(12,2);
  DECLARE v_potongan_bpjs DECIMAL(12,2);
  DECLARE v_bruto DECIMAL(15,2);
  DECLARE v_bruto_setahun DECIMAL(15,2);
  DECLARE v_pph_sebelumnya DECIMAL(15,2);
  DECLARE v_jumlah_bulan INT;
  DECLARE v_biaya_jabatan DECIMAL(15,2);
  DECLARE v_pkp DECIMAL(15,2);
  DECLARE v_pph21 DECIMAL(12,2);
  DECLARE cur CURSOR FOR
    SELECT k.id, k.kategori FROM tbl_karyawan k
    WHERE (k.kategori = 'Internal' AND k.status IN ('Aktif', 'Cuti'))
       OR (k.kategori = 'Lapangan' AND EXISTS (
             SELECT 1 FROM tbl_penempatan p
             WHERE p.id_karyawan = k.id
               AND p.tgl_mulai <= v_akhir
               AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= v_awal)))
    ORDER BY k.id;
  -- total_gaji kolom GENERATED STORED (tidak diisi di INSERT).
  -- Hanya FETCH yang memicu handler ini; pencarian kontrak memakai handler sendiri di bawah.
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF p_bulan IS NULL OR p_bulan NOT BETWEEN 1 AND 12 OR p_tahun IS NULL OR p_tahun NOT BETWEEN 2000 AND 2100 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Periode payroll tidak valid';
  END IF;

  SET v_awal = CONCAT(p_tahun, '-', LPAD(p_bulan, 2, '0'), '-01');
  SET v_akhir = LAST_DAY(v_awal);
  SET v_hari_bulan = DAY(v_akhir);

  START TRANSACTION;
  OPEN cur;
  loop_karyawan: LOOP
    FETCH cur INTO v_id, v_kategori;
    IF v_done THEN LEAVE loop_karyawan; END IF;

    SET v_gaji = NULL;
    SET v_potongan = 0;
    SET v_hari_wajib = NULL;
    SET v_hari_masuk = NULL;
    SET v_hari_absen = NULL;
    SET v_tunjangan = 0;
    SET v_pinjaman = 0;
    SET v_backup = 0;
    SET v_id_klien = NULL;
    SET v_bpjs_metode = NULL;
    SET v_bpjs_nilai = NULL;
    SET v_potongan_bpjs = 0;
    SET v_pph21 = 0;

    -- Payroll yang sudah ada (apa pun statusnya) dilewati: nominal & status bayar tidak ditimpa.
    SELECT COUNT(*) INTO v_ada FROM tbl_payroll
    WHERE id_karyawan = v_id AND periode_bulan = p_bulan AND periode_tahun = p_tahun;

    IF v_ada = 0 THEN
      IF v_kategori = 'Lapangan' THEN
        SET v_gaji_kontrak = NULL;
        SET v_hari_kerja = NULL;
        BEGIN
          DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_gaji_kontrak = NULL;
          SELECT c.gaji_pokok, c.hari_kerja_per_bulan, p.id_klien
          INTO v_gaji_kontrak, v_hari_kerja, v_id_klien
          FROM tbl_kontrak c JOIN tbl_penempatan p ON c.id_penempatan = p.id
          WHERE p.id_karyawan = v_id
            AND p.tgl_mulai <= v_akhir
            AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= v_awal)
          ORDER BY p.tgl_mulai DESC, p.id DESC, c.id DESC
          LIMIT 1;
        END;

        -- Gaji pokok sebulan diinput Keuangan di Komponen Gaji (dari sekretaris); nilai terakhir yang berlaku
        -- sampai periode ini dipakai. Bila belum pernah diinput, tetap memakai gaji pada kontrak penempatan.
        IF v_gaji_kontrak IS NOT NULL THEN
          SET v_gaji_kontrak = COALESCE(fn_gaji_pokok_berlaku(v_id, p_bulan, p_tahun), v_gaji_kontrak);
        END IF;

        -- Penempatan tanpa kontrak: dilewati (tidak menghentikan karyawan lain).
        IF v_gaji_kontrak IS NOT NULL AND v_hari_kerja > 0 THEN
          SET v_tarif = v_gaji_kontrak / v_hari_kerja;
          -- Hari wajib = hari Kerja di roster + hari tanpa jadwal (prorata kontrak seperti rumus lama).
          SET v_hari_wajib = fn_hari_wajib_roster(v_id, NULL, v_awal, v_akhir, v_hari_kerja);
          -- Absensi pada tanggal Libur di roster tidak dihitung hari masuk biasa (dibayar lewat upah_backup).
          -- Sakit dan Cuti (cuti berbayar yang disetujui HRD) dihitung hari masuk, sehingga tidak dipotong.
          SET v_hari_masuk = (SELECT COUNT(*) FROM tbl_absensi a
                              WHERE a.id_karyawan = v_id AND a.tgl BETWEEN v_awal AND v_akhir
                                AND a.status_kehadiran IN ('Hadir', 'Terlambat', 'Sakit', 'Cuti')
                                AND NOT (fn_status_roster(v_id, a.tgl) <=> 'Libur'));
          SET v_hari_libur_kerja = (SELECT COUNT(*) FROM tbl_absensi a
                                    WHERE a.id_karyawan = v_id AND a.tgl BETWEEN v_awal AND v_akhir
                                      AND a.status_kehadiran IN ('Hadir', 'Terlambat')
                                      AND fn_status_roster(v_id, a.tgl) <=> 'Libur');
          SET v_backup = ROUND(v_tarif * v_hari_libur_kerja, 2);
          SET v_hari_absen = GREATEST(0, v_hari_wajib - v_hari_masuk);
          SET v_gaji = ROUND(v_tarif * v_hari_wajib, 2);
          SET v_potongan = ROUND(v_tarif * v_hari_absen, 2);

          SELECT bpjs_metode, bpjs_nilai INTO v_bpjs_metode, v_bpjs_nilai
          FROM tbl_klien WHERE id = v_id_klien;
        END IF;
      ELSE
        SET v_gaji = (SELECT gaji_pokok FROM tbl_karyawan WHERE id = v_id);
        IF v_gaji IS NOT NULL THEN
          SET v_hari_wajib = 25;
          SET v_hari_absen = (SELECT COUNT(*) FROM tbl_absensi
                              WHERE id_karyawan = v_id AND tgl BETWEEN v_awal AND v_akhir
                                AND status_kehadiran IN ('Izin', 'Alpha'));
          SET v_potongan = fn_hitung_potongan_absen(v_gaji, 25, v_hari_absen);
        END IF;
      END IF;

      IF v_gaji IS NOT NULL THEN
        -- Lembur per absensi valid: jam pertama 1,5x, berikutnya 2x -> 1,5 + 2 * (jam - 1) = 2 * jam - 0,5.
        SET v_kelipatan_lembur = (SELECT COALESCE(SUM(2 * jam_lembur - 0.5), 0) FROM tbl_absensi
                                  WHERE id_karyawan = v_id AND tgl BETWEEN v_awal AND v_akhir
                                    AND jam_masuk IS NOT NULL AND jam_keluar IS NOT NULL
                                    AND status_kehadiran IN ('Hadir', 'Terlambat')
                                    AND jam_lembur >= 1);
        SET v_lembur = ROUND(v_gaji * v_kelipatan_lembur / 173, 2);

        SELECT COALESCE(MAX(tunjangan), 0), COALESCE(MAX(potongan_pinjaman), 0)
        INTO v_tunjangan, v_pinjaman
        FROM tbl_komponen_gaji
        WHERE id_karyawan = v_id AND periode_bulan = p_bulan AND periode_tahun = p_tahun;

        -- BPJS = persentase klien x gaji pokok; selain persentase tidak dihitung.
        IF v_bpjs_metode = 'Persentase' AND v_bpjs_nilai IS NOT NULL THEN
          SET v_potongan_bpjs = ROUND(v_gaji * v_bpjs_nilai / 100, 2);
        ELSE
          SET v_bpjs_metode = NULL;
          SET v_bpjs_nilai = NULL;
        END IF;

        -- PPh 21: bruto = gaji - potongan absen + tunjangan + upah back-up + lembur (TER Jan-Nov dan setahun Desember).
        SET v_bruto = v_gaji - v_potongan + v_tunjangan + v_backup + v_lembur;
        IF p_bulan < 12 THEN
          SET v_pph21 = ROUND(v_bruto * fn_tarif_ter_a(v_bruto) / 100, 0);
        ELSE
          SELECT COALESCE(SUM(gaji_pokok - potongan_absen + komponen_tunjangan + upah_backup + total_lembur), 0),
                 COALESCE(SUM(pph21), 0), COUNT(*)
          INTO v_bruto_setahun, v_pph_sebelumnya, v_jumlah_bulan
          FROM tbl_payroll
          WHERE id_karyawan = v_id AND periode_tahun = p_tahun AND periode_bulan < 12;

          SET v_bruto_setahun = v_bruto_setahun + v_bruto;
          SET v_jumlah_bulan = v_jumlah_bulan + 1;
          SET v_biaya_jabatan = LEAST(ROUND(v_bruto_setahun * 0.05, 2), 500000 * v_jumlah_bulan);
          SET v_pkp = GREATEST(0, FLOOR((v_bruto_setahun - v_biaya_jabatan - fn_ptkp_tahunan(v_id)) / 1000) * 1000);
          SET v_pph21 = fn_pph21_pasal17(v_pkp) - v_pph_sebelumnya;
        END IF;

        INSERT INTO tbl_payroll
          (id_karyawan, periode_bulan, periode_tahun, gaji_pokok, total_lembur, potongan_absen,
           komponen_tunjangan, upah_backup, potongan_pinjaman, pph21,
           hari_wajib, hari_masuk, hari_absen, id_klien_bpjs, bpjs_metode, bpjs_nilai, potongan_bpjs)
        VALUES
          (v_id, p_bulan, p_tahun, v_gaji, v_lembur, v_potongan,
           v_tunjangan, v_backup, v_pinjaman, v_pph21,
           v_hari_wajib, v_hari_masuk, v_hari_absen, v_id_klien, v_bpjs_metode, v_bpjs_nilai, v_potongan_bpjs);
      END IF;
    END IF;
  END LOOP;
  CLOSE cur;
  COMMIT;
END //

DROP PROCEDURE IF EXISTS `sp_input_ketidakhadiran` //
CREATE PROCEDURE `sp_input_ketidakhadiran`(
  IN p_id_karyawan INT, IN p_tgl DATE, IN p_status VARCHAR(10), IN p_keterangan VARCHAR(255))
BEGIN
  DECLARE v_kategori VARCHAR(10);
  DECLARE v_status_karyawan VARCHAR(20);
  DECLARE v_pen_id INT;
  DECLARE v_id_alpha INT DEFAULT NULL;

  IF p_status IS NULL OR p_status NOT IN ('Izin', 'Sakit', 'Alpha') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status ketidakhadiran hanya boleh Izin, Sakit, atau Alpha';
  END IF;
  IF p_tgl IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal ketidakhadiran wajib diisi';
  END IF;
  IF p_tgl > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal ketidakhadiran tidak boleh di masa depan';
  END IF;

  SET v_kategori = (SELECT kategori FROM tbl_karyawan WHERE id = p_id_karyawan);
  SET v_status_karyawan = (SELECT status FROM tbl_karyawan WHERE id = p_id_karyawan);

  IF v_kategori IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Karyawan tidak ditemukan';
  END IF;
  IF v_status_karyawan = 'Nonaktif' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Karyawan berstatus Nonaktif tidak dapat dicatat ketidakhadirannya';
  END IF;

  -- Alpha tanpa check-in (termasuk Alpha otomatis) boleh diganti keterangan yang sebenarnya (Izin/Sakit).
  SET v_id_alpha = (SELECT id FROM tbl_absensi
                    WHERE id_karyawan = p_id_karyawan AND tgl = p_tgl AND status_kehadiran = 'Alpha' AND jam_masuk IS NULL);
  IF v_id_alpha IS NOT NULL AND p_status <> 'Alpha' THEN
    UPDATE tbl_absensi SET status_kehadiran = p_status, keterangan = NULLIF(TRIM(p_keterangan), '') WHERE id = v_id_alpha;
  ELSE
    IF EXISTS (SELECT 1 FROM tbl_absensi WHERE id_karyawan = p_id_karyawan AND tgl = p_tgl) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Karyawan sudah memiliki catatan absensi pada tanggal tersebut';
    END IF;

    SET v_pen_id = (
      SELECT id FROM tbl_penempatan
      WHERE id_karyawan = p_id_karyawan
        AND tgl_mulai <= p_tgl AND (tgl_selesai IS NULL OR tgl_selesai >= p_tgl)
      ORDER BY tgl_mulai DESC, id DESC
      LIMIT 1);

    IF v_kategori = 'Lapangan' AND v_pen_id IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Karyawan Lapangan tidak memiliki penempatan pada tanggal tersebut';
    END IF;

    INSERT INTO tbl_absensi (id_karyawan, id_penempatan, tgl, status_kehadiran, keterangan)
    VALUES (p_id_karyawan, v_pen_id, p_tgl, p_status, NULLIF(TRIM(p_keterangan), ''));
  END IF;
END //

DROP PROCEDURE IF EXISTS `sp_rotasi_karyawan` //
CREATE PROCEDURE `sp_rotasi_karyawan`(
  IN p_id_penempatan_lama INT, IN p_id_klien_baru INT,
  IN p_tgl_mulai_baru DATE, IN p_tgl_selesai_baru DATE,
  IN p_lokasi_baru VARCHAR(255),
  IN p_jam_datang_baru TIME, IN p_jam_pulang_baru TIME, IN p_dibuat_oleh INT)
BEGIN
  DECLARE v_tidak_ada INT DEFAULT 0;
  DECLARE v_status_lama VARCHAR(20);
  DECLARE v_status_klien VARCHAR(20);
  DECLARE v_tgl_mulai_lama DATE;
  DECLARE v_karyawan INT;
  DECLARE v_gaji DECIMAL(12,2);
  DECLARE v_jam_datang TIME;
  DECLARE v_jam_pulang TIME;
  DECLARE v_pen_id INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_tidak_ada = 1;

  IF p_tgl_mulai_baru IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal mulai penempatan baru wajib diisi';
  END IF;
  IF p_tgl_selesai_baru IS NOT NULL AND p_tgl_selesai_baru < p_tgl_mulai_baru THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal selesai kontrak baru tidak boleh sebelum tanggal mulai';
  END IF;
  IF p_lokasi_baru IS NULL OR TRIM(p_lokasi_baru) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lokasi kerja baru wajib diisi';
  END IF;

  START TRANSACTION;
    SELECT status, id_karyawan, tgl_mulai, jam_datang, jam_pulang
    INTO v_status_lama, v_karyawan, v_tgl_mulai_lama, v_jam_datang, v_jam_pulang
    FROM tbl_penempatan
    WHERE id = p_id_penempatan_lama
    FOR UPDATE;

    IF v_tidak_ada = 1 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penempatan lama tidak ditemukan';
    END IF;
    IF v_status_lama <> 'Aktif' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanya penempatan berstatus Aktif yang dapat dirotasi';
    END IF;
    IF p_tgl_mulai_baru <= v_tgl_mulai_lama THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal mulai baru harus setelah tanggal mulai penempatan lama';
    END IF;

    SET v_tidak_ada = 0;
    SELECT status
    INTO v_status_klien
    FROM tbl_klien
    WHERE id = p_id_klien_baru
    FOR UPDATE;
    IF v_tidak_ada = 1 OR v_status_klien IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Klien tujuan tidak ditemukan';
    END IF;
    IF v_status_klien <> 'Aktif' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Klien tujuan berstatus Nonaktif';
    END IF;

    SET v_tidak_ada = 0;
    SELECT gaji_pokok
    INTO v_gaji
    FROM tbl_kontrak
    WHERE id_penempatan = p_id_penempatan_lama
    ORDER BY id DESC
    LIMIT 1
    FOR UPDATE;

    IF v_tidak_ada = 1 OR v_gaji IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kontrak penempatan lama tidak ditemukan';
    END IF;

    UPDATE tbl_penempatan
    SET status = 'Rotasi', tgl_selesai = DATE_SUB(p_tgl_mulai_baru, INTERVAL 1 DAY)
    WHERE id = p_id_penempatan_lama AND status = 'Aktif';

    -- Jadwal penempatan lama setelah tanggal selesai barunya dihapus (beserta riwayat perubahannya) bila belum
    -- ada absensi pada tanggal itu dan jadwal tidak dipakai pengajuan tukar shift.
    DELETE r FROM tbl_jadwal_kerja_riwayat r
      JOIN tbl_jadwal_kerja j ON j.id = r.id_jadwal_kerja
    WHERE j.id_penempatan = p_id_penempatan_lama
      AND j.tanggal_kerja > DATE_SUB(p_tgl_mulai_baru, INTERVAL 1 DAY)
      AND NOT EXISTS (SELECT 1 FROM tbl_absensi a WHERE a.id_penempatan = j.id_penempatan AND a.tgl = j.tanggal_kerja)
      AND NOT EXISTS (SELECT 1 FROM tbl_pertukaran_shift ps WHERE ps.id_jadwal_pengaju = j.id);
    DELETE j FROM tbl_jadwal_kerja j
    WHERE j.id_penempatan = p_id_penempatan_lama
      AND j.tanggal_kerja > DATE_SUB(p_tgl_mulai_baru, INTERVAL 1 DAY)
      AND NOT EXISTS (SELECT 1 FROM tbl_absensi a WHERE a.id_penempatan = j.id_penempatan AND a.tgl = j.tanggal_kerja)
      AND NOT EXISTS (SELECT 1 FROM tbl_pertukaran_shift ps WHERE ps.id_jadwal_pengaju = j.id);

    INSERT INTO tbl_penempatan
      (id_karyawan, id_klien, lokasi_kerja, jam_datang, jam_pulang, tgl_mulai, tgl_selesai, status, dibuat_oleh)
    VALUES
      (v_karyawan, p_id_klien_baru, p_lokasi_baru,
       IFNULL(p_jam_datang_baru, v_jam_datang), IFNULL(p_jam_pulang_baru, v_jam_pulang),
       p_tgl_mulai_baru, p_tgl_selesai_baru, 'Aktif', p_dibuat_oleh);
    SET v_pen_id = LAST_INSERT_ID();
    INSERT INTO tbl_kontrak (id_penempatan, gaji_pokok)
    VALUES (v_pen_id, v_gaji);
  COMMIT;
END //

DROP PROCEDURE IF EXISTS `sp_selesai_penempatan` //
CREATE PROCEDURE `sp_selesai_penempatan`(IN p_id_penempatan INT, IN p_tgl_selesai DATE)
BEGIN
  DECLARE v_status VARCHAR(10);
  DECLARE v_karyawan INT;
  DECLARE v_tgl_mulai DATE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF p_tgl_selesai IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal selesai penempatan wajib diisi';
  END IF;

  START TRANSACTION;
    BEGIN
      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_status = NULL;
      SELECT status, id_karyawan, tgl_mulai INTO v_status, v_karyawan, v_tgl_mulai
      FROM tbl_penempatan WHERE id = p_id_penempatan
      FOR UPDATE;
    END;

    IF v_status IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penempatan tidak ditemukan';
    END IF;
    IF v_status <> 'Aktif' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penempatan sudah tidak berstatus Aktif';
    END IF;
    IF p_tgl_selesai < v_tgl_mulai THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tanggal selesai tidak boleh sebelum tanggal mulai penempatan';
    END IF;

    UPDATE tbl_penempatan SET status = 'Selesai', tgl_selesai = p_tgl_selesai
    WHERE id = p_id_penempatan;
    -- Jadwal setelah tanggal selesai dihapus (beserta riwayat perubahannya) bila belum ada absensi pada tanggal
    -- itu dan jadwal tidak dipakai pengajuan tukar shift; logika sama dengan sp_rotasi_karyawan.
    DELETE r FROM tbl_jadwal_kerja_riwayat r
      JOIN tbl_jadwal_kerja j ON j.id = r.id_jadwal_kerja
    WHERE j.id_penempatan = p_id_penempatan
      AND j.tanggal_kerja > p_tgl_selesai
      AND NOT EXISTS (SELECT 1 FROM tbl_absensi a WHERE a.id_penempatan = j.id_penempatan AND a.tgl = j.tanggal_kerja)
      AND NOT EXISTS (SELECT 1 FROM tbl_pertukaran_shift ps WHERE ps.id_jadwal_pengaju = j.id);
    DELETE j FROM tbl_jadwal_kerja j
    WHERE j.id_penempatan = p_id_penempatan
      AND j.tanggal_kerja > p_tgl_selesai
      AND NOT EXISTS (SELECT 1 FROM tbl_absensi a WHERE a.id_penempatan = j.id_penempatan AND a.tgl = j.tanggal_kerja)
      AND NOT EXISTS (SELECT 1 FROM tbl_pertukaran_shift ps WHERE ps.id_jadwal_pengaju = j.id);
    -- Kembali Tersedia hanya bila tidak ada penempatan Aktif lain untuk karyawan ini.
    UPDATE tbl_karyawan SET status = 'Tersedia'
    WHERE id = v_karyawan
      AND NOT EXISTS (SELECT 1 FROM tbl_penempatan
                      WHERE id_karyawan = v_karyawan AND status = 'Aktif');
  COMMIT;
END //

DROP PROCEDURE IF EXISTS `sp_setujui_pengajuan_ketidakhadiran` //
CREATE PROCEDURE `sp_setujui_pengajuan_ketidakhadiran`(IN p_id INT, IN p_diproses_oleh INT)
BEGIN
  DECLARE v_karyawan INT DEFAULT NULL;
  DECLARE v_kategori VARCHAR(10);
  DECLARE v_jenis VARCHAR(10);
  DECLARE v_mulai DATE;
  DECLARE v_selesai DATE;
  DECLARE v_status VARCHAR(10) DEFAULT NULL;
  DECLARE v_alasan VARCHAR(500);
  DECLARE v_tgl DATE;
  DECLARE v_pen INT;
  DECLARE v_id_alpha INT;
  DECLARE v_jumlah INT DEFAULT 0;
  DECLARE v_pesan VARCHAR(255);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN SET @sji_pengajuan_disetujui = NULL; RESIGNAL; END;

  IF p_diproses_oleh IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pemroses pengajuan wajib diisi.';
  END IF;

  SELECT id_karyawan, jenis, tgl_mulai, tgl_selesai, status, alasan
  INTO v_karyawan, v_jenis, v_mulai, v_selesai, v_status, v_alasan
  FROM tbl_pengajuan_ketidakhadiran WHERE id = p_id
  FOR UPDATE;

  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengajuan ketidakhadiran tidak ditemukan.';
  END IF;
  IF v_status <> 'Menunggu' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengajuan ini sudah diproses sebelumnya dan tidak dapat diproses lagi.';
  END IF;

  SET v_kategori = (SELECT kategori FROM tbl_karyawan WHERE id = v_karyawan);

  -- Tahap periksa: tidak ada baris yang ditulis bila satu tanggal saja bermasalah.
  -- Hari Libur di roster (termasuk jadwal yang digantikan rekan) dan hari tanpa penempatan dilewati.
  -- Alpha tanpa check-in (termasuk Alpha otomatis) bukan halangan: barisnya diganti jenis pengajuan.
  SET v_tgl = v_mulai;
  WHILE v_tgl <= v_selesai DO
    SET v_pen = (SELECT id FROM tbl_penempatan
                 WHERE id_karyawan = v_karyawan AND tgl_mulai <= v_tgl AND (tgl_selesai IS NULL OR tgl_selesai >= v_tgl)
                 ORDER BY tgl_mulai DESC, id DESC LIMIT 1);
    IF NOT (fn_status_roster(v_karyawan, v_tgl) <=> 'Libur') AND (v_pen IS NOT NULL OR v_kategori = 'Internal') THEN
      IF EXISTS (SELECT 1 FROM tbl_absensi WHERE id_karyawan = v_karyawan AND tgl = v_tgl
                 AND NOT (status_kehadiran = 'Alpha' AND jam_masuk IS NULL)) THEN
        SET v_pesan = CONCAT('Karyawan sudah memiliki catatan absensi pada ', DATE_FORMAT(v_tgl, '%d-%m-%Y'),
                             '. Pengajuan tidak dapat disetujui.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_pesan;
      END IF;
      -- Payroll yang sudah dibuat tidak dihitung ulang, jadi absensi periodenya tidak boleh berubah lagi.
      IF EXISTS (SELECT 1 FROM tbl_payroll WHERE id_karyawan = v_karyawan
                 AND periode_bulan = MONTH(v_tgl) AND periode_tahun = YEAR(v_tgl)) THEN
        SET v_pesan = CONCAT('Payroll periode ', DATE_FORMAT(v_tgl, '%m/%Y'),
                             ' karyawan ini sudah dibuat. Pengajuan tidak dapat disetujui.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_pesan;
      END IF;
      SET v_jumlah = v_jumlah + 1;
    END IF;
    SET v_tgl = v_tgl + INTERVAL 1 DAY;
  END WHILE;

  IF v_jumlah = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tidak ada hari kerja dalam rentang pengajuan (semua Libur atau di luar masa penempatan).';
  END IF;

  -- Tahap catat.
  SET v_tgl = v_mulai;
  WHILE v_tgl <= v_selesai DO
    SET v_pen = (SELECT id FROM tbl_penempatan
                 WHERE id_karyawan = v_karyawan AND tgl_mulai <= v_tgl AND (tgl_selesai IS NULL OR tgl_selesai >= v_tgl)
                 ORDER BY tgl_mulai DESC, id DESC LIMIT 1);
    IF NOT (fn_status_roster(v_karyawan, v_tgl) <=> 'Libur') AND (v_pen IS NOT NULL OR v_kategori = 'Internal') THEN
      SET v_id_alpha = (SELECT id FROM tbl_absensi
                        WHERE id_karyawan = v_karyawan AND tgl = v_tgl AND status_kehadiran = 'Alpha' AND jam_masuk IS NULL);
      IF v_id_alpha IS NOT NULL THEN
        UPDATE tbl_absensi
        SET status_kehadiran = v_jenis, keterangan = LEFT(CONCAT('Pengajuan #', p_id, ': ', v_alasan), 255)
        WHERE id = v_id_alpha;
      ELSE
        INSERT INTO tbl_absensi (id_karyawan, id_penempatan, tgl, status_kehadiran, keterangan)
        VALUES (v_karyawan, v_pen, v_tgl, v_jenis, LEFT(CONCAT('Pengajuan #', p_id, ': ', v_alasan), 255));
      END IF;
    END IF;
    SET v_tgl = v_tgl + INTERVAL 1 DAY;
  END WHILE;

  SET @sji_pengajuan_disetujui = p_id;
  UPDATE tbl_pengajuan_ketidakhadiran
  SET status = 'Disetujui', diproses_oleh = p_diproses_oleh, diproses_pada = NOW(), updated_at = NOW()
  WHERE id = p_id;
  SET @sji_pengajuan_disetujui = NULL;
END //

DROP PROCEDURE IF EXISTS `sp_tandai_alpha_otomatis` //
CREATE PROCEDURE `sp_tandai_alpha_otomatis`(IN p_waktu DATETIME)
BEGIN
  IF p_waktu IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Waktu acuan Alpha otomatis wajib diisi.';
  END IF;

  -- Satu pekerja bisa punya lebih dari satu shift Kerja pada tanggal yang sama (penempatan berbeda, jam tidak
  -- bertabrakan). Absensi hanya satu baris per tanggal, jadi Alpha dicatat setelah shift TERAKHIR berakhir
  -- (sampai saat itu ia masih bisa check-in), pada penempatan shift pertamanya.
  INSERT INTO tbl_absensi (id_karyawan, id_penempatan, tgl, status_kehadiran, keterangan)
  SELECT s.id_pekerja,
         CAST(SUBSTRING_INDEX(GROUP_CONCAT(s.id_penempatan ORDER BY s.mulai, s.id_penempatan), ',', 1) AS UNSIGNED),
         s.tanggal_kerja,
         'Alpha',
         CONCAT('Alpha otomatis: tidak check-in sampai shift berakhir pukul ', TIME_FORMAT(MAX(s.selesai), '%H:%i'), '.')
  FROM (
    SELECT COALESCE(j.id_karyawan_pengganti, p.id_karyawan) AS id_pekerja,
           j.id_penempatan,
           j.tanggal_kerja,
           TIMESTAMP(j.tanggal_kerja, j.jam_masuk) AS mulai,
           TIMESTAMP(IF(j.jam_pulang <= j.jam_masuk, j.tanggal_kerja + INTERVAL 1 DAY, j.tanggal_kerja), j.jam_pulang) AS selesai
    FROM tbl_jadwal_kerja j
    JOIN tbl_penempatan p ON p.id = j.id_penempatan
    WHERE j.status = 'Kerja'
      AND j.jam_masuk IS NOT NULL AND j.jam_pulang IS NOT NULL
      AND j.tanggal_kerja BETWEEN DATE(p_waktu) - INTERVAL 8 DAY AND DATE(p_waktu)
      AND j.tanggal_kerja >= p.tgl_mulai
      AND (p.tgl_selesai IS NULL OR j.tanggal_kerja <= p.tgl_selesai)
  ) s
  JOIN tbl_karyawan k ON k.id = s.id_pekerja
  WHERE k.status NOT IN ('Nonaktif', 'Cuti')
    AND NOT EXISTS (SELECT 1 FROM tbl_absensi a WHERE a.id_karyawan = s.id_pekerja AND a.tgl = s.tanggal_kerja)
    AND NOT EXISTS (SELECT 1 FROM tbl_payroll py WHERE py.id_karyawan = s.id_pekerja
                    AND py.periode_bulan = MONTH(s.tanggal_kerja) AND py.periode_tahun = YEAR(s.tanggal_kerja))
  GROUP BY s.id_pekerja, s.tanggal_kerja
  HAVING MAX(s.selesai) <= p_waktu
     AND MAX(s.selesai) > p_waktu - INTERVAL 7 DAY;
END //

DROP PROCEDURE IF EXISTS `sp_update_status_bayar` //
CREATE PROCEDURE `sp_update_status_bayar`(
  IN p_jenis VARCHAR(10), IN p_id INT, IN p_tanggal DATE)
BEGIN
  IF p_jenis = 'INVOICE' THEN
    UPDATE tbl_invoice SET status = 'Lunas', tgl_pembayaran = p_tanggal WHERE id = p_id;
  ELSEIF p_jenis = 'PAYROLL' THEN
    IF NOT EXISTS (SELECT 1 FROM tbl_payroll WHERE id = p_id) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payroll tidak ditemukan';
    END IF;
    UPDATE tbl_payroll SET status_bayar = 'Sudah Lunas', tgl_bayar = p_tanggal
    WHERE id = p_id AND status_bayar = 'Belum Dibayar';
    IF ROW_COUNT() = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payroll ini sudah dicairkan sebelumnya';
    END IF;
  ELSE
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jenis harus INVOICE atau PAYROLL';
  END IF;
END //

DELIMITER ;

-- ############################################################
-- sql/final/05_trigger.sql
-- ############################################################

-- ============================================================
-- sql/final/05_trigger.sql — Trigger
-- Diekspor dari database db_sji (MySQL 8) setelah migration terakhir (sql/Komponen/27). DEFINER dihapus agar bisa
-- diimpor di komputer lain. Urutan impor: lihat sql/README.md.
-- ============================================================

-- Charset koneksi saat impor: klien mysql di Windows memakai cp850 bila tidak diatur.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

DELIMITER //

DROP TRIGGER IF EXISTS `trg_validasi_absen_masuk` //
CREATE TRIGGER `trg_validasi_absen_masuk` BEFORE INSERT ON `tbl_absensi` FOR EACH ROW BEGIN
  DECLARE v_kategori VARCHAR(10);
  DECLARE v_pen INT;
  DECLARE v_telat INT;
  DECLARE v_tidak_ada INT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_tidak_ada = 1;

  IF NEW.jam_masuk IS NOT NULL THEN
    SELECT kategori INTO v_kategori FROM tbl_karyawan WHERE id = NEW.id_karyawan;

    IF NEW.id_penempatan IS NULL THEN
      SELECT p.id INTO v_pen
      FROM tbl_penempatan p
      WHERE p.id_karyawan = NEW.id_karyawan AND p.status = 'Aktif'
        AND p.tgl_mulai <= NEW.tgl AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= NEW.tgl)
      ORDER BY p.tgl_mulai DESC, p.id DESC
      LIMIT 1;
      SET NEW.id_penempatan = v_pen;
    END IF;

    IF NEW.foto_masuk IS NOT NULL THEN
      IF fn_id_absensi_aktif(NEW.id_karyawan) IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Anda masih tercatat bekerja pada shift sebelumnya. Lakukan check-out terlebih dahulu.';
      END IF;

      IF v_kategori = 'Lapangan' AND NEW.id_penempatan IS NULL THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Anda belum memiliki penempatan aktif. Absensi dapat dilakukan setelah ditempatkan oleh bagian Operasional.';
      END IF;
    END IF;

    IF NEW.status_kehadiran = 'Hadir' THEN
      SET v_telat = fn_menit_terlambat(fn_jadwal_absensi(NEW.id_penempatan, NEW.tgl, 'datang'), NEW.jam_masuk);
      IF v_telat IS NOT NULL AND v_telat > 30 THEN
        SET NEW.status_kehadiran = 'Terlambat';
        SET NEW.menit_terlambat = v_telat;
      END IF;
    END IF;
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_cek_penempatan_absensi_insert` //
CREATE TRIGGER `trg_cek_penempatan_absensi_insert` BEFORE INSERT ON `tbl_absensi` FOR EACH ROW BEGIN
  CALL sp_cek_penempatan_absensi(NEW.id_karyawan, NEW.id_penempatan, NEW.tgl);
END //

DROP TRIGGER IF EXISTS `trg_auto_hitung_lembur` //
CREATE TRIGGER `trg_auto_hitung_lembur` BEFORE UPDATE ON `tbl_absensi` FOR EACH ROW BEGIN
  DECLARE v_durasi INT;
  DECLARE v_pulang TIME;
  DECLARE v_sampai_pulang INT;
  DECLARE v_pesan VARCHAR(255);

  IF NEW.jam_keluar IS NOT NULL AND OLD.jam_keluar IS NULL AND NEW.jam_masuk IS NOT NULL THEN
    SET v_durasi = FLOOR(MOD(TIME_TO_SEC(NEW.jam_keluar) - TIME_TO_SEC(NEW.jam_masuk) + 86400, 86400) / 60);

    IF NEW.foto_keluar IS NOT NULL AND v_durasi < 30 THEN
      SET v_pesan = CONCAT('Check-out ditolak: minimal 30 menit setelah check-in (baru ', v_durasi, ' menit).');
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_pesan;
    END IF;

    SET v_pulang = fn_jadwal_absensi(NEW.id_penempatan, NEW.tgl, 'pulang');
    IF v_pulang IS NULL THEN
      SET NEW.jam_lembur = 0;
    ELSE
      SET v_sampai_pulang = FLOOR(MOD(TIME_TO_SEC(v_pulang) - TIME_TO_SEC(NEW.jam_masuk) + 86400, 86400) / 60);
      SET NEW.jam_lembur = GREATEST(0, FLOOR((v_durasi - v_sampai_pulang) / 60));
    END IF;
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_cek_penempatan_absensi_update` //
CREATE TRIGGER `trg_cek_penempatan_absensi_update` BEFORE UPDATE ON `tbl_absensi` FOR EACH ROW BEGIN
  IF NOT (NEW.id_karyawan <=> OLD.id_karyawan) OR NOT (NEW.id_penempatan <=> OLD.id_penempatan) OR NOT (NEW.tgl <=> OLD.tgl) THEN
    CALL sp_cek_penempatan_absensi(NEW.id_karyawan, NEW.id_penempatan, NEW.tgl);
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_log_status_invoice` //
CREATE TRIGGER `trg_log_status_invoice` AFTER UPDATE ON `tbl_invoice` FOR EACH ROW BEGIN
  IF NOT (NEW.status <=> OLD.status) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_invoice', 'UPDATE', NEW.id,
            LEFT(CONCAT('Status invoice ', NEW.nomor_invoice, ': ', OLD.status, ' -> ', NEW.status), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_cek_jadwal_kerja_insert` //
CREATE TRIGGER `trg_cek_jadwal_kerja_insert` BEFORE INSERT ON `tbl_jadwal_kerja` FOR EACH ROW BEGIN
  IF NEW.id_karyawan_pengganti IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengganti shift hanya dapat ditetapkan melalui pengajuan backup shift yang disetujui.';
  END IF;
  CALL sp_cek_jadwal_kerja(NULL, NEW.id_penempatan, NEW.tanggal_kerja, NEW.status, NEW.jam_masuk, NEW.jam_pulang, NULL);
END //

DROP TRIGGER IF EXISTS `trg_cek_jadwal_kerja_update` //
CREATE TRIGGER `trg_cek_jadwal_kerja_update` BEFORE UPDATE ON `tbl_jadwal_kerja` FOR EACH ROW BEGIN
  IF EXISTS (SELECT 1 FROM tbl_pertukaran_shift WHERE id_jadwal_pengaju = OLD.id AND status = 'Menunggu')
     AND (NOT (NEW.status <=> OLD.status) OR NOT (NEW.jam_masuk <=> OLD.jam_masuk) OR NOT (NEW.jam_pulang <=> OLD.jam_pulang)
          OR NOT (NEW.id_penempatan <=> OLD.id_penempatan) OR NOT (NEW.tanggal_kerja <=> OLD.tanggal_kerja)
          OR NOT (NEW.id_karyawan_pengganti <=> OLD.id_karyawan_pengganti)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jadwal ini sedang diajukan untuk backup shift. Proses atau tunggu pengajuan tersebut selesai terlebih dahulu.';
  END IF;
  IF NEW.id_karyawan_pengganti IS NOT NULL AND NOT (NEW.id_karyawan_pengganti <=> OLD.id_karyawan_pengganti)
     AND NOT EXISTS (SELECT 1 FROM tbl_pertukaran_shift
                     WHERE id_jadwal_pengaju = NEW.id AND id_karyawan_rekan = NEW.id_karyawan_pengganti AND status = 'Disetujui') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengganti shift hanya dapat ditetapkan melalui pengajuan backup shift yang disetujui.';
  END IF;
  CALL sp_cek_jadwal_kerja(OLD.id, NEW.id_penempatan, NEW.tanggal_kerja, NEW.status, NEW.jam_masuk, NEW.jam_pulang, NEW.id_karyawan_pengganti);
END //

DROP TRIGGER IF EXISTS `trg_set_status_karyawan_baru` //
CREATE TRIGGER `trg_set_status_karyawan_baru` BEFORE INSERT ON `tbl_karyawan` FOR EACH ROW BEGIN
  IF NEW.kategori = 'Internal' THEN
    IF NEW.gaji_pokok IS NULL THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Karyawan Internal wajib diisi gaji_pokoknya';
    END IF;
    SET NEW.status = 'Aktif';
    SET NEW.id_jenis_layanan = NULL;
  ELSE
    IF NEW.id_jenis_layanan IS NULL THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Karyawan Lapangan wajib dipilih jenis layanannya';
    END IF;
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_karyawan_validasi_status` //
CREATE TRIGGER `trg_karyawan_validasi_status` BEFORE UPDATE ON `tbl_karyawan` FOR EACH ROW BEGIN
  DECLARE v_penempatan_aktif INT;

  IF NOT (NEW.status <=> OLD.status) THEN
    IF NEW.kategori = 'Internal' THEN
      IF NEW.status NOT IN ('Aktif', 'Cuti', 'Nonaktif') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status karyawan Internal hanya boleh Aktif, Cuti, atau Nonaktif';
      END IF;
    ELSE
      SET v_penempatan_aktif = (SELECT COUNT(*) FROM tbl_penempatan
                                WHERE id_karyawan = NEW.id AND status = 'Aktif');
      IF NEW.status = 'Ditempatkan' THEN
        IF v_penempatan_aktif = 0 THEN
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status Ditempatkan hanya diatur otomatis saat penempatan dibuat oleh Operasional';
        END IF;
      ELSEIF NEW.status NOT IN ('Tersedia', 'Cuti', 'Nonaktif') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status karyawan Lapangan hanya boleh Tersedia, Cuti, atau Nonaktif';
      ELSEIF v_penempatan_aktif > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status tidak dapat diubah karena karyawan masih memiliki penempatan Aktif. Akhiri penempatan terlebih dahulu';
      END IF;
    END IF;
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_auto_akun_karyawan` //
CREATE TRIGGER `trg_auto_akun_karyawan` AFTER INSERT ON `tbl_karyawan` FOR EACH ROW BEGIN
  DECLARE v_role INT;

  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_karyawan', 'INSERT', NEW.id,
          LEFT(CONCAT('Karyawan baru ', NEW.nip, ' - ', NEW.nama, ' (', NEW.kategori, ', ', NEW.status, ')'), 255));

  -- Password awal = hash bcrypt terkunci; aplikasi (App\Support\AkunKaryawan) langsung menggantinya dengan bcrypt(NIP).
  IF NEW.kategori = 'Lapangan' THEN
    SELECT id INTO v_role FROM tbl_roles WHERE nama_role = 'Karyawan Lapangan';
    INSERT INTO tbl_users (id_karyawan, username, password, id_role)
    VALUES (NEW.id, NEW.nip, '$2y$10$vD0pmH1xSX9/QIv0rxl02O/TxC6DOMswXqBkiMXsizEn4ougEBwqi', v_role);
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_karyawan_sinkron_akun` //
CREATE TRIGGER `trg_karyawan_sinkron_akun` AFTER UPDATE ON `tbl_karyawan` FOR EACH ROW BEGIN
  IF NOT (NEW.status <=> OLD.status) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_karyawan', 'UPDATE', NEW.id,
            LEFT(CONCAT('Status karyawan ', NEW.nip, ' - ', NEW.nama, ': ', OLD.status, ' -> ', NEW.status), 255));

    IF NEW.status = 'Nonaktif' THEN
      UPDATE tbl_users SET status = 'Nonaktif' WHERE id_karyawan = NEW.id;
    ELSEIF OLD.status = 'Nonaktif' AND NEW.status IN ('Tersedia', 'Aktif') THEN
      UPDATE tbl_users SET status = 'Aktif' WHERE id_karyawan = NEW.id;
    END IF;
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_karyawan_log_hapus` //
CREATE TRIGGER `trg_karyawan_log_hapus` AFTER DELETE ON `tbl_karyawan` FOR EACH ROW BEGIN
  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_karyawan', 'DELETE', OLD.id,
          LEFT(CONCAT('Karyawan dihapus ', OLD.nip, ' - ', OLD.nama, ' (', OLD.kategori, ')'), 255));
END //

DROP TRIGGER IF EXISTS `trg_klien_kode_otomatis` //
CREATE TRIGGER `trg_klien_kode_otomatis` BEFORE INSERT ON `tbl_klien` FOR EACH ROW BEGIN
  DECLARE v_urut INT UNSIGNED;

  SELECT COALESCE(MAX(CAST(SUBSTRING(kode_klien, 3) AS UNSIGNED)), 0) + 1 INTO v_urut
  FROM tbl_klien
  WHERE kode_klien LIKE 'KL%';

  SET NEW.kode_klien = CONCAT('KL', LPAD(v_urut, GREATEST(3, CHAR_LENGTH(v_urut)), '0'));
END //

DROP TRIGGER IF EXISTS `trg_klien_kode_tetap` //
CREATE TRIGGER `trg_klien_kode_tetap` BEFORE UPDATE ON `tbl_klien` FOR EACH ROW BEGIN
  IF NOT (NEW.kode_klien <=> OLD.kode_klien) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kode klien dibuat otomatis dan tidak dapat diubah.';
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_klien_log_tambah` //
CREATE TRIGGER `trg_klien_log_tambah` AFTER INSERT ON `tbl_klien` FOR EACH ROW BEGIN
  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_klien', 'INSERT', NEW.id,
          LEFT(CONCAT('Klien baru ', NEW.kode_klien, ' - ', NEW.nama_perusahaan, ' (', NEW.status, ')'), 255));
END //

DROP TRIGGER IF EXISTS `trg_klien_log_ubah` //
CREATE TRIGGER `trg_klien_log_ubah` AFTER UPDATE ON `tbl_klien` FOR EACH ROW BEGIN
  IF NOT (NEW.status <=> OLD.status) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_klien', 'UPDATE', NEW.id,
            LEFT(CONCAT('Status klien ', NEW.kode_klien, ' - ', NEW.nama_perusahaan, ': ', OLD.status, ' -> ', NEW.status), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_koreksi_check_out_insert` //
CREATE TRIGGER `trg_koreksi_check_out_insert` BEFORE INSERT ON `tbl_koreksi_check_out` FOR EACH ROW BEGIN
  CALL sp_cek_koreksi_check_out(NEW.id_absensi, NEW.jam_keluar);
END //

DROP TRIGGER IF EXISTS `trg_koreksi_check_out_update` //
CREATE TRIGGER `trg_koreksi_check_out_update` BEFORE UPDATE ON `tbl_koreksi_check_out` FOR EACH ROW BEGIN
  -- Diperiksa ulang saat disetujui, termasuk pengajuan yang dibuat sebelum aturan ini ada.
  IF (NEW.status = 'Disetujui' AND OLD.status <> 'Disetujui')
     OR NOT (NEW.jam_keluar <=> OLD.jam_keluar) OR NOT (NEW.id_absensi <=> OLD.id_absensi) THEN
    CALL sp_cek_koreksi_check_out(NEW.id_absensi, NEW.jam_keluar);
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_log_aktivitas_tolak_update` //
CREATE TRIGGER `trg_log_aktivitas_tolak_update` BEFORE UPDATE ON `tbl_log_aktivitas` FOR EACH ROW BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Log aktivitas tidak boleh diubah karena merupakan jejak audit';
END //

DROP TRIGGER IF EXISTS `trg_log_aktivitas_tolak_delete` //
CREATE TRIGGER `trg_log_aktivitas_tolak_delete` BEFORE DELETE ON `tbl_log_aktivitas` FOR EACH ROW BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Log aktivitas tidak boleh dihapus karena merupakan jejak audit';
END //

DROP TRIGGER IF EXISTS `trg_log_status_payroll` //
CREATE TRIGGER `trg_log_status_payroll` AFTER UPDATE ON `tbl_payroll` FOR EACH ROW BEGIN
  IF NOT (NEW.status_bayar <=> OLD.status_bayar) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_payroll', 'UPDATE', NEW.id,
            LEFT(CONCAT('Status bayar payroll ', LPAD(NEW.periode_bulan, 2, '0'), '/', NEW.periode_tahun, ' karyawan #', NEW.id_karyawan,
                        ': ', OLD.status_bayar, ' -> ', NEW.status_bayar), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_penempatan_log_tambah` //
CREATE TRIGGER `trg_penempatan_log_tambah` AFTER INSERT ON `tbl_penempatan` FOR EACH ROW BEGIN
  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_penempatan', 'INSERT', NEW.id,
          LEFT(CONCAT('Penempatan baru: ',
                      IFNULL((SELECT CONCAT(nip, ' - ', nama) FROM tbl_karyawan WHERE id = NEW.id_karyawan), CONCAT('karyawan #', NEW.id_karyawan)),
                      ' ke ', IFNULL((SELECT nama_perusahaan FROM tbl_klien WHERE id = NEW.id_klien), CONCAT('klien #', NEW.id_klien)),
                      ' mulai ', NEW.tgl_mulai), 255));
END //

DROP TRIGGER IF EXISTS `trg_penempatan_log_ubah` //
CREATE TRIGGER `trg_penempatan_log_ubah` AFTER UPDATE ON `tbl_penempatan` FOR EACH ROW BEGIN
  IF NOT (NEW.status <=> OLD.status) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_penempatan', 'UPDATE', NEW.id,
            LEFT(CONCAT('Status penempatan #', NEW.id, ' (',
                        IFNULL((SELECT nama FROM tbl_karyawan WHERE id = NEW.id_karyawan), CONCAT('karyawan #', NEW.id_karyawan)),
                        '): ', OLD.status, ' -> ', NEW.status,
                        IF(NEW.tgl_selesai IS NULL, '', CONCAT(', selesai ', NEW.tgl_selesai))), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_penempatan_batalkan_backup` //
CREATE TRIGGER `trg_penempatan_batalkan_backup` AFTER UPDATE ON `tbl_penempatan` FOR EACH ROW BEGIN
  IF NOT (NEW.status <=> OLD.status) OR NOT (NEW.tgl_selesai <=> OLD.tgl_selesai) OR NOT (NEW.tgl_mulai <=> OLD.tgl_mulai) THEN
    -- Jadwal pengaju berada di penempatan yang berakhir/dirotasi.
    UPDATE tbl_pertukaran_shift ps
    JOIN tbl_jadwal_kerja j ON j.id = ps.id_jadwal_pengaju
    SET ps.status = 'Dibatalkan',
        ps.catatan_keputusan = 'Dibatalkan otomatis: penempatan pengaju berakhir atau dirotasi.',
        ps.diproses_pada = NOW(), ps.updated_at = NOW()
    WHERE ps.status = 'Menunggu' AND j.id_penempatan = NEW.id
      AND (NEW.status <> 'Aktif' OR j.tanggal_kerja < NEW.tgl_mulai
           OR (NEW.tgl_selesai IS NOT NULL AND j.tanggal_kerja > NEW.tgl_selesai));

    -- Rekan tidak lagi punya penempatan aktif pada tanggal shift yang diminta.
    UPDATE tbl_pertukaran_shift ps
    SET ps.status = 'Dibatalkan',
        ps.catatan_keputusan = 'Dibatalkan otomatis: penempatan rekan pengganti berakhir atau dirotasi.',
        ps.diproses_pada = NOW(), ps.updated_at = NOW()
    WHERE ps.status = 'Menunggu' AND ps.id_karyawan_rekan = NEW.id_karyawan
      AND NOT EXISTS (SELECT 1 FROM tbl_penempatan p
                      WHERE p.id_karyawan = NEW.id_karyawan AND p.status = 'Aktif'
                        AND p.tgl_mulai <= ps.tanggal_kerja AND (p.tgl_selesai IS NULL OR p.tgl_selesai >= ps.tanggal_kerja));
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_pengajuan_ketidakhadiran_insert` //
CREATE TRIGGER `trg_pengajuan_ketidakhadiran_insert` BEFORE INSERT ON `tbl_pengajuan_ketidakhadiran` FOR EACH ROW BEGIN
  DECLARE v_pesan VARCHAR(255);
  DECLARE v_bentrok DATE DEFAULT NULL;

  IF NEW.status <> 'Menunggu' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengajuan ketidakhadiran baru harus berstatus Menunggu.';
  END IF;
  IF (SELECT status FROM tbl_karyawan WHERE id = NEW.id_karyawan) = 'Nonaktif' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Karyawan berstatus Nonaktif tidak dapat mengajukan ketidakhadiran.';
  END IF;

  SET v_bentrok = (SELECT MIN(pk.tgl_mulai) FROM tbl_pengajuan_ketidakhadiran pk
                   WHERE pk.id_karyawan = NEW.id_karyawan AND pk.status IN ('Menunggu', 'Disetujui')
                     AND pk.tgl_mulai <= NEW.tgl_selesai AND pk.tgl_selesai >= NEW.tgl_mulai);
  IF v_bentrok IS NOT NULL THEN
    SET v_pesan = CONCAT('Rentang tanggal bertabrakan dengan pengajuan lain yang mulai ', DATE_FORMAT(v_bentrok, '%d-%m-%Y'),
                         ' (Menunggu/Disetujui).');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_pesan;
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_pengajuan_ketidakhadiran_update` //
CREATE TRIGGER `trg_pengajuan_ketidakhadiran_update` BEFORE UPDATE ON `tbl_pengajuan_ketidakhadiran` FOR EACH ROW BEGIN
  IF NOT (NEW.id_karyawan <=> OLD.id_karyawan) OR NOT (NEW.jenis <=> OLD.jenis)
     OR NOT (NEW.tgl_mulai <=> OLD.tgl_mulai) OR NOT (NEW.tgl_selesai <=> OLD.tgl_selesai)
     OR NOT (NEW.alasan <=> OLD.alasan) OR NOT (NEW.file_bukti <=> OLD.file_bukti) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Isi pengajuan ketidakhadiran tidak dapat diubah setelah dikirim.';
  END IF;
  IF OLD.status <> 'Menunggu' AND NOT (NEW.status <=> OLD.status) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengajuan ini sudah diproses sebelumnya dan tidak dapat diproses lagi.';
  END IF;
  -- Persetujuan wajib lewat procedure agar baris absensi tercatat dalam operasi yang sama.
  IF NEW.status = 'Disetujui' AND OLD.status = 'Menunggu' AND NOT (@sji_pengajuan_disetujui <=> NEW.id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Persetujuan ketidakhadiran hanya dapat dilakukan melalui sp_setujui_pengajuan_ketidakhadiran.';
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_pertukaran_shift_insert` //
CREATE TRIGGER `trg_pertukaran_shift_insert` BEFORE INSERT ON `tbl_pertukaran_shift` FOR EACH ROW BEGIN
  IF NEW.status <> 'Menunggu' OR NEW.status_rekan <> 'Menunggu' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengajuan backup shift baru harus berstatus Menunggu.';
  END IF;
  CALL sp_cek_pertukaran_shift(NEW.id_jadwal_pengaju, NEW.id_karyawan_pengaju, NEW.id_karyawan_rekan, NEW.tanggal_kerja);
END //

DROP TRIGGER IF EXISTS `trg_pertukaran_shift_update` //
CREATE TRIGGER `trg_pertukaran_shift_update` BEFORE UPDATE ON `tbl_pertukaran_shift` FOR EACH ROW BEGIN
  IF NOT (NEW.id_jadwal_pengaju <=> OLD.id_jadwal_pengaju) OR NOT (NEW.id_karyawan_pengaju <=> OLD.id_karyawan_pengaju)
     OR NOT (NEW.id_karyawan_rekan <=> OLD.id_karyawan_rekan) OR NOT (NEW.tanggal_kerja <=> OLD.tanggal_kerja) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jadwal, pengaju, rekan, dan tanggal pengajuan tidak dapat diubah.';
  END IF;
  IF OLD.status <> 'Menunggu' AND NOT (NEW.status <=> OLD.status) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengajuan ini sudah diproses sebelumnya dan tidak dapat diproses lagi.';
  END IF;
  IF OLD.status_rekan <> 'Menunggu' AND NOT (NEW.status_rekan <=> OLD.status_rekan) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rekan sudah menanggapi pengajuan ini.';
  END IF;
  IF NEW.status = 'Disetujui' AND OLD.status = 'Menunggu' AND NEW.status_rekan <> 'Diterima' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pengajuan belum diterima rekan sehingga belum dapat disetujui.';
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_users_log_tambah` //
CREATE TRIGGER `trg_users_log_tambah` AFTER INSERT ON `tbl_users` FOR EACH ROW BEGIN
  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_users', 'INSERT', NEW.id,
          LEFT(CONCAT('Akun baru ', NEW.username, ' (role ',
                      IFNULL((SELECT nama_role FROM tbl_roles WHERE id = NEW.id_role), NEW.id_role), ', ', NEW.status, ')'), 255));
END //

DROP TRIGGER IF EXISTS `trg_users_log_ubah` //
CREATE TRIGGER `trg_users_log_ubah` AFTER UPDATE ON `tbl_users` FOR EACH ROW BEGIN
  IF NOT (NEW.id_role <=> OLD.id_role) OR NOT (NEW.status <=> OLD.status) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_users', 'UPDATE', NEW.id,
            LEFT(CONCAT('Akun ', NEW.username, ': ', CONCAT_WS('; ',
                 IF(NEW.id_role <=> OLD.id_role, NULL,
                    CONCAT('role ', IFNULL((SELECT nama_role FROM tbl_roles WHERE id = OLD.id_role), OLD.id_role),
                           ' -> ', IFNULL((SELECT nama_role FROM tbl_roles WHERE id = NEW.id_role), NEW.id_role))),
                 IF(NEW.status <=> OLD.status, NULL, CONCAT('status ', OLD.status, ' -> ', NEW.status)))), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_users_log_hapus` //
CREATE TRIGGER `trg_users_log_hapus` AFTER DELETE ON `tbl_users` FOR EACH ROW BEGIN
  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_users', 'DELETE', OLD.id,
          LEFT(CONCAT('Akun dihapus ', OLD.username), 255));
END //

DROP TRIGGER IF EXISTS `trg_komponen_gaji_log_tambah` //
CREATE TRIGGER `trg_komponen_gaji_log_tambah` AFTER INSERT ON `tbl_komponen_gaji` FOR EACH ROW BEGIN
  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_komponen_gaji', 'INSERT', NEW.id,
          LEFT(CONCAT('Komponen gaji ', LPAD(NEW.periode_bulan, 2, '0'), '/', NEW.periode_tahun, ' karyawan #', NEW.id_karyawan,
                        ': gaji pokok ', IFNULL(NEW.gaji_pokok, '-'), ', tunjangan ', NEW.tunjangan, ', potongan pinjaman ', NEW.potongan_pinjaman), 255));
END //

DROP TRIGGER IF EXISTS `trg_komponen_gaji_log_ubah` //
CREATE TRIGGER `trg_komponen_gaji_log_ubah` AFTER UPDATE ON `tbl_komponen_gaji` FOR EACH ROW BEGIN
  IF NOT (NEW.gaji_pokok <=> OLD.gaji_pokok AND NEW.tunjangan <=> OLD.tunjangan
          AND NEW.potongan_pinjaman <=> OLD.potongan_pinjaman) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_komponen_gaji', 'UPDATE', NEW.id,
            LEFT(CONCAT('Komponen gaji ', LPAD(NEW.periode_bulan, 2, '0'), '/', NEW.periode_tahun, ' karyawan #', NEW.id_karyawan,
                        ': gaji pokok ', IFNULL(NEW.gaji_pokok, '-'), ', tunjangan ', NEW.tunjangan, ', potongan pinjaman ', NEW.potongan_pinjaman), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_users_password_bcrypt_insert` //
CREATE TRIGGER `trg_users_password_bcrypt_insert` BEFORE INSERT ON `tbl_users` FOR EACH ROW BEGIN
  IF NEW.password IS NULL OR LEFT(NEW.password, 4) <> '$2y$' OR CHAR_LENGTH(NEW.password) <> 60 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password harus berupa hash bcrypt ($2y$).';
  END IF;
END //

DROP TRIGGER IF EXISTS `trg_users_password_bcrypt_update` //
CREATE TRIGGER `trg_users_password_bcrypt_update` BEFORE UPDATE ON `tbl_users` FOR EACH ROW BEGIN
  -- Hanya saat password diganti, agar akun lama non-bcrypt masih bisa diubah kolom lainnya.
  IF NOT (NEW.password <=> OLD.password) AND (NEW.password IS NULL OR LEFT(NEW.password, 4) <> '$2y$' OR CHAR_LENGTH(NEW.password) <> 60) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password harus berupa hash bcrypt ($2y$).';
  END IF;
END //

DELIMITER ;

-- ############################################################
-- sql/final/06_event.sql
-- ############################################################

-- ============================================================
-- sql/final/06_event.sql — Event (butuh event_scheduler=ON agar berjalan)
-- Diekspor dari database db_sji (MySQL 8) setelah migration terakhir (sql/Komponen/27). DEFINER dihapus agar bisa
-- diimpor di komputer lain. Urutan impor: lihat sql/README.md.
-- ============================================================

-- Charset koneksi saat impor: klien mysql di Windows memakai cp850 bila tidak diatur.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Event menyimpan zona waktu sesi saat dibuat; NOW() di dalamnya harus WIB seperti aplikasi (config database
-- timezone +07:00), bukan zona waktu sistem server.
SET time_zone = '+07:00';

DELIMITER //

DROP EVENT IF EXISTS `ev_tandai_alpha_otomatis` //
CREATE EVENT `ev_tandai_alpha_otomatis` ON SCHEDULE EVERY 15 MINUTE STARTS '2026-11-27 22:15:36' ON COMPLETION PRESERVE ENABLE COMMENT 'Catat Alpha untuk shift Kerja yang berakhir tanpa check-in (sp_tandai_alpha_otomatis)' DO CALL sp_tandai_alpha_otomatis(NOW()) //

DROP EVENT IF EXISTS `ev_selesaikan_penempatan` //
CREATE EVENT `ev_selesaikan_penempatan` ON SCHEDULE EVERY 1 DAY STARTS '2026-11-30 00:10:00' ON COMPLETION PRESERVE ENABLE COMMENT 'Selesaikan penempatan Aktif yang tgl_selesai-nya sudah lewat (sp_selesai_penempatan)' DO BEGIN
    DECLARE v_selesai INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_tgl DATE;
    DECLARE cur CURSOR FOR
      SELECT id, tgl_selesai FROM tbl_penempatan
      WHERE status = 'Aktif' AND tgl_selesai IS NOT NULL AND tgl_selesai < CURDATE()
      ORDER BY id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_selesai = 1;

    OPEN cur;
    ulang: LOOP
      FETCH cur INTO v_id, v_tgl;
      IF v_selesai THEN LEAVE ulang; END IF;
      -- Satu penempatan yang gagal (mis. ditolak trigger) tidak menghentikan penempatan lain.
      BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION BEGIN END;
        CALL sp_selesai_penempatan(v_id, v_tgl);
      END;
      SET v_selesai = 0;
    END LOOP;
    CLOSE cur;
  END //

DELIMITER ;

-- ############################################################
-- sql/final/07_hak_akses.sql
-- ############################################################

-- ============================================================
-- /sql/komponen/10_hak_akses_database.sql
-- Manajemen hak akses MySQL (DCL): satu ROLE per bagian, prinsip hak minimum.
--
-- JALANKAN PALING TERAKHIR (setelah file 01-09 dan 11), dengan database db_sji terpilih (USE db_sji).
-- Di aplikasi cukup: php artisan migrate (migrasi 2026_11_15_112908_hak_akses_database; setiap
-- migrasi 2026_11_16_* yang menambah/menghapus objek juga memasang ulang file ini).
-- File ini AMAN dijalankan ulang: setiap role dicabut semua haknya dulu, lalu diberi ulang,
-- sehingga isi file ini selalu menjadi satu-satunya sumber kebenaran hak akses.
--
-- File ini TIDAK membuat user dan TIDAK berisi password (repo public).
-- User per bagian dibuat dengan:  php artisan sji:buat-user-db
-- (password acak, ditampilkan sekali di terminal).
--
-- Prinsip:
--   1. Tidak ada role yang boleh CREATE/DROP/ALTER/GRANT.
--   2. Perubahan data penting (penempatan, kontrak, payroll, invoice, buku kas) HANYA lewat
--      stored procedure / trigger. Semua procedure, function, dan view di db_sji memakai
--      SQL SECURITY DEFINER, sehingga cukup diberi EXECUTE/SELECT tanpa hak ke tabel dasarnya.
--   3. Data pribadi (no_ktp, alamat, no_telp, email, tgl_lahir) dan tbl_users.password
--      hanya terlihat oleh HRD. Bagian lain diberi hak per KOLOM.
--   4. Karyawan Lapangan TIDAK diberi akun MySQL: view absensi/slip gaji berisi data semua
--      karyawan dan GRANT tidak bisa membatasi per baris. Pembatasan "data milik sendiri"
--      dilakukan aplikasi (App\Support\KaryawanAktif).
--   5. Tabel internal Laravel (users, sessions, cache, jobs, migrations, ...) tidak diberikan
--      ke role bagian; hanya dipakai aplikasi lewat sji_role_app (user sji_app).
-- ============================================================

CREATE ROLE IF NOT EXISTS 'sji_role_hrd', 'sji_role_operasional', 'sji_role_keuangan', 'sji_role_ceo', 'sji_role_app';

REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'sji_role_hrd', 'sji_role_operasional', 'sji_role_keuangan', 'sji_role_ceo', 'sji_role_app';

-- ------------------------------------------------------------
-- Aplikasi Laravel (user sji_app) — dipakai web saat berjalan, BUKAN untuk migration.
-- DML pada semua tabel database aplikasi (termasuk tabel internal Laravel: users, sessions, cache, jobs),
-- SELECT pada view, EXECUTE pada routine. Tanpa CREATE/DROP/ALTER/INDEX/TRIGGER/EVENT/GRANT, jadi bila
-- terjadi SQL injection, penyerang tetap tidak bisa mengubah struktur, menghapus tabel, atau menaikkan hak.
-- "ON *" = semua objek di database yang sedang dipakai (USE db_sji / koneksi migration).
-- Pemakaian: php artisan sji:buat-user-db app, lalu isi DB_USERNAME=sji_app dan DB_PASSWORD di .env
-- server; migration tetap dijalankan dengan user pemilik skema (root/admin).
-- ------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON * TO 'sji_role_app';

-- ------------------------------------------------------------
-- HRD — rekrutmen, data karyawan, dokumen, akun login
-- ------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON tbl_karyawan TO 'sji_role_hrd';
GRANT SELECT, INSERT, UPDATE, DELETE ON tbl_sertifikat TO 'sji_role_hrd';
GRANT SELECT, INSERT, UPDATE, DELETE ON tbl_users TO 'sji_role_hrd';
GRANT SELECT ON tbl_roles TO 'sji_role_hrd';
GRANT SELECT ON tbl_jenis_layanan TO 'sji_role_hrd';
GRANT SELECT ON tbl_klien TO 'sji_role_hrd';
GRANT SELECT ON tbl_penempatan TO 'sji_role_hrd';
GRANT SELECT ON tbl_absensi TO 'sji_role_hrd';
GRANT SELECT ON v_pool_karyawan_hrd TO 'sji_role_hrd';
GRANT SELECT ON v_absensi_harian TO 'sji_role_hrd';
GRANT SELECT ON v_rekap_absensi_pribadi TO 'sji_role_hrd';
-- Dokumentasi absensi (laporan aktivitas Satpam/Cleaning Service/Driver & P2H Driver): hanya baca.
GRANT SELECT ON tbl_laporan_aktivitas TO 'sji_role_hrd';
GRANT SELECT ON tbl_p2h TO 'sji_role_hrd';
GRANT SELECT ON tbl_p2h_item TO 'sji_role_hrd';
-- Perbaikan lupa check-out: HRD memutuskan pengajuan dan mengisi jam_keluar (lembur dihitung trigger).
GRANT SELECT, INSERT, UPDATE ON tbl_koreksi_check_out TO 'sji_role_hrd';
GRANT UPDATE (jam_keluar) ON tbl_absensi TO 'sji_role_hrd';
-- sp_cek_koreksi_check_out sengaja tanpa GRANT: hanya dipanggil trigger trg_koreksi_check_out_insert/_update.
-- sp_tandai_alpha_otomatis sengaja tanpa GRANT: hanya dipanggil event ev_tandai_alpha_otomatis (hak definer).
GRANT SELECT ON v_dashboard_eksekutif TO 'sji_role_hrd';
-- Status & sisa hari sertifikat dihitung di view (kolom status tidak disimpan).
GRANT SELECT ON v_sertifikat_karyawan TO 'sji_role_hrd';
GRANT EXECUTE ON FUNCTION fn_sisa_hari_dokumen TO 'sji_role_hrd';
GRANT EXECUTE ON PROCEDURE sp_input_ketidakhadiran TO 'sji_role_hrd';
-- Pengajuan Izin/Sakit/Cuti dibuat karyawan (lewat aplikasi). HRD menolak dengan UPDATE status dan menyetujui
-- HANYA lewat procedure, yang sekaligus mencatat baris tbl_absensi (dijaga trigger trg_pengajuan_ketidakhadiran_update).
GRANT SELECT, UPDATE (status, catatan_keputusan, diproses_oleh, diproses_pada, updated_at)
  ON tbl_pengajuan_ketidakhadiran TO 'sji_role_hrd';
GRANT EXECUTE ON PROCEDURE sp_setujui_pengajuan_ketidakhadiran TO 'sji_role_hrd';

-- ------------------------------------------------------------
-- Operasional — klien, penempatan, rotasi, monitoring lapangan
-- Penempatan & kontrak TIDAK bisa diubah langsung: wajib lewat procedure.
-- ------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON tbl_klien TO 'sji_role_operasional';
GRANT SELECT ON tbl_penempatan TO 'sji_role_operasional';
GRANT SELECT ON tbl_kontrak TO 'sji_role_operasional';
GRANT SELECT ON tbl_jenis_layanan TO 'sji_role_operasional';
GRANT SELECT (id, nip, nama, kategori, id_jenis_layanan, status, tgl_masuk)
  ON tbl_karyawan TO 'sji_role_operasional';
GRANT SELECT ON v_monitoring_sebaran_operasional TO 'sji_role_operasional';
GRANT SELECT ON v_penugasan_aktif TO 'sji_role_operasional';
GRANT SELECT ON v_pool_karyawan_hrd TO 'sji_role_operasional';
GRANT EXECUTE ON PROCEDURE sp_assign_penempatan TO 'sji_role_operasional';
GRANT EXECUTE ON PROCEDURE sp_rotasi_karyawan TO 'sji_role_operasional';
GRANT EXECUTE ON PROCEDURE sp_selesai_penempatan TO 'sji_role_operasional';
-- Jadwal Kerja (roster): tanpa DELETE, template dinonaktifkan dan riwayat hanya ditambah.
GRANT SELECT, INSERT, UPDATE ON tbl_template_shift TO 'sji_role_operasional';
GRANT SELECT, INSERT, UPDATE ON tbl_jadwal_kerja TO 'sji_role_operasional';
GRANT SELECT, INSERT ON tbl_jadwal_kerja_riwayat TO 'sji_role_operasional';
-- sp_cek_jadwal_kerja sengaja tanpa GRANT: hanya dipanggil trigger trg_cek_jadwal_kerja_insert/_update (hak definer).
-- Template Jadwal Bulanan: template dinonaktifkan (tanpa DELETE); DELETE pada detail diperlukan
-- karena mengosongkan hari = menghapus baris pola (Belum Diatur); log penerapan hanya ditambah.
GRANT SELECT, INSERT, UPDATE ON tbl_template_jadwal TO 'sji_role_operasional';
GRANT SELECT, INSERT, UPDATE, DELETE ON tbl_template_jadwal_detail TO 'sji_role_operasional';
GRANT SELECT, INSERT ON tbl_template_jadwal_penerapan TO 'sji_role_operasional';
-- Pertukaran Shift: Operasional hanya membaca dan memutuskan (UPDATE status); pengajuan dibuat karyawan.
GRANT SELECT, UPDATE ON tbl_pertukaran_shift TO 'sji_role_operasional';
-- JSON riwayat jadwal dalam bentuk kolom (Finalisasi Tahap 7).
GRANT SELECT ON v_riwayat_jadwal_kerja TO 'sji_role_operasional';
-- Penolakan otomatis pengajuan backup shift saat penempatan berakhir dijalankan trigger (hak definer).

-- ------------------------------------------------------------
-- Keuangan — payroll, invoice, buku kas
-- Payroll dan invoice TIDAK bisa diubah langsung: wajib lewat procedure/trigger.
-- Fungsi hari roster (fn_hari_kerja_roster_klien, fn_hari_tanpa_jadwal_klien, fn_status_roster,
-- fn_hari_kerja_kontrak, fn_hari_wajib_roster, fn_total_hari_wajib_roster) sengaja tanpa GRANT:
-- hanya dipanggil dari sp_generate_payroll_bulanan/sp_generate_invoice_klien (SQL SECURITY DEFINER).
-- ------------------------------------------------------------
GRANT SELECT ON tbl_payroll TO 'sji_role_keuangan';
GRANT SELECT, INSERT, UPDATE ON tbl_komponen_gaji TO 'sji_role_keuangan';
GRANT SELECT ON tbl_invoice TO 'sji_role_keuangan';
-- Lampiran invoice (snapshot dari payroll) dan catatan tukar shift pada lampiran: hanya dibaca.
GRANT SELECT ON tbl_invoice_detail TO 'sji_role_keuangan';
GRANT SELECT ON tbl_pertukaran_shift TO 'sji_role_keuangan';
-- Mode edit dokumen tagihan: teks surat & catatan manual per invoice, riwayat audit hanya ditambah.
GRANT SELECT, INSERT, UPDATE ON tbl_invoice_dokumen TO 'sji_role_keuangan';
GRANT SELECT, INSERT, UPDATE, DELETE ON tbl_invoice_catatan TO 'sji_role_keuangan';
GRANT SELECT, INSERT ON tbl_invoice_dokumen_riwayat TO 'sji_role_keuangan';
GRANT SELECT ON tbl_klien TO 'sji_role_keuangan';
GRANT SELECT ON tbl_kontrak TO 'sji_role_keuangan';
GRANT SELECT ON tbl_penempatan TO 'sji_role_keuangan';
GRANT SELECT ON tbl_jenis_layanan TO 'sji_role_keuangan';
GRANT SELECT (id, nip, nama, kategori, id_jenis_layanan, gaji_pokok, status)
  ON tbl_karyawan TO 'sji_role_keuangan';
GRANT SELECT (id, id_karyawan, id_penempatan, tgl, status_kehadiran, menit_terlambat, jam_lembur)
  ON tbl_absensi TO 'sji_role_keuangan';
GRANT SELECT ON v_slip_gaji_detail TO 'sji_role_keuangan';
GRANT SELECT ON v_arus_kas_bulanan TO 'sji_role_keuangan';
GRANT EXECUTE ON PROCEDURE sp_generate_payroll_bulanan TO 'sji_role_keuangan';
GRANT EXECUTE ON PROCEDURE sp_generate_invoice_klien TO 'sji_role_keuangan';
GRANT EXECUTE ON PROCEDURE sp_update_status_bayar TO 'sji_role_keuangan';
GRANT EXECUTE ON FUNCTION fn_total_piutang TO 'sji_role_keuangan';
GRANT EXECUTE ON FUNCTION fn_hitung_potongan_absen TO 'sji_role_keuangan';

-- ------------------------------------------------------------
-- CEO — monitoring eksekutif, HANYA BACA, tanpa data pribadi & akun login
-- ------------------------------------------------------------
GRANT SELECT ON tbl_klien TO 'sji_role_ceo';
GRANT SELECT ON tbl_penempatan TO 'sji_role_ceo';
GRANT SELECT ON tbl_kontrak TO 'sji_role_ceo';
GRANT SELECT ON tbl_payroll TO 'sji_role_ceo';
GRANT SELECT ON tbl_invoice TO 'sji_role_ceo';
GRANT SELECT ON tbl_jenis_layanan TO 'sji_role_ceo';
GRANT SELECT (id, nip, nama, kategori, id_jenis_layanan, gaji_pokok, status, tgl_masuk)
  ON tbl_karyawan TO 'sji_role_ceo';
GRANT SELECT ON v_dashboard_eksekutif TO 'sji_role_ceo';
GRANT SELECT ON v_arus_kas_bulanan TO 'sji_role_ceo';
GRANT SELECT ON v_monitoring_sebaran_operasional TO 'sji_role_ceo';
GRANT SELECT ON v_slip_gaji_detail TO 'sji_role_ceo';
GRANT SELECT ON tbl_log_aktivitas TO 'sji_role_ceo';
GRANT SELECT ON tbl_template_shift TO 'sji_role_ceo';
GRANT SELECT ON tbl_jadwal_kerja TO 'sji_role_ceo';
GRANT SELECT ON tbl_template_jadwal TO 'sji_role_ceo';
GRANT SELECT ON tbl_template_jadwal_detail TO 'sji_role_ceo';
GRANT SELECT ON tbl_template_jadwal_penerapan TO 'sji_role_ceo';
GRANT EXECUTE ON FUNCTION fn_total_piutang TO 'sji_role_ceo';

-- ------------------------------------------------------------
-- Contoh membuat user secara manual (JANGAN commit password asli; lebih baik pakai
-- php artisan sji:buat-user-db):
--   CREATE USER 'sji_hrd'@'localhost' IDENTIFIED BY '<password-kuat>';
--   GRANT 'sji_role_hrd' TO 'sji_hrd'@'localhost';
--   SET DEFAULT ROLE 'sji_role_hrd' TO 'sji_hrd'@'localhost';
-- Cek hak akses:  SHOW GRANTS FOR 'sji_hrd'@'localhost' USING 'sji_role_hrd';
-- ------------------------------------------------------------

-- ############################################################
-- sql/final/08_data_awal.sql
-- ############################################################

-- ============================================================
-- sql/final/08_data_awal.sql — Data awal: tbl_roles, tbl_jenis_layanan, migrations (agar php artisan migrate tidak mengulang migrasi)
-- Diekspor dari database db_sji (MySQL 8) setelah migration terakhir (sql/Komponen/27). DEFINER dihapus agar bisa
-- diimpor di komputer lain. Urutan impor: lihat sql/README.md.
-- ============================================================

-- Charset koneksi saat impor: klien mysql di Windows memakai cp850 bila tidak diatur.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

LOCK TABLES `tbl_roles` WRITE;
INSERT INTO `tbl_roles` (`id`, `nama_role`, `deskripsi`) VALUES (1,'HRD','Rekrutmen, data karyawan, dokumen');
INSERT INTO `tbl_roles` (`id`, `nama_role`, `deskripsi`) VALUES (2,'Operasional','Penempatan, rotasi, monitoring lapangan');
INSERT INTO `tbl_roles` (`id`, `nama_role`, `deskripsi`) VALUES (3,'Keuangan','Payroll semua karyawan, invoice, pencatatan status pembayaran');
INSERT INTO `tbl_roles` (`id`, `nama_role`, `deskripsi`) VALUES (4,'Karyawan Lapangan','Absensi dan informasi pribadi satpam/driver/cleaning service');
INSERT INTO `tbl_roles` (`id`, `nama_role`, `deskripsi`) VALUES (5,'CEO','Monitoring eksekutif dan profitabilitas');
UNLOCK TABLES;

LOCK TABLES `tbl_jenis_layanan` WRITE;
INSERT INTO `tbl_jenis_layanan` (`id`, `nama_layanan`, `tarif_dasar`, `deskripsi`) VALUES (1,'Satpam',3500000.00,'Layanan keamanan lingkungan');
INSERT INTO `tbl_jenis_layanan` (`id`, `nama_layanan`, `tarif_dasar`, `deskripsi`) VALUES (2,'Driver',3200000.00,'Layanan pengemudi operasional');
INSERT INTO `tbl_jenis_layanan` (`id`, `nama_layanan`, `tarif_dasar`, `deskripsi`) VALUES (3,'Cleaning Service',2800000.00,'Layanan kebersihan gedung');
UNLOCK TABLES;

LOCK TABLES `migrations` WRITE;
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (1,'0001_01_01_000000_create_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (2,'0001_01_01_000001_create_cache_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (3,'0001_01_01_000002_create_jobs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (4,'2026_11_10_092842_add_auth_columns_to_tbl_users_table',2);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (6,'2026_11_15_000000_add_foto_checkin_to_tbl_absensi',3);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (7,'2026_11_14_161048_tambah_geofence_dan_shift_absensi',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (8,'2026_11_15_052355_add_jadwal_kerja_to_tbl_penempatan_table',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (9,'2026_11_15_064609_ganti_absensi_gps_menjadi_foto',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (10,'2026_11_15_071700_remove_tunjangan_from_payroll_calculation',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (11,'2026_11_15_085812_jadwal_absensi_hanya_dari_penempatan',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (12,'2026_11_15_111405_perbaikan_database',5);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (14,'2026_11_15_112908_hak_akses_database',6);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (15,'2026_11_16_070835_tahap1_hapus_fitur_rating',7);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (16,'2026_11_16_071548_tahap2_bersihkan_kolom_tak_terpakai',8);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (17,'2026_11_16_071754_tahap3_input_ketidakhadiran',9);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (18,'2026_11_16_072431_tahap4_status_karyawan_dan_akhiri_penempatan',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (19,'2026_11_16_073131_tahap5_payroll_invoice_prorata',11);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (20,'2026_11_16_074230_tahap6_persetujuan_lembur',12);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (21,'2026_11_16_080423_tahap7_status_sertifikat_otomatis',13);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (22,'2026_11_16_080731_tahap8_log_aktivitas',14);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (23,'2026_11_16_153307_align_sp_rotasi_karyawan_contract_dates',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (24,'2026_11_16_155958_create_jadwal_kerja_tables',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (25,'2026_11_16_173550_create_template_jadwal_tables',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (26,'2026_11_17_005858_create_sp_selesai_penempatan',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (27,'2026_11_17_050241_add_status_pernikahan_and_nama_ibu_kandung_to_tbl_karyawan_table',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (28,'2026_11_17_065725_add_management_fee_to_tbl_klien_table',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (29,'2026_11_17_065726_add_filter_ids_to_v_monitoring_sebaran_operasional',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (30,'2026_11_17_132028_create_tbl_pertukaran_shift_table',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (31,'2026_11_17_134725_jadwal_absensi_dari_roster',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (32,'2026_11_18_023510_add_tanggal_kerja_rekan_to_tbl_pertukaran_shift_table',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (33,'2026_11_18_041642_bpjs_klien_payroll_invoice',16);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (34,'2026_11_17_131228_add_jenis_jaminan_kesehatan_to_tbl_karyawan_table',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (35,'2026_11_17_230642_create_laporan_aktivitas_dan_p2h_tables',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (36,'2026_11_17_230643_add_persetujuan_rekan_to_tbl_pertukaran_shift_table',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (37,'2026_11_18_000001_create_tbl_komponen_gaji',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (38,'2026_11_18_050000_gabung_komponen_gaji_bpjs_klien',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (39,'2026_11_18_060000_payroll_pph21_pencairan',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (40,'2026_11_19_000001_invoice_payroll_fee_ppn',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (41,'2026_11_19_000002_invoice_dokumen_edit',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (43,'2026_11_23_042014_finalisasi_tahap1_hapus_persetujuan_lembur',18);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (47,'2026_11_23_044935_finalisasi_tahap2_payroll_invoice_roster',19);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (49,'2026_11_23_050734_finalisasi_tahap3_aturan_jadwal_kerja',20);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (52,'2026_11_23_054448_finalisasi_tahap4_konsistensi_struktur',21);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (54,'2026_11_23_060544_finalisasi_tahap5_indeks_optimasi',22);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (56,'2026_11_23_062404_finalisasi_tahap7_teknologi_lanjutan',23);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (58,'2026_11_23_063356_finalisasi_tahap8_role_aplikasi',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (60,'2026_11_23_064517_finalisasi_tahap10_perbaikan_hari_tanpa_jadwal',25);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (62,'2026_11_23_081550_log_append_only',26);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (64,'2026_11_23_082124_perbaikan_jadwal_event_sertifikat',27);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (66,'2026_11_23_085129_arus_kas_dari_transaksi',28);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (67,'2026_11_25_043434_gaji_pokok_komponen_gaji',29);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (68,'2026_11_25_140336_backup_shift_dan_integritas_absensi',29);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (69,'2026_11_27_212431_sertifikat_ketidakhadiran_dan_integritas_absensi',30);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (70,'2026_11_27_220209_alpha_otomatis_shift_tanpa_absensi',30);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (71,'2026_11_27_235157_pindahkan_foto_karyawan_ke_disk_privat',30);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (76,'2026_11_29_051929_audit_database_keamanan_relasi_dan_pph21',31);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (78,'2026_11_29_060937_kode_klien_otomatis',32);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (80,'2026_11_29_063052_selesai_penempatan_hapus_jadwal',33);
UNLOCK TABLES;

-- ############################################################
-- Akun CEO awal (bukan password asli siapa pun; password awal di sql/README.md, wajib diganti saat login pertama)
-- ############################################################

INSERT INTO `tbl_users` (`username`, `nama`, `password`, `id_role`, `status`, `must_change_password`)
VALUES ('ceo', 'CEO', '$2y$12$1TRYBTNwIIEzjsqZKYLCyO6UOolkK1TPaFOY8eUy5rLCZUcRo/Reu', 5, 'Aktif', 1);
