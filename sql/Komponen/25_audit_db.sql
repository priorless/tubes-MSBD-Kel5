-- ============================================================
-- 25_audit_db.sql — Hasil audit database (keamanan, penempatan, pembersihan, relasi, trigger, tipe & CHECK, PPh 21).
--
-- [TAHAP 1] Keamanan: trigger tbl_users menolak password non-bcrypt ($2y$, 60 karakter; UPDATE hanya bila password
--           diganti), CHECK chk_users_identitas (id_karyawan atau nama wajib ada). trg_auto_akun_karyawan memakai
--           hash bcrypt terkunci; aplikasi (App\Support\AkunKaryawan) mengisi password awal bcrypt(NIP).
-- [TAHAP 2] Penempatan & jadwal: sp_rotasi_karyawan menghapus jadwal penempatan lama setelah tanggal selesai barunya
--           (bila belum ada absensi & tidak dipakai tukar shift); event harian ev_selesaikan_penempatan memanggil
--           sp_selesai_penempatan untuk penempatan Aktif yang tgl_selesai < CURDATE(). Kontrak tidak lagi diberi status.
-- [TAHAP 3] Hapus yang tidak terpakai: v_pertukaran_shift_snapshot, fn_hari_tanpa_jadwal, fn_hari_kerja_roster,
--           fn_hitung_lembur, fn_profit_klien, tbl_mutasi_keuangan (beserta UNION di v_arus_kas_bulanan dan
--           v_dashboard_eksekutif), kolom tbl_jenis_layanan.tarif_tagihan_klien & tbl_invoice.biaya_bpjs, serta
--           nilai enum 'Nominal' pada bpjs_metode (klien, invoice, payroll) dan CHECK-nya.
-- [TAHAP 4] Relasi: hapus FK tunggal yang sudah tercakup FK komposit (id_absensi, id_karyawan) pada
--           tbl_laporan_aktivitas & tbl_p2h; hapus tbl_kontrak.status (status mengikuti penempatan).
-- [TAHAP 5] Trigger: trg_mutasi_invoice_lunas -> trg_log_status_invoice, trg_mutasi_payroll_cair ->
--           trg_log_status_payroll; log INSERT/UPDATE tbl_komponen_gaji.
-- [TAHAP 6] Tipe & CHECK: tbl_invoice.total_tagihan DECIMAL(14,2); CHECK periode 1-12, nominal >= 0, hari kerja
--           kontrak 1-31, tanggal penempatan, jam lembur >= 0.
-- [TAHAP 7] PPh 21: bruto = gaji - potongan_absen + tunjangan + upah_backup + lembur (TER Jan-Nov dan setahun
--           Desember); tbl_payroll.total_gaji menjadi GENERATED STORED.
-- Rollback: 25_audit_db_rollback.sql (TAHAP 7 -> 1). Data tbl_mutasi_keuangan & kolom yang dihapus tidak kembali.
-- ============================================================

-- [TAHAP 1]
DELIMITER //

ALTER TABLE tbl_users ADD CONSTRAINT chk_users_identitas CHECK (id_karyawan IS NOT NULL OR nama IS NOT NULL) //

DROP TRIGGER IF EXISTS trg_users_password_bcrypt_insert //

CREATE TRIGGER trg_users_password_bcrypt_insert BEFORE INSERT ON tbl_users FOR EACH ROW BEGIN
  IF NEW.password IS NULL OR LEFT(NEW.password, 4) <> '$2y$' OR CHAR_LENGTH(NEW.password) <> 60 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password harus berupa hash bcrypt ($2y$).';
  END IF;
END //

DROP TRIGGER IF EXISTS trg_users_password_bcrypt_update //
CREATE TRIGGER trg_users_password_bcrypt_update BEFORE UPDATE ON tbl_users FOR EACH ROW BEGIN
  -- Hanya saat password diganti, agar akun lama non-bcrypt masih bisa diubah kolom lainnya.
  IF NOT (NEW.password <=> OLD.password) AND (NEW.password IS NULL OR LEFT(NEW.password, 4) <> '$2y$' OR CHAR_LENGTH(NEW.password) <> 60) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password harus berupa hash bcrypt ($2y$).';
  END IF;
