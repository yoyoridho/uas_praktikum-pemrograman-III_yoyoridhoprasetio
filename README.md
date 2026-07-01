# Ukri Laundry Manager

Aplikasi Flutter untuk membantu pelanggan membuat pesanan laundry dan membantu pengelola mencatat, memproses, serta memantau pesanan. Tujuan aplikasi ini adalah menjadi sistem laundry sederhana dengan alur pelanggan dan pengelola yang terpisah.

## Arah Pengembangan

Ukri Laundry Manager tidak hanya menampilkan data layanan. Aplikasi ini diarahkan untuk:

- Pelanggan membuat pesanan berdasarkan layanan dan berat cucian.
- Pengelola melihat seluruh pesanan, mengubah status, dan mengatur layanan/harga.
- Menghitung estimasi total bayar secara otomatis.
- Memantau status pengerjaan: Baru, Dicuci, Disetrika, Siap Diambil, dan Selesai.
- Melihat ringkasan operasional dari dashboard, seperti pesanan aktif, cucian siap ambil, omzet selesai, dan jumlah layanan.
- Menjadi dasar pengembangan fitur lanjutan seperti cetak nota, reminder WhatsApp, riwayat pembayaran, dan laporan omzet.

## Alur Pengguna

### Pelanggan

1. Login sebagai pelanggan atau registrasi dengan role Pelanggan.
2. Masuk ke Beranda Pelanggan.
3. Melihat katalog layanan dan harga.
4. Membuat pesanan dengan memilih layanan, mengisi berat cucian, nomor HP, dan catatan.
5. Melihat Pesanan Saya untuk memantau status dan estimasi pengambilan.

### Pengelola

1. Login menggunakan akun pengelola yang sudah tersedia.
2. Masuk ke Dashboard Pengelola.
3. Mengelola master layanan dan harga.
4. Melihat semua pesanan pelanggan.
5. Membuat, mengedit, menghapus pesanan, serta mengubah status pengerjaan.
6. Melihat ringkasan pesanan aktif, cucian siap diambil, dan omzet selesai.

## Fitur Utama

- Login dan registrasi dengan validasi form.
- Role akun Pelanggan dan Pengelola, dengan registrasi umum otomatis menjadi Pelanggan.
- Beranda pelanggan untuk membuat dan melacak pesanan sendiri.
- Dashboard pengelola dengan statistik pesanan dan menu utama.
- CRUD pesanan laundry: list, tambah, detail, edit, hapus, dan update status.
- Hitung total pesanan otomatis dari harga layanan dan berat cucian.
- CRUD data layanan dan harga laundry.
- Katalog layanan read-only untuk pelanggan.
- Search data pesanan dan layanan.
- Dialog sukses/gagal dan dialog konfirmasi hapus.
- Loading indicator saat proses login, registrasi, simpan data, dan load data.
- SharedPreferences untuk menyimpan status login, data layanan, dan data pesanan.
- Navigasi antarhalaman menggunakan Navigator.

## Akun Demo

Pengelola:
- Email: admin@ukri.com
- Password: 12345678

Pelanggan:
- Email: pelanggan@ukri.com
- Password: 12345678

Kamu juga bisa membuat akun baru dari halaman Registrasi.

## Cara Menjalankan

1. Jalankan perintah dependency:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi:
   ```bash
   flutter run
   ```

## Struktur Folder

```text
lib/
|-- main.dart
|-- model/
|   |-- laundry_order.dart
|   |-- laundry_service.dart
|-- ui/
|   |-- login_page.dart
|   |-- registrasi_page.dart
|   |-- customer_home_page.dart
|   |-- dashboard_page.dart
|   |-- order_page.dart
|   |-- order_form.dart
|   |-- order_detail.dart
|   |-- service_catalog_page.dart
|   |-- data_page.dart
|   |-- data_form.dart
|   |-- data_detail.dart
|-- helpers/
|   |-- user_info.dart
|   |-- order_repository.dart
|   |-- service_repository.dart
|-- widget/
    |-- success_dialog.dart
    |-- warning_dialog.dart
```
