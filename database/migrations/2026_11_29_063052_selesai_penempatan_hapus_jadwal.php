<?php

use App\Support\SqlKomponen;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Akhiri penempatan (sql/Komponen/27_selesai_penempatan_jadwal.sql): sp_selesai_penempatan menghapus jadwal
 * setelah tanggal selesai yang belum punya absensi dan tidak dipakai tukar shift; komentar
 * fn_hari_tanpa_jadwal_klien dirapikan. Hak akses dipasang ulang karena DROP PROCEDURE ikut menghapus GRANT.
 *
 * Hanya untuk MySQL/MariaDB: tabel inti tidak dibuat di SQLite.
 */
return new class extends Migration
{
    private const string FILE_SQL = 'sql/Komponen/27_selesai_penempatan_jadwal.sql';

    private const string FILE_ROLLBACK = 'sql/Komponen/27_selesai_penempatan_jadwal_rollback.sql';

    private const int JUMLAH_TAHAP = 2;

    public function up(): void
    {
        if (! $this->skemaTersedia()) {
            return;
        }

        foreach (range(1, self::JUMLAH_TAHAP) as $tahap) {
            SqlKomponen::jalankanBlok(self::FILE_SQL, $tahap);
        }

        SqlKomponen::pasangHakAkses();
    }

    public function down(): void
    {
        if (! $this->skemaTersedia()) {
            return;
        }

        foreach (range(self::JUMLAH_TAHAP, 1) as $tahap) {
            SqlKomponen::jalankanBlok(self::FILE_ROLLBACK, $tahap);
        }

        SqlKomponen::pasangHakAkses();
    }

    private function skemaTersedia(): bool
    {
        return in_array(DB::getDriverName(), ['mysql', 'mariadb'], true)
            && Schema::hasTable('tbl_jadwal_kerja_riwayat')
            && Schema::hasTable('tbl_pertukaran_shift');
    }
};
