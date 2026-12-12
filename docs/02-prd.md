# GATEBREAKER — 02: PRD (Product Requirements Document)

Platform: **Android & iOS**, portrait, **offline-first**. Engine: **Godot 4**.
Status dokumen: draf untuk persetujuan. Label **MVP** menandai fitur yang wajib ada di rilis pertama.

---

## 1. Tujuan Produk

- Membuat **roguelite auto-battler defense mobile** yang intinya mesin slot, mudah dimulai, dalam saat dimainkan serius, dan bisa dimainkan **tanpa internet**.
- Rasa khas GATEBREAKER: setiap tarikan tuas adalah taruhan kecil; setiap operasi adalah cerita perang yang pendek.

**Target metrik (indikatif, untuk game premium/offline):**

| Metrik | Target |
| --- | --- |
| D1 retention | ≥ 35% |
| D7 retention | ≥ 15% |
| Panjang sesi | 6–12 menit |
| Sesi per hari | 2–4 |
| Crash-free sessions | ≥ 99,5% |
| Waktu menuju "aha" (menang wave pertama) | ≤ 3 menit |

## 2. Target Pengguna

| Persona | Kebutuhan |
| --- | --- |
| **Commuter kasual** | Main 5–10 menit sekali duduk; tidak mau grinding; progres harus terasa. |
| **Fans auto-battler/roguelite** | Build mendalam, sinergi Core, optimasi peluang, tantangan sulit. |
| **Penggemar anime & mecha** | Rasa "gacha/aksi" yang memuaskan, karakter dan unit mecha yang keren, momen epik. |
| **Idle/incremental fan** | Angka bertumbuh, upgrade permanen, tidak ada waktu terbuang. |

## 3. Ruang Lingkup

### 3.1 MVP (wajib)

| ID | Fitur | Prioritas | Catatan |
| --- | --- | --- | --- |
| F-01 | **Mesin slot 3×3** (tarik tuas, baca garis, simbol unit/Item/Core/void) | P0 | Jantung permainan. |
| F-02 | **Summon unit** dari kombinasi garis ke papan tempur | P0 | Termasuk unit duplikat. |
| F-03 | **Absorb/evolve**: lebur unit untuk menaikkan bintang & stat | P0 | Unit lemah memangsa/makan. |
| F-04 | **Random Stats + Imprint** saat unit dipanggil | P0 | Variasi tiap unit. |
| F-05 | **12 unit MVP** (4 Infantri, 4 Droid, 3 Mecha, 1 Prism) | P0 | Lihat dok. 04. |
| F-06 | **8 musuh + 1 boss** (Bab 1) | P0 | Horde/Elite/Hakim. |
| F-07 | **Wave + Judgement Wave + Boss Wave** (30 wave, 1 bab) | P0 | Ujian terjadwal. |
| F-08 | **Item & Core** (mengubah peluang & sinergi) | P0 | Minimal 12 Item, 10 Core. |
| F-09 | **Skill aktif** (mis. Airstrike, Flare, Overclock) dengan cooldown | P1 | Bahan Energy. |
| F-10 | **Ekonomi**: Credits, Energy | P0 | Lihat dok. 04. |
| F-11 | **Meta-progression**: Intel & upgrade permanen | P0 | Antar-run. |
| F-12 | **Save lokal** + auto-save | P0 | Format JSON/Resource (lihat TRD). |
| F-13 | **Tutorial interaktif** | P0 | Kontekstual, satu instruksi per langkah. |
| F-14 | **Cerita Bab 1** + arsip lore dasar | P0 | Data-driven. |
| F-15 | **Audio** (SFX + musik) & pengaturan | P1 | Volume terpisah. |
| F-16 | **Clearance (prestige)** | **P0** | Reset run, dapat Intel (hook roguelite — dok. 07 §C5). |
| F-17 | Misi harian & achievement | P2 | Offline (berbasis tanggal lokal). |
| F-18 | Aksesibilitas: ukuran teks, mode buta warna, getar opsional | P1 | |

### 3.2 Pasca-MVP
Bab 2–5, mode **Endless Rift**, unit Prism tambahan, event musiman, lokalisasi tambahan, cloud save opsional, leaderboard lokal.

### 3.3 Di luar scope awal
Multiplayer real-time, PvP, sistem gacha berbayar dengan uang nyata (karena offline).

## 4. User Stories (ringkas)

1. Sebagai pemain baru, aku ingin tutorial singkat agar paham tanpa membaca panjang.
2. Sebagai pemain, aku ingin satu ketukan untuk menarik tuas dan melihat hasilnya cepat.
3. Sebagai pemain, aku ingin bisa "mengubah keberuntungan" lewat Item/Core agar tidak merasa cuma bergantung hoki.
4. Sebagai pemain, aku ingin setiap unit tetap berguna (bisa di-absorb) supaya tidak ada pull yang sia-sia.
5. Sebagai pemain, aku ingin tahu progres permanenku tumbuh walau aku kalah.
6. Sebagai pemain, aku ingin game jalan lancar di HP menengah ke bawah dan hemat baterai.

## 5. Kebutuhan Non-Fungsional

| Aspek | Target |
| --- | --- |
| Performa | 60 FPS di HP RAM 3 GB; minimal 30 FPS di low-end. |
| Ukuran | APK/IPA ≤ 150 MB (aset 2D, audio terkompresi). |
| Memori | < 300 MB saat gameplay. |
| Baterai | Mode hemat (30 FPS) bisa diaktifkan; auto-jeda saat layar mati. |
| Offline | 100% dimainkan tanpa internet. |
| Stabilitas | Crash-free sessions ≥ 99,5%. |
| Aksesibilitas | Ukuran teks, mode buta warna, getar opsional, tombol ≥ 48 dp. |
| Lokalisasi | Indonesia & Inggris sejak awal (string terpisah). |
| Determinisme | Simulasi berbasis seed agar hasil run bisa direproduksi & ditest. |

## 6. Ekonomi & Monetisasi (opsional, pasca-MVP)

Karena game offline, monetisasi bersifat **kosmetik & sukarela**, tanpa pay-to-win:
- IAP kosmetik: skin unit, tema UI, efek spin.
- "Supporter pack" sekali beli: mode Endless Rift + soundtrack.
- Iklan *rewarded* opsional (mis. revive sekali per run, gandakan Intel) — hanya jika pemain memilih; tidak ada iklan paksa.

## 7. Risiko & Mitigasi

| Risiko | Mitigasi |
| --- | --- |
| Balancing roguelite + RNG sulit | Semua angka di file data; **simulator headless** (Godot headless mode) untuk menguji ribuan run otomatis. |
| Pemain merasa "cuma hoki" | Sistem Item/Core/Imprint yang eksplisit mengubah peluang; jaminan anti-*dead spin* (lihat dok. 04). |
| Performa di HP low-end | Batasi partikel, object pooling, sprite atlas, mode hemat. |
| Scope creep | MVP dibatasi 1 bab; fitur lain jelas dipisah. |
| Bug progres/save | Transaksi save, versi skema + migrasi, unit test logika. |
| Ukuran aset anime besar | Kompresi WebP/ETC2, atlas, resolusi adaptif. |

## 8. Asumsi & Ketergantungan

- Pemain memakai perangkat dengan OpenGL ES 3.0 / Vulkan (minimum Godot 4 mobile).
- Aset gambar dibuat lewat pipeline aset lokal.
- Tidak ada backend server untuk MVP; sinkronisasi opsional di masa depan.
