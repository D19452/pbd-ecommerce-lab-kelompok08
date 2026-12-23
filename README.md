# Relational Database Engineering with MySQL — Kelompok 08

Repositori pengumpulan Praktikum **Perancangan Basis Data** (*E-Commerce Order Management System* — Database `ecommerce_lab`), Program Studi Teknologi Informasi, Universitas Yarsi Pratama.

---

## 1. Identitas Kelompok & Parameter

| Atribut | Keterangan |
| :--- | :--- |
| **Nomor Kelompok (`K`)** | `08` |
| **Driver** | Damar Jalu Barqiansyah (`250702027`) |
| **Navigator** | Fira Chiara Dwi Chatlina (`250702009`) |
| **Kota Driver** | Tangerang |
| **Parameter Eksekusi (`HARGA_UNIK` / `STOK_UNIK` / `QTY_UNIK`)** | `Rp420.000` / `4` unit / `2` unit |
| **Database** | `ecommerce_lab` (6 tabel InnoDB berelasi) |

---

## 2. Spesifikasi Lingkungan

* **DBMS Engine:** MySQL Community Server `8.4.3` (GPL)
* **Antarmuka Eksekusi:** Windows Command Prompt (`mysql -u root -p`, 100% terminal tanpa GUI)
* **Sistem Operasi:** Microsoft Windows 11 (`Version 10.0.26300.10251`)
* **Tanggal Eksekusi:** 23 Desember 2026

---

## 3. Struktur Direktori Repositori

```text
pbd-ecommerce-lab-kelompok08/
├── README.md
├── sql/
│   ├── 01_schema_ddl.sql
│   ├── 02_seed_data.sql
│   ├── 03_guided_lab.sql
│   └── 04_tantangan_anti_ai.sql
├── screenshots/
│   ├── SC-1.png ... SC-12.png
│   └── T-1.png ... T-7.png
└── laporan/
    └── Laporan_Kelompok08.pdf
```

---

## 4. Ringkasan Hasil & Galeri Verifikasi Tantangan Mandiri (T-1 s.d. T-7)

| Kode | Fokus Uji | Hasil Eksekusi Kelompok 08 |
| :--- | :--- | :--- |
| **T-1** | Audit Ghost Customer | 1 pelanggan pasif: **Hana Aulia** (`customer_id = 8`); `INNER JOIN` hanya mengembalikan 8 pelanggan yang bertransaksi. |
| **T-2** | Revenue Duplication Bug | Query cacat: **Rp24.750.000** vs Pendapatan Riil: **Rp12.375.000** (2× lipat karena setiap pesanan `COMPLETED`+`PAID` memiliki 2 baris `order_items`). Nominal duplikat: **Rp375.000** (2 transaksi: Order 3 & 10). |
| **T-3** | Deteksi Mismatch Pembayaran | `order_id = 14` terisolasi berstatus **`MISMATCH`** (`order_total = Rp990.000`, `payment_amount = Rp980.000`, selisih tepat **Rp10.000**). |
| **T-4** | Historical Price Drift (+25%) | Harga katalog baru `Kit Praktikum K08`: **Rp525.000**; harga historis di `order_items.unit_price` tetap terlindungi di **Rp420.000** (selisih Rp105.000). |
| **T-5** | Jebakan `NOT IN (..., NULL)` | Menghasilkan **0 baris (`Empty set`)** akibat *Three-Valued Logic* (`UNKNOWN` pada `phone <> NULL`). |
| **T-6** | Segmentasi Stok Kritis (`<= 5`) | **Ya, muncul.** `Kit Praktikum K08` (`stock = 4`) masuk daftar 4 produk prioritas dengan label **`KRITIS`**. |
| **T-7** | `EXPLAIN` Des 2026 & Full-Text vs `LIKE` | Kedua query `EXPLAIN` memakai `type: ALL` (10 baris) karena kolom `status` tidak disertakan pada indeks komposit `idx_order_status_date`, namun rentang SARGable menurunkan `filtered` dari `100.00` ke `11.11`. Pencarian Boolean `+laptop -tas` dan `LIKE` sama-sama mengembalikan **`Laptop Pro`**. |

### Bukti Visual Tantangan Mandiri

#### T-1 — Ghost Customer
![T-1](screenshots/T-1.png)

#### T-2 — Revenue Duplication Bug & Perbaikan
![T-2](screenshots/T-2.png)

#### T-3 — Deteksi Mismatch Pembayaran (Selisih Rp10.000)
![T-3](screenshots/T-3.png)

#### T-4 — Historical Price Drift (+25%)
![T-4](screenshots/T-4.png)

#### T-5 — Jebakan `NOT IN` Terhadap `NULL`
![T-5](screenshots/T-5.png)

#### T-6 — Segmentasi Stok Kritis
![T-6](screenshots/T-6.png)

#### T-7 — Optimasi Rentang Waktu & Boolean Full-Text vs `LIKE`
![T-7](screenshots/T-7.png)

---

## 5. Cara Push ke GitHub

```bash
git init
git add .
git commit -m "Selesai praktikum 120 menit: DDL, lab terpandu, tantangan anti-AI, dan screenshot"
git branch -M main
git remote add origin https://github.com/USERNAME/pbd-ecommerce-lab-kelompok08.git
git push -u origin main
```
