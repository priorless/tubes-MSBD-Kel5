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
