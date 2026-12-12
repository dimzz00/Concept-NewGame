# GATEBREAKER — 01: Konsep & Cerita

> Genre: **Roguelite auto-battler defense** dengan mesin **slot 3×3** sebagai jantungnya.
> Platform: **mobile (Android & iOS), portrait, offline-first.** Engine: **Godot 4**.
> Nada: **serius-militer heroik.** Arah seni: **anime aksi berwarna, siluet kuat.**

---

## 1. Ringkasan Konsep

**Pitch satu kalimat:**
Ketika Gerbang ke dunia lain terbuka di Bumi dan monster mulai "menghakimi" umat manusia, kamu memimpin unit operasi **GATEBREAKER** yang bertahan gelombang demi gelombang dengan satu senjata aneh: **mesin slot pemanggil** yang menarik bala bantuan dari celah Gerbang itu sendiri.

**Latar singkat:** Tahun 2031. Monster isekai (goblin, orc, wyvern, slime, hingga iblis) menyerbu lewat **Gate**. Aliansi militer dunia **Sentinel Command** merespons. Tapi logistik biasa tidak cukup — jadi mereka memakai **Summoner Rig**, mesin yang membuka portal mikro dan "mengundi" unit dari seluruh dunia (tentara, robot tempur, mecha). Setiap gulungan adalah hidup-mati, setiap tarikan tuas adalah keputusan.

**Pilar desain:**

1. **Satu tarikan tuas = harapan.** Dopamin dari jackpot; spin yang gagal harus tetap memberi rasa maju.
2. **Absorb & evolve.** Tidak ada unit sia-sia; unit lemah menjadi makanan bagi yang kuat.
3. **Keberuntungan bisa ditekuk.** Item, Core, dan Imprint mengubah peluang; kemenangan datang dari perencanaan, bukan cuma hoki.
4. **Bertahan & kepung.** Fokusnya pertahanan gelombang (auto-battle), keputusan terjadi saat menyusun pasukan di antara gelombang.
5. **Roguelite militer.** Setiap operasi gagal meninggalkan upgrade permanen; pemain maju menjangkau Gerbang yang lebih dalam.

**Loop inti (menit-ke-menit):**
Tarik tuas → simbol jatuh di slot 3×3 → garis yang cocok memanggil unit/Item/Core → susun & absorb pasukan → tahan wave → dapat Credits → ulangi dengan peluang yang lebih baik.

**Loop sesi:** Operasi (run) pendek 5–12 menit; di akhir run dapat **Intel** (mata uang meta) untuk upgrade permanen.

**Loop jangka panjang:** Buka unit & Core baru, naikkan **Clearance** (prestige), taklukkan Gerbang lebih dalam, kejar **Prism unit** legendaris.

---

## 2. Dunia & Premis

### 2.1 Gerbang
**Gate** adalah retakan realitas setinggi gedung, biasanya muncul di pusat keramaian (alun-alun, stasiun, kawasan industri). Ciri khasnya:

- **Aturan.** Setiap Gate punya "hukum" yang aneh dan harus dipecahkan. Salah satu yang terdokumentasi: Gate memanggil gelombang musuh secara berkala dan menamainya **"Judgement"** (Vonis) — seolah sedang menilai apakah peradaban ini layak.
- **Bisa dibalas.** Manusia belajar menarik materi dan energi dari dalam Gate. Summoner Rig adalah hasilnya: ia membuka portal mikro berdurasi sepersekian detik dan "mengundi" apa pun yang bisa dibawa pulang — personel cadangan, robot yang disimpan di server, atau unit mecha yang sedang tak bertugas di belahan dunia lain.
- **Semakin dalam, semakin gila.** Di balik lapisan pertama ada dunia isekai sesungguhnya: kerajaan-kerajaan monster dipimpin **Hakim** (Arbiter), iblis yang menganggap manusia sebagai "ujian".

> **Kenapa pakai Slot?** Karena luminansi Gate berubah acak dan tidak stabil — menarik unit secara presisi tidak mungkin. Satu-satunya cara adalah menaruh banyak "taruhan" sekaligus pada satu putaran dan berharap kombinasi yang tepat muncul. Itulah Summoner Rig, dan itulah mengapa prajurit menjuluki unit GATEBREAKER "para penjudi terakhir Bumi."

### 2.2 Ancaman
Monster isekai datang berlapis: mulai dari **Horde** (gerombolan lemah jumlah besar) sampai **Elite** dan **Hakim** (boss). Judgement wave muncul tiap beberapa gelombang sebagai "ujian" yang lebih keras; boss wave menutup tiap babak.

### 2.3 Nada
Serius, tegang, heroik. Rujukan rasa: **86 EIGHTY-SIX**, **Gundam**, **Attack on Titan** (tekanan & pengorbanan) dengan visual anime aksi berwarna yang tetap terbaca di layar HP.

---

## 3. Tokoh

