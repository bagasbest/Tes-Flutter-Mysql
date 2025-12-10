# Setup Backend untuk Flutter App

## Instruksi Setup

### 1. Install XAMPP
Pastikan XAMPP sudah terinstall dan MySQL serta Apache berjalan.

### 2. Copy Folder Backend
Copy folder `backend` dari project Flutter ke folder `htdocs` di XAMPP.

Struktur folder setelah dicopy:
```
C:\xampp\htdocs\sigma_backend\
├── api/
│   └── login.php
└── db_config.php
```

### 3. Konfigurasi Database
Pastikan database `sigma_db` sudah ada di phpMyAdmin. Buka `db_config.php` untuk mengatur kredensial database:

```php
$host = 'localhost';
$dbname = 'sigma_db';
$username = 'root';
$password = ''; // Ubah jika password MySQL tidak kosong
```

### 4. Test API
Buka browser dan akses:
```
http://localhost/sigma_backend/api/login.php
```

Seharusnya muncul error "Method not allowed" (ini normal karena perlu POST request).

### 5. Konfigurasi IP Address di Flutter

#### Untuk Android Emulator:
Di file `lib/services/api_service.dart`, gunakan:
```dart
static const String baseUrl = 'http://10.0.2.2';
```

#### Untuk Android Real Device (HP):
1. Pastikan HP dan PC dalam jaringan WiFi yang sama
2. Cari IP address PC:
   - Windows: Jalankan `ipconfig` di CMD
   - Mac/Linux: Jalankan `ifconfig` di Terminal
3. Gunakan IP tersebut, contoh:
```dart
static const String baseUrl = 'http://192.168.1.100';
```

### 6. Update api_service.dart
Ganti URL di `lib/services/api_service.dart` sesuai setup Anda:

```dart
static const String baseUrl = 'http://10.0.2.2/sigma_backend';
```

Catatan:
- Untuk Emulator: `http://10.0.2.2/sigma_backend`
- Untuk Real Device: `http://IP_ADDRESS_PC/sigma_backend`

### 7. Test Login
Coba login dengan kredensial dari database:
- Username: `budisantoso`
- Password: `password123`

## Troubleshooting

### Error: "Connection refused"
- Pastikan XAMPP Apache dan MySQL berjalan
- Cek firewall tidak memblokir koneksi

### Error: "Method not allowed"
- Pastikan menggunakan POST request (sudah dikonfigurasi di kode)

### Error: "Database connection failed"
- Cek kredensial database di `db_config.php`
- Pastikan database `sigma_db` sudah ada

### Error di HP Real Device
- Pastikan HP dan PC dalam satu jaringan WiFi
- Pastikan IP address PC benar
- Coba akses URL di browser HP: `http://IP_ADDRESS_PC/sigma_backend/api/login.php`

