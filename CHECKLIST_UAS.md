# Checklist Kesesuaian Soal UAS

| Ketentuan UAS | Implementasi di Project |
|---|---|
| Login | `lib/ui/login_page.dart` |
| Registrasi | `lib/ui/registrasi_page.dart` |
| Dashboard/Halaman Utama | `lib/ui/dashboard_page.dart` untuk pengelola dan `lib/ui/customer_home_page.dart` untuk pelanggan |
| List Data | `lib/ui/order_page.dart` menggunakan `ListView.builder` untuk daftar pesanan |
| Tambah Data | `lib/ui/order_form.dart` mode tambah pesanan |
| Detail Data | `lib/ui/order_detail.dart` |
| Edit Data | `lib/ui/order_form.dart` mode edit, data lama otomatis tampil |
| Hapus Data | `lib/ui/order_detail.dart` dengan dialog konfirmasi Ya/Batal |
| Validasi Form | Login, Registrasi, Form Pesanan, dan Form Layanan |
| Navigasi Antarhalaman | Menggunakan `Navigator.push`, `pushReplacement`, `pushAndRemoveUntil`, dan `pop` |
| Logout | Tombol logout di appbar dan drawer dashboard/beranda |
| StatelessWidget & StatefulWidget | Digunakan sesuai kebutuhan halaman |
| TextEditingController | Digunakan pada form login, registrasi, pesanan, dan layanan |
| Shared Preferences | `lib/helpers/user_info.dart`, `order_repository.dart`, dan `service_repository.dart` |
| Search Data | `lib/ui/order_page.dart`, `lib/ui/data_page.dart`, dan `lib/ui/service_catalog_page.dart` |
| Loading Indicator | Login, registrasi, tambah/edit, dashboard, list pesanan, dan list layanan |
| Dialog Sukses/Gagal | `lib/widget/success_dialog.dart` dan `warning_dialog.dart` |

## Pengembangan Tujuan Aplikasi

Project sudah diarahkan menjadi aplikasi kasir/manajemen pesanan laundry:

- Data utama aplikasi adalah pesanan pelanggan, bukan hanya katalog layanan.
- Pelanggan bisa membuat pesanan dan melihat status pesanannya sendiri.
- Pengelola bisa melihat semua pesanan, mengubah status, dan mengelola layanan/harga.
- Total biaya dihitung otomatis.
- Pesanan memiliki status kerja: Baru, Dicuci, Disetrika, Siap Diambil, dan Selesai.
- Dashboard menampilkan pesanan aktif, cucian siap ambil, omzet selesai, dan antrian terbaru.
- Data layanan tetap tersedia sebagai master data harga untuk mendukung pesanan.

## Alur Role

### Pelanggan

- Login/registrasi sebagai Pelanggan.
- Masuk ke `CustomerHomePage`.
- Bisa melihat katalog layanan tanpa tombol edit/hapus.
- Bisa membuat pesanan baru.
- Hanya melihat pesanan dengan email akun pelanggan tersebut.

### Pengelola

- Login menggunakan akun Pengelola yang sudah tersedia.
- Masuk ke `DashboardPage`.
- Bisa melihat semua pesanan.
- Bisa tambah, edit, hapus, dan update status pesanan.
- Bisa mengelola master data layanan dan harga.
