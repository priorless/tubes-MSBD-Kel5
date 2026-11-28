<?php

namespace Tests\Feature;

use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\Concerns\MemakaiDatabaseSji;
use Tests\TestCase;

/**
 * Hasil audit database (sql/Komponen/25_audit_db.sql) pada MySQL db_sji: trigger & CHECK baru,
 * rotasi yang membersihkan jadwal lama, log komponen gaji, dan total_gaji GENERATED.
 */
class AuditDatabaseTest extends TestCase
{
    use MemakaiDatabaseSji;

    protected function setUp(): void
    {
        parent::setUp();
        $this->setUpDatabaseSji();
    }

    protected function tearDown(): void
    {
        $this->tearDownDatabaseSji();
        parent::tearDown();
    }

    public function test_tbl_users_hanya_menerima_password_bcrypt_dan_wajib_punya_identitas(): void
    {
        $idRole = (int) DB::table('tbl_roles')->value('id');
        $akun = ['username' => 'tst-audit-'.uniqid(), 'id_role' => $idRole, 'nama' => 'Uji Audit'];

        $this->assertDitolak(fn () => DB::table('tbl_users')->insert([...$akun, 'password' => 'rahasia123']), 'bcrypt');
        $this->assertDitolak(fn () => DB::table('tbl_users')->insert([...$akun, 'password' => hash('sha256', 'x')]), 'bcrypt');
        $this->assertDitolak(fn () => DB::table('tbl_users')->insert([...$akun, 'nama' => null, 'password' => Hash::make('x')]), 'chk_users_identitas');

        $id = DB::table('tbl_users')->insertGetId([...$akun, 'password' => Hash::make('rahasia123')]);
        $this->assertDitolak(fn () => DB::table('tbl_users')->where('id', $id)->update(['password' => 'polos']), 'bcrypt');
        DB::table('tbl_users')->where('id', $id)->update(['password' => Hash::make('baru12345')]);
        $this->assertTrue(Hash::check('baru12345', DB::table('tbl_users')->where('id', $id)->value('password')));
    }

    public function test_akun_lapangan_dari_trigger_tidak_lagi_memakai_sha2(): void
    {
        $id = $this->buatKaryawan();

        $password = DB::table('tbl_users')->where('id_karyawan', $id)->value('password');
        $this->assertStringStartsWith('$2y$', $password);
        $this->assertNotSame(hash('sha256', DB::table('tbl_karyawan')->where('id', $id)->value('nip')), $password);
    }

    public function test_rotasi_menghapus_jadwal_lama_setelah_tanggal_selesai_kecuali_yang_sudah_ada_absensi(): void
    {
        $klienLama = $this->buatKlien();
        $klienBaru = $this->buatKlien();
        $karyawan = $this->buatKaryawan();
        $lama = $this->buatPenempatan($karyawan, $klienLama, '2099-03-01');
        $sebelum = $this->jadwal($lama, '2099-03-09');
        $setelah = $this->jadwal($lama, '2099-03-12');
        $setelahDenganAbsensi = $this->jadwal($lama, '2099-03-13');
        $this->buatAbsensi($karyawan, '2099-03-13', 'Izin', ['id_penempatan' => $lama]);

        DB::statement('CALL sp_rotasi_karyawan(?, ?, ?, NULL, ?, NULL, NULL, NULL)', [$lama, $klienBaru, '2099-03-11', 'Lokasi baru']);

        $tersisa = DB::table('tbl_jadwal_kerja')->where('id_penempatan', $lama)->pluck('id')->all();
        $this->assertEqualsCanonicalizing([$sebelum, $setelahDenganAbsensi], $tersisa);
        $this->assertNotContains($setelah, $tersisa);
        $this->assertSame('2099-03-10', DB::table('tbl_penempatan')->where('id', $lama)->value('tgl_selesai'));
    }

