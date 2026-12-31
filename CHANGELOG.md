# Changelog

## Gate 1 — Fondasi

- **Yang sudah dibuat**
  - Saya membuat aplikasi untuk melihat ringkasan stok, mencari dan memfilter barang, membuka detail produk, mencatat stok masuk/keluar, dan melihat riwayat mutasi.
  - Form barang bisa dipakai untuk menambah dan mengedit barang. Data pada tahap ini masih disimpan sementara di `InventoryStore`.
  - Kode data dan tampilan dipisah ke folder `models`, `data`, `screens`, dan `widgets`.
  - Navigasi dan layout menyesuaikan ukuran layar. Test widget sekarang memeriksa tampilan potret, landscape, dan ukuran lebar.
- **Kendala**
  - Pada tahap G1, data belum disimpan setelah aplikasi ditutup. Itu memang belum menjadi target gate tersebut.
  - Catatan uji langsung di emulator/perangkat: `<Isi setelah dicoba sendiri>`
- **Keputusan**
  - Saya memakai `InventoryStore` dengan `ChangeNotifier` supaya data yang dipakai beberapa layar tetap berasal dari satu tempat. Untuk tampilan yang ukurannya berubah-ubah, saya memakai layout adaptif, bukan ukuran kartu yang dikunci.
- **Bantuan AI**
  - AI membantu saya mencari bug dan memperbaiki error di aplikasi.
  - Perubahan yang saya lakukan sendiri setelah mencoba aplikasi: `<Isi perubahan yang benar-benar Anda lakukan>`

## Gate 2 — Data

**Status:** Fitur data dan autentikasi sudah ditambahkan. URL proyek dan anon key sudah tersedia, tetapi koneksi langsung ke Supabase belum diuji.

- **Yang sudah dibuat**
  - Aplikasi memakai Supabase Auth dan HTTP REST untuk daftar/masuk serta membaca, menyimpan, dan menghapus produk.
  - Produk dan antrean perubahan disimpan lokal. Jika jaringan terputus, perubahan disimpan agar bisa dicoba lagi saat sinkronisasi.
  - Token masuk disimpan lewat secure storage, tidak ditulis sebagai nilai tetap di source code.
  - URL proyek dicatat di README. Key digunakan sebagai nilai runtime dan tidak disimpan di repository.
- **Kendala**
  - Saya belum memeriksa alur ini dengan URL Supabase dan akun sungguhan, termasuk saat mode pesawat atau sesi kedaluwarsa.
  - Riwayat mutasi dan foto produk masih tersimpan di perangkat, belum dikirim ke server.
- **Keputusan**
  - Saya memilih request REST langsung supaya alur request ke server terlihat jelas. Cache lokal dipisah dari token masuk.
- **Bantuan AI**
  - AI membantu saya mencari bug dan memperbaiki error di aplikasi. Saya masih perlu mengecek koneksi dengan proyek Supabase sendiri.

**Peer review siklus 1:** `<Isi setelah peer review dilakukan>`

## Gate 3 — Arsitektur dan Kualitas

**Status:** State terpusat, fitur perangkat, dan test sudah ditambahkan.

- **Yang sudah dibuat**
  - `InventoryStore` memegang state inventaris, sesi, cache, dan antrean perubahan.
  - Test mencakup aturan status stok, tanggal kadaluarsa, serialisasi produk, dan mutasi stok. Widget test memeriksa form masuk serta layout pada beberapa ukuran layar dan skala teks 150%.
  - Saya sengaja mengubah aturan status stok saat memeriksa test. Test status stok gagal untuk stok kosong, lalu saya kembalikan aturannya dan test kembali lulus.
  - Form barang bisa memilih foto dari galeri. Aplikasi juga bisa membagikan ekspor inventaris dalam format JSON.
- **Kendala**
  - Izin galeri dan fitur berbagi masih perlu dicoba langsung pada perangkat yang akan dipakai.
- **Keputusan**
  - Untuk ukuran aplikasi sekarang, saya memilih `ChangeNotifier` karena sederhana dan bisa dipakai bersama oleh beberapa layar. Kalau aplikasinya makin besar, state bisa dipisah per bagian lalu dievaluasi lagi.
- **Bantuan AI**
  - AI membantu saya mencari bug dan memperbaiki error di aplikasi. Saya perlu memastikan sendiri fitur galeri dan berbagi berjalan di perangkat.

**Peer review siklus 2:** `<Isi setelah peer review dilakukan>`

## Gate 4 — Rilis

**Status:** Belum siap untuk rilis final.

- **Yang sudah dibuat**
  - README berisi langkah menjalankan proyek, gambaran struktur kode, dan keterbatasan yang diketahui.
  - Konfigurasi signing Android disiapkan agar rilis memakai keystore sendiri. File keystore dan kata sandinya tidak disimpan di repository.
- **Kendala**
  - Saya belum membuat dan memasang build rilis bertanda tangan.
  - Saya belum melakukan profiling, jadi belum punya angka sebelum dan sesudah untuk dilaporkan.
  - Di komputer pengembangan, build Android juga masih terhalang NDK versi `28.2.13676358` yang belum terpasang.
- **Keputusan**
  - Saya tidak akan memakai signing debug untuk membagikan aplikasi. Keystore perlu dibuat sendiri dan disimpan di luar repository.
