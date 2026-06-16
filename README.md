# Chrono Vanguard: Bonds of Fate 🛡️⚔️

**Chrono Vanguard: Bonds of Fate** adalah sebuah game RPG 2D bergaya *Retro Pixel Art* dengan fokus pada sistem progresi *incremental*. Game ini menggabungkan pertempuran taktis berbasis giliran (*Turn-Based RPG*), manajemen kota (Town), serta sistem menempa senjata di pandai besi (*Blacksmith*).

Game ini dibangun menggunakan **Godot Engine 4.6** dengan bahasa pemrograman **GDScript**.

---

## 🎮 Lingkaran Gameplay Utama (Core Loop)
1. **Ekspedisi Stage:** Pemain menjelajahi berbagai wilayah pertempuran (Stage 1, 2, atau 3) yang terbagi dalam 5 Wave musuh taktis.
2. **Loot & Rewards:** Mengalahkan musuh memberikan Gold dan EXP secara langsung, dengan peluang kecil menjatuhkan senjata/armor secara acak.
3. **Progresi Karakter (Incremental):** Gunakan EXP yang dikumpulkan untuk membeli peningkatan stat permanen (HP, ATK, DEF, Crit Rate, Speed, Mana) dengan biaya yang meningkat secara eksponensial.
4. **Menempa Senjata (Forging):** Gunakan Gold yang dikumpulkan untuk menempa dan menaikkan level senjata (+1 hingga +10) guna meningkatkan daya serang secara signifikan.

---

## ✨ Fitur Utama
*   **Sistem Tempur Turn-Based Taktis:** Pilih aksi terbaik di setiap giliran:
    *   `ATTACK`: Serangan fisik standar.
    *   `SLASH`: Skill *Vanguard Slash* dengan damage tinggi (220% ATK) menggunakan 20 MP (Cooldown 3 giliran).
    *   `FLEE`: Melarikan diri dari pertempuran kembali ke kota dengan tetap membawa seluruh Gold dan EXP yang diperoleh selama pertempuran.
*   **Upgrade Stat Incremental:** Tingkatkan stat dasar sesuai gaya bermain Anda:
    *   `HP`: +15 per level (Base cost: 10 EXP)
    *   `Mana`: +5 per level (Base cost: 10 EXP)
    *   `Defense`: +1.0 per level (Base cost: 12 EXP)
    *   `Attack`: +1.5 per level (Base cost: 15 EXP)
    *   `Speed`: +2.0 per level (Base cost: 15 EXP)
    *   `Critical Rate`: +1% per level (Base cost: 20 EXP)
    *   *Formula Peningkatan Biaya (Cost Scaling):* $\text{Cost} = \text{Base Cost} \times (1.15^{\text{Level}})$
*   **Stage & Balancing Tingkat Kesulitan:**
    *   **Stage 1 (Grassland):** Musuh Lv. 1 - 3, Boss: *Great Horned Wolf* (Wave 5).
    *   **Stage 2 (Forest):** Musuh Lv. 4 - 10, Boss: *Necromancer* (Wave 5).
    *   **Stage 3 (Obsidian Dungeon):** Musuh Lv. 11 - 15, Boss: *Ogre* (Wave 5).
    *   **Hard Mode:** Gandakan tingkat level musuh, tingkatkan HP musuh 2.5x, dan Attack 1.8x untuk mendapatkan bonus Gold 2.5x serta peningkatan drop rate item legendaris sebesar +15%.
*   **Visual Art & Tinting Dinamis:** Penyesuaian sprite sheet secara modular (misal: musuh zombie menggunakan sprite skeleton yang dimodulasi warna hijau lumut).
*   **UI/UX Responsif:** Tata letak menu kota dan inventori yang diperbesar (ikon tab navigasi berukuran 96px), layar hasil (*result screen*) yang disederhanakan, serta integrasi tombol keluar dan shortcut `ESC` untuk kembali ke Menu Utama.
*   **Sistem Simpan Enkripsi:** Progres permainan disimpan secara otomatis ke dalam berkas `user://save_game.dat` terenkripsi menggunakan kunci rahasia untuk mencegah kecurangan.

---

## 📁 Struktur Proyek
Berikut adalah peta folder utama dalam direktori proyek:
```text
├── assets/                  # Aset gambar, audio, font, dan sprite sheet
├── entities/                # Definis data entitas karakter dan musuh
├── scenes/                  # Semua berkas scene (.tscn)
│   ├── main_menu/           # Scene Menu Utama dan Credits
│   ├── stages/              # Scene arena pertempuran dan wilayah kota
│   └── ui/                  # Panel UI, inventori, dan layar hasil
├── scripts/                 # Logika script GDScript (.gd)
│   └── autoload/            # Script AutoLoad (Singletons) seperti GameManager, InventoryManager, dll.
├── project.godot            # File konfigurasi utama proyek Godot
└── README.md                # Dokumentasi proyek ini
```

---

## 🚀 Cara Menjalankan Game (Development)
1. Pasang **Godot Engine v4.6.2-stable** di komputer Anda.
2. Unduh atau kloning repositori proyek ini.
3. Buka Godot Project Manager, klik **Import**, lalu pilih berkas [project.godot](file:///E:/Project/Chronoguard/project.godot) di dalam folder proyek ini.
4. Klik tombol **Run (F5)** untuk mulai memainkan game langsung dari editor.

---

## 📦 Cara Ekspor Game (Menjadi Windows Executable .exe)
Untuk membuat berkas game agar bisa diunduh atau dimainkan di luar editor:
1. Pastikan Anda telah memasang **Godot Export Templates** versi **4.6.2-stable**. Jika belum, unduh berkas `.tpz` melalui tautan resmi di bawah ini:
   *   [Download Export Templates (GitHub)](https://github.com/godotengine/godot/releases/download/4.6.2-stable/Godot_v4.6.2-stable_export_templates.tpz)
2. Buka Godot Engine, lalu masuk ke menu **Editor -> Manage Export Templates...** di bagian atas.
3. Klik tombol **Install from File** di pojok kiri bawah, lalu pilih berkas `.tpz` yang telah Anda unduh.
4. Setelah terpasang, pergi ke **Project -> Export...**, klik **Add...** lalu pilih **Windows Desktop**.
5. Tentukan nama berkas keluaran (misalnya `Chronoguard.exe`) lalu klik **Export Project...** di bagian bawah.

---

## 📄 Lisensi & Kredit
*   **Engine:** Godot Engine 4.6.2-stable
*   **Programmer & Designer:** DJANU (Pengembang Utama)
*   **Aset Visual:** Aset Pixel Art Retro 2D
