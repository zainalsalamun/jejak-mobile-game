# G1 — Peta area dan alur layar bab pertama

**Versi:** 0.1 · 11 Desember 2026  
**Status:** draf untuk review PM; bukan peta art final atau level yang sudah dapat dimainkan.  
**Acuan:** [PRD](PRD.md), [TSD](TSD.md), [konsep](KONSEP-GAME.md).

## Tujuan bab dalam satu kalimat

Penjelajah, Luma, dan Banyu harus menemukan cara membuka saluran cadangan sebelum air merusak pematang dan menggenangi sawah desa.

## Peta tiga area

```mermaid
flowchart LR
    A[1. Pematang Sawah<br/>jejak sandal · tanda air] --> B[2. Pondok Sawah Tua<br/>kentongan · tali · roda air]
    B --> C[3. Rumpun Bambu & Pintu Air Batu<br/>bayangan caping · kendi · pesan · gerbang]
    C --> D[Penutup<br/>air dialihkan · sawah aman · ketukan dari lorong]
    B --> A
    C --> B
```

Perpindahan antarlokasi dapat dibalik sampai pintu air terbuka. Pemain tidak kehilangan petunjuk saat kembali. Satu bab berisi tiga scene area; rumpun bambu dan pintu air adalah dua bagian dalam area ketiga dengan kamera yang bergeser, bukan level tambahan.

| Area | Titik masuk dan ruang gerak | Objek yang dapat disentuh | Hasil yang membuka langkah berikut |
|---|---|---|---|
| **1. Pematang Sawah** | Mulai di sisi kiri; jalan ke kanan menuju pondok. Air dan rumah desa terlihat di latar | Jejak sandal, tiang tanda air, jalur ke pondok | Pemain melihat tanda air dan mendapat tujuan; jejak menuntun ke pondok |
| **2. Pondok Sawah Tua** | Masuk dari kiri; bisa kembali ke pematang atau maju ke bambu | Kentongan, tali di lantai, papan lantai, roda air, jalan ke bambu | Kentongan ternyata ditarik roda air; tanda pada papan mengarah ke rumpun bambu |
| **3. Rumpun Bambu & Pintu Air Batu** | Masuk dari kiri. Kamera mengikuti sampai gerbang batu di ujung kanan | Caping tergantung, tiga batang bambu bertanda, papan, kendi, pesan daun, lubang batu, pintu air | Kendi ditemukan dan pesannya dibaca; tutup kendi membuka pintu air dengan bantuan Luma dan Banyu |

## Alur aksi pemain

| Beat | Pemain lakukan | Respons yang terlihat | Status cerita |
|---|---|---|---|
| 1. Ancaman | Ketuk tanda air di pematang | Penjelajah menunjuk garis merah; Luma melihat sawah; tujuan muncul | `saw_water_mark` |
| 2. Bunyi | Ketuk kentongan di pondok | Kentongan bergerak tiga kali; Banyu menoleh ke lantai | `inspected_kentongan` |
| 3. Sumber bunyi | Ketuk tali lalu buka papan lantai | Penjelajah menarik papan; roda air tampak menarik tali | `found_rope`, `understood_wheel` |
| 4. Bayangan | Ketuk bayangan; minta Luma mengarahkan lampu | Luma mendekat dan menyorot; caping yang digoyang angin terlihat | petunjuk caping tercatat |
| 5. Kendi | Temukan papan dan minta Banyu menahannya | Banyu memegang papan; Penjelajah mengambil kendi | `found_jug` |
| 6. Pesan | Ketuk kendi dan baca gulungan daun | Tiga batang bambu dan tanda pintu air ditandai pada catatan jejak | `read_message` |
| 7. Lokasi pintu | Ketuk tiga batang bambu lalu batu berlumpur | Lumpur diseka; lubang batu muncul | `found_stone` |
| 8. Kerja sama akhir | Banyu menahan kendi, Luma mendorong batu, pemain memutar tutup | Tangan menyentuh sasaran, tutup berputar, batu bergeser, air beralih | `door_open` |
| 9. Akibat | Lihat aliran dan sawah | Garis air turun, sawah tetap terairi, rekan bereaksi lega | bab selesai dan tersimpan |

Beat 4 dan 5 adalah dua aksi kerja sama yang berbeda dari aksi akhir. Jika pemain belum memeriksa kentongan, jalan tetap terbuka tetapi dialog rekan mengarahkan kembali ke pondok. Tidak ada kondisi kalah karena terlalu lama membaca.

## Peta alur layar

