-- Simkopdes local infrastructure: initial schema
-- Executed automatically by the postgres container on first startup.

CREATE TABLE IF NOT EXISTS koperasi_profile (
    id_koperasi     VARCHAR(20) PRIMARY KEY,
    nama_koperasi   VARCHAR(255) NOT NULL,
    jenis_koperasi  VARCHAR(100),
    wilayah         VARCHAR(255),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS koperasi_variables (
    id              SERIAL PRIMARY KEY,
    id_koperasi     VARCHAR(20) NOT NULL REFERENCES koperasi_profile(id_koperasi),
    variable_key    VARCHAR(100) NOT NULL,
    variable_value  TEXT,
    variable_type   VARCHAR(50),
    source          VARCHAR(100),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS design_templates (
    template_id             VARCHAR(100) PRIMARY KEY,
    template_name           VARCHAR(255) NOT NULL,
    category                VARCHAR(100),
    manifest_object_key     TEXT,
    svg_object_key          TEXT,
    thumbnail_object_key    TEXT,
    version                 VARCHAR(20),
    status                  VARCHAR(50),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Datamart tingkat koperasi untuk Studio SIMKOPDES (profil, kelembagaan,
-- usaha, dan metrik performa per koperasi).
CREATE TABLE IF NOT EXISTS data_level_koperasi (
    nomor_induk_koperasi                        TEXT PRIMARY KEY,
    nama_koperasi                               TEXT,
    jenis_koperasi                              TEXT,
    wilayah                                     TEXT,
    provinsi                                    TEXT,
    kabupaten_kota                              TEXT,
    kecamatan                                   TEXT,
    desa_kelurahan                              TEXT,
    alamat                                      TEXT,
    status_aktif                                TEXT,
    tanggal_berdiri                             TEXT,
    jumlah_anggota                              INTEGER,
    nama_pengurus_koperasi                      TEXT,
    jabatan_pengurus                            TEXT,
    email_pengurus                              TEXT,
    telepon_pengurus                            TEXT,
    sektor_usaha                                TEXT,
    jenis_usaha_utama                           TEXT,
    produk_unggulan                             TEXT,
    jumlah_produk_aktif                         INTEGER,
    total_transaksi_anggota_bulan_ini           INTEGER,
    nilai_transaksi_bulanan_rp                  INTEGER,
    anggota_aktif_transaksi                     INTEGER,
    performa_koperasi_berdasarkan_sektor_usaha  TEXT,
    skor_performa                               INTEGER,
    volume_produksi_bulanan                     INTEGER,
    satuan_produksi                             TEXT,
    area_distribusi_utama                       TEXT,
    kanal_penjualan                             TEXT,
    kemitraan_corptrade                         TEXT,
    total_rfq_bulan_ini                         INTEGER,
    updated_at                                  TEXT
);

CREATE INDEX IF NOT EXISTS idx_data_level_koperasi_nama ON data_level_koperasi (nama_koperasi);
CREATE INDEX IF NOT EXISTS idx_data_level_koperasi_kabupaten ON data_level_koperasi (kabupaten_kota);
CREATE INDEX IF NOT EXISTS idx_data_level_koperasi_kecamatan ON data_level_koperasi (kecamatan);
CREATE INDEX IF NOT EXISTS idx_data_level_koperasi_jenis ON data_level_koperasi (jenis_koperasi);
CREATE INDEX IF NOT EXISTS idx_data_level_koperasi_sektor ON data_level_koperasi (sektor_usaha);
