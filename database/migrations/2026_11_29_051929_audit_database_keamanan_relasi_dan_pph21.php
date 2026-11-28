<?php

use App\Support\SqlKomponen;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Schema;
use Symfony\Component\Console\Output\ConsoleOutput;

/**
 * Audit database (sql/Komponen/25_audit_db.sql), tahap 1-7:
 * keamanan password & identitas user, penempatan/jadwal (event ev_selesaikan_penempatan, rotasi menghapus jadwal
 * lama), pembersihan objek tak terpakai (tbl_mutasi_keuangan, view/function/kolom, enum BPJS 'Nominal'),
 * relasi (FK mubazir, tbl_kontrak.status), rename/log trigger, tipe & CHECK, serta bruto PPh 21 dan
 * tbl_payroll.total_gaji GENERATED STORED.
 *
 * Hanya untuk MySQL/MariaDB: tabel inti tidak dibuat di SQLite.
 */
return new class extends Migration
{
    private const string FILE_SQL = 'sql/Komponen/25_audit_db.sql';

    private const string FILE_ROLLBACK = 'sql/Komponen/25_audit_db_rollback.sql';

    private const int JUMLAH_TAHAP = 7;

    public function up(): void
    {
        if (! $this->skemaTersedia()) {
            return;
        }

        foreach (range(1, self::JUMLAH_TAHAP) as $tahap) {
            SqlKomponen::jalankanBlok(self::FILE_SQL, $tahap);
        }

        SqlKomponen::pasangHakAkses();

        $penjadwal = strtoupper((string) DB::selectOne('SELECT @@event_scheduler AS nilai')->nilai);

        if ($penjadwal !== 'ON') {
            $pesan = 'PERINGATAN: event_scheduler MySQL sedang '.$penjadwal.'. Event ev_selesaikan_penempatan sudah dibuat '
                .'tetapi tidak akan berjalan. Aktifkan dengan: SET GLOBAL event_scheduler = ON;';
            Log::warning($pesan);
            (new ConsoleOutput)->writeln("<comment>{$pesan}</comment>");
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

        SqlKomponen::pasangHakAkses();
    }

    private function skemaTersedia(): bool
    {
        return in_array(DB::getDriverName(), ['mysql', 'mariadb'], true)
            && Schema::hasTable('tbl_payroll')
            && Schema::hasTable('tbl_pengajuan_ketidakhadiran');
    }
};
