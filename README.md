# Sahabat-Masjid-2.0
masjid
# Sahabat Masjid

## Menjalankan aplikasi lokal

1. Pastikan MariaDB, Python 3, dan Flutter sudah terpasang dan MariaDB sedang berjalan.
2. Isi `DB_PASSWORD` (serta sesuaikan `DB_NAME`/`DB_USER` bila perlu) di file `.env` pada folder utama proyek. Contoh konfigurasi ada di `.env.example`. Jika `DB_PASSWORD` belum diisi, skrip akan meminta password saat dijalankan.
3. Jalankan satu perintah dari folder proyek:

   ```bash
   ./start.sh
   ```

   Backend tersedia di `http://localhost:8000` dan Flutter Web di `http://localhost:5000`. Tekan `Ctrl+C` untuk menghentikan keduanya.

Skrip menyiapkan dependensi lokal jika belum tersedia, menjalankan migrasi, dan memastikan data awal tersedia. Database MariaDB `sahabat_masjid` harus sudah dibuat dan layanan MariaDB harus berjalan. Jika port 8000 atau 5000 sedang dipakai, hentikan server lama dahulu, lalu jalankan ulang perintah di atas.
