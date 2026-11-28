<?php

namespace App\Support;

/**
 * Label tampilan pengaturan BPJS (satu BPJS gabungan) dari tbl_klien, atau snapshotnya di
 * tbl_payroll/tbl_invoice. Perhitungan nilainya ada di database (sql/Komponen/14_bpjs_klien.sql).
 */
class LabelBpjs
{
    public const string PERSENTASE = 'Persentase';

    /**
     * Contoh: "5% × gaji pokok", atau $kosong bila tanpa BPJS. Sesuai sp_generate_payroll_bulanan: persentase
     * dikalikan gaji pokok (tanpa lembur, tidak dikurangi potongan absensi).
     */
    public static function aturan(?string $metode, float|int|string|null $nilai, string $kosong = 'Tanpa BPJS'): string
    {
        return match ($metode) {
            self::PERSENTASE => self::persen($nilai).' × gaji pokok',
            default => $kosong,
        };
    }

    /**
     * Persentase tanpa nol desimal yang tidak perlu: 5 -> "5%", 4.5 -> "4,5%", 2.25 -> "2,25%".
     */
    public static function persen(float|int|string|null $nilai): string
    {
        $teks = rtrim(rtrim(number_format((float) $nilai, 2, ',', '.'), '0'), ',');

        return $teks.'%';
    }
}
