# EWS Banjir

Aplikasi Flutter untuk memantau peringatan dini banjir.

## Menjalankan aplikasi

1. Pasang Flutter SDK yang memenuhi batas versi pada `pubspec.yaml` dan
   pastikan perintah `flutter` tersedia di PATH.
2. Dari folder project, jalankan:

   ```shell
   flutter pub get
   flutter run
   ```

3. Jalankan pengujian dengan:

   ```shell
   flutter test
   ```

## Fitur saat ini

- Tab Notifikasi menyediakan contoh riwayat dan interaksi tandai-dibaca.
- Nomor BPBD serta Ketua RT 19/20 dapat diatur di Pengaturan > Kontak Darurat.
  Nomor disimpan di perangkat dan dapat dibuka melalui aplikasi telepon.
- Notifikasi yang ditampilkan masih data contoh. Integrasi dengan sumber sensor
  dan layanan pengiriman notifikasi belum tersedia.
