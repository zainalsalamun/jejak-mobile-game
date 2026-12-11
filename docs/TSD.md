# TSD — Jejak Petualangan: Rahasia Pintu Air

**Versi:** 1.0 · 11 Desember 2026  
**Status:** rancangan teknis untuk review PM; prototipe tiga area awal sudah diimplementasikan.  
**Acuan produk:** [PRD](PRD.md), [konsep](KONSEP-GAME.md), [timeline](TIMELINE-PM.md).

## 1. Keputusan teknis dan alasannya

| Bagian | Rancangan | Alasan |
|---|---|---|
| Engine | Godot **4.7.2 stable**, edisi standar | Engine 2D gratis, ekspor Android/iOS, alat animasi dan input sentuh tersedia; hindari versi calon rilis untuk prototipe |
| Bahasa | GDScript | Jalur paling sederhana untuk proyek Godot kecil; tidak perlu menambah runtime C# |
| Tampilan | 2D samping, potret 9:16, kamera mengikuti Penjelajah | Mempertahankan siluet serial dan cocok untuk navigasi sentuh satu tangan |
| Target kerja | Mac untuk edit/uji, Android untuk build uji pertama | Perangkat Android ditentukan PM sebelum target performa dikunci |
| Data | Berkas lokal `user://`, tanpa akun/server | Prototipe dapat dimainkan luring dan mudah diuji |
| Sumber visual | Desain serial sebagai acuan; bagian karakter diekspor ulang ke aset game | Render video/komponen Remotion tidak dapat langsung menjadi karakter yang responsif |

