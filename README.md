# MiniStok

MiniStok adalah aplikasi Flutter sederhana untuk membantu minimarket kecil mencatat inventaris. Aplikasi menyediakan ringkasan stok, pencarian dan filter barang, detail serta riwayat mutasi, form tambah/edit, peringatan stok minimum/kadaluarsa, autentikasi, penyimpanan lokal, dan sinkronisasi REST.

## Fitur

- Ringkasan total SKU, unit, stok menipis/habis, dan nilai modal.
- Inventaris yang dapat dicari dan difilter; tampilan menyesuaikan ponsel potret, landscape, dan tablet.
- Detail produk, harga/margin, pemasok, tanggal kadaluarsa, dan mutasi stok masuk/keluar.
- Data inventaris serta antrean perubahan disimpan lokal agar tetap tersedia saat offline.
- Daftar/masuk melalui Supabase Auth REST; access token disimpan dengan `flutter_secure_storage`.
- Perubahan produk dikirim melalui Supabase REST dan dapat dicoba lagi melalui tombol sinkronisasi.
- Foto produk dapat dipilih dari galeri. Ekspor inventaris dapat dibagikan sebagai berkas JSON.

## Menjalankan dari awal

1. Pasang Flutter SDK yang memenuhi versi di `pubspec.yaml`, Android Studio/Android SDK, dan siapkan emulator atau perangkat Android.
2. Buat proyek Supabase. Di SQL Editor, jalankan skema berikut:

   ```sql
   create table public.products (
     id text primary key,
     user_id uuid not null references auth.users(id) on delete cascade,
     sku text not null,
     name text not null,
     category text not null,
     unit text not null,
     stock integer not null check (stock >= 0),
     min_stock integer not null check (min_stock >= 0),
     buy_price integer not null check (buy_price >= 0),
     sell_price integer not null check (sell_price >= 0),
     supplier text not null default '',
     expiry_date date
   );

   alter table public.products enable row level security;
   create policy "Users manage their own products"
     on public.products for all to authenticated
     using (auth.uid() = user_id)
     with check (auth.uid() = user_id);
   grant select, insert, update, delete on public.products to authenticated;
   ```

3. Project URL dari anon key yang diberikan adalah `https://emvqjhmykrvzdpttezmg.supabase.co`. Masukkan URL dan anon/publishable key saat menjalankan aplikasi. Jangan pernah memakai `service_role` key di aplikasi atau menyimpan key di source control:

   ```powershell
   flutter pub get
   flutter run --dart-define=SUPABASE_URL=https://emvqjhmykrvzdpttezmg.supabase.co --dart-define=SUPABASE_ANON_KEY=PASTE_PUBLIC_ANON_KEY_HERE
   ```

   Ganti `PASTE_PUBLIC_ANON_KEY_HERE` dengan anon/publishable key yang Anda berikan. Key hanya diteruskan ke proses build lokal dan tidak dimasukkan ke file proyek.

4. Daftar akun dari aplikasi, konfirmasi email bila diwajibkan konfigurasi Supabase, lalu masuk. Produk contoh lokal akan diunggah saat akun baru belum memiliki data.

Untuk memeriksa kode dan menjalankan test:

```powershell
flutter analyze
flutter test
```

## Arsitektur singkat

- `lib/models/product.dart`: model produk/mutasi, status stok, dan serialisasi.
- `lib/data/inventory_store.dart`: state terpusat, cache lokal, antrean offline, aturan mutasi, dan sinkronisasi.
- `lib/data/ministok_backend.dart`: request HTTP langsung ke Supabase Auth dan REST; membedakan jaringan, sesi kedaluwarsa, dan penolakan server.
- `lib/data/session_storage.dart`: penyimpanan token yang aman.
- `lib/screens/`: autentikasi, ringkasan, inventaris, detail/form, serta riwayat.
- `lib/utils/device_actions.dart`: ekspor berkas melalui dialog berbagi perangkat.

Produk dan antrean mutasi disimpan dengan `shared_preferences`; token tidak disimpan bersama data tersebut. Saat online, data dimuat dari REST. Saat offline, cache tetap dapat dibuka dan perubahan produk disimpan dalam antrean lokal untuk dicoba ulang ketika sinkronisasi dilakukan.

## Keterbatasan yang diketahui

- Sinkronisasi berjalan saat aplikasi dibuka/akun masuk, setelah perubahan, atau ketika tombol sinkronisasi ditekan; belum ada sinkronisasi latar belakang.
- REST server menyimpan entitas produk. Riwayat mutasi dan foto produk saat ini hanya berada di perangkat, sehingga belum dibagi antarperangkat.
- Token kedaluwarsa meminta pengguna masuk lagi; refresh token otomatis belum dibuat.
- Fitur galeri dan berbagi bergantung pada dukungan platform dan izin sistem. Uji penolakan izin pada perangkat nyata sebelum rilis.
- Build rilis bertanda tangan memerlukan keystore milik pemilik aplikasi. Keystore belum disertakan dan tidak boleh dimasukkan ke repository.
- Pengukuran profiling dan angka sebelum/sesudah, pemasangan di perangkat bersih, serta video/tag penyerahan harus dilakukan dan dicatat oleh pemilik proyek; belum diklaim selesai.

Untuk menyiapkan signing Android setelah membuat keystore milik sendiri:

```powershell
keytool -genkey -v -keystore android\app\ministok-upload-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ministok
```

Buat `android\key.properties` secara lokal (jangan commit), dengan `storeFile=ministok-upload-key.jks`, `storePassword`, `keyAlias=ministok`, dan `keyPassword`. Setelah memeriksa nilai dan keystore, build dengan `flutter build appbundle --release` serta `--dart-define` backend yang sama. Gradle menolak task release jika properti signing atau berkas keystore tidak tersedia.
