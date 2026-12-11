# Toko Sepatu - Proyek UTS Pemrograman IV

## Cara memasang (sesuai soal)

Ganti `<nama>` (nama depan, huruf kecil) dan `<npm>`. Contoh: budi + 2224510089.

```bash
mkdir "Project UTS dan UAS"
cd "Project UTS dan UAS"
flutter create --org com.<nama><npm> --project-name toko_sepatu toko_sepatu
cd toko_sepatu
```

Lalu salin isi folder ini ke proyek tersebut (timpa `lib/` dan `test/`):

- `lib/`  -> `toko_sepatu/lib/`
- `test/widget_test.dart` -> `toko_sepatu/test/widget_test.dart`

Jalankan:

```bash
flutter pub get
flutter run
```

Package name hasilnya otomatis: `com.<nama><npm>.toko_sepatu`
(cek di `android/app/build.gradle` atau `build.gradle.kts` -> `applicationId`).

Jika nama proyek diganti, ubah juga import `package:toko_sepatu/main.dart` di `test/widget_test.dart`.

## Akun demo
- Email: `demo@tokosepatu.com`
- Password: `123456`
