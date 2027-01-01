# Alquran Mobile

Aplikasi baca Al-Qur'an dan jadwal shalat. Gratis, tanpa iklan, dan bisa dipakai tanpa internet setelah dibuka sekali.

## Fitur

- Mushaf Madinah 604 halaman, tampilan alir, dan per ayat dengan terjemahan Kemenag
- Pencarian surah, nomor ayat, halaman, dan kata terjemahan
- Tanda ayat dan lanjut dari bacaan terakhir
- Jadwal shalat (Subuh 20°, Isya 18°, ihtiyat 2 menit), hitung mundur, dan arah kiblat
- Lokasi otomatis dari GPS
- Bisa dipasang di layar utama HP (PWA) dan dibaca offline
- Khusus proyek iPhone: notifikasi waktu shalat

## Isi repo

| Folder | Isi |
|---|---|
| `web/` | Versi web, sumber utama tampilan |
| `ios/` | Proyek Xcode, cara memasang ada di `ios/BACA-DULU.txt` |
| `server/`, `docker-compose.yml` | Menjalankan versi web di server sendiri |
| `alat/` | `perbarui.py`, dijalankan setiap selesai mengubah `web/` |

Ubah tampilan di `web/`, lalu jalankan `python3 alat/perbarui.py`. Skrip ini menyalin perubahan ke iPhone dan menaikkan versi simpanan offline, supaya HP pengguna mengambil versi baru. Jangan mengubah `ios/www/index.html` langsung karena akan tertimpa.

Mencoba versi web: `python3 -m http.server -d web 8000`, lalu buka http://localhost:8000.

## Mengubah kajian dan donasi

Isinya ada di `web/konten.json`. Setelah mengubahnya, jalankan `python3 alat/perbarui.py`.

Contoh kajian sekali dan kajian rutin (data contoh):

```json
{"judul": "Tafsir Surah Al-Kahf", "ustadz": "Ust. Fulan", "masjid": "Masjid Contoh", "alamat": "Jl. Contoh No. 1", "kota": "Pekanbaru", "mulai": "2027-01-09T18:30:00+07:00", "waktu": "Ba'da Magrib", "untuk": "Umum"}
{"judul": "Kajian fikih", "ustadz": "Ust. Fulan", "masjid": "Masjid Contoh", "kota": "Pekanbaru", "rutin": {"hari": 6, "jam": "05:15", "pekan": [1, 3]}}
```

- `hari`: 0 Ahad, 1 Senin, sampai 6 Sabtu. `pekan` dikosongkan kalau tiap pekan.
- Boleh dikosongkan: `ustadz`, `alamat`, `waktu`, `untuk`, `peta` (tautan Google Maps), `menit` (lama acara, bawaan 90), `zona` (WIB, WITA, WIT), dan `sampai` (batas kajian rutin).
- Kajian sekali hilang sendiri setelah selesai. Kajian rutin maju ke tanggal berikutnya.
- Program donasi hilang setelah `berakhir`.

Aplikasi hanya menautkan ke insandermawan.id, tidak memproses pembayaran.

## Memasang di server sendiri dengan Cloudflare Tunnel

Butuh Docker dengan Compose.

```
git clone https://github.com/bangnahan/Alquran-Mobile.git
cd Alquran-Mobile
docker compose up -d
curl -I http://localhost:8088
```

Lalu di dashboard Cloudflare, tambahkan public hostname pada tunnel dan isi Service sesuai letak `cloudflared`:

| `cloudflared` berjalan di | Service |
|---|---|
| Langsung di server (systemd) | `http://localhost:8088` |
| Kontainer Docker lain | `http://web:80`, setelah `docker network connect alquran_default NAMA_KONTAINER` |
| Belum ada tunnel | `http://web:80`. Isi `TUNNEL_TOKEN` di `.env` (salin dari `.env.example`), lalu `docker compose --profile tunnel up -d` |

Port 8088 hanya terbuka untuk server itu sendiri. Kalau bentrok, ganti `PORT` di `.env`.

Memperbarui: `git pull`. Kalau `server/nginx.conf` atau `docker-compose.yml` ikut berubah, jalankan `docker compose up -d --force-recreate`.

Situs diberi tanda `noindex` supaya belum muncul di Google. Hapus barisnya di `server/nginx.conf` setelah teks ditashih.

## Status

Versi uji. Proyek iPhone belum dicoba di perangkat asli, teks belum ditashih, dan jadwal perlu dicocokkan dengan jadwal resmi setempat. Versi Android menyusul.

## Sumber dan lisensi

- Teks Arab dan susunan halaman: KFGQPC UthmanicHafs v3.0 lewat [@quran.ws/text](https://www.npmjs.com/package/@quran.ws/text), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Data disusun ulang ke JSON, teksnya tidak diubah.
- Font KFGQPC HAFS v3.0: hak cipta King Fahd Glorious Quran Printing Complex. Boleh dibagikan gratis, tidak boleh dijual atau diubah.
- Terjemahan Kemenag: [QuranEnc.com](https://quranenc.com) lewat paket `quran-json`. Jangan diubah isinya.
- Hitungan waktu shalat: [Adhan](https://www.npmjs.com/package/adhan), MIT.
- Font tampilan: Plus Jakarta Sans, OFL.
