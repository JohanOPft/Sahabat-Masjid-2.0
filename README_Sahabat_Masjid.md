# 🕌 Sahabat Masjid

**Sistem Digitalisasi Donasi, Keuangan, dan Kegiatan Masjid Al-Ikhlas**\
Versi dokumentasi: `1.0` · Status: **Blueprint implementasi berdasarkan
SRS v1.0 dan Spesifikasi Teknis v1.0**

Sahabat Masjid adalah aplikasi untuk membantu pengurus Masjid Al-Ikhlas
mengelola kegiatan, donasi, pengeluaran, kas, konfirmasi transfer, dan
publikasi laporan secara transparan serta mudah digunakan jamaah.

Dokumen ini menjadi panduan teknis utama bagi tim pengembang:
arsitektur, pilihan teknologi, struktur direktori, persiapan lingkungan,
cara menjalankan aplikasi, akun awal, pemetaan kebutuhan, serta standar
kualitas dan keamanan.

> **Penting --- status implementasi:** README ini mendefinisikan
> rancangan dan target implementasi berdasarkan dokumen kebutuhan.
> Keberadaan fitur, endpoint, pengujian, atau kontrol keamanan di dalam
> rancangan ini tidak otomatis berarti semuanya sudah tersedia di source
> code. Tandai fitur sebagai selesai hanya setelah implementasi dan
> pengujiannya benar-benar dilakukan.

------------------------------------------------------------------------

## Daftar Isi

