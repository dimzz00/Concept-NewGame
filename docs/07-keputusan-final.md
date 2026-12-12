# GATEBREAKER — 07: Keputusan Final (Addendum)

> **Dokumen ini mengikat.** Bila ada bagian di dok. 01–06 yang bertentangan dengan halaman ini, **halaman ini yang berlaku**. Semua keputusan di sini sudah disetujui pemilik produk.

---

## A. Kebenaran dari Referensi (Slotbound asli)

Diambil dari screenshot resmi Slotbound (app Steam 4459590), untuk memastikan "setia aslinya":

- **Slot 3×3 adalah mesin rekrut/shop**, bukan papan pasukan. Simbolnya unit & gear (contoh nyata: "Bone Mage — Legendary, chance 0.1%"). Garis cocok = dapat unit/item.
- **Medan tempur terpisah**, **lane samping (side view, gaya PvZ)**: pasukanmu berkumpul di kiri, musuh datang dari kanan, ada base/bangunan di kiri.
- Ada **cap unit** (contoh 7/7), **track wave** di atas (contoh "in 4 waves"), **boss** (contoh "Bloodtal" dengan bar HP), dan slot item di kiri-bawah.
- Mata uang spin = **gold**, bukan stamina akun.

## B. Keputusan Mekanik & Tata Letak

| # | Topik | Keputusan |
| --- | --- | --- |
| B1 | **Layout portrait** | **Medan tempur di atas (layar utama) + panel mesin slot di sepertiga bawah** (selalu tampil, tuas dekat jempol). Bukan split tetap, bukan fase terpisah. |
| B2 | **Slot ↔ papan** | Slot = **generator hasil murni**. Garis cocok menentukan *apa* yang didapat; unit diatur pemain di medan tempur. Lock/Reroll/Weight/Wildcard bekerja pada **sel reel**, bukan posisi tempur. |
| B3 | **Medan tempur** | **Lane samping**: 3 jalur horizontal; pasukan pemain di sisi kiri, jalan ke base; musuh dari kanan. Musuh terbang (Wyvern) melewati unit darat tertentu. "Baris depan/belakang" = posisi kiri/kanan dalam klaster, memengaruhi Imprint (`Vanguard`). |
| B4 | **Rarity vs Bintang** | **Dua sumbu berbeda.** *Rarity* tetap per unit (Common/Rare/Epic/Prism) dan menentukan unit itu **jenis apa**. *Bintang* (★1–★5) = **progresi** yang naik lewat **Absorb**. Common bisa naik ke ★5; Prism mulai dari ★4 dan punya mekanik unik. Prism bukan otomatis "bintang 5". |
| B5 | **Mata uang** | `Credits` (spin/belanja, per-run), `Energy` (skill aktif, per-run), `Intel` (meta, antar-run), `Blueprint` (buka unit). **Tidak ada stamina akun** yang membatasi frekuensi bermain. |
| B6 | **Cap & bench** | Ada **cap unit** (awal 6, bisa naik lewat Core/meta) + **bench** (cadangan, 3 slot). Saat slot tempur penuh, unit baru masuk bench; **absorb manual** (tak ada auto-lebur di MVP). |
| B7 | **Persistensi** | Unit di medan tempur **bertahan antar-wave** sepanjang satu operasi. Reset hanya saat operasi berakhir. |
| B8 | **Kapan bisa spin** | **Slot bisa dipakai kapan saja selama operasi (live)**, termasuk saat bertempur. Wave berjalan otomatis; tidak ada tombol "mulai wave" yang mengunci slot. |
| B9 | **Item & Core** | Didapat dari: (1) **garis slot**, (2) **reward selesai wave**, (3) **Field Market** kecil antar-wave (beli dengan Credits). Semua juga punya slot tampil di panel bawah. |
| B10 | **Pool unit & meta** | **Unlock bertahap.** Pool summon = unit yang **sudah dimiliki**. `Blueprint`/Intel membuka unit baru ke pool. Awal game mulai dengan 3 unit. |

## C. Struktur Konten & Sesi

| # | Topik | Keputusan |
| --- | --- | --- |
| C1 | **Operasi (run)** | Satu operasi = **1 stage = ±15 wave** (wave 15 = boss stage). Durasi ±8–12 menit. |
| C2 | **Bab (chapter)** | Satu bab = **2–3 operasi/stage**. **MVP = Bab 1 (3 stage)**; Bab 2–5 pasca-MVP. |
| C3 | **Star rating (0–3)** | 1★ = selesaikan stage; 2★ = Base HP tersisa ≥ 50%; 3★ = tanpa unit tumbang. Untuk unlock & achievement. |
| C4 | **Judgement Wave** | Muncul di wave tengah (mis. wave 6 & 11) tiap stage; boss di wave terakhir. |
| C5 | **Clearance (prestige)** | **Masuk MVP (P0)**, bukan P1. Syarat: capai minimal wave 10 di stage mana pun. Memberi **Intel** permanen. |

## D. Keputusan Teknis (menutup temuan reviewer)

| # | Topik | Keputusan |
| --- | --- | --- |
| D1 | **Determinisme vs input** | Simulasi **deterministik terhadap seed + log input**. Aksi pemain (spin, absorb, skill aktif, posisi) dicatat sebagai `input_log` di `run_session`; replay = re-run seed + input_log. Ini menjaga reproducibility untuk test & balancing meski input real-time. |
| D2 | **Audio** | Di **luar scope paket dokumen ini**. Rencana: SFX CC0 (mis. Kenney, freesound) + musik lisensi bebas; akan didokumentasikan di `docs/08-audio.md` menyusul. |
| D3 | **Pipeline aset gambar** | **Ya, bagian dari rencana**: pipeline aset lokal di CPU, hasil di-upscale (512 → 1024). |
| D4 | **Skema save** | Tambah tabel **`bench_unit`** (cadangan) di samping `placed_unit`; `run_session.input_log` (TEXT/JSON) untuk replay. `owned_unit.permanent_stars` **tidak** ada — bintang adalah progresi dalam-run; permanen hanya *rarity/ownership* (`blueprint_unlocked`) dan *meta_upgrade*. |
| D5 | **Charge/tick** | Fixed timestep 30 tick/s untuk simulasi; render 60 FPS terpisah. |

## E. Ringkasan Perubahan yang Perlu Diterapkan ke Dok. 01–06

1. Dok. 03 §4.5: hapus "refill Energy offline" (B5: tidak ada stamina akun).
2. Dok. 04 §3.4: pisahkan **Rarity** dan **Bintang** (B4).
3. Dok. 04 §2 & Dok. 05 §5.1: ganti wireframe → **medan di atas, panel slot di bawah** (B1, B3).
4. Dok. 02 F-16: naikkan **Clearance ke P0** (C5).
5. Semua: operasi = ±15 wave; bab = 2–3 operasi (C1, C2).
