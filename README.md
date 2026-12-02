# SIDIAM 

Sistem monitoring kebisingan berbasis IoT untuk memantau tingkat paparan suara pekerja di lingkungan kerja **Stasiun Pondok Cina, Depok**. Perangkat ESP32 membaca suara lewat mikrofon digital, mengirim data secara real-time ke cloud, dan ditampilkan di aplikasi mobile lengkap dengan perhitungan paparan harian (TWA) serta notifikasi otomatis saat kebisingan melewati ambang batas.

> Tugas Akhir (Skripsi), D4 Teknik Informatika dan Komputer (Teknik Multimedia dan Jaringan), Politeknik Negeri Jakarta, 2026.

---

## Latar Belakang

Paparan kebisingan yang tinggi dan berlangsung lama dapat membahayakan pendengaran pekerja. Pemantauan secara manual sulit dilakukan secara berkelanjutan, sehingga dibutuhkan sistem yang mengukur, menghitung, dan memberi peringatan secara otomatis. SIDIAM dibuat untuk mendukung penerapan keselamatan dan kesehatan kerja (K3) berdasarkan standar yang berlaku.

## Fitur Utama

- **Pengukuran kebisingan real-time** memakai ESP32 dan mikrofon digital INMP441.
- **Penyimpanan data ke cloud** secara real-time (Supabase).
- **Aplikasi mobile Android** (Flutter) yang menampilkan data kebisingan secara langsung.
- **Perhitungan TWA** (Time Weighted Average) dan dosis paparan sesuai standar Permenaker.
- **Grafik akumulasi paparan** mingguan, bulanan, dan tahunan.
- **Notifikasi otomatis** saat kebisingan melewati ambang batas berbahaya (85 dB).
- **Buzzer peringatan** pada perangkat.
- **Ekspor laporan PDF** sebagai dokumentasi keselamatan kerja (K3).
- **Autentikasi pengguna** dan pembatasan akses data (Supabase Auth dan RLS).

## Arsitektur Sistem

```
INMP441 (mikrofon) ──► ESP32 ──HTTPS──► Supabase (PostgreSQL, Realtime, Edge Functions)
                          │                         │
                       Buzzer                       ├──► Aplikasi Flutter (Android)
                                                    └──► OneSignal (push notification)
```

**Alur kerja perangkat:**
1. Inisialisasi perangkat dan sensor.
2. Membaca sinyal suara dari mikrofon.
3. Penyaringan noise dan perhitungan nilai dB.
4. Perhitungan TWA dan dosis paparan.
5. Jika melewati ambang batas, buzzer aktif dan notifikasi dikirim.
6. Data dikirim ke cloud lewat HTTPS, lalu proses kembali ke pembacaan sensor.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Perangkat keras | ESP32, mikrofon digital INMP441, buzzer |
| Firmware | Arduino IDE (C/C++) dan library ESP32 |
| Aplikasi mobile | Flutter / Dart (Android) |
| Backend dan database | Supabase (PostgreSQL, Auth, Realtime, Edge Functions, Row Level Security) |
| Notifikasi | OneSignal |
| Laporan | Ekspor PDF dari aplikasi |

## Perhitungan TWA

Perhitungan paparan memakai metode NIOSH dengan exchange rate 3 dB:

```
T   = 480 / 2^((L - 85) / 3)         (durasi paparan yang diizinkan pada level L, dalam menit)
D   = Σ (C / T) × 100                (dosis paparan, C = durasi paparan aktual pada level L)
TWA = 10 × log10(D / 100) + 85       (dB)
```

Hasil dibandingkan dengan Nilai Ambang Batas (NAB) **85 dB** untuk 8 jam kerja sesuai Permenaker No. 5 Tahun 2018. Pada data pengujian, hasil perhitungan termasuk kategori **aman**.

## Struktur Database (Supabase)

| Tabel | Fungsi |
|---|---|
| `noise_realtime` | Data kebisingan terkini dari perangkat |
| `noise_history` | Riwayat data kebisingan |
| `noise_twa` | Hasil perhitungan TWA dan dosis paparan |
| `users` | Data pengguna aplikasi |

Penghapusan akun ditangani lewat fungsi RPC khusus yang menghapus data pengguna dari `public.users` dan `auth.users`.


## Status Pengerjaan

- Sudah berjalan: [pengukuran real-time, penyimpanan data, aplikasi, TWA, notifikasi, ekspor PDF]
- Diuji di: Stasiun Pondok Cina, Depok

## Keterbatasan

- Aplikasi baru tersedia untuk Android