```mermaid
flowchart TD
    Start[Layar pembuka] -->|Mainkan| A[Gameplay Pematang]
    Start -->|Lanjutkan, jika ada simpanan| Resume[Area dan checkpoint tersimpan]
    Start --> Settings[Pengaturan]
    A --> B[Gameplay Pondok]
    B --> C[Gameplay Bambu & Pintu Air]
    C --> End[Penutup bab]
    End --> Start
    End -->|Ulangi bab| A
    A & B & C --> Journal[Catatan Jejak]
    Journal --> A & B & C
    A & B & C --> Pause[Pause]
    Pause --> A & B & C
    Pause --> Settings
    Resume --> A & B & C
```

**Catatan implementasi:** Catatan Jejak, dialog, dan Pause adalah lapisan di atas gameplay; ketika ditutup, pemain kembali ke area yang sama. Diagram menunjukkan hasil navigasi, bukan berarti game memuat ulang area setiap kali membuka menu.

## Tata letak layar gameplay potret

```text
┌───────────────────────────────┐
│ Tujuan singkat   Air ▮▮▯   Pause │  ← aman dari notch
│                               │
│    Latar dan jalur karakter    │
│    Objek penting beranimasi    │
│                               │
│  Penjelajah  Luma  Banyu       │
│                               │
│ [Jejak]          [Aksi utama]  │
│ [Luma] [Banyu]                 │
│ Nama pembicara + subtitle     │
└───────────────────────────────┘
```

Tombol aksi muncul hanya saat ada sasaran valid. Potret rekan tidak menutupi gerak kaki atau objek yang sedang disentuh. Ukuran dan posisi akhir diuji pada HP Android pilihan PM; sketsa ini hanya prioritas ruang.

## Peraturan navigasi dan umpan balik

- Ketuk tanah yang dapat dilalui: Penjelajah berjalan ke titik tersebut dan berhenti. Ketuk objek: Penjelajah mendekat ke jarak interaksi, lalu memeriksa atau menampilkan tombol tindakan.
- Jika pemain mengetuk objek yang belum dapat dipakai, karakter menyebut alasan spesifik, misalnya “Aku belum tahu tanda di batu ini.”
- Selama aksi kerja sama, input jalan ditunda sampai gerak kontak dan perubahan objek selesai. Pause tetap tersedia.
- Saat pergantian area, posisi Penjelajah dan dua rekan ditetapkan oleh titik masuk bersama; tidak ada rekan yang muncul tiba-tiba di sisi yang salah.
- Petunjuk utama selalu punya bentuk visual dan teks. Bunyi kentongan tidak menjadi satu-satunya cara mengetahui arah.
- Tinggi air naik pada beat cerita tertentu, bukan menurut waktu nyata; pemain bebas membaca tanpa hukuman tersembunyi.

## Dua rancangan uji interaksi awal

1. **Pondok — Penjelajah dan Banyu:** pemain mengetuk papan lantai; Banyu mendengar mekanisme dan menunjuk, Penjelajah mengangkat papan. Uji arah pandang, tangan ke papan, engsel papan bergerak, lalu roda air terlihat.
2. **Bambu — Luma dan Penjelajah:** pemain meminta Luma menyinari bayangan; Luma berjalan ke titik aman, memegang lampu, berkas cahaya mengikuti arah tangannya, caping tampak jelas, Penjelajah bereaksi.

Keduanya menjadi sampel gerak sebelum rig dipakai untuk seluruh bab. Jika kontak atau langkah tampak salah, perbaiki rig dan titik sasaran dahulu.

## Gerbang review PM G1

- [ ] Tujuan menyelamatkan sawah jelas dalam 30 detik awal.
- [ ] Tiga area dan arah perjalanan mudah dipahami.
- [ ] Kentongan → roda air → kendi → pintu air memiliki hubungan sebab-akibat yang masuk akal.
- [ ] Pemain melakukan aksi nyata pada setiap area; dialog tidak menggantikan permainan.
- [ ] Ketegangan ringan sesuai dunia serial dan tidak bergantung pada kejutan ekstrem.
- [ ] Ruang layar untuk subtitle, tombol, dan objek utama masuk akal pada mode potret.
- [ ] Batas bab dan kaitan lorong di akhir disetujui.

**Keputusan PM yang dicatat setelah review:** `lolos`, `revisi`, atau `kurangi lingkup`. Tanggal dan catatan masuk ke `KEPUTUSAN.md`. Prototipe Godot dimulai setelah rancangan ini cukup jelas serta kebutuhan kickoff dalam `KEBUTUHAN-SEBELUM-MULAI.md` tersedia.
