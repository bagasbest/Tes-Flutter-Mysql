# Setup Login dan Koneksi XAMPP (Local PHP + MySQL)

Panduan singkat dari nol sampai aplikasi Flutter terhubung ke XAMPP, bisa login, reset password, dan memuat daftar dosen.

## 1) Salin sigma_backend ke htdocs

Folder sigma_backend ada di `sigma_backend/` (di root project).

- Mac (XAMPP default di /Applications/XAMPP):
```bash
cp -R sigma_backend /Applications/XAMPP/htdocs/
```

- Windows:
```
C:\xampp\htdocs\sigma_backend
```

- Linux (LAMPP):
```bash
sudo cp -R sigma_backend /opt/lampp/htdocs/
```

Setelah disalin, pastikan bisa diakses: `http://localhost/sigma_backend/api/login.php` → akan tampil "Method not allowed" untuk GET (normal).

## 2) Konfigurasi database MySQL (phpMyAdmin)

Buat database dan tabel minimal berikut (samakan dengan struktur Anda):

```sql
CREATE DATABASE IF NOT EXISTS sigma_db;
USE sigma_db;

-- Users
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  user_type VARCHAR(50) NOT NULL,        -- 'student' | 'lecturer' | 'admin'
  phone_number VARCHAR(20),
  email VARCHAR(100) UNIQUE,
  username VARCHAR(50) UNIQUE,
  password VARCHAR(255) NOT NULL         -- bcrypt atau plaintext (akan dimigrasi otomatis)
);

-- Majors (fakultas/jurusan)
CREATE TABLE IF NOT EXISTS majors (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(100) NOT NULL
);

-- Study Programs (prodi)
CREATE TABLE IF NOT EXISTS study_programs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  major_id INT NOT NULL,
  title VARCHAR(100) NOT NULL,
  KEY (major_id)
);

-- Lecturers (dosen)
CREATE TABLE IF NOT EXISTS lecturers (
  employee_number INT PRIMARY KEY,       -- NIK
  user_id INT NOT NULL,                  -- relasi ke users.id (lecturer)
  study_program_id INT NOT NULL,
  expertise VARCHAR(100),
  kuota_bimbingan INT DEFAULT 10
);
```

Isi data sample sesuai kebutuhan (users untuk login, dan lecturers untuk daftar dosen).

## 3) Konfigurasi koneksi DB

Edit `sigma_backend/db_config.php` jika password MySQL Anda tidak kosong:

```php
$host = 'localhost';
$dbname = 'sigma_db';
$username = 'root';
$password = ''; // ganti jika MySQL Anda pakai password
```

## 4) Jalankan XAMPP

Start Apache + MySQL dari XAMPP Control Panel.

## 5) Siapkan Flutter client

### a. Base URL
Edit `lib/services/api_service.dart`:

```dart
// Emulator Android
static const String baseUrl = 'http://10.0.2.2/sigma_backend';
// HP fisik: ganti ke IP PC, contoh:
// static const String baseUrl = 'http://192.168.1.100/sigma_backend';
```

Pastikan HP dan PC satu Wi‑Fi jika pakai HP fisik.

### b. Izin cleartext HTTP (Android)
Tambahkan di `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
    <uses-permission android:name="android.permission.INTERNET"/>
    <application
        android:usesCleartextTraffic="true"
        ...>
    </application>
</manifest>
```

## 6) Uji backend (opsional via curl)

Login API:
```bash
curl -X POST http://localhost/sigma_backend/api/login.php \
  -H 'Content-Type: application/json' \
  -d '{"username":"budisantoso","password":"Abc?1234"}'
```

Daftar dosen API:
```bash
curl 'http://localhost/sigma_backend/api/supervisors.php'
```

Reset password API:
```bash
curl -X POST http://localhost/sigma_backend/api/forgot_password.php \
  -H 'Content-Type: application/json' \
  -d '{"email":"budi.santoso@example.com","new_password":"passwordBaru"}'
```

## 7) Jalankan aplikasi Flutter

```bash
flutter clean
flutter pub get
flutter run
```

Login menggunakan data `users` (contoh `budisantoso` / `Abc?1234`).

## 8) Catatan password & keamanan

- Backend login mengenali 2 kondisi password:
  - Jika field `users.password` sudah bcrypt (`$2y$...`) → diverifikasi `password_verify`.
  - Jika masih plaintext → login tetap bisa, dan backend akan otomatis memigrasi ke bcrypt setelah login pertama (auto‑rehash).
- Endpoint lupa password (`forgot_password.php`) selalu menyimpan password baru sebagai bcrypt.

## 9) Halaman & fitur yang sudah terhubung

- Login (`login.php`) → sukses akan menuju pemilihan dosen.
- Lupa password (`forgot_password.php`) → input email + password baru.
- Daftar dosen (`supervisors.php`) → `request_supervisor_screen.dart` menampilkan data dari DB, bisa search Nama/NIK dan filter (major, prodi, expertise) serta reset filter.
- Pilih dosen → wajib isi judul TA → diarahkan ke halaman pending dan nama dosen yang dipilih akan ditampilkan.

## 10) Troubleshooting cepat

- "Connection refused" / "Failed host lookup": pastikan Apache & MySQL running, baseUrl benar, dan untuk HP fisik gunakan IP PC.
- GET `login.php` menampilkan "Method not allowed": normal (endpoint membutuhkan POST).
- 401 saat login: username/password salah (lihat pesan popup). Jika Anda yakin benar, cek spasi, huruf besar/kecil, atau pastikan user ada di tabel `users`.
- Tidak muncul daftar dosen: buka `http://localhost/sigma_backend/api/supervisors.php` untuk melihat error; pastikan relasi `lecturers.user_id`, `lecturers.study_program_id`, `study_programs.major_id` benar.

## Referensi cepat URL

- Login: `http://localhost/sigma_backend/api/login.php`
- Dosen: `http://localhost/sigma_backend/api/supervisors.php`
- Reset password: `http://localhost/sigma_backend/api/forgot_password.php`

