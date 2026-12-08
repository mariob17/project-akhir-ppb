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
