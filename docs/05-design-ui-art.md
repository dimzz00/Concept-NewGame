# GATEBREAKER — 05: Design UI/UX & Art

Arah visual terpilih: **anime aksi berwarna** — karakter & mecha berwarna vivid dengan efek energi, siluet kuat, terbaca di layar kecil. UI bergaya militer modern gelap dengan aksen neon agar unit dan efek "pop".

---

## 1. Arah Seni (Art Direction)

- **Gaya:** anime 2D, cel-shading bersih, garis tegas, warna saturasi tinggi untuk unit; lingkungan/UI lebih gelap agar kontras.
- **Siluet dulu:** tiap unit harus dikenali dari bentuk saja pada ukuran kecil (token slot ±64 px).
- **Kode warna faksi:** Infantri = kuning-amber, Droid = cyan, Mecha = ungu, Isekai/monster = magenta & hijau toksik.
- **Rim light & energi:** efek spin, summon, dan jackpot memakai glow/partikel sebagai umpan balik.
- **Ekspresi:** potret karakter ekspresif untuk splash & dialog; sprite papan lebih sederhana.
- **Referensi rasa:** anime aksi mecha-shonen; UI seperti terminal militer futuristik yang bersih.

---

## 2. Palet Warna (Theme Token)

| Token | Warna | Pakai untuk |
| --- | --- | --- |
| `bg_dark` | #0E1116 | Latar utama |
| `panel` | #1A2029 | Panel UI |
| `panel_hi` | #232C38 | Panel terangkat / hover |
| `accent_human` | #FF9E3D | Faksi Infantri, tombol aksi utama |
| `accent_droid` | #35D0FF | Faksi Droid, informasi |
| `accent_mecha` | #9B6BFF | Faksi Mecha, Core |
| `accent_isekai` | #FF3D7F | Musuh elite, bahaya |
| `toxic` | #7CFF3A | Debuff, racun, marker |
| `danger` | #E5383B | Base HP, peringatan |
| `success` | #4CE0A0 | Heal, sukses |
| `gold` | #FFC93C | Jackpot, Prism, reward |
| `text_primary` | #E9EEF4 | Teks utama |
| `text_muted` | #93A1B0 | Teks sekunder |

**Aturan:** aksen warna hanya untuk hal penting; latar selalu gelap & kalem. Efek emas (`gold`) khusus untuk momen jackpot/Prism agar terasa istimewa.

---

## 3. Tipografi

- **Judul/HUD:** font sans tebal & agak sempit, terasa teknologi/militer (contoh: *Rajdhani*, *Chakra Petch*, *Oxanium*).
- **Isi/dialog:** font sans netral dan sangat mudah dibaca (contoh: *Inter*, *Roboto*).
- **Angka:** font dengan tabular figures agar angka Credits/HP tidak "goyang" saat berubah.

---

## 4. Alur Layar (Screen Flow)

```
Splash
  -> Main Menu (Lanjut / Operasi Baru / Pengaturan)
       -> OP ROOM (Hub)  [Home]
            |-- Deploy (pilih Gate/stage) -> BATTLE -> Result -> Hub
            |-- Roster (unit & blueprint)
            |-- Arsenal (Core & Item)
            |-- Lab (meta-upgrade / Intel)
            |-- Archive (lore / misi / achievement)
            +-- Clearance (prestige)
       -> Pengaturan (audio, bahasa, aksesibilitas)
```

---

## 5. Wireframe Layar (Portrait)

### 5.1 Battle — medan di atas + panel slot di bawah
```
+--------------------------------+
| Wave 12/15   C 1.2K   E ####-- |   <- HUD atas
| [Base HP #####-----]  cap 5/6  |
+--------------------------------+
|   MEDAN TEMPUR (lane samping)  |
|   [T][T]  jalur 1  -> o o o    |
|   [T][ ]  jalur 2  -> o o      |
|   [T][T]  jalur 3  -> o o o    |
|   BASE <==                musuh |
+--------------------------------+
|  PANEL SLOT (bawah, jempol)    |
|  [u][c][u] [u][u][w] [u][i][v] |
|  [ TARIK TUAS ]  [Reroll][Lock]|
|  bench: [ ][ ][ ]   [Absorb]   |
|  [Airstrike][Overclock][Barricade]|
+--------------------------------+
```

