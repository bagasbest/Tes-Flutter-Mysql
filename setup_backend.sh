#!/bin/bash

# Script untuk setup backend ke htdocs XAMPP

echo "🚀 Setup Backend untuk Flutter App"
echo "===================================="
echo ""

# Cek apakah XAMPP htdocs ada
if [ ! -d "/Applications/XAMPP/htdocs" ]; then
    echo "❌ Folder XAMPP htdocs tidak ditemukan!"
    echo "Pastikan XAMPP sudah terinstall di /Applications/XAMPP/"
    exit 1
fi

echo "✅ Folder XAMPP htdocs ditemukan"
echo ""

# Copy backend folder
echo "📁 Copying backend folder..."
rm -rf /Applications/XAMPP/htdocs/sigma_backend
cp -r backend /Applications/XAMPP/htdocs/sigma_backend

echo "✅ Backend berhasil di-copy ke htdocs"
echo ""
echo "📍 Lokasi backend: /Applications/XAMPP/htdocs/sigma_backend"
echo ""
echo "📝 Selanjutnya:"
echo "1. Pastikan XAMPP Apache dan MySQL berjalan"
echo "2. Pastikan database 'sigma_db' sudah ada di phpMyAdmin"
echo "3. Untuk Android Emulator, API URL sudah dikonfigurasi di api_service.dart"
echo "4. Untuk Real Device, ganti IP address di api_service.dart"
echo ""
echo "🧪 Test API di browser:"
echo "http://localhost/sigma_backend/api/login.php"
echo ""
