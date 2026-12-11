# PRD — Jejak Petualangan: Rahasia Pintu Air

**Versi:** 1.0 · 11 Desember 2026  
**Status:** draf untuk review PM; belum mengizinkan pembangunan atau publikasi.  
**Pemilik produk:** PM (pengguna)  
**Dokumen terkait:** [konsep](KONSEP-GAME.md), [timeline](TIMELINE-PM.md), [kebutuhan kickoff](KEBUTUHAN-SEBELUM-MULAI.md), [TSD](TSD.md).

## 1. Ringkasan produk

Game petualangan cerita 2D vertikal berbahasa Indonesia. Pemain mengendalikan Penjelajah, bekerja sama dengan Luma dan Banyu, menyelidiki misteri di sawah, lalu mengalihkan air sebelum desa terendam. Nuansa horor ringan datang dari bayangan, kentongan, dan lorong gelap; ancaman utamanya nyata dan penyelesaiannya dapat dipahami.

**Produk yang dibuat pada fase ini:** satu bab prototipe luring berdurasi sasaran 10–15 menit, diuji di Mac dan minimal satu HP Android. iOS disiapkan sebagai tahap uji berikutnya. Rilis toko aplikasi bukan bagian fase ini.

## 2. Masalah dan nilai bagi pemain

Penonton serial telah mengenal karakter dan misteri, tetapi belum bisa mengambil keputusan atau beraksi bersama mereka. Game memberi pemain kesempatan menemukan petunjuk sendiri, meminta bantuan teman pada saat tepat, dan melihat akibat tindakannya pada lingkungan. Bab pertama harus terasa sebagai petualangan yang dapat dimainkan, bukan rangkaian dialog yang hanya diketuk untuk dilanjutkan.

## 3. Sasaran pemain

- Penonton Jejak Petualangan yang ingin ikut memecahkan misteri.
- Pemain kasual pada ponsel yang nyaman dengan kontrol sentuh sederhana dan sesi pendek.
- Remaja dan keluarga; tidak ada kejutan visual ekstrem atau kekerasan grafis.

## 4. Tujuan dan ukuran keberhasilan

| ID | Tujuan | Cara mengukur pada uji prototipe |
|---|---|---|
| O1 | Tujuan cerita jelas sejak awal | Setidaknya 4 dari 5 penguji dapat menjelaskan bahwa mereka harus menyelamatkan sawah dalam 30 detik awal |
| O2 | Pemain memahami kontrol tanpa pendamping | Setidaknya 4 dari 5 penguji mencapai pondok, memeriksa objek, dan memanggil bantuan dengan petunjuk di dalam game |
| O3 | Teka-teki masuk akal | Setidaknya 4 dari 5 penguji menyelesaikan bab tanpa bantuan pembuat; tombol petunjuk diperbolehkan |
| O4 | Aksi terasa nyata | Tidak ada adegan wajib di mana tangan meleset dari objek, karakter menghadap salah arah, kaki meluncur, atau keadaan objek berubah sebelum kontak |
| O5 | Cerita memancing lanjut | Setelah tamat, penguji dapat menjelaskan hubungan kentongan–kendi–pintu air dan ingin tahu sumber ketukan dari lorong |

Sampel lima orang adalah gerbang uji internal, belum ukuran statistik untuk peluncuran publik.

## 5. Lingkup bab pertama

### Alur area

1. **Pematang sawah:** pemain menemukan jejak sandal dan tanda air yang naik. Tujuan menyelamatkan sawah ditampilkan.
2. **Pondok sawah:** tiga ketukan kentongan memancing penyelidikan. Pemain menemukan bahwa roda air menarik talinya.
3. **Rumpun bambu dan pintu air batu:** pemain membongkar bayangan caping, menemukan kendi serta pesan, lalu menyelesaikan teka-teki pintu air. Latar ini dapat berupa satu area yang bergeser kamera, sehingga total tetap tiga area yang dapat dijelajahi.

**Penyelesaian:** arus dialihkan, sawah tetap terairi, rumah desa aman. Ketukan baru dari lorong menjadi kaitan bab berikutnya. Cerita memperluas Episode 65–68 tanpa mengubah hasil episode tersebut.

### Yang termasuk

- Satu bab lengkap dengan awal, tujuan, konflik, aksi, penyelesaian, dan cuplikan lanjutan.
- Tiga karakter dengan peran berbeda; Penjelajah dikendalikan pemain.
- Tiga area terhubung; perpindahan area mempertahankan keadaan cerita.
- Satu teka-teki utama, sedikitnya dua aksi kerja sama, catatan jejak ringkas.
- Dialog bahasa Indonesia dengan identitas pembicara, subtitle, musik, dan efek suara.
- Satu slot simpan otomatis lokal pada titik aman dan pilihan mulai ulang bab.
- Build uji Android internal; permainan juga dapat dijalankan dari Godot di Mac.

### Yang tidak termasuk

Multiplayer, akun/cloud save, iklan, pembelian dalam aplikasi, toko item, peringkat, peta wilayah besar, pilihan bercabang yang mengubah akhir, rilis Play Store/App Store, dan produksi semua episode sebagai level.

## 6. Pengalaman pemain