### 5.2 Op Room (Hub)
```
+--------------------------------+
| Intel 12   Credits 5.4M   ⭐ 3 |
+--------------------------------+
| [ OPERASI BARU ]  (tombol besar)|
+--------------------------------+
| Gate Terbuka:                  |
|  Bab 1 - Gerbang Pertama  1-30 |
|  (terkunci) Bab 2 ...          |
+--------------------------------+
| [Roster][Arsenal][Lab][Arsip]  |
+--------------------------------+
```

---

## 6. Prinsip UX Mobile

1. Target sentuh minimal **48 dp**.
2. Aksi penting (Tarik Tuas, skill) di **zona jempol** (bawah).
3. **Umpan balik instan:** getar halus, angka damage melayang, suara, kilatan warna.
4. Tombol **Reroll**, **Absorb Cepat**, dan **Auto-spin** untuk mengurangi tap berulang.
5. **Tutorial kontekstual:** sorot satu elemen, satu instruksi, tanpa teks panjang.
6. **Transparansi peluang:** tampilkan bobot/odds saat pemain memakai Item/Core (biar rasa "strategi", bukan hoki buta).
7. Animasi spin pendek (≤1,2 detik) dengan opsi percepat.

---

## 7. Audio

- **Musik:** ambien tegang militer; intensitas naik saat Judgement/Boss wave.
- **SFX spin:** mekanis-berat untuk tuas, tik-tik reel, **stinger** untuk jackpot/Prism.
- **Suara radio** untuk dialog cerita (echo, crackle).
- **Suara satuan:** tembakan, mecha berderak, monster meraung — dibedakan per faksi.
- **Mix bus** terpisah: Music / SFX / VO, bisa diatur.

---

## 8. Daftar Aset Gambar (Paket Menengah ~16)

Semua dibuat lewat pipeline aset lokal.

| # | File | Isi | Ukuran target |
| --- | --- | --- | --- |
| 1 | `key-art.png` | Key art utama: tim GATEBREAKER vs monster dari Gate | 1024×1536 |
| 2 | `hero-rifleman.png` | Infantri "Grunt" (tentara exo-suit, senapan energi) | 832×1216 |
| 3 | `hero-sniper.png` | Sniper "Longshot" | 832×1216 |
| 4 | `hero-breacher.png` | Breacher "Riot" (shotgun, armor berat) | 832×1216 |
| 5 | `hero-medic.png` | Medic "Vital" (drone medis / tas medis) | 832×1216 |
| 6 | `droid-scout.png` | Scout Drone "Wisp" | 832×1216 |
| 7 | `droid-assault.png` | Assault Bot "Fang" | 832×1216 |
| 8 | `droid-shield.png` | Shield Bot "Aegis" | 832×1216 |
| 9 | `mecha-interceptor.png` | Mecha "Kestrel" (ramping, cepat) | 832×1216 |
| 10 | `mecha-bastion.png` | Mecha "Bulwark" (berat, meriam besar) | 832×1216 |
| 11 | `mecha-artillery.png` | Mecha "Hammer" (artileri) | 832×1216 |
| 12 | `enemy-goblin.png` | Goblin Grunt + Archer | 832×832 |
| 13 | `enemy-orc.png` | Orc Warrior | 832×832 |
| 14 | `enemy-dragon.png` | Wyvern/dragon kecil | 832×832 |
| 15 | `enemy-slime.png` | Slime | 832×832 |
| 16 | `boss-gorum.png` | Boss "Gorum, Warden of the First Gate" | 1024×1024 |
| 17 | `prism-arkana.png` | Prism "Arkana" (penyintas isekai) | 832×1216 |
| 18 | `ui-menu.png` | Mockup menu utama (UI reference) | 1080×1920 |

> Paket menengah menghasilkan ±16–18 gambar. Daftar ini bisa dikecilkan/diperbesar sesuai selera.

---

## 9. Catatan Produksi Aset

- **Sumber:** pipeline aset lokal; hasil akhir di-upscale (512 → 1024).
- **Konsistensi:** gaya visual dan proporsi karakter dijaga seragam antar aset, dengan character sheet bila perlu.
- **Pembersihan:** simpan versi PNG transparan untuk sprite; kompres ke WebP untuk build.
- **Lisensi:** catat sumber & lisensi aset eksternal di `docs/ASSET-LICENSES.md`.
