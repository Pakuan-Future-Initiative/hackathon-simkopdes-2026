-- Simkopdes local infrastructure: demo seed data
-- Executed automatically by the postgres container after init.sql.

-- Koperasi aktif untuk demo, id-nya sengaja disamakan dengan baris nyata di
-- data_level_koperasi (nomor_induk_koperasi = 'NIKOP-3578-0003') supaya
-- koperasi_profile/koperasi_variables dan datamart tidak merujuk entitas
-- yang berbeda-beda untuk ID yang sama.
INSERT INTO koperasi_profile (id_koperasi, nama_koperasi, jenis_koperasi, wilayah)
VALUES ('NIKOP-3578-0003', 'Koperasi Tani Makmur Abadi', 'Produsen', 'Malang Raya')
ON CONFLICT (id_koperasi) DO NOTHING;

INSERT INTO koperasi_variables (id_koperasi, variable_key, variable_value, variable_type, source)
VALUES
    ('NIKOP-3578-0003', 'komoditas_dominan', 'Sayur Segar Kemasan', 'string', 'seed'),
    ('NIKOP-3578-0003', 'total_produk', '42', 'integer', 'seed'),
    ('NIKOP-3578-0003', 'total_anggota', '406', 'integer', 'seed'),
    ('NIKOP-3578-0003', 'skor_kesiapan_digital', '93', 'integer', 'seed');

INSERT INTO design_templates (
    template_id, template_name, category,
    manifest_object_key, svg_object_key, thumbnail_object_key,
    version, status
)
VALUES (
    'poster_produk_beras_a4',
    'Poster Produk Beras A4',
    'poster',
    'templates/poster_produk_beras_a4/manifest.json',
    'templates/poster_produk_beras_a4/template.svg',
    'templates/poster_produk_beras_a4/thumbnail.png',
    '1.0.0',
    'draft'
)
ON CONFLICT (template_id) DO NOTHING;

