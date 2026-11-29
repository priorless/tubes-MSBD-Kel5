<?php

namespace App\Support;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

/**
 * Akun login karyawan Lapangan dibuat trigger trg_auto_akun_karyawan dengan hash bcrypt terkunci
 * (tbl_users hanya menerima hash bcrypt, lihat trg_users_password_bcrypt). Aplikasi lalu mengisi
 * password awal = NIP (bcrypt) dalam transaksi yang sama; user wajib menggantinya saat login pertama.
 */
class AkunKaryawan
{
    public static function pasangPasswordAwal(int $idKaryawan, string $nip): void
    {
        DB::table('tbl_users')->where('id_karyawan', $idKaryawan)->update([
            'password' => Hash::make($nip),
            'must_change_password' => true,
        ]);
    }
}
