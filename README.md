# Alquran Mobile

Aplikasi baca Al-Qur'an dan jadwal shalat. Gratis, tanpa iklan, dan versi iPhone-nya bisa dipakai tanpa internet.

## Fitur

- Mushaf Madinah 604 halaman, tampilan alir, dan per ayat dengan terjemahan Kemenag
- Pencarian surah, nomor ayat, halaman, dan kata terjemahan
- Tanda ayat dan lanjut dari bacaan terakhir
- Jadwal shalat (Subuh 20°, Isya 18°, ihtiyat 2 menit), hitung mundur, dan arah kiblat
- Khusus iPhone: notifikasi waktu shalat dan lokasi GPS

## Isi repo

| Folder | Isi |
|---|---|
| `web/` | Versi web, sumber utama tampilan |
| `ios/` | Proyek Xcode, cara memasang ada di `ios/BACA-DULU.txt` |
| `alat/` | `web_ke_ios.py`, menyalin perubahan `web/` ke `ios/www/` |

Ubah tampilan di `web/`, lalu jalankan `python3 alat/web_ke_ios.py`. Jangan mengubah `ios/www/index.html` langsung karena akan tertimpa.

Mencoba versi web: `python3 -m http.server -d web 8000`, lalu buka http://localhost:8000.

## Status

Versi uji. Proyek iPhone belum dicoba di perangkat asli, teks belum ditashih, dan jadwal perlu dicocokkan dengan jadwal resmi setempat. Versi Android dan program donasi menyusul.

## Sumber dan lisensi

- Teks Arab dan susunan halaman: KFGQPC UthmanicHafs v3.0 lewat [@quran.ws/text](https://www.npmjs.com/package/@quran.ws/text), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Data disusun ulang ke JSON, teksnya tidak diubah.
- Font KFGQPC HAFS v3.0: hak cipta King Fahd Glorious Quran Printing Complex. Boleh dibagikan gratis, tidak boleh dijual atau diubah.
- Terjemahan Kemenag: [QuranEnc.com](https://quranenc.com) lewat paket `quran-json`. Jangan diubah isinya.
- Hitungan waktu shalat: [Adhan](https://www.npmjs.com/package/adhan), MIT.
- Font tampilan: Plus Jakarta Sans, OFL.
