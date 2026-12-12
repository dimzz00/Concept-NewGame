# GATEBREAKER — 04: Game Design (Mekanik)

Mekanik setia pada Slotbound: **slot 3×3 → summon → absorb/evolve → survive**. Semua angka di bawah adalah **nilai awal yang dapat dituning** (disimpan di `data/balance.json`), bukan harga mati.

---

## 1. Core Loop

```
        +-----------------------------+
        |        TARIK TUAS           |
        |  (biaya Energy; bayar Credits)|
        +-------------+---------------+
                      v
        +-----------------------------+
        |  SLOT 3x3 -> baca garis     |
        |  unit / Item / Core / void  |
        +-------------+---------------+
                      v
        +-----------------------------+
        |  SUMMON ke papan tempur     |
        |  + roll Random Stats        |
        |  + pasang Imprint           |
        +-------------+---------------+
                      v
        +-----------------------------+
        |  SUSUN: posisi, Absorb,     |
        |  pasang Core/Item           |
        +-------------+---------------+
                      v
        +-----------------------------+
        |  AUTO-BATTLE lawan wave     |
        |  (mungkin Judgement/Boss)   |
        +-------------+---------------+
                      v
              Menang -> Credits + naik wave
              Kalah  -> Run berakhir -> Intel
```

**Filosofi:** keputusan bermakna terjadi **di antara** gelombang (saat menyusun & menekuk peluang); saat gelombang berjalan, pemain menonton auto-battle dan sesekali memakai skill aktif.

---

## 2. Papan & Layout

- **Orientasi portrait.** **Medan tempur mengisi layar utama (atas).** **Panel Summoner Rig (slot 3×3) selalu tampil di sepertiga bawah**, tuas dekat jempol; tray Core/Item/skill menyatu di panel bawah (dok. 07 §B1).
- **Medan tempur = lane samping** (gaya PvZ): 3 jalur horizontal; pasukan pemain di sisi kiri menghadap kanan; musuh datang dari kanan menuju **Base** di kiri.
- **Cap unit** awal **6** di papan + **bench 3 slot**. Saat papan penuh, unit baru masuk bench; **absorb manual** (dok. 07 §B6).
- `Base HP` = nyawa run. 0 → run gagal.
- **Musuh** berjalan sepanjang jalur; berhenti menyerang bila bertemu unit (tergantung tipe). Musuh terbang melewati unit darat tertentu.

---

## 3. Mesin Slot 3×3

### 3.1 Simbol

| Simbol | Muncul | Efek bila garis cocok |
| --- | --- | --- |
| **Unit (Infantri/Droid/Mecha)** | Umum | Panggil unit tersebut ke papan. |
| **Prism** | Langka | Panggil unit legendaris. |
| **Item** | Sedang | Dapat 1 Item acak. |
| **Core** | Langka | Dapat/pasang 1 Core. |
| **Wildcard (Gate)** | Langka | Bisa menggantikan simbol apa pun. |
| **Void** | Umum | Kosong; memberi sedikit Credits. |

### 3.2 Garis (Lines)
- 3 **baris**, 3 **kolom**, 2 **diagonal** = 8 garis.
- Garis berisi **3 simbol sama** (atau dengan wildcard) → memicu efeknya.
- **Line level:**
  - 1 garis → summon dasar.
  - 2 garis bersamaan → unit yang dipanggil langsung **+1 bintang**.
  - 3+ garis → **Jackpot**: summon + bonus Credits/Energy.
- **Full board match** (jarang) → **Prism event**: panggil unit Prism.

### 3.3 Menekuk Peluang (inti strategi)
- **Reroll** sebagian reel (biaya Credits).
- **Lock** satu atau beberapa sel agar tidak berputar.
- **Weight chip** (Item) menaikkan peluang simbol tertentu sementara.
- **Pity counter:** jika N spin beruntun tanpa garis Unit, spin berikutnya dijamin unit (**anti-dead-spin**).
- **Core "Jackpot"** menaikkan bobot Prism/Core.

### 3.4 Rarity unit (bukan bintang)
**Rarity = jenis unit (tetap per unit). Bintang (★1–★5) adalah sumbu progresi terpisah lewat Absorb** — lihat dok. 07 §B4. Jangan samakan keduanya.

| Rarity | Peluang dasar | Catatan |
| --- | --- | --- |
| Common | 60% | Tulang punggung. Bisa naik sampai ★5 lewat Absorb. |
| Rare | 28% | Spesialis. |
| Epic | 10% | Kuat, efek unik. |
| **Prism** | 2% | Legendaris; mulai dari ★4 dan punya mekanik unik, bukan otomatis ★5. |

---

## 4. Roster Unit (MVP: 12)

Stat kunci tiap unit: `hp`, `atk`, `atk_speed`, `range`, `armor`, `trait`.