1. Layar pembuka menampilkan **Mainkan**, **Lanjutkan** bila simpanan ada, **Pengaturan**, dan kredit kecil “powered by Naltech”.
2. Dalam 30 detik, karakter melihat tanda banjir dan tujuan “Alihkan air sebelum pematang jebol” muncul bersama indikator tinggi air.
3. Pemain mengetuk tanah atau menahan sisi layar untuk berjalan. Ketuk objek untuk mendekat dan melihat aksi yang tersedia.
4. Saat menemui hambatan, pemain menyentuh potret Luma atau Banyu untuk meminta bantuan yang relevan. Rekan berpindah, menghadap benda, menyentuhnya, lalu benda bereaksi.
5. Catatan jejak merangkum petunjuk yang sudah ditemukan tanpa menebak otomatis.
6. Salah langkah memberi respons karakter dan petunjuk bertahap; tidak menghilangkan kemajuan atau membuat pemain terkunci.
7. Setelah pintu air berhasil dibuka, lingkungan berubah dan pemain menerima penutup cerita.

## 7. Persyaratan fungsional

| ID | Prioritas | Persyaratan | Kriteria penerimaan |
|---|---|---|---|
| F01 | Wajib | Kontrol jalan satu tangan | Ketuk area jalan menggerakkan Penjelajah ke titik valid; ia berhenti sebelum batas/objek dan animasi jalan berhenti saat tiba |
| F02 | Wajib | Hotspot objek | Hotspot kentongan, tali, papan, kendi, pesan, tanda bambu, dan pintu air punya area ketuk yang jelas; ketuk memunculkan respons tepat |
| F03 | Wajib | Dialog kontekstual | Nama pembicara dan subtitle tampil serempak; dialog dapat dilanjutkan dan tidak memotong aksi penting |
| F04 | Wajib | Bantuan Luma dan Banyu | Perintah tersedia saat relevan; rekan mendekat ke titik kerja sebelum animasi kontak dimulai |
| F05 | Wajib | Catatan jejak | Petunjuk yang ditemukan tersimpan dan dapat dibuka kembali; petunjuk yang belum ditemukan tidak terbuka |
| F06 | Wajib | Teka-teki pintu air | Hanya urutan sah membuka saluran; gerak tutup kendi, batu, dan air sinkron dengan tindakan; salah langkah aman untuk diulang |
| F07 | Wajib | Indikator air | Tinggi air berubah sesuai bab dan hasil aksi; tidak ada batas waktu yang berjalan saat dialog atau menu terbuka |
| F08 | Wajib | Simpan dan lanjutkan | Game menyimpan area, petunjuk, tahap teka-teki, dan pengaturan setelah titik aman; muat ulang tidak menduplikasi benda/aksi |
| F09 | Wajib | Pengaturan dasar | Volume suara/dialog dan musik/efek terpisah, subtitle selalu dapat diaktifkan; default subtitle menyala |
| F10 | Wajib | Penutup bab | Sawah selamat terlihat, kaitan ke lorong muncul, pemain dapat kembali ke menu atau mengulang bab |
| F11 | Penting | Petunjuk bertahap | Setelah pemain meminta bantuan, petunjuk pertama menunjuk area, berikutnya tindakan; tidak langsung mengungkap semua solusi |
| F12 | Penting | Akses tanpa suara | Semua informasi wajib tersampaikan oleh teks, indikator, atau animasi; efek suara bukan satu-satunya petunjuk |

## 8. Persyaratan kualitas

| ID | Persyaratan | Cara verifikasi |
|---|---|---|
| Q01 | Tampilan potret di perangkat uji tanpa kontrol tertutup notch/gesture | Screenshot layar pembuka, gameplay, dialog, dan teka-teki pada HP target |
| Q02 | Aksi karakter mulus dan terbaca | Review frame berurutan saat berjalan, menoleh, memegang, mendorong, dan melepaskan objek |
| Q03 | Build Android dapat dimainkan luring sampai tamat | Uji dari instalasi bersih, pindah area, simpan, tutup paksa, buka lagi, tamat |
| Q04 | Teks mudah dibaca dan tidak tertutup jari | Uji di HP target pada ukuran teks baku; periksa seluruh subtitle dan tombol penting |
| Q05 | Dialog terdengar jelas di atas musik; tidak ada lonjakan keras | Dengar lewat speaker HP dan earphone; catat bagian yang perlu remix |
| Q06 | Privasi prototipe sederhana | Tidak meminta akun, lokasi, kontak, atau koneksi jaringan; simpanan lokal saja |

Target angka performa akhir, ukuran APK, dan model minimum Android ditetapkan setelah PM memilih perangkat uji. Selama pengembangan, jeda atau patah gerak yang terasa pada perangkat target dianggap bug.

## 9. Kriteria selesai

PRD dianggap terpenuhi ketika F01–F10 dan Q01–Q06 lolos pada build uji Android, tidak ada bug yang mencegah tamat, dan gerbang G1–G6 di `TIMELINE-PM.md` telah ditinjau. F11–F12 tetap diupayakan pada prototipe, tetapi PM dapat memutuskan penyesuaian berdasarkan hasil uji.

## 10. Ketergantungan dan keputusan terbuka

- PM menetapkan tanggal kickoff, kapasitas tim, dan satu HP Android uji.
- PM mengonfirmasi aset karakter, logo, dan suara yang digunakan dalam game; materi dari proyek video tidak dipindah atau diubah tanpa pencatatan sumber.
- Urutan dialog final dan ambang petunjuk diuji dengan pemain, lalu dikunci sebelum rekaman/sintesis suara akhir.
- Keputusan iOS, penerbitan, anggaran rilis, dan fitur bab kedua dilakukan setelah hasil prototipe.

**Titik review PM berikutnya:** setujui PRD ini bersama TSD, kemudian masuk Minggu 1 untuk peta area, alur layar, dan inventaris aset. Tidak ada jadwal produksi video yang diaktifkan oleh dokumen ini.
