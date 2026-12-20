# Batik Kita

Aplikasi Flutter hasil implementasi desain Figma **"UI/UX tentang UMKM Batik"** untuk Piala Dekan Vol. 5, Fakultas Ilmu Komputer Universitas Bhayangkara Jakarta Raya.

Tim: **Faisal Zakiy** (202410715151) dan **M. Rifki Herlan Saputra** (202410715122).

- 📱 **APK Android**: [Releases → BatikKita.apk](../../releases/latest)
- 🌐 **Versi web** (iPhone, laptop, HP lain): https://zakiyy9.github.io/batikkita-app/
  Di iPhone buka lewat Safari → Bagikan → *Tambah ke Layar Utama* supaya tampil seperti aplikasi.

## Fitur

**Pembeli**
- Beranda, belanja per kategori, pencarian, produk sekitar
- Detail produk dengan pilihan ukuran S/M/L/XL untuk pakaian (stok per ukuran)
- Keranjang, checkout, pembayaran QRIS / VA / COD
- Lacak paket, terima pesanan, beri ulasan
- Chat toko, favorit, alamat, notifikasi

**Penjual (UMKM)**
- Dasbor dengan omzet hari ini, pesanan perlu dikemas, stok menipis
- Kelola produk, termasuk stok per ukuran untuk pakaian
- Kasir dengan pembayaran tunai (hitung kembalian) dan QRIS, lalu struk
- Laporan omzet, catat keuangan, laba rugi
- Promo, kemitraan UMKM, profil toko, pesan pembeli

**Umum**
- **Mode terang & mode gelap** (Akun → Tampilan: Terang / Gelap / Ikuti HP)
- Belajar & komunitas: artikel, pelatihan, info KUR, forum

## Dua mode data

| Mode | Kapan aktif | Data |
|---|---|---|
| **Mode demo** | Secret Supabase belum diisi | Disimpan di perangkat (contoh data sudah tersedia) |
| **Supabase** | Secret `SUPABASE_URL` dan `SUPABASE_ANON_KEY` diisi | Online, semua perangkat berbagi data yang sama |

Akun demo (mode demo saja), kata sandi `batik123`:
- `zaki@batikkita.id`: penjual, pemilik **Butik Zaki**
- `rifki@batikkita.id`: pembeli

## Menyambungkan Supabase (sekali saja)

1. Buat proyek baru di https://supabase.com (gratis).
2. Buka **SQL Editor** → *New query* → tempel isi `supabase/schema.sql` → **Run**.
3. Buat query baru lagi → tempel isi `supabase/seed.sql` → **Run** (contoh toko, produk, ulasan, forum).
4. **Authentication → Sign In / Providers → Email**: matikan **Confirm email** supaya akun langsung bisa dipakai setelah daftar.
5. **Project Settings → API**: salin **Project URL** dan **anon public key**.
   ⚠️ Jangan pernah memakai `service_role` key di aplikasi.
6. Di GitHub repo ini: **Settings → Secrets and variables → Actions → New repository secret**:
   - `SUPABASE_URL` = Project URL
   - `SUPABASE_ANON_KEY` = anon public key
7. Buka tab **Actions** → *Build APK & Web* → **Run workflow**. APK dan web baru otomatis tersambung ke Supabase.

**Mengambil alih toko Butik Zaki:** daftar di aplikasi sebagai **penjual** dengan nama toko persis `Butik Zaki`. Toko contoh dan semua produknya otomatis jadi milik akun itu. Cara yang sama berlaku untuk `Batik Lasem Lestari` dan `Rumah Batik Madura`.

## Mengaktifkan link web (sekali saja)

**Settings → Pages → Build and deployment → Source: Deploy from a branch → Branch: `gh-pages` / `(root)` → Save**. Setelah itu setiap push ke `main` memperbarui web dan APK secara otomatis.

## Menjalankan di komputer

```bash
flutter pub get
flutter run                       # mode demo
flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
flutter build apk --release       # APK di build/app/outputs/flutter-apk/
flutter build web --release
```

## Struktur

```
lib/
  main.dart              aplikasi, tema, pemilihan backend
  theme/app_theme.dart   token warna terang & gelap
  data/                  model, AppState (logika), backend lokal & Supabase (REST)
  screens/               layar pembeli, penjual, akun, belajar
  widgets/common.dart    komponen bersama
supabase/                schema.sql (tabel + RLS) dan seed.sql
assets/                  foto dari desain Figma, font Anton & Montserrat (OFL)
```
