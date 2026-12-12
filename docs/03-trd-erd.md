# GATEBREAKER — 03: TRD + ERD (Technical Requirements & Entity Relationship)

Target engine: **Godot 4.x**. Bahasa utama: **GDScript** (opsional C# bila tim memilih).
Target rilis: **Android (AAB) + iOS**, **offline-first**, portrait.

---

## 1. Ringkasan Teknologi

| Lapisan | Pilihan | Alasan |
| --- | --- | --- |
| Engine | **Godot 4.x** (versi stable terbaru) | Open source, ringan, satu proyek untuk Android & iOS, ukuran build kecil. |
| Bahasa | **GDScript** (ditulis sebagai kelas domain murni, tanpa Node) | Iterasi cepat, terintegrasi penuh; C# tersedia bila butuh performa/tipe kuat. |
| Render 2D | `CanvasItem` + `Sprite2D` / `AnimatedSprite2D`, `CanvasLayer` untuk UI | Cukup untuk 2D bergaya anime HD ber-atlas. |
| UI | **Control nodes** + `Theme` (resource tema terpusat) | Ganti tampilan di satu tempat; konsisten. |
| Efek | `GPUParticles2D`, `ShaderMaterial`, Tween | Efek energi/spin yang murah. |
| Data konten | **JSON** di `res://data/` (unit, musuh, wave, core, item, story) | Bisa diedit tanpa ubah kode; mudah di-diff/di-test. |
| Save | **JSON** (profil) + opsional **SQLite** (`godot-sqlite`) untuk data besar | ERD disiapkan untuk SQLite; fallback JSON untuk MVP. |
| Audio | `AudioStreamPlayer`, bus `Music`/`SFX`, `AudioServer` | Kontrol volume terpisah. |
| Test | **GUT / GdUnit4** (unit test) + **headless simulator** | Logika diuji tanpa membuka scene. |
| Export | Android (AAB), iOS (melalui Xcode) | Syarat toko + performa. |
| CI | GitHub Actions + Godot headless | Test & build otomatis. |

> **Prinsip penting:** logika permainan (domain) ditulis sebagai **kelas GDScript murni** (`RefCounted`/`Resource`) yang **tidak bergantung pada node/scene**. Node (`Node2D`, `Control`) hanya menjadi *view* dan *input handler*. Ini menjaga logika bisa diuji lewat headless tanpa rendering.

---

## 2. Arsitektur Berlapis

```text
+-----------------------------------------------------------+
| Presentation (Godot nodes): scene, Control, Sprite,        |
| animasi, audio, VFX, input sentuh                          |
+-----------------------------------------------------------+
| Application: use case (SpinSlot, AbsorbUnit, StartWave),   |
| state machine sesi, EventBus                               |
+-----------------------------------------------------------+
| Domain (GDScript murni): Slot, Reel, Unit, Wave, Combat,   |
| Economy, Core, Rarity, rules                               |
+-----------------------------------------------------------+
| Infrastructure: SaveRepository, DataLoader (JSON),        |
| Clock, Rng (seeded), platform services                     |
+-----------------------------------------------------------+
```

**Aturan dependensi:** lapisan luar boleh bergantung ke dalam, tidak sebaliknya. Domain tidak tahu soal node, file, atau platform. Hubungan ke luar lewat **interface** (di GDScript: kelas abstrak / duck typing dengan kontrak jelas).

---

## 3. Struktur Proyek Godot

```text
gatebreaker/
  project.godot
  addons/                 # godot-sqlite (opsional), GUT
  src/
    core/                 # utilitas umum (tanpa Node)
      big_num.gd, rng.gd, clock.gd, event_bus.gd, state_machine.gd,
      grid.gd, object_pool.gd, locale.gd, result.gd
    domain/               # aturan permainan (GDScript murni)
      slot/ (slot.gd, reel.gd, symbol.gd, payout_table.gd)
      unit/ (unit.gd, unit_stats.gd, imprint.gd, rarity.gd)
      combat/ (battlefield.gd, wave.gd, enemy.gd, damage.gd)
      meta/ (core.gd, item.gd, economy.gd, clearance.gd)
    application/          # use case & orkestrasi
      spin_slot_use_case.gd, absorb_use_case.gd, run_session.gd
    infrastructure/       # adapter
      save_repository.gd (interface), json_save_repository.gd,
      sqlite_save_repository.gd, data_loader.gd, rng_seeded.gd, clock_real.gd
    presentation/         # node/scene & UI
      scenes/ (MainMenu.tscn, Hub.tscn, Battle.tscn, Result.tscn)
      ui/ (Widgets: Reel.tscn, UnitCard.tscn, CoreCard.tscn, HUD.tscn)
      view/ (UnitView.gd, EnemyView.gd, SlotView.gd, void_phaser.gd)
  data/                   # konten (JSON)
    units.json, enemies.json, waves.json, cores.json, items.json,
    imprints.json, story/*.json, balance.json
  assets/
    art/ (sprites, portraits, ui, fx), audio/, fonts/
  tests/
    unit/ (domain & core), integration/
  tools/
    balance_sim/          # simulator headless (GDScript CLI)
    gen/                  # skrip generasi aset
  docs/                   # dokumen ini
```

---

## 4. Sistem Inti (ringkas teknis)

### 4.1 Slot 3×3
- `Slot` memegang 9 `Symbol` (grid 3×3) + `payout_table`.
- `spin()` mengambil hasil dari `Rng` dengan bobot (`weights`) yang bisa dimodifikasi oleh **Core/Item** (mis. `weight_override`, `pity_counter`, `reroll`).
- `evaluate_lines()` mencari garis (3 baris, 3 kolom, 2 diagonal) → daftar hasil (unit/item/core).
- **Anti-dead-spin:** `pity_counter` menjamin minimal 1 unit per N spin tanpa garis unit.

### 4.2 Papan Tempur & Auto-battle
- `Battlefield` = grid unit pemain (mis. baris 2×N) + jalur musuh + base.
- Simulasi **fixed timestep** (mis. 30 tick/s) agar deterministik; render terpisah dengan interpolasi.
- `Combat` menghitung targeting (spatial hashing pada grid), damage, status effect.

### 4.3 Absorb & Evolve
- `AbsorbUseCase`: ambil unit sumber + target → target naik `stars`/stat, sumber dihapus; hasil didorong lewat `EventBus` (`UnitAbsorbed`).

### 4.4 Determinisme
- `RngSeeded` (mis. xorshift/PCG) dengan seed per-run yang disimpan di `run_session.rng_seed`.
- Simulasi tidak memakai waktu nyata langsung; memakai `Clock` (real vs fake untuk test).

### 4.5 Progres Offline
- **Tidak ada stamina akun** (dok. 07 §B5). Yang berjalan offline hanyalah: penyegaran **misi harian** (berbasis tanggal lokal) dan pencatatan `last_seen_at`. Tidak ada simulasi pertempuran maupun refill Energy offline.

### 4.6 Event Bus
`SlotSpun`, `LineMatched`, `UnitSummoned`, `UnitAbsorbed`, `UnitEvolved`, `WaveStarted`, `WaveCleared`, `JudgementWaveStarted`, `BossWaveStarted`, `EnemyKilled`, `EnemyReachedBase`, `CurrencyChanged`, `RunWon`, `RunLost`, `ClearanceCompleted`, `CoreEquipped`, `AchievementUnlocked`, `StoryBeatTriggered`. Presentasi & audio hanya *subscribe*.

---

## 5. Performa Mobile

- **Object pooling** untuk proyektil, partikel, dan unit view.
- **Sprite atlas** + `CanvasItemMaterial` untuk batching; hindari alokasi per frame.
- **Spatial hashing** untuk pencarian target di grid.
- **Mode hemat baterai**: 30 FPS, partikel dikurangi, animasi spin dipercepat.
- **Adaptif resolusi** & batas partikel berdasarkan `Performance.get_monitor`.
- Profiling dengan Godot profiler + `--headless` untuk benchmark simulasi.

---

## 6. Build, CI/CD, Rilis

- **Android:** export AAB (arm64-v8a; armv7 opsional), keystore terkelola.
- **iOS:** export via `godot --export-release iOS`, arsip lewat Xcode, TestFlight.
- **CI (GitHub Actions + GameCI/Godot headless):** jalankan `godot --headless --check-only`, unit test (GUT), dan balance sim; unggah artefak.
- **Lisensi:** Godot MIT; pastikan lisensi aset eksternal dicatat di `docs/ASSET-LICENSES.md`.

---

## 7. Keamanan & Privasi

Data lokal (save) tidak sensitif. Tidak ada pengumpulan data pribadi di MVP. Jika kelak ada cloud save/analitik, patuhi kebijakan privasi toko dan minta persetujuan.

---

## 8. ERD (Skema Save)

Data statis (unit, musuh, wave, core, item) berada di `res://data/*.json`. Data dinamis pemain berada di database (SQLite) atau, untuk MVP, file JSON dengan struktur ekuivalen.

### 8.1 Diagram Relasi (teks)

```
PLAYER_PROFILE 1 ---- N CURRENCY_BALANCE
PLAYER_PROFILE 1 ---- N OWNED_UNIT ---- N UNIT_IMPRINT
PLAYER_PROFILE 1 ---- N RUN_SESSION ---- N PLACED_UNIT
PLAYER_PROFILE 1 ---- N RUN_SESSION ---- N EQUIPPED_CORE
PLAYER_PROFILE 1 ---- N META_UPGRADE
PLAYER_PROFILE 1 ---- N STAGE_PROGRESS
PLAYER_PROFILE 1 ---- N ACHIEVEMENT_PROGRESS
PLAYER_PROFILE 1 ---- N DAILY_MISSION
PLAYER_PROFILE 1 ---- N STORY_PROGRESS
PLAYER_PROFILE 1 ---- N INVENTORY_ITEM
PLAYER_PROFILE 1 ---- N CLEARANCE_LOG
PLAYER_PROFILE 1 ---- 1 SETTINGS
```

### 8.2 Tabel & Atribut

**player_profile**

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | INTEGER PK | |
| display_name | TEXT | |
| created_at | INTEGER | epoch detik |
| last_seen_at | INTEGER | hitung Energy offline |
| total_credits_earned | TEXT | BigNum serial |
| clearance_count | INTEGER | jumlah prestige |
| intel | INTEGER | mata uang meta |
| tutorial_done | INTEGER | boolean |
| save_version | INTEGER | migrasi skema |

**currency_balance**

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id (PK), profile_id (FK), currency_type (TEXT), amount (TEXT) | | currency_type: credits, energy, intel, blueprint |

**owned_unit** (unit yang sudah terbuka permanen di roster)

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id (PK), profile_id (FK), unit_kind (TEXT), unlocked_at (INTEGER), permanent_stars (INTEGER), blueprint_unlocked (INTEGER) | | |

**unit_imprint**

| Kolom | Tipe |
| --- | --- |
| id (PK), owned_unit_id (FK), imprint_id (TEXT), rolled_stats (TEXT/JSON) | |

**run_session** (satu operasi dalam satu Gate)

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id (PK), profile_id (FK), chapter (INT), stage (INT), current_wave (INT), base_hp (REAL), rng_seed (INTEGER), energy (REAL), credits (TEXT), started_at (INT), ended_at (INT NULL), result (TEXT NULL) | | result: won, lost, abandoned |

**placed_unit** (unit yang ada di papan selama run)

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id (PK), run_id (FK), unit_kind (TEXT), slot_x (INT), slot_y (INT), stars (INT), absorb_count (INT), imprint_id (TEXT) | | |

**equipped_core**

| Kolom | Tipe |
| --- | --- |
| id (PK), run_id (FK), core_id (TEXT), stacks (INT) | |

**meta_upgrade** (permanen lintas run)

| Kolom | Tipe |
| --- | --- |
| id (PK), profile_id (FK), upgrade_id (TEXT), level (INT), unlocked_at (INT) | |

**stage_progress**

| Kolom | Tipe |
| --- | --- |
| id (PK), profile_id (FK), chapter (INT), stage (INT), best_wave (INT), stars (INT 0–3), cleared (INT) | |

**achievement_progress**

| Kolom | Tipe |
| --- | --- |
| id (PK), profile_id (FK), achievement_id (TEXT), progress (INT), unlocked_at (INT NULL), claimed (INT) | |

**daily_mission**

| Kolom | Tipe |
| --- | --- |
| id (PK), profile_id (FK), mission_id (TEXT), target (INT), progress (INT), date (TEXT), claimed (INT) | |

**story_progress**

| Kolom | Tipe |
| --- | --- |
| id (PK), profile_id (FK), chapter (INT), beat_id (TEXT), seen_at (INT), choice (TEXT NULL) | |

**inventory_item** (lore, skin, konsumabel)

| Kolom | Tipe |
| --- | --- |
| id (PK), profile_id (FK), item_type (TEXT), item_id (TEXT), quantity (INT), acquired_at (INT) | |

**clearance_log** (riwayat prestige)

| Kolom | Tipe |
| --- | --- |
| id (PK), profile_id (FK), performed_at (INT), intel_gained (INT), wave_reached (INT), credits_earned (TEXT) | |

**settings** (1:1 dengan profile)

| Kolom | Tipe |
| --- | --- |
| profile_id (PK, FK), language, music_volume, sfx_volume, haptics, battery_saver, colorblind_mode, text_scale | |

### 8.3 Aturan Integritas

- Semua FK `ON DELETE CASCADE` ke `player_profile`.
- Index pada `(profile_id)` di semua tabel anak dan `(run_id)` di `placed_unit`, `equipped_core`.
- `save_version` + migrasi berurutan (`migrations/001_init.sql`, dst).
- BigNum disimpan sebagai TEXT agar presisi aman.
- Penulisan penting dibungkus **transaksi** (atau tulis-lalu-rename untuk JSON) agar tidak korup bila aplikasi ditutup mendadak.
- Auto-save tiap 30 detik dan saat aplikasi masuk *background* (`NOTIFICATION_APPLICATION_PAUSED`).

### 8.4 Data Statis (JSON, bukan tabel)

`units.json`, `enemies.json`, `waves.json`, `cores.json`, `items.json`, `imprints.json`, `balance.json`, `story/*.json`. Dimuat saat start, divalidasi skema, lalu dipakai oleh factory.
