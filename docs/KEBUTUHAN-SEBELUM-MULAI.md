# Kebutuhan sebelum pembangunan prototipe

Dokumen ini memisahkan hal yang sudah jelas dari masukan yang perlu PM tetapkan. Kita bisa menyiapkan peta dan daftar aset sambil keputusan terbuka diselesaikan. **Belum ada kewajiban membeli layanan atau memublikasikan game.**

## Sudah ditetapkan dari percakapan

- **Bentuk:** game mobile petualangan cerita 2D, layar vertikal, bahasa Indonesia.
- **Bab pertama:** Pondok Sawah Tua; tujuan menyelamatkan sawah dengan bantuan Luma dan Banyu.
- **Engine yang direkomendasikan dan disepakati untuk rencana:** Godot dengan GDScript; uji di Mac, kemudian Android, lalu iOS.
- **Identitas karakter:** Penjelajah bertopi hijau dan tas oranye, Luma bernuansa pirus, Banyu berkalung/syal merah.
- **Suara:** identitas suara Zainal untuk Penjelajah pada serial; penggunaan ulang untuk game perlu diputuskan bersama materi dialog final.
- **Produksi video harian:** dijeda sampai ada perintah baru; jadwal game ini tidak mengaktifkannya.

## Keputusan yang diperlukan sebelum kickoff

| Prioritas | Kebutuhan | Usulan awal agar pekerjaan bisa direncanakan |
|---|---|---|
| **Wajib** | Tentukan satu HP Android untuk uji: model dan versi Android | Gunakan HP yang sudah tersedia; catat ukuran layar dan performanya |
| **Wajib** | Tetapkan pemilik keputusan akhir untuk cerita, visual, dan kelulusan tiap tahap | PM memberi satu keputusan terkonsolidasi per gerbang kualitas |
| **Wajib** | Sepakati batas prototipe: satu bab, tiga area, satu teka-teki utama | Gunakan lingkup pada konsep game; perubahan masuk daftar setelah prototipe |
| **Wajib** | Konfirmasi penggunaan desain, logo Naltech, dan rekaman suara yang sudah ada untuk prototipe game | Simpan salinan aset yang digunakan di folder proyek ini; catat sumber dan izin |
| **Wajib** | Tentukan tanggal kickoff dan kapasitas kerja mingguan | Timeline enam minggu dimulai setelah persiapan selesai |
| **Sebelum uji iOS** | Ketersediaan iPhone serta Xcode pada Mac | Uji iOS sesudah APK Android memenuhi gerbang kualitas |

## Persiapan teknis

1. Pasang **Godot versi stabil** dan export template yang sesuai. Saat diperiksa pada 11 Desember 2026, Godot belum ditemukan di PATH maupun `/Applications/Godot.app` pada Mac ini.
2. Buat proyek Godot di `godot/` dengan ukuran layar rancangan vertikal dan orientasi potret.
3. Siapkan Android SDK/alat build saat memasuki uji perangkat. Belum perlu untuk menggambar peta atau membuat prototipe yang berjalan di Mac.
4. Inventaris desain karakter dan latar dari serial. Salin hanya aset yang akan dipakai ke `assets/`; pertahankan berkas sumber serial di proyek animasi.
5. Pisahkan karakter menjadi bagian animasi yang dapat digerakkan: kepala, badan, lengan, tangan, kaki, ekspresi, serta titik pegangan benda.
6. Siapkan daftar dialog dan cue musik/efek yang diperlukan untuk satu bab; subtitle harus tetap dapat dibaca tanpa suara.

## Kriteria siap masuk Minggu 1

- PM menetapkan lingkup satu bab dan tanggal kickoff.
- Ada satu perangkat Android uji yang disebutkan secara spesifik.
- Aset yang boleh dipakai untuk prototipe telah diidentifikasi.
- Godot terpasang dan proyek kosong dapat dibuka di Mac.

**Langkah kerja berikutnya setelah daftar ini siap:** gambar peta tiga area dan prototipe kontrol sentuh satu area. Kita tidak perlu menunggu keputusan iOS atau penerbitan toko aplikasi untuk memulai.
