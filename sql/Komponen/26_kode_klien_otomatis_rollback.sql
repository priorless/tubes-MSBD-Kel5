-- ============================================================
-- 26_kode_klien_otomatis_rollback.sql — Membatalkan 26_kode_klien_otomatis.sql (jalankan TAHAP 2 lalu TAHAP 1).
-- Kode klien kembali diisi manual oleh aplikasi; kode yang sudah dirapikan (KL001, ...) tetap seperti sekarang.
-- ============================================================

-- [TAHAP 1]
DELIMITER //

ALTER TABLE tbl_klien DROP CONSTRAINT chk_klien_kode //

DELIMITER ;

-- [TAHAP 2]
DELIMITER //

DROP TRIGGER IF EXISTS trg_klien_kode_otomatis //

DROP TRIGGER IF EXISTS trg_klien_kode_tetap //

DELIMITER ;