END //

DROP TRIGGER IF EXISTS trg_auto_akun_karyawan //

CREATE TRIGGER trg_auto_akun_karyawan AFTER INSERT ON `tbl_karyawan` FOR EACH ROW BEGIN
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

DELIMITER ;

-- [TAHAP 2]
DELIMITER //

DROP PROCEDURE IF EXISTS sp_rotasi_karyawan //

CREATE PROCEDURE sp_rotasi_karyawan(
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

DROP PROCEDURE IF EXISTS sp_selesai_penempatan //

CREATE PROCEDURE sp_selesai_penempatan(IN p_id_penempatan INT, IN p_tgl_selesai DATE)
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
    -- Kembali Tersedia hanya bila tidak ada penempatan Aktif lain untuk karyawan ini.
    UPDATE tbl_karyawan SET status = 'Tersedia'
    WHERE id = v_karyawan
      AND NOT EXISTS (SELECT 1 FROM tbl_penempatan
                      WHERE id_karyawan = v_karyawan AND status = 'Aktif');
  COMMIT;
END //

DROP EVENT IF EXISTS ev_selesaikan_penempatan //

CREATE EVENT ev_selesaikan_penempatan
  ON SCHEDULE EVERY 1 DAY STARTS (TIMESTAMP(CURDATE() + INTERVAL 1 DAY, '00:10:00'))
  ON COMPLETION PRESERVE ENABLE
  COMMENT 'Selesaikan penempatan Aktif yang tgl_selesai-nya sudah lewat (sp_selesai_penempatan)'
  DO BEGIN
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

-- [TAHAP 3]
DELIMITER //

DROP VIEW IF EXISTS v_pertukaran_shift_snapshot //

DROP FUNCTION IF EXISTS fn_hari_tanpa_jadwal //

DROP FUNCTION IF EXISTS fn_hari_kerja_roster //

DROP FUNCTION IF EXISTS fn_hitung_lembur //

DROP FUNCTION IF EXISTS fn_profit_klien //

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_arus_kas_bulanan AS select year(`kas`.`tgl`) AS `tahun`,month(`kas`.`tgl`) AS `bulan`,sum(`kas`.`masuk`) AS `total_masuk`,sum(`kas`.`keluar`) AS `total_keluar`,sum((`kas`.`masuk` - `kas`.`keluar`)) AS `selisih` from (select `i`.`tgl_pembayaran` AS `tgl`,`i`.`total_tagihan` AS `masuk`,0 AS `keluar` from `tbl_invoice` `i` where ((`i`.`status` = 'Lunas') and (`i`.`tgl_pembayaran` is not null)) union all select `p`.`tgl_bayar` AS `tgl_bayar`,0 AS `0`,`p`.`total_gaji` AS `total_gaji` from `tbl_payroll` `p` where ((`p`.`status_bayar` = 'Sudah Lunas') and (`p`.`tgl_bayar` is not null))) `kas` group by year(`kas`.`tgl`),month(`kas`.`tgl`) //

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_dashboard_eksekutif AS select (select count(0) from `tbl_karyawan` where ((`tbl_karyawan`.`kategori` = 'Lapangan') and (`tbl_karyawan`.`status` = 'Ditempatkan'))) AS `lapangan_bertugas`,(select count(0) from `tbl_karyawan` where ((`tbl_karyawan`.`kategori` = 'Lapangan') and (`tbl_karyawan`.`status` = 'Tersedia'))) AS `lapangan_siap`,(select count(0) from `tbl_karyawan` where ((`tbl_karyawan`.`kategori` = 'Internal') and (`tbl_karyawan`.`status` = 'Aktif'))) AS `internal_aktif`,`fn_total_piutang`() AS `total_piutang`,((select coalesce(sum(`tbl_invoice`.`total_tagihan`),0) from `tbl_invoice` where ((`tbl_invoice`.`status` = 'Lunas') and (`tbl_invoice`.`tgl_pembayaran` between date_format(curdate(),'%Y-%m-01') and last_day(curdate())))) - (select coalesce(sum(`tbl_payroll`.`total_gaji`),0) from `tbl_payroll` where ((`tbl_payroll`.`status_bayar` = 'Sudah Lunas') and (`tbl_payroll`.`tgl_bayar` between date_format(curdate(),'%Y-%m-01') and last_day(curdate()))))) AS `profit_bulan_berjalan` //

DROP TABLE IF EXISTS tbl_mutasi_keuangan //

DROP PROCEDURE IF EXISTS sp_generate_invoice_klien //

CREATE PROCEDURE sp_generate_invoice_klien(IN p_id_klien INT, IN p_bulan INT, IN p_tahun INT)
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

ALTER TABLE tbl_jenis_layanan DROP COLUMN tarif_tagihan_klien //

ALTER TABLE tbl_invoice DROP COLUMN biaya_bpjs //

ALTER TABLE tbl_klien DROP CHECK chk_klien_bpjs //

ALTER TABLE tbl_klien MODIFY bpjs_metode ENUM('Persentase') COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Metode BPJS default; NULL = belum ditentukan / tanpa BPJS' //

ALTER TABLE tbl_invoice MODIFY bpjs_metode ENUM('Persentase') COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL //

ALTER TABLE tbl_payroll MODIFY bpjs_metode ENUM('Persentase') COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL //

ALTER TABLE tbl_klien ADD CONSTRAINT chk_klien_bpjs CHECK (((bpjs_metode IS NULL AND bpjs_nilai IS NULL) OR (bpjs_metode = 'Persentase' AND bpjs_nilai > 0 AND bpjs_nilai <= 100)) IS TRUE) //

DELIMITER ;

-- [TAHAP 4]
DELIMITER //

ALTER TABLE tbl_laporan_aktivitas DROP FOREIGN KEY fk_laporan_absensi //

ALTER TABLE tbl_laporan_aktivitas DROP FOREIGN KEY fk_laporan_karyawan //

ALTER TABLE tbl_p2h DROP FOREIGN KEY fk_p2h_absensi //

ALTER TABLE tbl_p2h DROP FOREIGN KEY fk_p2h_karyawan //

ALTER TABLE tbl_kontrak DROP COLUMN status //

DELIMITER ;

-- [TAHAP 5]
DELIMITER //

DROP TRIGGER IF EXISTS trg_mutasi_invoice_lunas //

DROP TRIGGER IF EXISTS trg_log_status_invoice //

CREATE TRIGGER trg_log_status_invoice AFTER UPDATE ON `tbl_invoice` FOR EACH ROW BEGIN
  IF NOT (NEW.status <=> OLD.status) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_invoice', 'UPDATE', NEW.id,
            LEFT(CONCAT('Status invoice ', NEW.nomor_invoice, ': ', OLD.status, ' -> ', NEW.status), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS trg_mutasi_payroll_cair //

DROP TRIGGER IF EXISTS trg_log_status_payroll //

CREATE TRIGGER trg_log_status_payroll AFTER UPDATE ON `tbl_payroll` FOR EACH ROW BEGIN
  IF NOT (NEW.status_bayar <=> OLD.status_bayar) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_payroll', 'UPDATE', NEW.id,
            LEFT(CONCAT('Status bayar payroll ', LPAD(NEW.periode_bulan, 2, '0'), '/', NEW.periode_tahun, ' karyawan #', NEW.id_karyawan,
                        ': ', OLD.status_bayar, ' -> ', NEW.status_bayar), 255));
  END IF;
END //

DROP TRIGGER IF EXISTS trg_komponen_gaji_log_tambah //

CREATE TRIGGER trg_komponen_gaji_log_tambah AFTER INSERT ON tbl_komponen_gaji FOR EACH ROW BEGIN
  INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
  VALUES (@app_user_id, 'tbl_komponen_gaji', 'INSERT', NEW.id,
          LEFT(CONCAT('Komponen gaji ', LPAD(NEW.periode_bulan, 2, '0'), '/', NEW.periode_tahun, ' karyawan #', NEW.id_karyawan,
                        ': gaji pokok ', IFNULL(NEW.gaji_pokok, '-'), ', tunjangan ', NEW.tunjangan, ', potongan pinjaman ', NEW.potongan_pinjaman), 255));
END //

DROP TRIGGER IF EXISTS trg_komponen_gaji_log_ubah //
CREATE TRIGGER trg_komponen_gaji_log_ubah AFTER UPDATE ON tbl_komponen_gaji FOR EACH ROW BEGIN
  IF NOT (NEW.gaji_pokok <=> OLD.gaji_pokok AND NEW.tunjangan <=> OLD.tunjangan
          AND NEW.potongan_pinjaman <=> OLD.potongan_pinjaman) THEN
    INSERT INTO tbl_log_aktivitas (id_user, nama_tabel, aksi, id_data, keterangan)
    VALUES (@app_user_id, 'tbl_komponen_gaji', 'UPDATE', NEW.id,
            LEFT(CONCAT('Komponen gaji ', LPAD(NEW.periode_bulan, 2, '0'), '/', NEW.periode_tahun, ' karyawan #', NEW.id_karyawan,
                        ': gaji pokok ', IFNULL(NEW.gaji_pokok, '-'), ', tunjangan ', NEW.tunjangan, ', potongan pinjaman ', NEW.potongan_pinjaman), 255));
  END IF;
END //

DELIMITER ;

-- [TAHAP 6]
DELIMITER //

ALTER TABLE tbl_invoice MODIFY total_tagihan DECIMAL(14,2) NOT NULL //

ALTER TABLE tbl_payroll ADD CONSTRAINT chk_payroll_periode CHECK (periode_bulan BETWEEN 1 AND 12) //

ALTER TABLE tbl_payroll ADD CONSTRAINT chk_payroll_nominal CHECK (gaji_pokok >= 0 AND total_lembur >= 0 AND potongan_absen >= 0 AND komponen_tunjangan >= 0 AND upah_backup >= 0 AND potongan_pinjaman >= 0 AND potongan_bpjs >= 0) //

ALTER TABLE tbl_invoice ADD CONSTRAINT chk_invoice_periode CHECK (periode_bulan BETWEEN 1 AND 12) //

ALTER TABLE tbl_invoice ADD CONSTRAINT chk_invoice_nominal CHECK (sub_total >= 0 AND management_fee >= 0 AND ppn >= 0 AND total_tagihan >= 0) //

ALTER TABLE tbl_komponen_gaji ADD CONSTRAINT chk_komponen_gaji_periode CHECK (periode_bulan BETWEEN 1 AND 12) //

ALTER TABLE tbl_komponen_gaji ADD CONSTRAINT chk_komponen_gaji_nominal CHECK ((gaji_pokok IS NULL OR gaji_pokok >= 0) AND tunjangan >= 0 AND potongan_pinjaman >= 0) //

ALTER TABLE tbl_kontrak ADD CONSTRAINT chk_kontrak_hari_kerja CHECK (hari_kerja_per_bulan BETWEEN 1 AND 31) //

ALTER TABLE tbl_kontrak ADD CONSTRAINT chk_kontrak_gaji CHECK (gaji_pokok >= 0) //

ALTER TABLE tbl_penempatan ADD CONSTRAINT chk_penempatan_tanggal CHECK (tgl_selesai IS NULL OR tgl_selesai >= tgl_mulai) //

ALTER TABLE tbl_absensi ADD CONSTRAINT chk_absensi_jam_lembur CHECK (jam_lembur >= 0) //

DELIMITER ;

-- [TAHAP 7]
DELIMITER //

DROP PROCEDURE IF EXISTS sp_generate_payroll_bulanan //

CREATE PROCEDURE sp_generate_payroll_bulanan(IN p_bulan INT, IN p_tahun INT)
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

ALTER TABLE tbl_payroll MODIFY total_gaji DECIMAL(12,2) GENERATED ALWAYS AS (gaji_pokok + komponen_tunjangan + upah_backup + total_lembur - (potongan_absen + potongan_bpjs + potongan_pinjaman + pph21)) STORED NOT NULL //

DELIMITER ;
