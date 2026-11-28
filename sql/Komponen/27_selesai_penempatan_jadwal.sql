-- ============================================================
-- 27_selesai_penempatan_jadwal.sql — Akhiri penempatan ikut membersihkan jadwal setelah tanggal selesai.
--
-- [TAHAP 1] sp_selesai_penempatan menghapus tbl_jadwal_kerja (beserta tbl_jadwal_kerja_riwayat-nya) dengan
--           tanggal_kerja > p_tgl_selesai, hanya bila belum ada absensi pada tanggal itu dan jadwal tidak dipakai
--           tbl_pertukaran_shift (logika sama dengan sp_rotasi_karyawan). Dipakai juga oleh event
--           ev_selesaikan_penempatan.
-- [TAHAP 2] fn_hari_tanpa_jadwal_klien dibuat ulang hanya untuk merapikan komentar (menyebut
--           fn_hari_kerja_roster yang sudah dihapus di sql/Komponen/25); logikanya tidak berubah.
-- Rollback: 27_selesai_penempatan_jadwal_rollback.sql (TAHAP 2 -> 1). Jadwal yang sudah terhapus tidak kembali.
-- ============================================================

-- [TAHAP 1]
DELIMITER //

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

DELIMITER ;

-- [TAHAP 2]
DELIMITER //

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

DELIMITER ;