### Infantri (Manusia)
| # | Unit | Peran | Kelebihan | Kelemahan |
| --- | --- | --- | --- | --- |
| 1 | **Rifleman "Grunt"** | DPS dasar | Murah, tembakan cepat | Damage kecil |
| 2 | **Sniper "Longshot"** | Burst single-target | Damage besar, jarak jauh | Lambat, rapuh |
| 3 | **Breacher "Riot"** | Area dekat | Shotgun, *knockback* | Harus dekat |
| 4 | **Medic "Vital"** | Support | Heal unit/base | Damage minimal |

### Droid (Robot)
| # | Unit | Peran | Kelebihan | Kelemahan |
| --- | --- | --- | --- | --- |
| 5 | **Scout Drone "Wisp"** | Marker/debuff | Cepat, menandai target (+damage diterima) | HP rendah |
| 6 | **Assault Bot "Fang"** | Bruiser | Tahan lama, melee cepat | Rentan splash |
| 7 | **Shield Bot "Aegis"** | Kontrol | Taunt, blok jalur | Damage kecil |
| 8 | **Repair Drone "Nurse"** | Sustain | Perbaiki unit & Base | Lambat |

### Mecha
| # | Unit | Peran | Kelebihan | Kelemahan |
| --- | --- | --- | --- | --- |
| 9 | **Interceptor "Kestrel"** | Mobile DPS | Dash, serang beberapa target | Rapuh terhadap fokus |
| 10 | **Bastion "Bulwark"** | Tank area | Area damage, memperlambat | Mahal, lambat |
| 11 | **Artillery "Hammer"** | Splash jauh | Ledakan besar ke kerumunan | Sangat lambat, butuh lindung |

### Prism
| # | Unit | Peran | Kelebihan | Kelemahan |
| --- | --- | --- | --- | --- |
| 12 | **Arkana** | Hybrid caster | Sihir isekai + fisik; ultimate mengubah medan (zona) | Langka; butuh build pendukung |

> **Pasca-MVP:** tambah kelas **Aerial** (jet/drone tempur) dan unit Prism kedua (**"Sovereign"**, mecha prototipe ber-AI).

---

## 5. Random Stats & Imprint

Saat unit dipanggil, ia **me-roll** stat (variasi ±): 
`atk_speed`, `crit_chance`, `crit_damage`, `lifesteal`, `armor`, `bonus_vs_elite`.
Roll ditampilkan singkat ("ATK SPD +8%") agar terasa seperti menarik gacha.

**Imprint** (1 per unit) menambah identitas, contoh:
- `Vanguard`: +15% damage di baris depan.
- `Overwatch`: menembak musuh pertama yang masuk jarak.
- `Field Medic`: menyembuhkan diri saat HP < 30%.
- `Berserker`: makin cepat menyerang saat HP turun.

---

## 6. Absorb & Evolve

- **Absorb:** lebur unit sumber ke unit target. Target dapat **+1 bintang** (atau +stat bila sudah ★★★★) dan `absorb_count + 1`.
- Biaya: absorbsi berbiaya Credits kecil; gratis bila target & sumber sama jenis (bonus tema).
- **Aturan:** unit ★★★★ tidak bisa naik bintang, hanya menyerap stat.
- **Absorb Core:** mengubah hasil absorb (mis. +1 bintang ekstra setiap 3 absorb, atau memberi AoE saat menyerap).
- **Evolve:** pada bintang tertentu (mis. ★★★), unit membuka **cabang upgrade** (mis. Longshot: *Headshot* vs *Armor-Piercing*).

---

## 7. Core (MVP: 10)

Core adalah *build-definer*. Dipasang saat run; beberapa bisa menumpuk.

| Core | Efek |
| --- | --- |
| **Overclock** | +X% attack speed seluruh unit. |
| **Volatile** | Unit yang mati meledak (AoE). |
| **Aegis Grid** | Semua unit dapat shield tiap awal wave. |
| **Swarm** | Makin banyak unit sejenis, makin besar bonus. |
| **Vampiric** | Lifesteal untuk semua unit. |
| **Chain** | Serangan melompat ke musuh terdekat. |
| **Cryo** | Serangan memperlambat musuh. |
| **Jackpot** | +peluang Prism/Core di slot. |
| **Absorb Matrix** | Absorb memberi bonus tambahan. |
| **Command Link** | Aura: unit berdekatan saling buff. |

---

## 8. Item (MVP: 12)

Item dibuat untuk **menekuk keberuntungan** dan menghadapi momen kritis.

| Item | Efek |
| --- | --- |
| Reroll Token | Putar ulang sebagian reel. |
| Reel Lock | Kunci 1 sel saat spin. |
| Weight Chip | Naikkan bobot 1 simbol tipe tertentu. |
| Emergency Summon | Panggil 1 unit acak gratis. |
| Flare | Tandai semua musuh (kena +damage). |
| Airstrike | Damage area ke jalur musuh. |
| Medkit | Pulihkan Base/unit. |
| Energy Cell | Isi ulang Energy. |
| Credit Chip | Tambah Credits seketika. |
| Magnet | Tarik semua Item/Core yang tergeletak. |
| Prism Shard | Menaikkan pity Prism sedikit. |
| Gate Wildcard | Ubah 1 simbol jadi Wildcard. |

