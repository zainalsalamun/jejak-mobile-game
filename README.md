# Jejak Petualangan — game mobile

## Selamatkan Cempe · V4

Scene utama Godot kini `godot/cempe/game.tscn` dalam orientasi lanskap 1280 × 720. Jalankan dengan F5. Berkas uji Android ada di `builds/jejak-cempe-v4.apk`. Untuk ekspor ulang gunakan preset Android dengan jalur keluaran tersebut.

Tahan kanan hingga mendekati ujung tebing, lalu tekan lompat. Ketuk lompat lagi dari masing-masing batu. Tombol aksi menyalakan petunjuk Luma dan mengelus Cempe saat sudah dekat. Setelah penyelamatan, ketuk Ulang. Pada keyboard gunakan A/D atau panah, Spasi, E, P dan R.

Pose V4 disimpan dalam atlas transparan. Logika di game.gd mengatur posisi, arah, kontak pijakan, fase animasi dan kamera sesuai input. Uji tiga pendaratan, interaksi, dan pemulihan setelah jatuh dengan Godot --headless --path godot --script res://qa/cempe_test.gd.

Folder induk untuk semua dokumen, aset kerja, kode Godot, hasil uji, dan build game. Proyek game terpisah dari pipeline video di `../jejak-animation`.

## Isi folder

| Lokasi | Fungsi |
|---|---|
| `docs/KONSEP-GAME.md` | Konsep cerita dan pengalaman bermain |
| `docs/PRD.md` | Kebutuhan produk dan kriteria penerimaan pemain |
| `docs/TSD.md` | Rancangan teknis Godot, aset, status game, dan QA |
| `docs/PETA-AREA-DAN-ALUR-LAYAR.md` | Draf G1: peta tiga area, alur pemain, layar, dan titik review PM |
| `docs/TIMELINE-PM.md` | Tahap kerja, estimasi, hasil, dan titik keputusan PM |
| `docs/KEBUTUHAN-SEBELUM-MULAI.md` | Masukan dan perangkat yang diperlukan sebelum pembangunan prototipe |
| `docs/KEPUTUSAN.md` | Keputusan yang sudah diambil dan yang masih terbuka |
| `assets/characters/` | Bagian karakter, rig, pose, dan ekspresi yang siap dipakai game |
| `assets/backgrounds/` | Latar, objek interaktif, dan elemen UI |
| `assets/audio/` | Dialog, musik, dan efek suara yang dipakai game |
| `godot/` | Proyek Godot dan kode permainan |
| `qa/` | Catatan uji perangkat dan umpan balik pemain |
| `builds/` | APK dan build uji; jangan simpan rilis publik di sini sebelum diperiksa |

**Catatan prototipe awal:** konsep, PRD, TSD, timeline, dan draf peta G1 tersedia. Prototipe tiga area sudah dapat dijalankan di Godot pada Mac. APK debug Android tersedia secara lokal di `builds/jejak-ch01-debug.apk`. Uji emulator Pixel 7a API 35 berhasil dari tanda air hingga masuk pondok. Produksi video harian sedang dijeda sesuai permintaan PM.

## Menjalankan prototipe di Mac

1. Buka Godot **4.7.2 stable**. Pada Mac kerja ini, aplikasi ada di `tools/Godot.app`. Folder `tools/` tidak ikut di GitHub; jika mengunduh proyek dari GitHub, pasang Godot dari [situs resminya](https://godotengine.org/download/archive/4.7.2-stable/).
2. Pilih **Import**, lalu pilih `godot/project.godot`.
3. Tekan **F6** untuk menjalankan scene yang terbuka, atau **F5** untuk menjalankan proyek.

Untuk prototipe lama, buka `scenes/main.tscn` secara terpisah. Mulai di **Pematang Sawah**: ketuk tiang bergaris merah, lalu panah kanan untuk masuk pondok. Ketuk tanah untuk berjalan; di pondok, ketuk kentongan, tekan **Banyu**, lalu ketuk papan lantai dan roda di bawahnya. Panah kanan membawa pemain ke **Rumpun Bambu**. Di sana, ketuk caping, panggil **Luma** untuk menyorot, periksa papan, panggil **Banyu**, baca kendi, lalu ketuk pintu air dua kali. Panah kiri kembali ke area sebelumnya. Tombol **Petunjuk** memberi petunjuk sesuai progres dan **Ulangi** mengatur ulang percobaan. Area serta progres teka-teki tersimpan secara lokal.

Ini prototipe alur dan kontrol tiga area. Langkah karakter mengikuti jarak tempuh, arah hadap berubah sesuai gerak, dan rekan mencapai titik aksi sebelum objek berubah. Gambar karakter serta lingkungan masih bentuk vektor sementara; dialog bersuara, rig karakter final, dan uji HP Android fisik masuk tahap berikutnya. Cuplikan tampilan dan kontak ada di `qa/screenshot-*.png`.

Hasil uji dan batasan saat ini tercatat di `qa/PROTOTYPE-CH01.md`.

## Sasaran versi pertama

Satu bab 2D vertikal sekitar 10–15 menit, tiga area terhubung, Penjelajah sebagai tokoh pemain, bantuan Luma dan Banyu, satu teka-teki utama, dialog Indonesia, dan akhir yang membuka bab berikutnya. Target uji pertama adalah Android; proyek tetap disiapkan agar dapat diuji di Mac dan kemudian iOS.