INSERT INTO data_level_koperasi (
    nomor_induk_koperasi, nama_koperasi, jenis_koperasi, wilayah, provinsi,
    kabupaten_kota, kecamatan, desa_kelurahan, alamat, status_aktif,
    tanggal_berdiri, jumlah_anggota, nama_pengurus_koperasi, jabatan_pengurus,
    email_pengurus, telepon_pengurus, sektor_usaha, jenis_usaha_utama,
    produk_unggulan, jumlah_produk_aktif, total_transaksi_anggota_bulan_ini,
    nilai_transaksi_bulanan_rp, anggota_aktif_transaksi,
    performa_koperasi_berdasarkan_sektor_usaha, skor_performa,
    volume_produksi_bulanan, satuan_produksi, area_distribusi_utama,
    kanal_penjualan, kemitraan_corptrade, total_rfq_bulan_ini, updated_at
)
VALUES
    ('NIKOP-3273-0001','Koperasi Merah Putih Sejahtera','Konsumen','Bandung Raya','Jawa Barat','Kabupaten Bandung','Cileunyi','Cibiru Hilir','Jl. Raya Cileunyi No. 12','Aktif','2018-03-12',248,'Siti Nurhayati','Ketua','siti.nurhayati@koperasimp.id','0812-3456-7001','Perdagangan','Toko sembako dan kebutuhan anggota','Beras Premium',36,1284,184250000,173,'Sangat Baik',91,7200,'kg','Bandung Timur','Toko koperasi, WhatsApp, CorpTrade','Aktif',8,'2026-07-10'),
    ('NIKOP-3174-0002','Koperasi Digital Nusantara','Jasa','Jabodetabek','DKI Jakarta','Jakarta Selatan','Pasar Minggu','Pejaten Timur','Jl. Siaga Raya No. 8','Aktif','2020-08-20',112,'Andi Prasetyo','Manager','andi.prasetyo@kopdigi.id','0812-3456-7002','Jasa Digital','Layanan pembayaran dan loket digital','Paket Pembayaran PPOB',18,963,98200000,88,'Baik',82,0,'layanan','Jakarta Selatan','Aplikasi, loket, marketplace internal','Uji Coba',14,'2026-07-09'),
    ('NIKOP-3578-0003','Koperasi Tani Makmur Abadi','Produsen','Malang Raya','Jawa Timur','Kabupaten Malang','Pujon','Pandanrejo','Jl. Pertanian No. 21','Aktif','2016-01-10',406,'Bambang Suharto','Ketua','bambang.suharto@tanmakmur.id','0812-3456-7003','Pertanian','Produksi sayuran dan distribusi hasil tani','Sayur Segar Kemasan',42,1510,221450000,268,'Sangat Baik',93,18500,'kg','Malang dan Surabaya','Pasar induk, CorpTrade, RFQ','Aktif',21,'2026-07-08'),
    ('NIKOP-1371-0004','Koperasi Pesisir Mina Jaya','Produsen','Pesisir Barat Sumatera','Sumatera Barat','Kota Padang','Koto Tangah','Pasie Nan Tigo','Jl. Pantai Nelayan No. 5','Aktif','2015-06-04',332,'Yusril Mahendra','Ketua','yusril.mahendra@minajaya.id','0812-3456-7004','Perikanan','Pengolahan hasil laut dan ikan kering','Ikan Teri Kering',27,785,134800000,204,'Baik',79,9200,'kg','Padang dan Bukittinggi','Agen, toko koperasi, WhatsApp','Aktif',9,'2026-07-08'),
    ('NIKOP-7371-0005','Koperasi Wanita Melati Mandiri','Konsumen','Makassar Metropolitan','Sulawesi Selatan','Kota Makassar','Rappocini','Gunung Sari','Jl. Melati No. 33','Aktif','2019-11-15',189,'Nur Aisyah','Ketua','nur.aisyah@melatimandiri.id','0812-3456-7005','Perdagangan','Ritel anggota dan produk UMKM perempuan','Snack Kering UMKM',31,642,76250000,119,'Cukup Baik',72,3100,'pack','Makassar dan Gowa','Toko koperasi, bazar, Instagram','Belum Aktif',6,'2026-07-07'),
    ('NIKOP-6471-0006','Koperasi Sawit Rakyat Mandiri','Produsen','Balikpapan-Samarinda','Kalimantan Timur','Kabupaten Kutai Kartanegara','Tenggarong Seberang','Bangun Rejo','Jl. Perkebunan No. 19','Aktif','2014-09-25',521,'Hendra Wijaya','Ketua','hendra.wijaya@sawitrakyat.id','0812-3456-7006','Perkebunan','Pengumpulan dan distribusi TBS sawit','TBS Sawit',16,1190,367900000,344,'Sangat Baik',90,31000,'kg','Kaltim dan Kalimantan Selatan','Pabrik mitra, CorpTrade','Aktif',17,'2026-07-10'),
    ('NIKOP-5171-0007','Koperasi Serba Usaha Dharma Sedana','Serba Usaha','Bali Selatan','Bali','Kota Denpasar','Denpasar Selatan','Sanur Kauh','Jl. Bypass Ngurah Rai No. 88','Aktif','2017-05-30',275,'I Made Wirawan','Ketua','made.wirawan@dharmasedana.id','0812-3456-7007','Pariwisata & Perdagangan','Produk oleh-oleh dan layanan anggota','Kopi Bali Kemasan',24,903,145650000,192,'Baik',84,4800,'pack','Denpasar, Badung, Gianyar','Toko koperasi, hotel mitra, online','Aktif',11,'2026-07-09'),
    ('NIKOP-1275-0008','Koperasi Kopi Gayo Bersama','Produsen','Dataran Tinggi Gayo','Aceh','Kabupaten Aceh Tengah','Bebesen','Kemili','Jl. Kopi Arabika No. 2','Aktif','2013-02-18',684,'Rahmat Hidayat','Ketua','rahmat.hidayat@kopigayo.id','0812-3456-7008','Perkebunan','Pengolahan kopi arabika dan pemasaran','Kopi Arabika Gayo',38,1425,429300000,421,'Sangat Baik',95,27500,'kg','Aceh, Medan, Jakarta','Eksportir, CorpTrade, marketplace','Aktif',24,'2026-07-10'),
    ('NIKOP-3671-0009','Koperasi Laut Biru Sentosa','Produsen','Banten Pesisir','Banten','Kota Cilegon','Pulomerak','Suralaya','Jl. Pelabuhan No. 14','Aktif','2021-04-05',156,'Dewi Lestari','Manager','dewi.lestari@lautbiru.id','0812-3456-7009','Perikanan','Produk olahan ikan dan distribusi dingin','Bakso Ikan Beku',22,480,60450000,93,'Cukup Baik',70,1800,'kg','Cilegon, Serang, Tangerang','Cold chain lokal, WhatsApp','Uji Coba',5,'2026-07-06'),
    ('NIKOP-3374-0010','Koperasi Batik Lestari Solo','Produsen','Solo Raya','Jawa Tengah','Kota Surakarta','Laweyan','Sondakan','Jl. Batik No. 45','Aktif','2012-10-03',213,'Retno Wulandari','Ketua','retno.wulandari@batiklestari.id','0812-3456-7010','Industri Kreatif','Produksi batik dan aksesoris kain','Kain Batik Tulis',29,557,112750000,137,'Baik',80,1250,'lembar','Solo, Yogyakarta, Semarang','Galeri, pameran, marketplace','Aktif',13,'2026-07-07'),
    ('NIKOP-3573-0011','Koperasi Susu Ternak Sejahtera','Produsen','Malang Raya','Jawa Timur','Kabupaten Malang','Poncokusumo','Ngadas','Jl. Peternakan No. 7','Aktif','2011-12-11',742,'Agus Santoso','Ketua','agus.santoso@susuternak.id','0812-3456-7011','Peternakan','Produksi susu segar dan olahan susu','Susu Pasteurisasi',33,1882,314600000,509,'Sangat Baik',92,22100,'liter','Malang dan Pasuruan','Retail dingin, sekolah mitra, CorpTrade','Aktif',19,'2026-07-10'),
    ('NIKOP-3276-0012','Koperasi Kreatif Sunda Rahayu','Jasa','Priangan Timur','Jawa Barat','Kota Tasikmalaya','Cihideung','Argasari','Jl. Kerajinan No. 17','Aktif','2019-02-22',124,'Rina Kurniasih','Ketua','rina.kurniasih@sundarahayu.id','0812-3456-7012','Industri Kreatif','Kerajinan bordir dan jasa pelatihan','Bordir Tasik',21,335,38950000,67,'Cukup Baik',68,850,'pcs','Tasikmalaya dan Garut','Galeri, komunitas, online','Belum Aktif',4,'2026-07-05'),
    ('NIKOP-2171-0013','Koperasi Maritim Kepri Jaya','Produsen','Kepulauan Riau','Kepulauan Riau','Kota Batam','Batu Aji','Tanjung Uncang','Jl. Maritim No. 26','Aktif','2018-07-19',298,'Muhammad Fadli','Ketua','muhammad.fadli@keprijaya.id','0812-3456-7013','Perikanan','Pengolahan seafood dan logistik maritim','Udang Beku',26,710,187900000,184,'Baik',81,7600,'kg','Batam, Bintan, Singapura','Cold storage, CorpTrade','Aktif',15,'2026-07-08'),
    ('NIKOP-3471-0014','Koperasi Angkutan Mandiri Jogja','Jasa','DIY','DI Yogyakarta','Kota Yogyakarta','Umbulharjo','Sorosutan','Jl. Transportasi No. 9','Aktif','2020-01-14',178,'Slamet Riyadi','Manager','slamet.riyadi@angkutanmandiri.id','0812-3456-7014','Transportasi','Layanan angkutan barang anggota','Jasa Distribusi Lokal',12,423,52100000,101,'Cukup Baik',73,0,'layanan','Yogyakarta dan Sleman','Aplikasi, telepon, loket koperasi','Uji Coba',7,'2026-07-07'),
    ('NIKOP-5271-0015','Koperasi Tenun Sasak Gemilang','Produsen','Lombok','Nusa Tenggara Barat','Kabupaten Lombok Tengah','Praya','Puyung','Jl. Tenun No. 11','Aktif','2016-08-29',267,'Lalu Arifin','Ketua','lalu.arifin@sasakgemilang.id','0812-3456-7015','Industri Kreatif','Produksi kain tenun dan cinderamata','Tenun Sasak',18,462,85350000,142,'Baik',78,920,'lembar','Lombok, Bali, Surabaya','Galeri wisata, hotel mitra','Aktif',10,'2026-07-06'),
    ('NIKOP-5371-0016','Koperasi Jagung Flobamora','Produsen','Kupang Raya','Nusa Tenggara Timur','Kabupaten Kupang','Fatuleu','Camplong II','Jl. Jagung No. 4','Aktif','2015-03-08',385,'Maria Yosephine','Ketua','maria.yosephine@flobamora.id','0812-3456-7016','Pertanian','Produksi jagung pipil dan distribusi pakan','Jagung Pipil Kering',20,696,126400000,231,'Baik',77,15400,'kg','Kupang dan Timor Tengah Selatan','Pakan ternak, RFQ, CorpTrade','Aktif',12,'2026-07-09'),
    ('NIKOP-3275-0017','Koperasi Simpan Pinjam Amanah','Simpan Pinjam','Bogor Raya','Jawa Barat','Kota Bogor','Bogor Utara','Tegal Gundil','Jl. Amanah No. 30','Aktif','2010-05-17',916,'Ahmad Fauzi','Ketua','ahmad.fauzi@kspamanah.id','0812-3456-7017','Keuangan Mikro','Simpan pinjam anggota dan pembiayaan mikro','Pembiayaan Usaha Mikro',9,2575,508200000,692,'Sangat Baik',88,0,'layanan','Bogor Raya','Loket, aplikasi anggota','Belum Aktif',3,'2026-07-10'),
    ('NIKOP-6472-0018','Koperasi Energi Desa Mandiri','Jasa','Kalimantan Timur','Kalimantan Timur','Kota Balikpapan','Balikpapan Utara','Karang Joang','Jl. Energi No. 6','Aktif','2022-02-02',98,'Yuliana Sari','Manager','yuliana.sari@energidesa.id','0812-3456-7018','Energi & Utilitas','Layanan energi komunitas dan pembayaran','Token Listrik Kolektif',11,388,44200000,74,'Cukup Baik',69,0,'layanan','Balikpapan Utara','Loket digital, WA, aplikasi','Uji Coba',8,'2026-07-08'),
    ('NIKOP-1671-0019','Koperasi Karet Musi Makmur','Produsen','Sumatera Selatan','Sumatera Selatan','Kabupaten Musi Banyuasin','Sekayu','Kayuara','Jl. Karet No. 23','Aktif','2014-04-21',604,'Rudi Hartono','Ketua','rudi.hartono@musimakmur.id','0812-3456-7019','Perkebunan','Pengumpulan karet rakyat dan distribusi bahan baku','Bokar Karet',14,1008,276900000,377,'Baik',83,24800,'kg','Palembang dan Jambi','Pabrik mitra, CorpTrade','Aktif',16,'2026-07-09'),
    ('NIKOP-1871-0020','Koperasi Lada Lampung Berkah','Produsen','Lampung','Lampung','Kabupaten Lampung Timur','Sukadana','Pasar Sukadana','Jl. Lada No. 15','Aktif','2017-07-07',344,'Sri Wahyuni','Ketua','sri.wahyuni@ladaberkah.id','0812-3456-7020','Perkebunan','Pengolahan lada hitam dan lada putih','Lada Hitam',17,604,157700000,205,'Baik',76,6400,'kg','Lampung, Banten, Jakarta','Agen, RFQ, marketplace','Aktif',13,'2026-07-07'),
    ('NIKOP-6171-0021','Koperasi Ikan Kapuas Mandiri','Produsen','Kalimantan Barat','Kalimantan Barat','Kota Pontianak','Pontianak Timur','Tanjung Hulu','Jl. Kapuas No. 28','Aktif','2020-09-01',221,'Indra Gunawan','Ketua','indra.gunawan@kapuasmandiri.id','0812-3456-7021','Perikanan','Budidaya ikan air tawar dan olahan','Ikan Patin Segar',23,515,71900000,130,'Cukup Baik',71,3900,'kg','Pontianak dan Kubu Raya','Pasar lokal, cold chain kecil','Belum Aktif',5,'2026-07-06'),
    ('NIKOP-7171-0022','Koperasi Kelapa Minahasa Prima','Produsen','Sulawesi Utara','Sulawesi Utara','Kabupaten Minahasa Utara','Airmadidi','Sukur','Jl. Kelapa No. 18','Aktif','2016-06-16',478,'Grace Mandagi','Ketua','grace.mandagi@minahasaprima.id','0812-3456-7022','Perkebunan','Pengolahan kelapa dan produk turunannya','Minyak Kelapa Murni',28,825,203500000,297,'Baik',85,11200,'liter','Manado dan Bitung','Distributor, CorpTrade, RFQ','Aktif',18,'2026-07-09'),
    ('NIKOP-7571-0023','Koperasi Cokelat Tadulako','Produsen','Sulawesi Tengah','Sulawesi Tengah','Kabupaten Sigi','Dolo','Kotapulu','Jl. Kakao No. 13','Aktif','2015-10-12',367,'Anwar Saleh','Ketua','anwar.saleh@cokelattadulako.id','0812-3456-7023','Perkebunan','Fermentasi kakao dan produk cokelat','Biji Kakao Fermentasi',19,690,171250000,218,'Baik',79,8700,'kg','Palu, Makassar, Surabaya','Pabrik cokelat, CorpTrade','Aktif',14,'2026-07-08'),
    ('NIKOP-8171-0024','Koperasi Rempah Maluku Jaya','Produsen','Maluku','Maluku','Kota Ambon','Sirimau','Batu Merah','Jl. Rempah No. 20','Aktif','2013-12-09',296,'Farida Pattiasina','Ketua','farida.pattiasina@malukujaya.id','0812-3456-7024','Perkebunan','Pengumpulan pala, cengkeh, dan rempah','Pala Kering',25,572,139400000,166,'Baik',78,5100,'kg','Ambon, Ternate, Surabaya','Agen rempah, RFQ','Aktif',11,'2026-07-07'),
    ('NIKOP-9171-0025','Koperasi Sagu Papua Sejahtera','Produsen','Papua','Papua','Kabupaten Jayapura','Sentani','Hinekombe','Jl. Sagu No. 3','Aktif','2018-11-23',254,'Matius Wenda','Ketua','matius.wenda@sagupapua.id','0812-3456-7025','Pangan Lokal','Produksi tepung sagu dan olahan pangan lokal','Tepung Sagu',15,438,68900000,139,'Cukup Baik',70,6200,'kg','Jayapura dan sekitarnya','Pasar lokal, koperasi mitra','Belum Aktif',6,'2026-07-06')
ON CONFLICT (nomor_induk_koperasi) DO NOTHING;
