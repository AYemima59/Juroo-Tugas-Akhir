PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS hasil_rekomendasi;
DROP TABLE IF EXISTS jawaban_siswa;
DROP TABLE IF EXISTS kunci_jawaban;
DROP TABLE IF EXISTS pertanyaan;
DROP TABLE IF EXISTS rekomendasi_jurusan;
DROP TABLE IF EXISTS rekomendasi_sekolah;
DROP TABLE IF EXISTS artikel;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;
DROP TABLE IF EXISTS sekolah;
DROP TABLE IF EXISTS jurusan;

CREATE TABLE roles (
    roles_id TEXT PRIMARY KEY,
    role TEXT UNIQUE NOT NULL
);

CREATE TABLE users (
    users_id TEXT PRIMARY KEY,
    nama TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    jenis_kelamin TEXT,
    password TEXT NOT NULL,
    roles_id TEXT,
    FOREIGN KEY (roles_id) REFERENCES roles(roles_id)
);

CREATE TABLE sekolah (
    sekolah_id TEXT PRIMARY KEY,
    nama_sekolah TEXT NOT NULL,
    alamat TEXT NOT NULL,
    tingkat_sekolah TEXT,
    lokasi TEXT
);

CREATE TABLE jurusan (
    jurusan_id TEXT PRIMARY KEY,
    nama_jurusan TEXT NOT NULL,
    deskripsi TEXT
);

CREATE TABLE artikel (
    artikel_id TEXT PRIMARY KEY,
    judul TEXT NOT NULL,
    tanggal TEXT,
    jenis_artikel TEXT,
    deskripsi TEXT
);

CREATE TABLE pertanyaan (
    pertanyaan_id TEXT PRIMARY KEY,
    isi_pertanyaan TEXT NOT NULL
);

CREATE TABLE kunci_jawaban (
    jawaban_id TEXT PRIMARY KEY,
    pertanyaan_id TEXT,
    isi_jawaban TEXT NOT NULL,
    FOREIGN KEY (pertanyaan_id) REFERENCES pertanyaan(pertanyaan_id)
);

CREATE TABLE jawaban_siswa (
    jawabansiswa_id TEXT PRIMARY KEY,
    siswa_id TEXT,
    pertanyaan_id TEXT,
    jawaban_id TEXT,
    FOREIGN KEY (siswa_id) REFERENCES users(users_id),
    FOREIGN KEY (pertanyaan_id) REFERENCES pertanyaan(pertanyaan_id),
    FOREIGN KEY (jawaban_id) REFERENCES kunci_jawaban(jawaban_id)
);

CREATE TABLE rekomendasi_jurusan (
    rekomendasi_jurusan_id TEXT PRIMARY KEY,
    siswa_id TEXT,
    jurusan_id TEXT,
    FOREIGN KEY (siswa_id) REFERENCES users(users_id),
    FOREIGN KEY (jurusan_id) REFERENCES jurusan(jurusan_id)
);

CREATE TABLE rekomendasi_sekolah (
    rekomendasi_sekolah_id TEXT PRIMARY KEY,
    rekomsekolah_id TEXT,
    rekomjurusan_id TEXT,
    sekolah_id TEXT,
    FOREIGN KEY (rekomsekolah_id) REFERENCES rekomendasi_sekolah(rekomendasi_sekolah_id),
    FOREIGN KEY (rekomjurusan_id) REFERENCES rekomendasi_jurusan(rekomendasi_jurusan_id),
    FOREIGN KEY (sekolah_id) REFERENCES sekolah(sekolah_id)
);

CREATE TABLE hasil_rekomendasi (
    hasil_id TEXT PRIMARY KEY,
    jawabansiswa_id TEXT,
    rekomendasi_jurusan_id TEXT,
    rekomendasi_sekolah_id TEXT,
    FOREIGN KEY (jawabansiswa_id) REFERENCES jawaban_siswa(jawabansiswa_id),
    FOREIGN KEY (rekomendasi_jurusan_id) REFERENCES rekomendasi_jurusan(rekomendasi_jurusan_id),
    FOREIGN KEY (rekomendasi_sekolah_id) REFERENCES rekomendasi_sekolah(rekomendasi_sekolah_id)
); 