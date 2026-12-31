<div align="center">

# 🥟 Jajan Pintar 🥥
### Sistem Basis Data Kasir UMKM

![MySQL](https://img.shields.io/badge/MySQL-8.4-4479A1?logo=mysql&logoColor=white)
![Normalisasi](https://img.shields.io/badge/Normalisasi-3NF-success)
![UAS](https://img.shields.io/badge/UAS-Sistem%20Basisdata-orange)

**Salwa Salsabila** · **202512019**<br>
Teknik Informatika · Sekolah Tinggi Teknologi Bontang<br>
Dosen: Ir. Abadi Nugroho, S.Kom., M.Kom.

[🎬 **Tonton Video Demo**](https://youtu.be/GrcP6aN1ovM)

</div>

---

## 📌 Studi Kasus
Jajan Pintar menjual **dimsum kukus** dan **es kelapa**. Sistem ini mencatat penjualan dalam satu alur utama:

> 🙋 Pelanggan membeli → 🧾 Kasir membuat nota → 🛒 Produk dicatat di detail nota → 📊 Laporan

## 🗺️ Rancangan ERD
![ERD Kasir UMKM](ERD_Kasir_UMKM.png)

| Tabel | Isi | Kunci |
|---|---|---|
| `pelanggan` | data pembeli | PK `id_pelanggan` |
| `kasir` | data petugas | PK `id_kasir` |
| `produk` | menu, harga, stok | PK `id_produk` |
| `transaksi` | kepala nota | PK `id_transaksi`, FK pelanggan & kasir |
| `detail_transaksi` | isi nota | PK gabungan `id_transaksi` + `id_produk` (keduanya FK) |

💡 `transaksi` dan `produk` berelasi **Many-to-Many**, lalu dipecah melalui `detail_transaksi`.

## 🧩 Normalisasi
- **1NF** ✅ Satu kolom berisi satu nilai, tiap barang ditulis per baris.
- **2NF** ✅ `jumlah` bergantung pada seluruh PK gabungan, nama produk disimpan di `produk`.
- **3NF** ✅ Data pelanggan dan kasir tidak diulang di nota, total dihitung lewat query.

`harga_satuan` menyimpan harga **saat transaksi**, sehingga nota lama tidak ikut berubah.

## 🛡️ Uji Integritas Data
| Percobaan | Hasil | Penjaga |
|---|---|---|
| Nota untuk pelanggan 99 | ❌ Ditolak (1452) | Foreign Key |
| Hapus pelanggan yang punya nota | ❌ Ditolak (1451) | `ON DELETE RESTRICT` |
| Harga produk negatif | ❌ Ditolak (3819) | `CHECK` |
| Jumlah beli nol | ❌ Ditolak (3819) | `CHECK` |
| Nomor HP kembar | ❌ Ditolak (1062) | `UNIQUE` |

🔁 Penghapusan nota juga diuji: detail ikut terhapus (`ON DELETE CASCADE`), lalu dipulihkan dengan `ROLLBACK`.

## 📊 Query Laporan
| No | Laporan | Teknik | Temuan (data contoh) |
|---|---|---|---|
| Q1 | Rincian penjualan Desember | `JOIN`, `WHERE`, `ORDER BY` | 19 baris penjualan |
| Q2 | Produk terlaris | `SUM`, `GROUP BY`, `HAVING` | Dimsum Udang, omzet Rp90.000 |
| Q3 | Pelanggan berulang | `COUNT`, `AVG`, `HAVING` | Andi, 3 nota, Rp141.000 |
| Q4 | Nota di atas rata-rata | `Subquery` | Nota 5, 3, 9, 7 |
| Q5 | Kinerja kasir | `VIEW` | Fajar, omzet Rp135.000 |

## 🖼️ Bukti Eksekusi Query
<details>
<summary>Hasil Q1</summary>

![Hasil Q1](Q1.png)

</details>

<details>
<summary>Hasil Q2</summary>

![Hasil Q2](Q2.png)

</details>

<details>
<summary>Hasil Q3</summary>

![Hasil Q3](Q3.png)

</details>

<details>
<summary>Hasil Q4</summary>

![Hasil Q4](Q4.png)

</details>

<details>
<summary>Hasil Q5</summary>

![Hasil Q5](Q5.png)

</details>

## 🚀 Cara Menjalankan
> ⚠️ Skrip menghapus database `db_jajan_pintar` jika sudah ada, lalu membuatnya lagi.

```sql
source C:/uas/db_uas_202512019.sql
```

<details>
<summary>🔍 Perintah untuk memeriksa struktur</summary>

```sql
USE db_jajan_pintar;
SHOW TABLES;
DESC transaksi;
SHOW CREATE TABLE detail_transaksi\G
```
</details>

## 📂 Isi Repositori
```
├── README.md
├── ERD_Kasir_UMKM.png
├── db_uas_202512019.sql        # DDL, data contoh, query laporan
└── Q1.png sampai Q5.png  # hasil query laporan
```

---
<div align="center">

*Seluruh data pelanggan dan transaksi adalah data contoh.*

</div>
