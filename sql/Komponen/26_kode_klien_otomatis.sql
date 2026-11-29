-- ============================================================
-- 26_kode_klien_otomatis.sql — Kode klien dibuat otomatis oleh database.
--
-- Format: 'KL' + nomor urut minimal 3 digit (KL001 ... KL999, lalu KL1000, KL12345, ...). Kolom VARCHAR(10)
-- menampung nomor sampai 8 digit. LPAD memakai GREATEST(3, CHAR_LENGTH(n)) agar nomor >= 1000 tidak terpotong.
--
-- [TAHAP 1] Data lama dirapikan: kode klien diberi ulang berurutan menurut id (klien paling awal = KL001), lalu
--           CHECK chk_klien_kode memastikan format KL + 3-8 digit.
-- [TAHAP 2] Trigger trg_klien_kode_otomatis (BEFORE INSERT) selalu mengisi kode = nomor kode terbesar + 1
--           (BEFORE INSERT belum mengetahui id AUTO_INCREMENT baris baru), dan trg_klien_kode_tetap (BEFORE UPDATE)
--           menolak perubahan kode setelah klien dibuat. Keunikan tetap dijaga UNIQUE uq_klien_kode.
-- Rollback: 26_kode_klien_otomatis_rollback.sql (TAHAP 2 -> 1). Kode lama sebelum dirapikan tidak dikembalikan.
-- ============================================================

-- [TAHAP 1]
DELIMITER //

-- Dua langkah agar tidak bentrok dengan UNIQUE uq_klien_kode saat kode lama ditukar ke kode baru.
UPDATE tbl_klien SET kode_klien = CONCAT('~', id) //

UPDATE tbl_klien k
JOIN (SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS urut FROM tbl_klien) x ON x.id = k.id
SET k.kode_klien = CONCAT('KL', LPAD(x.urut, GREATEST(3, CHAR_LENGTH(x.urut)), '0')) //

ALTER TABLE tbl_klien ADD CONSTRAINT chk_klien_kode CHECK (REGEXP_LIKE(kode_klien, '^KL[0-9]{3,8}$', 'c')) //

DELIMITER ;

-- [TAHAP 2]
DELIMITER //

DROP TRIGGER IF EXISTS trg_klien_kode_otomatis //

CREATE TRIGGER trg_klien_kode_otomatis BEFORE INSERT ON tbl_klien FOR EACH ROW BEGIN
  DECLARE v_urut INT UNSIGNED;

  SELECT COALESCE(MAX(CAST(SUBSTRING(kode_klien, 3) AS UNSIGNED)), 0) + 1 INTO v_urut
  FROM tbl_klien
  WHERE kode_klien LIKE 'KL%';

  SET NEW.kode_klien = CONCAT('KL', LPAD(v_urut, GREATEST(3, CHAR_LENGTH(v_urut)), '0'));
END //

DROP TRIGGER IF EXISTS trg_klien_kode_tetap //

CREATE TRIGGER trg_klien_kode_tetap BEFORE UPDATE ON tbl_klien FOR EACH ROW BEGIN
  IF NOT (NEW.kode_klien <=> OLD.kode_klien) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kode klien dibuat otomatis dan tidak dapat diubah.';
  END IF;
END //

DELIMITER ;