-   [1. Tujuan dan ruang lingkup](#1-tujuan-dan-ruang-lingkup)
-   [2. Acuan dan keputusan teknologi](#2-acuan-dan-keputusan-teknologi)
-   [3. Arsitektur sistem](#3-arsitektur-sistem)
-   [4. Teknologi yang digunakan](#4-teknologi-yang-digunakan)
-   [5. Struktur direktori](#5-struktur-direktori)
-   [6. Persyaratan perangkat](#6-persyaratan-perangkat)
-   [7. Konfigurasi dan menjalankan
    proyek](#7-konfigurasi-dan-menjalankan-proyek)
-   [8. Akun pengguna awal](#8-akun-pengguna-awal)
-   [9. Pemetaan fitur terhadap SRS](#9-pemetaan-fitur-terhadap-srs)
-   [10. Rancangan data dan aturan
    integritas](#10-rancangan-data-dan-aturan-integritas)
-   [11. Standar API](#11-standar-api)
-   [12. Kualitas perangkat lunak dan
    pengujian](#12-kualitas-perangkat-lunak-dan-pengujian)
-   [13. Keamanan](#13-keamanan)
-   [14. Backup dan pemulihan](#14-backup-dan-pemulihan)
-   [15. Alur kerja Git](#15-alur-kerja-git)
-   [16. Checklist sebelum rilis](#16-checklist-sebelum-rilis)
-   [17. Catatan keputusan dan hal yang perlu
    dikonfirmasi](#17-catatan-keputusan-dan-hal-yang-perlu-dikonfirmasi)

------------------------------------------------------------------------

## 1. Tujuan dan ruang lingkup

Sistem ditujukan untuk tiga kelompok pengguna:

1.  **Jamaah dan donatur (publik):** melihat informasi masjid, kegiatan,
    cara berdonasi, mengirim konfirmasi transfer, dan membaca laporan
    yang telah dipublikasikan.
2.  **Admin/Marbot:** mengelola kegiatan operasional serta mencatat
    donasi dan pengeluaran sesuai kewenangannya.
3.  **Takmir:** mengawasi data keuangan, menyetujui publikasi laporan,
    membatalkan transaksi dengan alasan, dan mengelola akun pengurus.

Prinsip rancangan:

-   Kebutuhan fungsional tetap mengacu pada `SRS v1.0` (42 Functional
    Requirements).
-   Kebutuhan nonfungsional mengacu pada 19 Non-Functional Requirements
    dalam SRS.
-   Antarmuka mengutamakan keterbacaan, aksesibilitas, dan alur tugas
    yang ringkas.
-   Data keuangan harus dapat ditelusuri dan tidak dihapus permanen.
-   Backend dan frontend dipisahkan melalui REST API.
-   MariaDB menjadi database utama; tidak ada perpindahan database
    otomatis secara diam-diam.

## 2. Acuan dan keputusan teknologi

### 2.1 Dokumen acuan

  -----------------------------------------------------------------------
  Dokumen                             Peran
  ----------------------------------- -----------------------------------
  Software Requirements Specification Sumber kebutuhan fungsional,
  (SRS) Sahabat Masjid v1.0           nonfungsional, aturan bisnis, dan
                                      alur sistem

  Laporan Spesifikasi Teknologi       Acuan stack, infrastruktur,
  Sahabat Masjid v1.0                 keamanan, dan deployment
  -----------------------------------------------------------------------

### 2.2 Penyelarasan perbedaan dokumen

Terdapat perbedaan pilihan implementasi backend di antara dokumen:

  -----------------------------------------------------------------------
  Aspek             SRS/README        Laporan           Keputusan README
                    rancangan         spesifikasi       ini
                    sebelumnya        teknis            
  ----------------- ----------------- ----------------- -----------------
  Backend           FastAPI /         Django 5.2 LTS +  Django + DRF
                    Starlette         DRF               

  Autentikasi API   HMAC-SHA256       JWT SimpleJWT     JWT SimpleJWT

  Hash password     SHA-256 dengan    Argon2id          Argon2id melalui
                    salt                                Django

  Database          MySQL/MariaDB dan MariaDB 10.11,    MariaDB 10.11
                    SQLite fallback   InnoDB            sebagai database
                                                        utama

  Frontend          Flutter           Flutter Android   Flutter Android;
                    Web/Mobile                          Web Admin dapat
                                                        menjadi
                                                        pengembangan
                                                        lanjutan
  -----------------------------------------------------------------------

**Alasan keputusan:** laporan spesifikasi teknis merupakan dokumen
pemilihan teknologi yang lebih rinci. Kebutuhan dan perilaku fitur dari
SRS tidak berubah. Jangan menggabungkan FastAPI dan Django dalam satu
backend untuk aplikasi ini kecuali ada keputusan arsitektur baru yang
terdokumentasi.

SQLite fallback tidak digunakan pada rancangan ini karena dapat membuat
lingkungan pengujian dan produksi memakai mesin database berbeda. Untuk
pengembangan lokal, gunakan MariaDB lokal agar perilaku database
konsisten.

## 3. Arsitektur sistem

### 3.1 Pola arsitektur

Sistem menggunakan pola **Client--Server** dengan komunikasi **RESTful
API**.

``` mermaid
flowchart TD
    A["Aplikasi Flutter Android"] -->|"HTTPS / JSON"| B["Nginx Reverse Proxy"]
    B --> C["Gunicorn"]
    C --> D["Django + Django REST Framework"]
    D --> E["JWT Authentication & RBAC"]
    D --> F["Service / Business Logic"]
    F --> G[("MariaDB 10.11 - InnoDB")]
    F --> H["Penyimpanan File Bukti"]
    D --> I["Audit Logs"]
    J["Jamaah / Donatur"] --> A
    K["Admin / Marbot / Takmir"] --> A
```

Pada pengembangan lokal, Flutter dapat berkomunikasi langsung ke Django
development server. Pada produksi, seluruh komunikasi dari aplikasi
menuju backend harus melalui HTTPS dan reverse proxy Nginx.

### 3.2 Tanggung jawab tiap lapisan

  -----------------------------------------------------------------------
  Lapisan                             Tanggung jawab
  ----------------------------------- -----------------------------------
  Flutter                             Tampilan, navigasi, validasi awal,
                                      state, kompresi gambar, penyimpanan
                                      token secara aman

  REST API                            Autentikasi, otorisasi, validasi
                                      data, aturan bisnis, serialisasi,
                                      dan respons API

  Service/domain                      Proses donasi, pengeluaran, kas,
                                      pembatalan, persetujuan, dan
                                      pembuatan laporan

  MariaDB                             Penyimpanan relasional, foreign
                                      key, transaksi, dan konsistensi
                                      data

  File storage                        Penyimpanan foto bukti transaksi;
                                      database menyimpan metadata/path
                                      file

  Audit log                           Catatan tindakan penting dan
                                      perubahan data yang dapat
                                      ditelusuri

  Nginx + Gunicorn                    Reverse proxy dan proses aplikasi
                                      Django pada server produksi
  -----------------------------------------------------------------------

### 3.3 Alur transaksi keuangan

``` mermaid
flowchart TD
    A["Pengurus mengirim data transaksi"] --> B["API memvalidasi input dan hak akses"]
    B --> C{"Valid?"}
    C -->|"Tidak"| D["Kirim respons kesalahan"]
    C -->|"Ya"| E["Mulai database transaction"]
    E --> F["Simpan transaksi dan metadata bukti"]
    F --> G["Simpan audit log"]
    G --> H{"Semua proses berhasil?"}
    H -->|"Tidak"| I["Rollback transaksi"]
    H -->|"Ya"| J["Commit transaksi"]
    J --> K["Kirim respons berhasil"]
```

Untuk proses yang menyertakan unggahan file, file perlu divalidasi dan
ditangani dengan strategi yang aman. Transaksi database tidak otomatis
dapat me-rollback file pada filesystem. Implementasi harus menghapus
file sementara jika penyimpanan database gagal, serta memiliki proses
pembersihan file yatim.

## 4. Teknologi yang digunakan

  -------------------------------------------------------------------------------
  Bagian                  Teknologi                       Keterangan
  ----------------------- ------------------------------- -----------------------
  Mobile frontend         Dart, Flutter SDK               Aplikasi Android

  UI                      Material 3                      Komponen konsisten dan
                                                          responsif

  State management        Provider atau Riverpod          Pilih satu dan gunakan
                                                          konsisten

  HTTP client             Dio                             REST API, timeout,
                                                          interceptor

  Secure storage          flutter_secure_storage          Penyimpanan token sesi

  Image picker/compress   image_picker,                   Foto bukti; target
                          flutter_image_compress          ukuran maksimal 1 MB
                                                          sesuai spesifikasi

  Backend                 Python 3.12+                    Bahasa backend

  Web framework           Django 5.2 LTS                  Struktur backend dan
                                                          ORM

  REST API                Django REST Framework           Serializer, view,
                                                          permission, throttling

  Authentication          djangorestframework-simplejwt   Access/refresh token

  Password hashing        Argon2id                        Hash password satu arah

  Database                MariaDB 10.11, InnoDB           Database utama

  Python DB driver        mysqlclient                     Konektor Django ke
                                                          MariaDB

  Production app server   Gunicorn                        Menjalankan Django

  Reverse proxy           Nginx                           Terminasi HTTPS dan
                                                          proxy

  OS server               Ubuntu 24.04 LTS                Server produksi

  TLS                     Certbot / Let's Encrypt         Sertifikat HTTPS

  Backup                  Cron + Rclone ke Google Drive   Database dan file bukti
                          resmi masjid                    

  Version control         Git + GitHub                    Kolaborasi dan rilis

  API testing             Postman atau Thunder Client     Pengujian endpoint

  UI/UX                   Figma                           Wireframe dan prototipe
  -------------------------------------------------------------------------------

**Catatan versi:** gunakan versi patch yang masih didukung dan
kompatibel. Kunci versi dependency pada file `requirements.txt` dan
`pubspec.lock`; jangan mengandalkan instalasi versi terbaru tanpa
pengujian.

## 5. Struktur direktori

Struktur dibuat modular tetapi tidak berlebihan. Pisahkan frontend,
backend, database, dan dokumentasi. Di backend, pisahkan modul
berdasarkan domain agar mudah dipelihara.

``` text
sahabat-masjid/
├── README.md
├── .gitignore
├── .env.example
├── docs/
│   ├── SRS.md
│   ├── TECH_SPEC.md
│   ├── API.md
│   ├── DATABASE.md
│   ├── TEST_PLAN.md
│   └── diagrams/
│       ├── architecture.mmd
│       └── workflows.mmd
│
├── backend/
│   ├── manage.py
│   ├── requirements.txt
│   ├── config/
│   │   ├── __init__.py
│   │   ├── settings.py
│   │   ├── urls.py
│   │   ├── wsgi.py
│   │   └── asgi.py
│   ├── apps/
│   │   ├── accounts/
│   │   │   ├── models.py
│   │   │   ├── serializers.py
│   │   │   ├── views.py
│   │   │   ├── permissions.py
│   │   │   └── urls.py
│   │   ├── activities/
│   │   ├── donations/
│   │   ├── expenses/
│   │   ├── cash_management/
│   │   ├── confirmations/
│   │   ├── reports/
│   │   ├── mosque_profile/
│   │   └── audit/
│   ├── common/
│   │   ├── pagination.py
│   │   ├── exceptions.py
│   │   └── validators.py
│   ├── media/
│   │   └── receipts/
│   └── tests/
│       ├── test_auth.py
│       ├── test_permissions.py
│       ├── test_donations.py
│       ├── test_expenses.py
│       └── test_reports.py
│
├── frontend/
│   ├── pubspec.yaml
│   ├── pubspec.lock
│   ├── android/
│   ├── assets/
│   │   ├── images/
│   │   └── icons/
│   └── lib/
│       ├── main.dart
│       ├── app.dart
│       ├── core/
│       │   ├── config/
│       │   ├── network/
│       │   ├── storage/
│       │   ├── theme/
│       │   └── utils/
│       ├── models/
│       ├── services/
│       ├── providers/
│       ├── screens/
│       │   ├── public/
│       │   ├── auth/
│       │   └── admin/
│       └── widgets/
│
├── database/
│   ├── init/
│   │   └── create_database.sql
│   └── backups/
│       └── .gitkeep
│
└── scripts/
    ├── backup_database.sh
    └── restore_database.sh
```

### 5.1 Aturan penempatan kode

-   `models.py`: definisi model dan relasi database.
-   `serializers.py`: validasi dan representasi data API.
-   `views.py`: menerima request dan mengembalikan response; hindari
    menumpuk aturan bisnis di sini.
-   `permissions.py`: pembatasan akses berdasarkan peran.
-   `services.py` (buat pada modul yang membutuhkannya): aturan bisnis
    dan transaksi database.
-   `tests/`: pengujian unit, integrasi, permission, dan alur bisnis.
-   `frontend/core/network/`: konfigurasi Dio, interceptor, dan
    penanganan error.
-   `frontend/services/`: pemanggilan endpoint berdasarkan domain.
-   `frontend/screens/`: halaman UI; jangan menaruh query database atau
    aturan bisnis di widget.

Folder dan file di atas adalah target struktur. Buat modul secara
bertahap saat fiturnya mulai dikerjakan; tidak perlu membuat file kosong
untuk seluruh fitur di awal.

## 6. Persyaratan perangkat

### Perangkat lunak

-   Git.
-   Python 3.12 atau versi kompatibel yang didukung proyek.
-   MariaDB 10.11.
-   Flutter SDK dan Dart yang kompatibel dengan `pubspec.yaml`.
-   Android Studio atau VS Code.
-   Android SDK dan emulator atau perangkat Android.
-   Postman/Thunder Client (opsional, untuk pengujian API).

### Port pengembangan

  Layanan                                               Port default
  ------------------------------- ----------------------------------
  Django development server                                   `8000`
  Flutter Web (jika diaktifkan)     `5000` atau port pilihan Flutter
  MariaDB                                                     `3306`

Jangan membuka port database ke jaringan publik. Pada server produksi,
MariaDB sebaiknya hanya menerima koneksi dari host aplikasi atau
jaringan privat.

## 7. Konfigurasi dan menjalankan proyek

Petunjuk berikut menggunakan PowerShell pada Windows untuk pengembangan
lokal. Sesuaikan perintah aktivasi virtual environment jika memakai
macOS/Linux.

### 7.1 Ambil source code

``` powershell
git clone <URL_REPOSITORY>
cd sahabat-masjid
```

Ganti `<URL_REPOSITORY>` dengan URL repository GitHub tim.

### 7.2 Buat database dan user MariaDB

Masuk ke MariaDB sebagai administrator:

``` sql
CREATE DATABASE sahabat_masjid
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

CREATE USER 'sahabat_app'@'localhost'
  IDENTIFIED BY 'GANTI_PASSWORD_DATABASE_YANG_KUAT';

GRANT ALL PRIVILEGES ON sahabat_masjid.*
  TO 'sahabat_app'@'localhost';

FLUSH PRIVILEGES;
```

Gunakan user aplikasi khusus, bukan akun `root`. Simpan password
database di file environment, bukan di source code.

### 7.3 Siapkan backend Python

``` powershell
cd backend
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

Contoh dependency inti dalam `requirements.txt` (kunci versi final
setelah diuji bersama tim):

``` text
Django>=5.2,<5.3
djangorestframework
djangorestframework-simplejwt
mysqlclient
argon2-cffi
django-cors-headers
Pillow
gunicorn
```

Gunicorn digunakan pada Linux/produksi. Untuk Windows lokal, jalankan
Django dengan `runserver`.

### 7.4 Buat file environment

Buat `backend/.env` berdasarkan `.env.example`. Contoh variabel:

``` dotenv
DJANGO_SECRET_KEY=ganti-dengan-secret-key-acak-yang-panjang
DJANGO_DEBUG=True
DJANGO_ALLOWED_HOSTS=127.0.0.1,localhost

DB_NAME=sahabat_masjid
DB_USER=sahabat_app
DB_PASSWORD=GANTI_PASSWORD_DATABASE_YANG_KUAT
DB_HOST=127.0.0.1
DB_PORT=3306

CORS_ALLOWED_ORIGINS=http://localhost:5000
MEDIA_ROOT=media
```

Pastikan `settings.py` membaca environment variables (misalnya
menggunakan `django-environ` atau `python-decouple`). Jika memilih
library tambahan, masukkan dan kunci versinya pada `requirements.txt`.

Tambahkan `.env`, file database lokal, token, dan backup privat ke
`.gitignore`. Jangan pernah commit secret ke GitHub.

### 7.5 Migrasi database dan buat akun awal

Setelah konfigurasi Django dan model selesai dibuat:

``` powershell
python manage.py check
python manage.py makemigrations
python manage.py migrate
```

Buat data awal menggunakan management command khusus yang disiapkan
proyek, misalnya:

``` powershell
python manage.py seed_initial_data
```

Command `seed_initial_data` merupakan **perintah yang harus dibuat oleh
tim**, bukan perintah bawaan Django. Command tersebut sebaiknya
idempotent (aman dijalankan ulang), membuat role dan akun awal hanya
jika belum ada, serta tidak menimpa password akun yang sudah diubah.

Jika command seed belum tersedia, buat akun secara manual melalui
mekanisme resmi Django atau Django Admin. Jangan mengasumsikan akun
bawaan sudah ada sebelum proses seed berhasil.

### 7.6 Jalankan backend

``` powershell
python manage.py runserver 127.0.0.1:8000
```

Endpoint pemeriksaan kesehatan perlu disediakan oleh implementasi,
misalnya:

``` text
GET http://127.0.0.1:8000/api/health/
```

Django tidak menyediakan endpoint tersebut secara otomatis. Pastikan
route health check dibuat dan tidak membocorkan konfigurasi rahasia.

### 7.7 Jalankan frontend Flutter

Buka terminal baru:

``` powershell
cd frontend
flutter doctor
flutter pub get
flutter run
```

Pilih emulator atau perangkat Android yang tersedia.

Konfigurasikan base URL API di file konfigurasi frontend. Contoh:

``` dart
// Android Emulator: alamat khusus untuk mengakses host komputer.
const apiBaseUrl = 'http://10.0.2.2:8000/api';

// Perangkat fisik: ganti dengan IP LAN komputer pengembang.
```

`127.0.0.1` dari perangkat Android menunjuk ke perangkat itu sendiri,
bukan komputer pengembang. Untuk pengujian perangkat fisik, komputer dan
ponsel harus berada di jaringan yang dapat saling terhubung. HTTP hanya
untuk pengembangan lokal; produksi wajib HTTPS.

### 7.8 Jalankan pengujian backend

``` powershell
cd backend
python manage.py test
```

### 7.9 Menjalankan ulang pada hari berikutnya

1.  Jalankan service MariaDB.
2.  Buka terminal di folder `backend`, aktifkan `.venv`, lalu jalankan
    `python manage.py runserver`.
3.  Buka terminal lain di folder `frontend`, jalankan `flutter run`.
4.  Hentikan server dengan `Ctrl+C` saat selesai.
5.  Sebelum mengubah skema database, buat backup lokal bila data
    pengembangan penting.

## 8. Akun pengguna awal

Akun berikut diambil dari data awal yang dicantumkan dalam SRS. Akun
hanya boleh dibuat pada lingkungan pengembangan/demo melalui seed yang
terkontrol.

  ------------------------------------------------------------------------------------
  Peran            Nama           Email                  Password awal  Hak akses
                                                                        utama
  ---------------- -------------- ---------------------- -------------- --------------
  Takmir           Bapak Abdul    `takmir@alikhlas.id`   `takmir123`    Pengawasan
                                                                        kas,
                                                                        persetujuan
                                                                        publikasi,
                                                                        pembatalan
                                                                        transaksi
                                                                        dengan alasan,
                                                                        pengelolaan
                                                                        akun pengurus

  Admin/Marbot     Mas Risqon     `marbot@alikhlas.id`   `marbot123`    Pencatatan
                                                                        donasi dan
                                                                        pengeluaran,
                                                                        pengelolaan
                                                                        kegiatan
                                                                        operasional
                                                                        dan PJ

  Jamaah/Donatur   Publik         Tidak memerlukan akun  ---            Melihat
                                                                        informasi
                                                                        publik dan
                                                                        mengirim
                                                                        konfirmasi
                                                                        donasi
  ------------------------------------------------------------------------------------

**Peringatan keamanan:**

-   Password di atas adalah kredensial demo yang diketahui publik;
    jangan gunakan pada produksi.
-   Wajib ganti password sebelum sistem digunakan dengan data nyata.
-   Password disimpan dalam bentuk hash Argon2id, tidak boleh disimpan
    sebagai teks biasa.
-   Jangan menampilkan password default di aplikasi atau log.
-   Batasi pembuatan akun pengurus kepada Takmir atau prosedur
    administrasi yang disetujui.
-   Buat akun produksi dengan password unik dan kuat melalui proses
    provisioning yang aman.

## 9. Pemetaan fitur terhadap SRS

Pemetaan berikut mempertahankan kelompok dan rentang kode kebutuhan pada
README/SRS yang tersedia. Rincian acceptance criteria setiap FR tetap
harus diperiksa terhadap dokumen SRS lengkap.

  --------------------------------------------------------------------------
                    No. Modul            Kode kebutuhan   Ruang lingkup
  --------------------- ---------------- ---------------- ------------------
                      1 Login dan hak    FR-01--FR-05     Login pengurus,
                        akses                             autentikasi, role
                                                          Admin/Marbot dan
                                                          Takmir, pembatasan
                                                          fitur, pengelolaan
                                                          akun pengurus

                      2 Kegiatan dan     FR-06--FR-10     Tambah/ubah
                        jadwal PJ                         kegiatan, jadwal,
                                                          penanggung jawab,
                                                          salin kegiatan
                                                          mingguan, penanda
                                                          kegiatan tanpa PJ

                      3 Pencatatan       FR-11--FR-17     Donasi uang
                        donasi                            tunai/transfer,
                                                          barang, jasa,
                                                          makanan; nilai
                                                          taksiran; donatur
                                                          anonim/bernama;
                                                          pembatalan dengan
                                                          alasan dan audit

                      4 Pencatatan       FR-18--FR-21     Pengeluaran per
                        pengeluaran                       kegiatan,
                                                          kategori, bukti
                                                          foto, pembatalan
                                                          dengan alasan dan
                                                          audit

                      5 Kas dan selisih  FR-22--FR-26     Perhitungan
                        kegiatan                          surplus/defisit,
                                                          kas masuk/keluar,
                                                          penggunaan kas
                                                          untuk menutup
                                                          kekurangan,
                                                          validasi saldo

                      6 Konfirmasi       FR-27--FR-31     Form konfirmasi
                        donasi publik                     transfer, kode
                                                          referensi, daftar
                                                          konfirmasi,
                                                          verifikasi
                                                          pengurus, konversi
                                                          menjadi donasi
                                                          terverifikasi

                      7 Laporan dan      FR-32--FR-37     Penyusunan
                        publikasi                         laporan,
                                                          pemeriksaan dan
                                                          persetujuan
                                                          Takmir, publikasi,
                                                          masking identitas
                                                          donatur

                      8 Informasi publik FR-38--FR-40     Beranda, jadwal
                                                          terdekat, cara
                                                          donasi, informasi
                                                          rekening/QRIS,
                                                          profil masjid

                      9 Berbagi WhatsApp FR-41--FR-42     Membagikan
                                                          ringkasan kegiatan
                                                          dan laporan
                                                          melalui teks siap
                                                          kirim

                     10 Audit trail      Lintas modul;    Jejak tindakan
                                         terkait FR dan   penting:
                                         aturan bisnis    pencatatan,
                                                          perubahan,
                                                          persetujuan, dan
                                                          pembatalan
                                                          transaksi
  --------------------------------------------------------------------------

### 9.1 Matriks peran dan akses ringkas

  Fitur                                    Publik    Admin/Marbot     Takmir
  --------------------------------------- -------- ----------------- --------
  Melihat kegiatan terpublikasi              ✓             ✓            ✓
  Melihat cara donasi dan profil masjid      ✓             ✓            ✓
  Mengirim konfirmasi donasi                 ✓             ✓            ✓
  Mengelola kegiatan dan PJ                 ---            ✓            ✓
  Mencatat donasi                           ---            ✓            ✓
  Mencatat pengeluaran                      ---            ✓            ✓
  Mengelola kas operasional                 ---     Sesuai izin SRS     ✓
  Memverifikasi konfirmasi                  ---     Sesuai izin SRS     ✓
  Menyetujui publikasi laporan              ---           ---           ✓
  Membatalkan transaksi keuangan            ---           ---           ✓
  Mengelola akun pengurus                   ---           ---           ✓

Matriks ini merupakan ringkasan awal. Permission final per aksi harus
mengikuti definisi rinci pada SRS dan diuji pada backend, bukan hanya
menyembunyikan tombol di frontend.

### 9.2 Aturan bisnis penting

-   Jenis donasi dibedakan menjadi uang, barang, jasa, dan makanan.
-   Donasi non-uang dapat memiliki nilai taksiran sesuai aturan SRS;
    satuan makanan tetap dicatat dengan satuan yang sesuai.
-   Konfirmasi transfer publik belum menjadi donasi terverifikasi
    sebelum diperiksa dan disetujui.
-   Kode referensi konfirmasi harus unik.
-   Pengeluaran harus terhubung dengan kategori dan, bila relevan,
    kegiatan.
-   Perhitungan selisih kegiatan dilakukan oleh backend berdasarkan data
    yang sah.
-   Penggunaan kas untuk menutup defisit tidak boleh membuat saldo kas
    menjadi negatif.
-   Laporan publik hanya menampilkan data yang telah disetujui Takmir.
-   Identitas donatur harus dimasking sesuai aturan privasi.
-   Transaksi keuangan tidak dihapus permanen; koreksi dilakukan dengan
    pembatalan yang memiliki alasan dan audit trail.

## 10. Rancangan data dan aturan integritas

Laporan spesifikasi menyebut penyimpanan terstruktur sembilan tabel
transaksi keuangan. Nama dan kolom final harus mengikuti ERD pada SRS.
Jangan menambah atau mengurangi entitas inti tanpa memperbarui ERD dan
dokumentasi.

Kelompok entitas yang perlu dicakup oleh model:

-   Pengguna dan peran.
-   Kegiatan dan penanggung jawab.
-   Donasi dan rincian jenis donasi.
-   Pengeluaran dan bukti.
-   Kas dan mutasi kas.
-   Konfirmasi donasi.
-   Laporan dan status publikasi.
-   Audit log.
-   Profil/informasi masjid.

### 10.1 Ketentuan database

-   Gunakan MariaDB `10.11` dengan storage engine `InnoDB`.
-   Gunakan `utf8mb4` untuk mendukung karakter Unicode.
-   Terapkan primary key, foreign key, unique constraint, dan index
    sesuai pola query.
-   Gunakan tipe `DECIMAL` untuk nilai uang; hindari `FLOAT`/`DOUBLE`
    untuk perhitungan nominal.
-   Simpan waktu dengan kebijakan timezone yang konsisten; gunakan
    `Asia/Jakarta` pada tampilan aplikasi.
-   Gunakan transaksi database (`transaction.atomic()` di Django) untuk
    operasi yang mengubah beberapa tabel.
-   Validasi saldo dan mutasi kas di backend dalam transaksi yang aman
    dari race condition.
-   Gunakan status pembatalan, bukan hard delete, untuk transaksi
    keuangan.
-   Audit log harus mencatat aktor, waktu, aksi, objek terkait, dan
    alasan jika diwajibkan.

### 10.2 Penghapusan dan pembatalan

`on_delete` pada relasi database harus dipilih dengan hati-hati. Data
transaksi yang sudah menjadi bagian dari laporan atau audit tidak boleh
hilang karena akun/kegiatan terkait dihapus. Pertimbangkan `PROTECT`
atau status nonaktif untuk entitas yang sudah direferensikan.

## 11. Standar API

Gunakan prefix versi agar perubahan API dapat dikelola:

``` text
/api/v1/
```

Contoh kelompok endpoint yang direncanakan (nama final mengikuti
implementasi dan API contract):

  -----------------------------------------------------------------------------------------------------
  Domain                  Contoh endpoint                                       Akses
  ----------------------- ----------------------------------------------------- -----------------------
  Auth                    `POST /api/v1/auth/token/`                            Pengurus

  Auth                    `POST /api/v1/auth/token/refresh/`                    Pengurus

  Activities              `GET /api/v1/activities/`                             Publik/pengurus sesuai
                                                                                status

  Donations               `GET, POST /api/v1/donations/`                        Pengurus

  Expenses                `GET, POST /api/v1/expenses/`                         Pengurus

  Confirmations           `POST /api/v1/donation-confirmations/`                Publik

  Confirmations           `POST /api/v1/donation-confirmations/{id}/approve/`   Pengurus berwenang

  Reports                 `GET /api/v1/public/reports/`                         Publik

  Reports                 `POST /api/v1/reports/{id}/publish/`                  Takmir

  Mosque profile          `GET /api/v1/mosque-profile/`                         Publik

  Health                  `GET /api/health/`                                    Monitoring
  -----------------------------------------------------------------------------------------------------

Aturan API:

-   Gunakan serializer untuk validasi request.
-   Gunakan permission class untuk otorisasi di sisi server.
-   Terapkan pagination, filtering, dan ordering pada daftar data.
-   Gunakan status HTTP yang sesuai dan format error yang konsisten.
-   Terapkan throttling untuk login dan endpoint publik yang rawan spam.
-   Jangan mengirim field sensitif seperti password hash, secret, atau
    token ke respons.
-   Endpoint perubahan transaksi harus mencatat audit log.
-   Operasi pembatalan harus meminta alasan dan hanya dapat dilakukan
    role yang berwenang.

## 12. Kualitas perangkat lunak dan pengujian

Dokumen spesifikasi menyebut target verifikasi **42 FR dan 19 NFR**.
Seluruh kebutuhan tersebut harus memiliki kasus uji, hasil, bukti, dan
status.

### 12.1 Lapisan pengujian

  -----------------------------------------------------------------------
  Jenis                   Fokus                   Contoh
  ----------------------- ----------------------- -----------------------
  Unit test               Fungsi dan aturan       Kalkulasi defisit,
                          bisnis                  masking donatur,
                                                  validasi nominal

  API test                Request/response        Login, tambah donasi,
                          endpoint                persetujuan konfirmasi

  Permission test         Hak akses per role      Admin tidak dapat
                                                  melakukan aksi khusus
                                                  Takmir

  Integration test        Interaksi API dan       Transaksi multi-tabel,
                          MariaDB                 rollback, foreign key

  UI test                 Perilaku tampilan       Form validasi,
                                                  navigasi, error state

  UAT                     Kesesuaian dengan       Pengurus mencoba
                          proses masjid           skenario operasional

  Regression test         Fitur lama tidak rusak  Jalankan kembali suite
                                                  setelah perubahan
  -----------------------------------------------------------------------

### 12.2 Skenario uji minimum

-   Login berhasil dan gagal.
-   Login dibatasi setelah percobaan gagal berulang sesuai kebijakan.
-   Token kedaluwarsa dan refresh token.
-   Pengguna tanpa izin menerima `403 Forbidden`.
-   Donasi dari empat kategori tersimpan dengan satuan yang benar.
-   Konfirmasi publik tidak langsung masuk ke saldo donasi
    terverifikasi.
-   Persetujuan konfirmasi menghasilkan pencatatan yang konsisten dan
    tidak duplikat.
-   Pengeluaran menyimpan kategori, kegiatan, dan bukti yang valid.
-   Pembatalan memerlukan alasan dan meninggalkan audit trail.
-   Data transaksi tidak dapat dihapus permanen melalui API.
-   Penggunaan kas ditolak jika saldo tidak mencukupi.
-   Laporan yang belum disetujui tidak tampil di area publik.
-   Nama donatur dimasking pada laporan publik.
-   Foto yang terlalu besar atau format berbahaya ditolak.
-   Kegagalan salah satu langkah transaksi multi-tabel menghasilkan
    rollback.
-   Backup dapat dipulihkan pada lingkungan uji.

### 12.3 Kriteria penerimaan kualitas

-   Setiap FR memiliki test case dan bukti hasil.
-   Setiap NFR memiliki metode verifikasi yang jelas.
-   Tidak ada bug kritis/tinggi yang belum diselesaikan saat rilis.
-   Tidak ada kegagalan permission atau kebocoran data pada pengujian
    keamanan.
-   Alur utama dapat diselesaikan dengan ringkas sesuai target SRS.
-   Tampilan memenuhi ukuran teks minimal 16sp, kontras memadai, dan
    target aksesibilitas.
-   Hasil UAT disetujui perwakilan pengurus masjid.

## 13. Keamanan

Keamanan adalah target desain dan proses verifikasi, bukan jaminan bahwa
sistem kebal terhadap semua serangan.

### 13.1 Autentikasi dan akun

-   Gunakan Django password hasher Argon2id.
-   Jangan pernah menyimpan password dalam bentuk plaintext atau SHA-256
    buatan sendiri.
-   Gunakan JWT SimpleJWT dengan masa berlaku access token yang pendek
    dan refresh token sesuai kebijakan.
-   Simpan token di Flutter Secure Storage.
-   Terapkan throttling/rate limit pada login dan endpoint sensitif.
-   Sediakan proses perubahan password dan pencabutan sesi/token ketika
    akun dicurigai disalahgunakan.
-   Jangan gunakan akun demo pada produksi.

### 13.2 Otorisasi

-   Terapkan Role-Based Access Control (RBAC) di backend.
-   Setiap endpoint privat harus memeriksa identitas dan permission.
-   Jangan mengandalkan kontrol tampilan Flutter sebagai pengaman.
-   Uji akses horizontal dan vertikal: pengguna tidak boleh mengakses
    data atau aksi milik role lain tanpa izin.

### 13.3 Validasi dan perlindungan data

-   Gunakan Django ORM/parameterized query; hindari menyusun SQL dari
    input pengguna.
-   Validasi semua input melalui serializer dan validator.
-   Batasi ukuran, ekstensi, dan MIME type file; lakukan pemeriksaan
    konten file.
-   Simpan file bukti di lokasi yang tidak dapat mengeksekusi script.
-   Jangan membuat nama file berdasarkan input mentah pengguna.
-   Masking data pribadi pada laporan publik.
-   Jangan mencatat password, token, atau data sensitif ke log.
-   Gunakan CORS allowlist yang spesifik; jangan membuka semua origin
    tanpa alasan.

### 13.4 Keamanan produksi

-   Wajib HTTPS/TLS.
-   Set `DEBUG=False` dan `ALLOWED_HOSTS` secara tepat.
-   Simpan `SECRET_KEY` dan kredensial di environment/secret manager.
-   Jalankan Django melalui Gunicorn di belakang Nginx.
-   Jalankan proses aplikasi dengan user Linux non-root.
-   Batasi akses SSH, firewall, dan akses database.
-   Perbarui OS dan dependency secara berkala.
-   Atur izin folder media dan backup.
-   Lindungi dashboard aaPanel; jangan biarkan panel administrasi
    terbuka tanpa pembatasan.
-   Lakukan audit dependency dan pemeriksaan konfigurasi sebelum rilis.

### 13.5 Integritas keuangan dan audit

-   Gunakan transaksi InnoDB untuk operasi keuangan multi-tabel.
-   Gunakan decimal untuk nominal.
-   Cegah transaksi ganda dengan validasi dan constraint unik yang
    sesuai.
-   Pembatalan wajib menyimpan alasan, aktor, dan waktu.
-   Audit log tidak boleh dapat diubah oleh pengguna operasional biasa.
-   Perubahan saldo harus berasal dari mutasi yang dapat ditelusuri,
    bukan mengedit angka saldo tanpa jejak.
-   Uji kondisi permintaan bersamaan agar saldo tidak menjadi tidak
    konsisten.

## 14. Backup dan pemulihan

Spesifikasi teknis menetapkan backup otomatis pukul **02.00 WIB** ke
Google Drive resmi masjid menggunakan Cron dan Rclone.

Cakupan backup:

1.  Dump database MariaDB.
2.  Seluruh file bukti transaksi dan media yang diperlukan.
3.  Konfigurasi penting tanpa memasukkan secret ke repository.
4.  Log atau manifest backup untuk memudahkan verifikasi.

Contoh dump database manual:

``` bash
mariadb-dump \
  --user=sahabat_app \
  --password \
  --single-transaction \
  --routines \
  --triggers \
  sahabat_masjid > sahabat_masjid_backup.sql
```

Pemulihan contoh:

``` bash
mariadb \
  --user=sahabat_app \
  --password \
  sahabat_masjid < sahabat_masjid_backup.sql
```

Ketentuan operasional:

-   Backup harus dienkripsi sebelum disimpan di lokasi eksternal.
-   Batasi akses Google Drive dan kredensial Rclone.
-   Terapkan retensi harian/mingguan/bulanan yang disepakati.
-   Pantau keberhasilan job backup dan kapasitas penyimpanan.
-   Lakukan uji restore berkala; file backup yang belum pernah diuji
    restore belum dapat dianggap andal.
-   Simpan salinan cadangan terpisah dari VPS utama.

## 15. Alur kerja Git

Gunakan alur sederhana:

-   `main`: versi stabil yang siap dirilis.
-   `dev`: integrasi fitur yang sedang dikembangkan.
-   `feature/nama-fitur`: cabang pekerjaan masing-masing fitur.

Contoh:

``` bash
git checkout dev
git pull origin dev
git checkout -b feature/donation-module

# lakukan perubahan dan pengujian

git add .
git commit -m "feat: add donation module"
git push -u origin feature/donation-module
```

Gabungkan ke `dev` melalui Pull Request setelah review dan pengujian.
Rilis ke `main` setelah UAT dan checklist rilis terpenuhi.

Konvensi commit yang disarankan:

-   `feat:` fitur baru.
-   `fix:` perbaikan bug.
-   `docs:` dokumentasi.
-   `test:` pengujian.
-   `refactor:` perubahan struktur tanpa mengubah perilaku.
-   `chore:` pekerjaan pemeliharaan.

## 16. Checklist sebelum rilis

### Fungsional

-   [ ] Semua FR-01 sampai FR-42 telah ditelusuri ke implementasi dan
    test case.
-   [ ] Seluruh 19 NFR memiliki hasil verifikasi.
-   [ ] Hak akses publik, Admin/Marbot, dan Takmir sudah diuji.
-   [ ] Alur donasi, pengeluaran, kas, konfirmasi, dan publikasi laporan
    sudah diuji.
-   [ ] UAT telah dilakukan dan disetujui.

### Keamanan

-   [ ] Password di-hash dengan Argon2id.
-   [ ] Kredensial demo telah diganti.
-   [ ] JWT, expiry, refresh, dan throttling telah diuji.
-   [ ] Permission diperiksa di backend.
-   [ ] Tidak ada secret di repository.
-   [ ] HTTPS aktif dan konfigurasi production Django aman.
-   [ ] Upload file divalidasi.
-   [ ] Audit trail dan mekanisme pembatalan telah diuji.

### Operasional

-   [ ] MariaDB InnoDB dan constraint telah diverifikasi.
-   [ ] Backup otomatis berjalan.
-   [ ] Restore backup telah diuji.
-   [ ] Monitoring health check dan log tersedia.
-   [ ] Dokumentasi deployment dan prosedur pemulihan tersedia.
-   [ ] Akun, domain, VPS, dan Google Drive dikelola melalui email resmi
    masjid.

## 17. Catatan keputusan dan hal yang perlu dikonfirmasi

Sebelum implementasi final, tim perlu memastikan hal berikut terhadap
dokumen SRS/ERD lengkap:

1.  **ERD dan sembilan tabel keuangan:** cocokkan nama tabel, atribut,
    relasi, dan constraint satu per satu dengan Bab ERD SRS.
2.  **Hak akses detail:** pastikan aksi Admin/Marbot dan Takmir
    ditetapkan per FR, khususnya verifikasi donasi, kas, dan pembatalan.
3.  **Flutter Web:** laporan teknis memprioritaskan Android; dukungan
    Web Admin perlu diputuskan sebagai ruang lingkup versi ini atau
    pengembangan berikutnya.
4.  **Satuan dan valuasi donasi non-uang:** tetapkan aturan nilai
    taksiran barang/jasa serta pencatatan jumlah makanan.
5.  **Retensi audit dan backup:** tetapkan periode penyimpanan dan
    prosedur akses oleh pengurus.
6.  **Endpoint final:** dokumentasikan request, response, permission,
    dan error untuk setiap endpoint di `docs/API.md`.

------------------------------------------------------------------------

## Referensi

-   Software Requirements Specification (SRS) Sahabat Masjid v1.0.
-   Laporan Spesifikasi Teknis & Arsitektur Teknologi Sahabat Masjid
    v1.0.
-   Dokumentasi resmi Django, Django REST Framework, SimpleJWT, MariaDB,
    dan Flutter.

**Prinsip akhir:** implementasikan kebutuhan SRS secara bertahap, jaga
konsistensi data keuangan, uji hak akses pada backend, dan
dokumentasikan setiap keputusan yang mengubah perilaku sistem.