    public function test_check_baru_menolak_tanggal_penempatan_dan_periode_komponen_gaji_tidak_valid(): void
    {
        $karyawan = $this->buatKaryawan();
        $penempatan = $this->buatPenempatan($karyawan, $this->buatKlien(), '2099-03-10');

        $this->assertDitolak(fn () => DB::table('tbl_penempatan')->where('id', $penempatan)->update(['tgl_selesai' => '2099-03-01']), 'chk_penempatan_tanggal');
        $this->assertDitolak(fn () => DB::table('tbl_komponen_gaji')->insert([
            'id_karyawan' => $karyawan, 'periode_bulan' => 13, 'periode_tahun' => 2099, 'tunjangan' => 0, 'potongan_pinjaman' => 0,
        ]), 'chk_komponen_gaji_periode');
        $this->assertDitolak(fn () => DB::table('tbl_kontrak')->where('id_penempatan', $penempatan)->update(['hari_kerja_per_bulan' => 0]), 'chk_kontrak_hari_kerja');
    }

    public function test_komponen_gaji_tercatat_di_log_dan_total_gaji_dihitung_database(): void
    {
        $karyawan = $this->buatKaryawan();
        $id = DB::table('tbl_komponen_gaji')->insertGetId([
            'id_karyawan' => $karyawan, 'periode_bulan' => 3, 'periode_tahun' => 2099, 'tunjangan' => 150000, 'potongan_pinjaman' => 0,
        ]);
        DB::table('tbl_komponen_gaji')->where('id', $id)->update(['tunjangan' => 200000]);

        $log = DB::table('tbl_log_aktivitas')->where('nama_tabel', 'tbl_komponen_gaji')->where('id_data', $id)->orderBy('id')->get();
        $this->assertSame(['INSERT', 'UPDATE'], $log->pluck('aksi')->all());
        $this->assertStringContainsString('tunjangan 200000', $log[1]->keterangan);

        $this->catatPeriodeUji(3, 2099);
        $idPayroll = DB::table('tbl_payroll')->insertGetId([
            'id_karyawan' => $karyawan, 'periode_bulan' => 3, 'periode_tahun' => 2099, 'gaji_pokok' => 5000000,
            'komponen_tunjangan' => 200000, 'total_lembur' => 100000, 'potongan_absen' => 300000, 'pph21' => 50000,
        ]);
        $this->assertEquals(4950000, (float) DB::table('tbl_payroll')->where('id', $idPayroll)->value('total_gaji'));
    }

    public function test_kode_klien_dibuat_database_berurutan_dan_tidak_dapat_diubah(): void
    {
        $terakhir = (int) DB::table('tbl_klien')->where('kode_klien', 'like', 'KL%')
            ->max(DB::raw('CAST(SUBSTRING(kode_klien, 3) AS UNSIGNED)'));

        $pertama = $this->buatKlien();
        $kedua = $this->buatKlien();

        $this->assertSame(sprintf('KL%03d', $terakhir + 1), DB::table('tbl_klien')->where('id', $pertama)->value('kode_klien'));
        $this->assertSame(sprintf('KL%03d', $terakhir + 2), DB::table('tbl_klien')->where('id', $kedua)->value('kode_klien'));
        $this->assertDitolak(fn () => DB::table('tbl_klien')->where('id', $kedua)->update(['kode_klien' => 'KL999']), 'tidak dapat diubah');
    }

    private function jadwal(int $idPenempatan, string $tanggal): int
    {
        return (int) DB::table('tbl_jadwal_kerja')->insertGetId([
            'id_penempatan' => $idPenempatan, 'tanggal_kerja' => $tanggal, 'status' => 'Libur',
        ]);
    }

    private function assertDitolak(callable $aksi, string $pesan): void
    {
        try {
            DB::transaction(fn () => $aksi());
            $this->fail("Seharusnya ditolak database ({$pesan}).");
        } catch (QueryException $exception) {
            $this->assertStringContainsString($pesan, $exception->getMessage());
        }
    }
}