| Tokoh | Peran | Watak |
| --- | --- | --- |
| **Kapten (pemain)** | Komandan lapangan unit GATEBREAKER | Pendiam, dingin di medan, tetapi tidak kehilangan kemanusiaan. Nama bisa diganti pemain. |
| **Mayor Sena Aditya** | Perwira taktis; membuka sistem pasukan & meta-upgrade | Tegas, strategis, percaya bahwa perhitungan mengalahkan takdir. |
| **Dr. Elena Wardhani** | Ilmuwan Gate; membuka riset/permanent upgrade | Penasaran sampai obsesif; menyimpan rahasia soal asal Gate. |
| **Sersan Bara "Slug" Nugraha** | Veteran; membuka kelas unit baru & absorbsi lanjutan | Keras, jenaka kering, banyak murid mati di bawah komandonya. |
| **ARIA** | AI pemandu Summoner Rig (unit droid bersuara) | Tenang, sesekali jujur menyakitkan; kadang terlihat "lebih hidup" dari seharusnya. |
| **Arkana** | Penyintas isekai yang membelot ke pihak manusia (unit Prism pertama) | Galak, tak percaya manusia, tetapi diikat janji. |
| **Vael, Sang Hakim Gerbang** | Antagonis utama; Archfiend yang memimpin "vonis" | Sombong, metodis, menganggap perang ini ritual, bukan pembantaian. |

---

## 4. Struktur Cerita (5 Bab)

Cerita disampaikan lewat dialog singkat (maks. 3 baris) sebelum/sesudah wave penting, **log radio harian**, dan **arsip lore** yang bisa dikoleksi.

### Bab 1 — "Gerbang Pertama" (Hari 1–3, tutorial)
Gate pertama terbuka di sebuah kota. Kapten memimpin respons awal. Slug mengajarkan dasar: tarik tuas, baca garis, summon unit. Sena membuka sistem pasukan. ARIA memperkenalkan Summoner Rig. Pemain belajar `spin`, `absorb`, dan bertahan sampai wave pertama.
**Hook:** setelah wave terakhir, Vael menampakkan diri lewat celah Gate dan menyebut seluruh Bumi sebagai "ujian nomor tujuh".

### Bab 2 — "Vonis" (Hari 4–9)
Gate mulai memanggil **Judgement wave** terjadwal. Dunia menyadari ini bukan sekadar invasi — ini penilaian. Dr. Elena bergabung, membuka Lab. Muncul musuh tipe baru (Elite bersenjata). Pemain pertama kali mencoba sistem **Absorb** untuk menaikkan unit ke bintang lebih tinggi dan merasakan **Clearance** pertama (prestige mini).

### Bab 3 — "Malam Panjang" (Hari 10–16)
Serangan siber ke jaringan Sentinel, listrik kota padam (mekanik: visibilitas turun, sebagian unit tidak bisa dipanggil). Hujan "void" mengubah sebagian monster menjadi **Corrupted** (varian kuat). Elena mengungkap Gate bukan alami — ada pihak yang membukanya. ARIA mulai menyimpan data yang tidak seharusnya.

### Bab 4 — "Pengkhianatan" (Hari 17–23)
Faksi manusia terpecah: ada yang menyerah pada Hakim dan berharap jadi "yang selamat". Cerita bercabang kecil (**percayai** atau **bersihkan** faksi pengkhianat) yang memengaruhi bonus & unit yang bisa direkrut, bukan akhir cerita (scope aman). Musuh: **Absorbed** — manusia yang telah ditelan Gate dan berbalik melawan.

### Bab 5 — "GATEBREAKER" (Hari 24–30)
Aliansi memutuskan serangan balik: membuka Gate dari dalam. Pemain masuk ke dunia isekai. Klimaks: boss multi-fase **Vael, Sang Hakim Gerbang**.

**Ending:**
- **Ending A — "Gerbang Ditutup":** Gate disegel, Bumi selamat, tetapi ancaman tetap ada di baliknya.
- **Ending B — "Hakim Terbunuh":** Vael dihancurkan dan aturan Gate dipatahkan; membuka mode **New Game+ / Endless Rift** (endless mode + variasi Core).

### 4.1 Cara Cerita Disampaikan (data-driven)
Semua teks disimpan di `data/story/*.json` (atau Resource), jadi cerita bisa ditambah tanpa menyentuh kode. Beat cerita dipicu oleh event domain (`WaveCleared`, `RunWon`, `UnitUnlocked`).

---

## 5. Glosarium Istilah (untuk konsistensi di semua dokumen)

| Istilah | Arti |
| --- | --- |
| **Gate** | Retakan realitas tempat monster isekai masuk. |
| **GATEBREAKER** | Nama unit operasi khusus (dan judul game). |
| **Sentinel Command** | Aliansi militer dunia yang melawan Gate. |
| **Summoner Rig** | Mesin slot pembuka portal mikro; sumber mekanik spin 3×3. |
| **Spin** | Satu putaran slot; biaya **Energy**. |
| **Absorb** | Meleburkan unit untuk menaikkan unit lain (naik bintang/stat). |
| **Imprint** | Sifat pasif yang menempel pada unit saat direkrut. |
| **Core** | Modifier besar yang membentuk build & sinergi. |
| **Item** | Konsumabel/pasif yang mengubah peluang atau papan. |
| **Judgement Wave** | Gelombang ujian keras yang dijadwalkan. |
| **Boss Wave** | Gelombang penutup bab, memunculkan Elite/Hakim. |
| **Credits** | Mata uang dalam run (spin, beli unit/Item). |
| **Energy** | Sumber daya spin & skill aktif. |
| **Intel** | Mata uang meta antar-run (prestige/upgrade permanen). |
| **Clearance** | Tingkat prestise pemain (menentukan kedalaman Gerbang). |
| **Prism** | Kelas tertinggi unit legendaris. |
| **Hakim (Arbiter)** | Iblis pemimpin vonis; bos utama. |
