#!/bin/bash

echo "🚀 QUICK SETUP - Ready untuk Login!"
echo "====================================="
echo ""

# Step 1: Copy backend
echo "📁 Step 1: Copy backend folder..."
if [ -d "/Applications/XAMPP/xamppfiles/htdocs" ]; then
    cp -r backend /Applications/XAMPP/xamppfiles/htdocs/ 2>/dev/null
    echo "✅ Backend folder berhasil di-copy!"
else
    echo "❌ Folder XAMPP tidak ditemukan!"
    echo "   Pastikan XAMPP sudah terinstall dan running"
fi

echo ""
echo "🧪 Step 2: Test backend API..."
echo "   Buka: http://localhost/backend/api/login.php"
echo ""

echo "📝 Step 3: Konfigurasi Flutter..."
echo "   Edit: lib/services/api_service.dart"
echo "   BASE_URL untuk Android Emulator:"
echo "     static const String BASE_URL = 'http://10.0.2.2/backend/api';"
echo ""

echo "📝 Step 4: Cara Login:"
echo "   Username: budisantoso"
echo "   atau Email: budi.santoso@example.com"
echo "   Password: (perlu tahu password aslinya dari database)"
echo ""

echo "🎯 NEXT STEPS:"
echo "   1. flutter run"
echo "   2. Login dengan username/email dari database"
echo "   3. Jika error, cek PANDUAN_LOGIN.md"
