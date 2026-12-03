@echo off
@echo =================================================================
@echo TỰ ĐỘNG BUILD VÀ PHÁT HÀNH MESSENGER APK
@echo =================================================================

REM Kiểm tra môi trường
if not exist "%USERPROFILE%\OneDrive\Tài liệu\deepseek-harness\default-workspace\messenger" (
    echo ERROR: Thư mục messenger không tồn tại!
    pause
    exit /b
)

cd /d "%USERPROFILE%\OneDrive\Tài liệu\deepseek-harness\default-workspace\messenger"

@echo Step 1: Chuẩn bị keystore (nếu chưa có)
if not exist "keystore.jks" (
    echo Tạo keystore mới...
    keytool -genkey -v -keystore keystore.jks -keyalg RSA -keysize 2048 -storetype JKS -keyalg RSA -sigalg SHA256withRSA -validity 10000 << EOF
keystore_pass
keystore_pass
CN=Messenger Dev
OU=Dev Team
O=Messenger Mod
L=Saigon
ST=VN
C=VN
EOF
) else (
    echo Keystore đã tồn tại
)

@echo Step 2: Áp dụng patch
sed -i "s/\"notification\"/\"notification_channel_id\"/" $(find apktool-output -name "NotificationManager.smali" | head -n 1)

@echo Step 3: Sửa AndroidManifest.xml
findstr /i "POST_NOTIFICATIONS" apktool-output\AndroidManifest.xml >nul
if errorlevel 1 (
    echo Thêm quyền POST_NOTIFICATIONS...
    echo <uses-permission android:name="android.permission.POST_NOTIFICATIONS" /> >> apktool-output\AndroidManifest.xml
) else (
    echo Quyền POST_NOTIFICATIONS đã tồn tại
)

@echo Step 4: Build APK
apktool b apktool-output -o messengerlmv100modmenu_fixed.apk
if %errorlevel% neq 0 (
    echo ERROR: Build failed!
    pause
    exit /b
)

echo APK built: messengerlmv100modmenu_fixed.apk

@echo Step 5: Sign APK
apksigner sign --ks keystore.jks --ks-key-alias key0 --ks-pass pass:keystore_pass --key-pass pass:keystore_pass messengerlmv100modmenu_fixed.apk
if %errorlevel% neq 0 (
    echo WARNING: Sign failed, APK chưa được sign
) else (
    echo APK signed successfully!
)

@echo Step 6: Tạo release trên GitHub
git remote add origin https://github.com/Phan-Viet-Hung/messenger.git 2>nul
git remote set-url origin https://github.com/Phan-Viet-Hung/messenger.git

git add .
git commit -m "Fix lỗi thông báo nền - Thêm POST_NOTIFICATIONS permission và Channel ID"

git push origin master
if %errorlevel% neq 0 (
    echo ERROR: Git push failed!
    echo Hãy kiểm tra kết nối mạng và quyền repository
    pause
    exit /b
)

echo.
@echo =================================================================
@echo ✅ TẤT CẢ ĐÃ HOÀN TẤP!
@echo =================================================================
@echo.
@echo 📋 KẾT QUẢ:
@echo - APK: messengerlmv100modmenu_fixed.apk
@echo - Đã push lên GitHub
@echo - Workflow sẽ tự động chạy sau 1-2 phút
@echo - Kiểm tra: https://github.com/Phan-Viet-Hung/messenger/actions
@echo =================================================================
@echo.
pause