---

## 9. Musuh (MVP: 8 + 1 boss)

| Musuh | Ciri | Counter |
| --- | --- | --- |
| **Goblin Grunt** | Lemah, banyak | Area (Riot/Artillery) |
| **Goblin Archer** | Serang dari jauh | Sniper/Drone |
| **Orc Warrior** | HP besar, lambat | Sniper, fokus |
| **Slime** | Terbelah saat mati | Area, Cryo |
| **Wyvern** | Terbang, cepat | Anti-air (Kestrel/Wisp) |
| **Shaman** | Buff musuh, summon | Prioritaskan target |
| **Ogre** | Tank raksasa | Armor-piercing, Bastion |
| **Dark Knight** | Elite, armor tebal | AP, debuff |
| **Gorum, Warden of the First Gate** | Boss bab 1, multi-fase, memanggil Horde | Kombinasi + Core |

> **Babak lanjut:** Corrupted variants, **Absorbed** (manusia yang ditelan), dan akhirnya **Vael, Sang Hakim Gerbang**.

---

## 10. Wave & Judgement (Bab 1: 30 Wave)

- **Wave normal:** 1–3 jalur, komposisi bertingkat.
- **Judgement Wave:** tiap **kelipatan 5** (5, 10, 15, 20, 25). Musuh lebih kuat & punya aturan khusus (mis. hanya bisa dilukai saat ditandai).
- **Boss Wave:** **wave 30** → Gorum.
- **Reward:** Credits tiap musuh mati + bonus tiap wave selesai; Core/Item dari slot & drop.

**Formula kunci (dapat dituning):**
- HP musuh wave *w*: `hp = base_hp * growth^w` (growth ≈ 1.10).
- Jumlah musuh: `count = base_count + floor(w * k)`.
- Credits per kill: `base_credit * (1 + 0.05 * w)`.

---

## 11. Ekonomi

| Mata uang | Fungsi | Cara dapat |
| --- | --- | --- |
| **Credits** | Spin, reroll, absorb, beli unit/Item/Core dalam run | Bunuh musuh, selesai wave, void |
| **Energy** | Biaya spin & skill aktif; regen lambat | Regen, Energy Cell, selesai Judgement |
| **Intel** | Upgrade permanen antar-run | Clearance |
| **Blueprint** | Membuka unit baru di roster | Boss, achievement, misi |

**Formula (awal):**
- Biaya spin: `spin_cost = base_spin * (1 + 0.03 * spins_this_run)`.
- Regen Energy: `+1 per X detik`, cap dasar 10 (naik lewat meta-upgrade).
- Clearance: `intel = floor(sqrt(total_credits_earned / 1e6))`, `+5%` efektivitas per poin Intel.
- BigNum: format `1.2K, 3.4M, 5.6B`, lalu notasi ilmiah.

---

## 12. Skill Aktif (MVP: 4)

| Skill | Efek | Cooldown / biaya |
| --- | --- | --- |
| **Airstrike** | Damage area besar ke jalur | Energy + cooldown |
| **Overclock** | +attack speed sementara | Energy + cooldown |
| **Barricade** | Blok jalur beberapa detik | Credits |
| **Emergency Summon** | Spin gratis tanpa biaya Energy | Cooldown panjang |

---

## 13. Meta-Progression

### 13.1 Clearance (prestige)
Menyelesaikan atau menyerah di tengah run dengan syarat (mis. sudah lewat wave 10) → dapat **Intel**, lalu roster run di-reset. Meta-upgrade & roster permanen dipertahankan.

### 13.2 Meta-upgrade (contoh)
| Upgrade | Efek |
| --- | --- |
| Logistics | +max Energy |
| Fortify | +Base HP awal |
| R&D | +peluang Core |
| Training | Unit mulai dengan +stat kecil |
| Black Market | Diskun biaya spin awal |
| Arsenal | Membuka Item/Core baru |

---

## 14. Contoh Build (untuk rasa)

- **"Swarm Bulwark":** Bazion (tank) + banyak Fang + Core **Swarm** & **Command Link** → pasukan kecil yang saling buff.
- **"Artillery Line":** Hammer + Aegis + Core **Cryo** → tahan & hujani area.
- **"Jackpot Prism":** Core **Jackpot** + Prism Shard + banyak reroll → mengejar Arkana tiap run.

---

## 15. Tuas Balancing

Semua di file data: bobot simbol, growth HP musuh, kurva biaya spin, kekuatan Core/Item, dan tingkat pity. Simulator headless (`tools/balance_sim`) menjalankan ribuan run otomatis untuk menguji win-rate per bab dan mendeteksi build yang terlalu kuat.
