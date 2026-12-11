# Hasil uji prototipe bab 1

**Tanggal:** 11 Desember 2026  
**Engine:** Godot 4.7.2 stable, macOS Apple M2  
**Cakupan:** tiga area dan alur teka-teki dari tanda air sampai pintu air terbuka.

## Sudah diperiksa

- Proyek Godot dimuat tanpa galat parser.
- Input sentuh untuk tanda air, perpindahan Pematang → Pondok → Bambu, serta tindakan pada objek.
- Urutan kentongan → bantuan Banyu → papan → roda air.
- Urutan caping → bantuan Luma → papan → bantuan Banyu → kendi → batu → pintu air.
- Aksi prematur pada papan bambu tidak membuka tahap berikutnya.
- Simpanan versi 3 memulihkan area dan status pintu air setelah scene dimuat ulang; tombol Ulangi mengembalikan bab ke awal.
- Tiga tangkapan layar potret dibuat dengan renderer Godot Mac: `screenshot-pematang.png`, `screenshot-pondok.png`, dan `screenshot-bambu.png`.

Perintah uji dari folder kerja utama:

```sh
rtk proxy work/jejak-mobile-game/tools/Godot.app/Contents/MacOS/Godot --headless --path work/jejak-mobile-game/godot --script res://qa/smoke.gd
```

## Masih perlu uji berikutnya

- Rasa kontrol pada layar sentuh Android sungguhan dan berbagai ukuran layar.
- Pergerakan serta kontak karakter dalam kualitas final; gambar vektor saat ini hanya placeholder prototipe.
- Dialog bersuara, musik, efek, dan pengaturan audio.
- Keterbacaan seluruh teks dan tombol pada perangkat target.
- Ekspor APK, uji tutup paksa, dan uji lima pemain sesuai timeline PM.
