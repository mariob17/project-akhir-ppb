# Changelog

## Gate 1 — Fondasi (P07)

**Video Demo (5 menit, Unlisted YouTube):** `<TEMPELKAN_LINK_YOUTUBE_UNLISTED_DI_SINI>`

- **Jadi**
  - Alur utama inventaris minimarket berjalan utuh dari layar ke layar menggunakan data lokal sementara (*in-memory*) di `InventoryStore`: melihat ringkasan stok di **Ringkasan**, mencari dan memfilter barang di **Inventaris**, membuka **Detail Barang**, mencatat **Stok Masuk / Stok Keluar** lewat bottom sheet tervalidasi, menambah/mengedit/menghapus barang lewat **Form Barang**, serta melihat log pergerakan di tab **Mutasi**.
  - Struktur data (`lib/models/product.dart`, `lib/data/inventory_store.dart`) terpisah dari lapisan tampilan (`lib/screens/`, `lib/widgets/`).
  - Tata letak adaptif bertahan di 3 konfigurasi layar tanpa overflow: Portrait ponsel (`NavigationBar` + grid 2 kolom), Landscape ponsel (`NavigationRail` + form 2 kolom), dan Tablet/layar lebar (`NavigationRail` extended + split view Master-Detail pada daftar inventaris).

- **Macet**
  - *(Isi jujur sebelum tag `gate-1`: catat hal yang sempat gagal saat Anda uji di emulator/perangkat Anda sendiri dan dugaan penyebabnya — misalnya jika sempat mengalami error build Android/emulator atau tata letak pada ukuran layar tertentu. Jangan diklaim lancar semua jika memang ada kendala.)*

- **Keputusan**
  - **Keputusan teknis:** Memisahkan state inventaris sementara ke kelas `InventoryStore` (`ChangeNotifier`) di folder `lib/data/` dan meneruskannya ke layar melalui konstruktor, serta memakai `LayoutBuilder` + `Wrap` untuk kartu ringkasan dan navigasi adaptif (`NavigationBar` vs `NavigationRail`).
  - **Alasan & alternatif yang ditolak:** Alternatif meletakkan list dummy langsung di `StatefulWidget` halaman utama ditolak karena menyulitkan sinkronisasi stok antar tab dan menyulitkan transisi ke lapisan kontrak data/API di Gate 2. Alternatif `GridView` dengan `childAspectRatio` tetap juga ditolak karena rentan `RenderFlex overflow` saat orientasi landscape atau skala font diperbesar.

- **AI**
  - **Bagian yang dibantu AI:** Pembuatan struktur awal proyek Flutter untuk Gate 1 (`models/product.dart`, `data/inventory_store.dart`, `utils/formatters.dart`, widgets, 4 layar utama beserta navigasi adaptif, dan draf `README.md` / `CHANGELOG.md`).
  - **Prompt kunci (apa adanya):**
    > `halo apakah kamu bisa membantu saya membantu tugas saya dengan membaca readme.md yang sedang saya buka saya ingin membuat scope aplikasi saya yaitu menjadi manajemen inventaris barang sebuah minimarket kecil. coba ikuti aturan readme.md ini dan buatlah secara bertahap dimulai dari G1 dulu dan jangan lanjut mengerjakan data selanjutnya`
  - **Perubahan manual yang dilakukan sendiri:** *(WAJIB Anda isi setelah meninjau dan mencoba kode ini di perangkat/emulator Anda, misalnya: menyesuaikan daftar barang awal minimarket, mengubah skema warna/teks UI, memverifikasi responsivitas di 3 ukuran layar, dan memastikan Anda memahami seluruh alur kode untuk sesi tanya jawab.)*

## Gate 2 — Data (P10)

**Status:** Implementasi tersedia; verifikasi Supabase/perangkat dan penyerahan masih perlu dilakukan.

**Video Demo:** `<TEMPELKAN_LINK_VIDEO_UNLISTED_SETELAH_MEREKAM>`

- **Jadi**
  - Menambahkan Supabase Auth dan operasi REST langsung untuk membaca, membuat/memperbarui, serta menghapus produk.
  - Cache produk, mutasi, dan antrean perubahan disimpan lokal; access token disimpan terpisah di secure storage.
  - Antrean offline dikirim ulang ketika sinkronisasi dijalankan. Gangguan jaringan, sesi kedaluwarsa, dan penolakan server memberi pesan berbeda.
