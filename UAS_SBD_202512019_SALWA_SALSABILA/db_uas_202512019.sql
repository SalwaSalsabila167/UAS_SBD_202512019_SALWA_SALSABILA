-- UAS Sistem Basisdata - Sistem Kasir UMKM "Jajan Pintar"
-- Nama : SALWA SALSABILA
-- NIM  : 202512019
-- PERHATIAN: baris DROP menghapus database db_jajan_pintar yang sudah ada.
DROP DATABASE IF EXISTS db_jajan_pintar;
CREATE DATABASE db_jajan_pintar;
USE db_jajan_pintar;

-- ============ DDL ============
CREATE TABLE pelanggan (
  id_pelanggan   INT AUTO_INCREMENT PRIMARY KEY,
  nama_pelanggan VARCHAR(100) NOT NULL,
  no_hp          VARCHAR(15)  NOT NULL UNIQUE,
  alamat         VARCHAR(150) NOT NULL DEFAULT 'Bontang',
  tgl_daftar     DATE         NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

CREATE TABLE kasir (
  id_kasir   INT AUTO_INCREMENT PRIMARY KEY,
  nama_kasir VARCHAR(100) NOT NULL,
  username   VARCHAR(30)  NOT NULL UNIQUE,
  shift      VARCHAR(10)  NOT NULL DEFAULT 'Pagi',
  CONSTRAINT chk_shift CHECK (shift IN ('Pagi','Siang','Malam'))
) ENGINE=InnoDB;

CREATE TABLE produk (
  id_produk   INT AUTO_INCREMENT PRIMARY KEY,
  nama_produk VARCHAR(100) NOT NULL UNIQUE,
  kategori    VARCHAR(10)  NOT NULL,
  harga       INT          NOT NULL,
  stok        INT          NOT NULL DEFAULT 0,
  CONSTRAINT chk_kategori CHECK (kategori IN ('Makanan','Minuman')),
  CONSTRAINT chk_harga CHECK (harga > 0),
  CONSTRAINT chk_stok CHECK (stok >= 0)
) ENGINE=InnoDB;

CREATE TABLE transaksi (
  id_transaksi  INT AUTO_INCREMENT PRIMARY KEY,
  id_pelanggan  INT         NOT NULL,
  id_kasir      INT         NOT NULL,
  tgl_transaksi DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  metode_bayar  VARCHAR(10) NOT NULL DEFAULT 'Tunai',
  CONSTRAINT chk_metode CHECK (metode_bayar IN ('Tunai','QRIS','Transfer')),
  CONSTRAINT fk_trx_pelanggan FOREIGN KEY (id_pelanggan)
    REFERENCES pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_trx_kasir FOREIGN KEY (id_kasir)
    REFERENCES kasir(id_kasir) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Tabel penghubung relasi M:N antara transaksi dan produk
CREATE TABLE detail_transaksi (
  id_transaksi INT NOT NULL,
  id_produk    INT NOT NULL,
  jumlah       INT NOT NULL DEFAULT 1,
  harga_satuan INT NOT NULL,   -- harga saat transaksi terjadi
  PRIMARY KEY (id_transaksi, id_produk),
  CONSTRAINT chk_jumlah CHECK (jumlah > 0),
  CONSTRAINT chk_harga_satuan CHECK (harga_satuan > 0),
  CONSTRAINT fk_det_trx FOREIGN KEY (id_transaksi)
    REFERENCES transaksi(id_transaksi) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_det_produk FOREIGN KEY (id_produk)
    REFERENCES produk(id_produk) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============ DML ============
INSERT INTO pelanggan (nama_pelanggan,no_hp,alamat,tgl_daftar) VALUES
('Andi Saputra','081200000001','Bontang Utara','2026-11-01'),
('Siti Rahma','081200000002','Bontang Selatan','2026-11-02'),
('Budi Santoso','081200000003','Bontang Barat','2026-11-05'),
('Dewi Lestari','081200000004','Bontang Utara','2026-11-10'),
('Rizky Maulana','081200000005','Bontang Selatan','2026-11-12'),
('Nur Aisyah','081200000006','Bontang Barat','2026-11-20');

INSERT INTO kasir (nama_kasir,username,shift) VALUES
('Fajar','fajar','Pagi'),('Lina','lina','Siang'),('Yoga','yoga','Malam'),
('Putri','putri','Pagi'),('Hendra','hendra','Siang');

INSERT INTO produk (nama_produk,kategori,harga,stok) VALUES
('Dimsum Ayam','Makanan',12000,100),
('Dimsum Udang','Makanan',15000,80),
('Dimsum Keju','Makanan',14000,70),
('Dimsum Mix','Makanan',16000,60),
('Es Kelapa Original','Minuman',8000,90),
('Es Kelapa Gula Aren','Minuman',10000,75),
('Es Kelapa Susu','Minuman',12000,50);

INSERT INTO transaksi (id_pelanggan,id_kasir,tgl_transaksi,metode_bayar) VALUES
(1,1,'2026-12-01 09:15:00','Tunai'),
(2,2,'2026-12-02 13:20:00','QRIS'),
(3,3,'2026-12-03 19:05:00','Tunai'),
(1,4,'2026-12-05 10:00:00','QRIS'),
(4,5,'2026-12-07 14:30:00','Transfer'),
(5,1,'2026-12-10 08:45:00','Tunai'),
(2,2,'2026-12-12 15:10:00','QRIS'),
(6,3,'2026-12-15 20:00:00','Tunai'),
(1,1,'2026-12-18 09:40:00','QRIS'),
(3,4,'2026-12-20 11:25:00','Tunai');

INSERT INTO detail_transaksi VALUES
(1,1,2,12000),(1,5,2,8000),
(2,2,1,15000),(2,6,1,10000),
(3,4,3,16000),(3,7,2,12000),
(4,3,2,14000),(4,5,1,8000),
(5,1,4,12000),(5,6,4,10000),
(6,2,2,15000),
(7,4,2,16000),(7,7,2,12000),
(8,1,1,12000),(8,5,1,8000),
(9,2,3,15000),(9,6,2,10000),
(10,3,1,14000),(10,7,1,12000);

-- ============ QUERY LAPORAN ============

-- Q1. JOIN 5 tabel + WHERE + ORDER BY: rincian penjualan Desember 2026
SELECT t.id_transaksi, t.tgl_transaksi, p.nama_pelanggan, k.nama_kasir,
       pr.nama_produk, d.jumlah, d.jumlah*d.harga_satuan AS subtotal
FROM transaksi t
JOIN pelanggan p ON p.id_pelanggan=t.id_pelanggan
JOIN kasir k ON k.id_kasir=t.id_kasir
JOIN detail_transaksi d ON d.id_transaksi=t.id_transaksi
JOIN produk pr ON pr.id_produk=d.id_produk
WHERE t.tgl_transaksi >= '2026-12-01' AND t.tgl_transaksi < '2027-01-01'
ORDER BY t.tgl_transaksi, pr.nama_produk;

-- Q2. SUM + GROUP BY + HAVING: produk terjual minimal 5 porsi/gelas
SELECT pr.nama_produk, SUM(d.jumlah) AS total_terjual,
       SUM(d.jumlah*d.harga_satuan) AS omzet
FROM detail_transaksi d
JOIN produk pr ON pr.id_produk=d.id_produk
GROUP BY pr.id_produk, pr.nama_produk
HAVING SUM(d.jumlah) >= 5
ORDER BY omzet DESC;

-- Q3. COUNT + AVG + HAVING: pelanggan yang belanja lebih dari sekali
SELECT p.nama_pelanggan, COUNT(*) AS jumlah_transaksi,
       SUM(x.total) AS total_belanja, ROUND(AVG(x.total)) AS rata_rata
FROM pelanggan p
JOIN transaksi t ON t.id_pelanggan=p.id_pelanggan
JOIN (SELECT id_transaksi, SUM(jumlah*harga_satuan) AS total
      FROM detail_transaksi GROUP BY id_transaksi) x
  ON x.id_transaksi=t.id_transaksi
GROUP BY p.id_pelanggan, p.nama_pelanggan
HAVING COUNT(*) > 1
ORDER BY total_belanja DESC;

-- Q4. Subquery: transaksi bernilai di atas rata-rata
SELECT id_transaksi, SUM(jumlah*harga_satuan) AS total
FROM detail_transaksi
GROUP BY id_transaksi
HAVING total > (SELECT AVG(total) FROM
   (SELECT SUM(jumlah*harga_satuan) AS total
    FROM detail_transaksi GROUP BY id_transaksi) r)
ORDER BY total DESC;

-- Q5. VIEW: laporan kinerja kasir
CREATE OR REPLACE VIEW v_kinerja_kasir AS
SELECT k.id_kasir, k.nama_kasir, k.shift,
       COUNT(DISTINCT t.id_transaksi) AS jumlah_transaksi,
       SUM(d.jumlah*d.harga_satuan) AS omzet
FROM kasir k
JOIN transaksi t ON t.id_kasir=k.id_kasir
JOIN detail_transaksi d ON d.id_transaksi=t.id_transaksi
GROUP BY k.id_kasir, k.nama_kasir, k.shift;

SELECT * FROM v_kinerja_kasir ORDER BY omzet DESC;
