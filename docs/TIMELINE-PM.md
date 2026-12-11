# Timeline PM — prototipe Jejak Petualangan

**Versi:** 1.0 · 11 Desember 2026  
**Tujuan:** satu bab game mobile 2D yang dapat dimainkan dan diuji, bukan rilis toko aplikasi.  
**Estimasi:** 6 minggu kerja setelah kebutuhan pada `KEBUTUHAN-SEBELUM-MULAI.md` terpenuhi. Ini estimasi perencanaan, bukan jadwal otomatis. Tanggal mulai, kapasitas tim, dan hari libur ditetapkan PM sebelum kickoff.  
**Asumsi kapasitas:** satu pengembang utama yang juga mengintegrasikan animasi, dukungan aset/audio dari materi serial, dan PM sebagai penentu keputusan. Jika aset karakter harus digambar ulang dari awal, estimasi perlu ditambah.

| Tahap | Fokus kerja | Hasil yang bisa direview | Keputusan PM agar lanjut |
|---|---|---|---|
| **Minggu 1 — praproduksi** | Kunci tujuan bab, peta tiga area, daftar objek interaktif, alur teka-teki, dan rancangan layar sentuh; siapkan proyek Godot | Peta area, alur layar, daftar aset, proyek Godot terbuka di Mac | Setujui alur cerita, cakupan satu bab, dan kontrol utama |
| **Minggu 2 — gerak dasar** | Penjelajah berjalan dan berhenti, kamera, perpindahan area, ketuk objek, dialog dasar | Build Mac: pemain bisa bergerak dari pematang ke pondok dan memeriksa kentongan | Kontrol mudah dipahami tanpa instruksi lisan |
| **Minggu 3 — karakter dan kerja sama** | Rig dan siklus jalan Penjelajah, Luma, Banyu; arah pandang, reaksi pendengar, kontak tangan dengan benda | Satu adegan kerja sama yang benar-benar bisa dimainkan | Gerak tidak kaku; tangan menyentuh sasaran dan akibatnya terlihat |
| **Minggu 4 — bab lengkap** | Rumpun bambu, kendi, pesan penjaga, pintu air batu, logika teka-teki, petunjuk saat pemain buntu | Bab dapat dimainkan dari awal hingga akhir tanpa pengisi sementara pada aksi utama | Tujuan dan solusi cerita masuk akal; durasi mendekati 10–15 menit |
| **Minggu 5 — suara dan perangkat** | Dialog Indonesia, subtitle, musik/efek, simpan lokal, ukuran tombol, ekspor dan uji Android | APK uji internal; catatan performa dan masalah layar sentuh | Suara jelas, teks terbaca, dan permainan stabil di HP uji |
| **Minggu 6 — uji pemain dan perbaikan** | Uji minimal lima orang, perbaiki kebingungan, bug, dan animasi yang meleset | Build kandidat prototipe, daftar masalah yang ditutup, ringkasan hasil uji | Terima prototipe atau putuskan satu putaran revisi terarah |

## Gerbang kualitas

- **G1 — rancangan:** pemain tahu tujuan menyelamatkan sawah dalam 30 detik pertama; peta dan teka-teki tidak saling bertentangan.
- **G2 — rasa kontrol:** ketuk atau tahan untuk bergerak terasa responsif pada layar ponsel; sasaran interaksi cukup besar.
- **G3 — animasi:** badan dan mata menghadap sasaran pada fase bersiap, menyentuh, dan menyelesaikan aksi; kaki menapak; karakter tidak saling menumpuk tanpa alasan.
- **G4 — cerita lengkap:** kentongan, kendi, dan pintu air punya hubungan sebab-akibat yang dapat dijelaskan pemain; ada penyelesaian dan satu kaitan ke bab berikutnya.
- **G5 — perangkat:** satu APK uji berjalan sampai tamat di Android target, tanpa kehilangan kemajuan pada titik simpan.
- **G6 — uji pemain:** sedikitnya 4 dari 5 penguji dapat tamat dengan petunjuk di dalam game, tanpa bantuan pembuat.

Jika gerbang belum lolos, selesaikan masalah pada tahap tersebut sebelum memperluas konten. PM mencatat keputusan **lolos / revisi / kurangi lingkup** pada akhir tiap minggu.

## Yang sengaja di luar prototipe

Penerbitan ke Play Store/App Store, akun pemain, multiplayer, iklan, pembelian dalam aplikasi, peta dunia besar, dan semua episode serial. Keputusan tentang fitur tersebut dibuat setelah hasil uji prototipe.

## Risiko yang perlu dipantau PM

| Risiko | Tanda awal | Tindakan |
|---|---|---|
| Rig video tidak siap dipakai interaktif | Bagian tubuh dan titik sendi tidak terpisah | Buat rig game khusus dari desain karakter; jangan masukkan video jadi karakter permainan |
| Animasi kontak terlihat salah | Tangan meleset dari pintu, kendi, atau teman | Review rangkaian frame bersambung sebelum menambah adegan lain |
| Cerita terlalu banyak dialog | Penguji menunggu alih-alih bermain | Pindahkan petunjuk ke objek, aksi, dan reaksi karakter |
| Performa HP rendah | Gerak tersendat atau audio terlambat | Uji Android sejak minggu 2, kurangi lapisan/ukuran tekstur bila perlu |
| Lingkup melebar | Area atau fitur baru masuk sebelum bab pertama tamat | Masukkan ide ke daftar setelah prototipe; PM hanya menyetujui perubahan setelah dampak waktu jelas |

## Laporan mingguan untuk PM

Satu ringkasan setiap akhir minggu: **selesai**, **sedang dikerjakan**, **hambatan**, **video/gambar uji**, **keputusan yang diminta**, dan **perkiraan perubahan timeline**. Tidak ada jadwal laporan otomatis yang diaktifkan oleh dokumen ini.