- **Macet**
  - Belum diuji dengan URL/proyek Supabase nyata, token rusak, dan mode pesawat pada perangkat.
- **Keputusan**
  - Memilih HTTP REST langsung dengan URL/key saat runtime, SharedPreferences untuk cache, dan secure storage untuk token; tidak menaruh rahasia server di source code.
  - Riwayat mutasi dan foto masih lokal; tabel server hanya menyimpan produk.
- **AI**
  - AI membantu mengembangkan klien REST, cache/antrean lokal, dan dokumentasi skema. Pemilik proyek perlu meninjau kode, mengisi perubahan manual, dan mencatat hasil uji perangkat sendiri.

**Peer review:** `<ISI_HASIL_PEER_REVIEW_SIKLUS_1>`

## Gate 3 — Arsitektur & Kualitas (P13)

**Status:** State terpusat dan test disiapkan; fitur perangkat tersedia. Jalankan dan verifikasi seluruhnya sebelum menandai gate selesai.

**Video Demo:** `<TEMPELKAN_LINK_VIDEO_UNLISTED_SETELAH_MEREKAM>`

- **Jadi**
  - `InventoryStore` menjadi sumber state bersama untuk produk, mutasi, autentikasi, cache, dan antrean sinkronisasi.
  - Test logika menguji status stok, batas kadaluarsa, serialisasi, serta validasi dan perubahan mutasi. Widget test menguji form masuk dan tiga ukuran/orientasi layar pada skala teks 150%.
  - Verifikasi mutasi: mengubah batas status stok habis membuat test status stok gagal (stok 0 terbaca menipis); perubahan dikembalikan dan test normal dijalankan lagi.
  - Alur form memakai galeri untuk foto produk dan fitur berbagi perangkat untuk mengekspor JSON.
- **Macet**
  - Izin galeri ditolak, perangkat tanpa plugin, dan test di perangkat bersih harus tetap diperiksa pada perangkat/emulator sasaran.
- **Keputusan**
  - Memilih `ChangeNotifier` bawaan Flutter karena kebutuhan MiniStok kecil dan state inventaris perlu dikonsumsi beberapa layar. Menolak state lokal terpisah per layar agar perubahan stok dan antrean offline tetap konsisten. Jika jumlah fitur/state tumbuh sepuluh kali lipat, pecah store per domain dan evaluasi solusi state teruji seperti Riverpod/Bloc.
- **Saran AI yang ditolak**
  - `<GANTI_DENGAN_SARAN_AI_YANG_BENAR-BENAR_DITOLAK, ALASAN, DAN PILIHAN_PENGGANTI.>`
- **AI**
  - AI membantu menambah test dan akses fitur galeri/berbagi. Jalankan test dari nol dan catat satu saran yang benar-benar ditolak berdasarkan konteks proyek sebelum penyerahan.

**Peer review:** `<ISI_HASIL_PEER_REVIEW_SIKLUS_2>`

## Gate 4 — Rilis (P15)

**Status:** Belum siap diserahkan sebagai rilis bertanda tangan; bukti perangkat, keystore, dan profiling belum tersedia.

**Video Demo:** `<TEMPELKAN_LINK_VIDEO_UNLISTED_SETELAH_MEREKAM>`

- **Jadi**
  - README menjelaskan setup dari nol, konfigurasi backend, arsitektur, dan keterbatasan yang diketahui.
  - Kunci Supabase dan keystore tidak ditanamkan di source code.
- **Macet**
  - Belum dibuat/dipasang build release bertanda tangan. Belum ada hasil profiling dan pengukuran sebelum/sesudah yang dapat dicatat dengan jujur.
- **Keputusan**
  - Jangan memakai signing debug untuk distribusi. Buat keystore lokal milik pemilik aplikasi, simpan kredensial di luar repository, lalu profil build release di perangkat sasaran sebelum menyatakan aplikasi siap rilis.
- **AI**
  - `<TULIS_SATU_PARAGRAF_REFLEKSI_PENGALAMAN_AI_SEPANJANG_SEMESTER; GANTI_PLACEHOLDER_INI>`
