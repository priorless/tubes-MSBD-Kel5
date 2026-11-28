<?php

use App\Support\SqlKomponen;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Kode klien otomatis (sql/Komponen/26_kode_klien_otomatis.sql): data lama dirapikan menjadi KL001, KL002, ...,
 * CHECK chk_klien_kode, trigger trg_klien_kode_otomatis (BEFORE INSERT) dan trg_klien_kode_tetap (BEFORE UPDATE).
 *
 * Hanya untuk MySQL/MariaDB: tabel inti tidak dibuat di SQLite.
 */
return new class extends Migration
{
    private const string FILE_SQL = 'sql/Komponen/26_kode_klien_otomatis.sql';

    private const string FILE_ROLLBACK = 'sql/Komponen/26_kode_klien_otomatis_rollback.sql';

    private const int JUMLAH_TAHAP = 2;

    public function up(): void
    {
        if (! $this->skemaTersedia()) {
            return;
        }

        foreach (range(1, self::JUMLAH_TAHAP) as $tahap) {
            SqlKomponen::jalankanBlok(self::FILE_SQL, $tahap);
        }
    }

    public function down(): void
    {
        if (! $this->skemaTersedia()) {
            return;
        }

        foreach (range(self::JUMLAH_TAHAP, 1) as $tahap) {
            SqlKomponen::jalankanBlok(self::FILE_ROLLBACK, $tahap);
        }
    }

    private function skemaTersedia(): bool
    {
        return in_array(DB::getDriverName(), ['mysql', 'mariadb'], true) && Schema::hasTable('tbl_klien');
    }
};