Versi Godot dicatat sesuai [arsip rilis resmi](https://godotengine.org/download/archive/4.7.2-stable/). [Dokumentasi Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/animation/2d_skeletons.html) mendukung animasi rangka 2D; keputusan rig per karakter tetap diuji pada satu aksi sebelum dipakai luas.

## 2. Batas sistem

Satu aplikasi lokal berisi tiga area, tiga karakter, satu teka-teki utama, dialog, suara, dan simpanan. Tidak ada backend, login, analitik daring, atau panggilan jaringan. Kode dan aset game berada di `../godot/` dan `../assets/`; proyek video di `../../jejak-animation/` hanya sumber referensi, tidak menjadi dependensi runtime.

```mermaid
flowchart LR
    Input[Sentuh / mouse uji] --> World[Area dan hotspot]
    World --> Flow[Alur bab & status teka-teki]
    Flow --> Actors[Penjelajah, Luma, Banyu]
    Flow --> Dialogue[Dialog & subtitle]
    Flow --> Audio[Musik, suara, efek]
    Flow --> Save[Simpanan lokal]
    Actors --> Feedback[Perubahan pintu, air, dan lingkungan]
    Feedback --> Flow
```

## 3. Struktur proyek yang akan dibuat

```text
jejak-mobile-game/
├── docs/                     # PRD, TSD, konsep, timeline, keputusan
├── assets/
│   ├── characters/           # sumber bagian karakter dan lembar pose
│   ├── backgrounds/          # latar, objek, UI sumber
│   └── audio/                # sumber dialog, musik, efek, daftar lisensi
├── godot/
│   ├── project.godot
│   ├── scenes/
│   │   ├── boot.tscn
│   │   ├── menu.tscn
│   │   ├── chapter_01.tscn
│   │   ├── areas/            # pematang, pondok, bambu/pintu air
│   │   ├── actors/           # penjelajah, luma, banyu
│   │   └── ui/               # dialog, catatan jejak, tombol, pengaturan
│   ├── scripts/
│   │   ├── chapter_state.gd  # kemajuan cerita dan aksi
│   │   ├── interaction.gd    # validasi jarak/arah/kontak
│   │   ├── dialogue.gd
│   │   ├── companion.gd
│   │   └── save_store.gd
│   ├── data/                 # dialog, hotspot, petunjuk
│   └── imported/             # aset runtime yang sudah diproses
├── qa/                       # perangkat, frame, skenario uji
└── builds/                   # APK uji internal
```

Struktur di atas adalah rancangan target. Implementasi awal yang bisa dimainkan sekarang berada di `godot/project.godot`, `godot/scenes/main.tscn`, dan `godot/scripts/main.gd`; pemisahan scene dan komponen pada diagram dilakukan saat bab diperluas.

## 4. Komponen utama

### Area dan navigasi

- Setiap area adalah scene 2D dengan latar berlapis, bidang jalan, batas gerak, hotspot, dan titik masuk/keluar.
- Penjelajah memakai `CharacterBody2D` untuk gerak terkontrol. Karena permainan berbentuk jalur samping, gerak otomatis menuju posisi x yang valid; tidak ada lompatan atau fisika rumit pada prototipe.
- Kamera mengikuti Penjelajah dalam batas area. Saat masuk area baru, `ChapterState` menentukan posisi masuk yang konsisten agar karakter tidak berpindah mendadak.
- Hotspot memakai `Area2D` atau kontrol UI yang dipasang pada objek. Ketukan pada hotspot memiliki prioritas atas perintah berjalan; jika terlalu jauh, Penjelajah mendekat lalu aksi dimulai.

### Alur cerita dan teka-teki

- Satu `ChapterState` menyimpan flag eksplisit: `saw_water_mark`, `inspected_kentongan`, `found_rope`, `understood_wheel`, `found_jug`, `read_message`, `found_stone`, `door_open`.
- Aksi mempunyai prasyarat dan efek. Contoh: `open_stone_door` memerlukan `read_message`, `found_stone`, Banyu di titik tahan, dan Luma di titik dorong.
- Aksi dijalankan sebagai urutan **mendekat → menghadap → menyentuh → benda berubah → reaksi → status disimpan**. Perintah baru dibatasi selama urutan kontak agar tidak terjadi dua aksi sekaligus.
- Nilai tinggi air merupakan keadaan cerita yang berubah pada peristiwa tertentu. Ia tidak terus menghitung mundur selama dialog atau menu terbuka.
- Salah urutan tidak menghapus petunjuk; dialog memberi respons dan tombol petunjuk bertahap.

### Karakter dan animasi

- Penjelajah, Luma, dan Banyu masing-masing punya scene dan state `idle`, `walk`, `turn`, `listen`, `point`, `hold`, `push`, `release`.
- Desain dipisah menjadi kepala, badan, lengan, tangan, kaki, ekspresi, dan titik pegangan. Gunakan `AnimationPlayer`/`AnimationTree`; `Skeleton2D` hanya bila uji rig cutout memberi hasil lebih baik dari pivot bagian sederhana.
- Aksi objek memakai titik kontak bernama pada kedua sisi: `hand_anchor` karakter dan `grip_anchor` objek. Posisi aktor diselaraskan sebelum animasi kontak; perubahan benda baru dimulai setelah kontak tercapai.
- Kaki berpegang pada lantai selama fase tumpu; langkah mengikuti jarak gerak, bukan loop waktu ketika aktor diam.
- Mata dan badan menghadap sasaran saat bersiap, menyentuh, dan menyelesaikan aksi. Pendengar memberi reaksi visual singkat saat karakter lain berbicara.
- Desain Penjaga hanya muncul sebagai unsur cerita jika bab mengharuskannya; bab prototipe inti tetap tiga karakter utama.

### Input dan UI

- Satu lapisan input menerjemahkan ketuk, tahan, dan lepaskan menjadi perintah permainan yang sama pada mouse uji dan layar sentuh.
- Tindakan utama muncul sebagai tombol besar dengan kata kerja. Potret Luma/Banyu hanya aktif ketika aksi bantuan tersedia.
- Semua tombol ditempatkan dalam area aman layar dan diuji pada HP yang dipilih PM; ukuran final tidak dikunci sebelum perangkat diketahui.
- Dialog menampilkan nama pembicara, subtitle, dan indikator lanjut. Catatan jejak menampilkan petunjuk yang benar-benar telah ditemukan.
- Tombol pause menghentikan gerak, audio terkait, dan perubahan tinggi air; pemain dapat melanjutkan, mengubah volume, atau kembali ke menu.

### Audio

- Bus terpisah: `Voice`, `Music`, `SFX`. Musik diturunkan saat dialog agar ucapan mudah dipahami.
- Suara Penjelajah mengikuti identitas Zainal setelah penggunaan rekaman untuk game dikonfirmasi PM. Luma dan Banyu memiliki identitas suara berbeda.
- Setiap baris dialog memiliki teks, pembicara, dan berkas audio opsional. Tanpa suara, subtitle dan aksi visual tetap menyampaikan petunjuk wajib.
- Berkas audio game disimpan lokal. Tidak ada streaming saat bermain.

### Simpanan

- Satu slot `user://save_v1.json` berisi `schema_version`, `chapter_id`, `area_id`, `spawn_id`, flag cerita, tahap teka-teki, dan pengaturan audio/subtitle. Tidak menyimpan data pribadi.
- Simpan setelah perpindahan area dan setelah aksi penting selesai. Tulis berkas sementara lebih dulu lalu ganti simpanan aktif setelah tulisan berhasil; muat hanya schema yang dikenal.
- Jika simpanan rusak, tampilkan pilihan mulai ulang; jangan masuk ke adegan dengan keadaan setengah terbuka.

## 5. Contoh data, bukan implementasi akhir

```json
{
  "id": "kentongan_tali",
  "area": "pondok",
  "requires": ["inspected_kentongan"],
  "actor": "Penjelajah",
  "action": "Periksa",
  "sets": ["found_rope"],
  "dialogue": "dlg_rope_found"
}
```

ID konten stabil memudahkan dialog, simpanan, dan QA. Perubahan nama tampilan tidak mengubah ID yang tersimpan.

## 6. Alur peristiwa pintu air

1. Ketuk batu: hotspot memeriksa jarak dan flag `read_message`.
2. Penjelajah mendekat; Luma dan Banyu bergerak ke titik bantuan masing-masing.
3. Ketiganya menghadap sasaran; tangan Banyu memegang kendi, Luma menyentuh batu, Penjelajah mencapai tutup kendi.
4. Pemain menekan **Putar**; roda/tutup berputar, batu bergeser, lalu air berpindah saluran.
5. Dialog dan animasi reaksi dimainkan; `door_open` disimpan setelah aksi selesai.
6. Bila animasi terhenti karena pause atau aplikasi ditutup, pemuatan kembali memakai checkpoint sebelum atau sesudah aksi, tidak keadaan setengah jalan.

Urutan ini memetakan F04, F06, F08, Q02, dan Q03 pada PRD.

### Jejak kebutuhan PRD ke komponen

| ID PRD | Komponen utama | Bukti uji |
|---|---|---|
| F01–F02 | Input, `CharacterBody2D`, hotspot area | Ketuk jalan/objek pada Mac dan Android |
| F03, F09, F12 | Dialog, subtitle, UI pengaturan, bus audio | Uji dengan suara menyala dan mute |
| F04, F06 | `Companion`, `Interaction`, `ChapterState` | Rangkaian frame aksi pintu air dan skenario salah urutan |
| F05, F11 | Catatan jejak dan pengelola petunjuk | Petunjuk terkunci/terbuka sesuai flag |
| F07 | `ChapterState` dan indikator air | Periksa pause dan perubahan pada peristiwa cerita |
| F08 | `SaveStore` | Tutup paksa dan lanjutkan dari titik aman |
| F10 | Adegan penutup dan status selesai | Tonton penutup sesudah pintu air terbuka |

## 7. Pipeline aset dari serial

1. Inventaris bagian karakter dan sumber visual pada `../../jejak-animation/`; salin yang dibutuhkan ke `assets/` sambil mencatat asal dan izin penggunaan.
2. Ekspor bagian tubuh dan objek interaktif menjadi PNG transparan pada resolusi sesuai kebutuhan layar. SVG sederhana boleh dicoba, tetapi hasil impor diperiksa karena dukungan elemen SVG dapat terbatas. [Panduan impor Godot](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_images.html).
3. Pasang pivot dan titik kontak pada scene karakter Godot. Uji 8–12 detik animasi interaksi sebelum memperbanyak pose.
4. Simpan berkas sumber resolusi tinggi di `assets/`, berkas runtime yang dioptimalkan di `godot/imported/`; jangan memasukkan MP4 episode sebagai sprite game.
5. Catat lisensi musik, font, dan logo yang benar-benar masuk build. “powered by Naltech” ditempatkan di pembuka/kredit, tidak menutupi UI.

## 8. Build dan perangkat

- **Mac:** buka `godot/project.godot` dalam Godot lalu jalankan proyek untuk uji cepat. Editor lokal tersedia di `tools/Godot.app`.
- **Android:** siapkan export template, OpenJDK/Android SDK sesuai [panduan resmi Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html), lalu hasilkan APK debug untuk perangkat internal. Aktifkan USB debugging hanya pada perangkat uji.
- **iOS:** setelah Android lolos gerbang uji dan PM menyediakan iPhone, ekspor proyek lewat Godot dan build di Xcode pada Mac sesuai [panduan resmi](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html). Tidak termasuk rilis App Store fase ini.
- **Penamaan build:** `jejak-petualangan-prototype-ch01-v<versi>-android-debug.apk`; catat versi, tanggal, perangkat, dan daftar perubahan di `qa/`.

## 9. Verifikasi dan gerbang teknis

| Tahap | Pemeriksaan | Bukti di `qa/` |
|---|---|---|
| Peta/scene | Semua pintu masuk/keluar dan hotspot dapat dicapai | Peta area, daftar hotspot |
| Kontrol | Ketuk tanah, ketuk objek, tahan/lepas, pause, dan resume tidak bertabrakan | Rekaman uji Mac + HP |
| Animasi | Sampel frame sebelum, saat, sesudah kontak pada tiap aksi utama; tidak ada arah salah atau tumpang tindih yang mengganggu | Contact sheet dan catatan perbaikan |
| Cerita | Flag prasyarat menolak aksi prematur dan tetap benar setelah simpan/muat | Daftar skenario lulus/gagal |
| Audio/UI | Subtitle cocok dengan ucapan; mute masih memungkinkan menyelesaikan teka-teki | Video uji tanpa suara dan dengan suara |
| Android | Instal bersih → tamat → tutup paksa → lanjutkan → tamat | Model perangkat, versi OS, hasil uji |

Otomasi pengujian dipakai untuk aturan status dan simpanan yang rawan regresi. Penilaian gerak, keterbacaan, serta rasa kontrol tetap dilakukan di perangkat sungguhan. Kinerja akhir ditetapkan terhadap HP target pilihan PM.

## 10. Ketergantungan, risiko, dan keputusan terbuka

- Godot 4.7.2 stable sudah tersedia lokal di `tools/Godot.app`. Export template Android belum disiapkan.
- Model Android uji belum disebutkan; target resolusi tekstur, ukuran tombol final, dan ambang performa menunggu perangkat tersebut.
- Hak pemakaian desain, logo, rekaman suara, font, dan musik untuk game dikonfirmasi sebelum aset masuk build uji yang dibagikan.
- Keputusan membuat rig cutout dengan pivot sederhana atau `Skeleton2D` diambil setelah satu aksi kerja sama diuji. Jangan mengunci seluruh pipeline pada rig yang belum terbukti.
- Konten bab dibatasi oleh PRD. Perubahan fitur dicatat bersama dampak pada timeline oleh PM.

**Langkah sesudah review dokumen:** kunci PRD dan rancangan teknis, lalu buat peta tiga area dan inventaris aset pada Minggu 1. TSD ini tidak mengaktifkan jadwal produksi video.
