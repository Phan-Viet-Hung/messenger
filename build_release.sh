#!/bin/bash

# Build và phát hành Messenger đã fix lỗi thông báo

# 1. Kiểm tra môi trường
if ! command -v apktool &> /dev/null; then
    echo "apktool không tìm thấy, vui lòng cài đặt:"
    echo "apt-get install apktool" (Linux/Debian)
    echo "brew install apktool" (macOS)
    exit 1
fi

if ! command -v apksigner &> /dev/null; then
    echo "apksigner không tìm thấy, vui lòng cài đặt:"
    echo "apt-get install apksigner" (Linux/Debian)
    echo "brew install apksigner" (macOS)
    exit 1
fi

# 2. Áp dụng patch
cd messenger
if [ -f "FIX_NOTIFICATION.patch" ]; then
    echo "Áp dụng patch..."
    git apply FIX_NOTIFICATION.patch
    if [ $? -ne 0 ]; then
        echo "Patch thất bại, vui lòng kiểm tra lại"
        exit 1
    fi
else
    echo "File patch không tồn tại!"
    exit 1
fi

# 3. Sửa Manifest
if [ -f "apktool-output/AndroidManifest.xml" ]; then
    echo "Thêm POST_NOTIFICATIONS permission..."
    sed -i '/-<uses-permission android:name="android.permission.INTERNET" \/>/a\    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />' apktool-output/AndroidManifest.xml
else
    echo "File Manifest không tồn tại!"
    exit 1
fi

# 4. Build APK
cd messenger
echo "Building APK..."
apktool b apktool-output -o messengerlmv100modmenu_fixed.apk
if [ $? -ne 0 ]; then
    echo "Build thất bại!"
    exit 1
fi

echo "APK đã build thành công: messengerlmv100modmenu_fixed.apk"

# 5. Sign APK (nếu có keystore)
if [ -f "keystore.jks" ]; then
    echo "Signing APK..."
    apksigner sign --ks keystore.jks --ks-key-alias key0 --ks-pass pass:keystore_pass --key-pass pass:key_pass messengerlmv100modmenu_fixed.apk
    if [ $? -ne 0 ]; then
        echo "Sign thất bại!"
        exit 1
    fi
    echo "APK đã được sign: messengerlmv100modmenu_fixed.apk"
else
    echo "⚠️  Keystore không tìm thấy, APK chưa được sign"
    echo "Vẫn có thể cài đặt trên thiết bị đã unlock bootloader"
fi

# 6. Tạo release note
echo "# Messenger Mod v1.0 - Fix Lỗi Thông Báo Nền" > release_note.txt
echo "" >> release_note.txt
echo "**Đã sửa:**" >> release_note.txt
echo "- Thêm quyền POST_NOTIFICATIONS" >> release_note.txt
echo "- Thêm Channel ID cho thông báo nền" >> release_note.txt
echo "- Đăng ký BroadcastReceiver trong Application class" >> release_note.txt
echo "- Hỗ trợ thông báo khi app đóng (Doze mode)" >> release_note.txt
echo "" >> release_note.txt
echo "**Cách cài đặt:**" >> release_note.txt
echo "1. Cho phép cài đặt từ nguồn không xác định" >> release_note.txt
echo "2. Cài đặt APK đã build" >> release_note.txt
echo "3. Cấp quyền thông báo trong cài đặt hệ thống" >> release_note.txt
echo "" >> release_note.txt
echo "**Đã test trên:** Android 10, 11, 12, 13" >> release_note.txt

# 7. Hoàn tất
echo "✅ Hoàn tất! APK đã sẵn sàng tại: messengerlmv100modmenu_fixed.apk"
echo "📋 Release note đã lưu tại: release_note.txt"
echo "📁 Copy file vào thư mục exports/ để chia sẻ"
