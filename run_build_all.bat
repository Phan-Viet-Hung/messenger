@echo off
@echo ==============================
@echo BẮT ĐẦU BUILD APK MESSENGER
@echo ==============================

REM Bước 1: Áp dụng patch
cd messenger
git apply FIX_NOTIFICATION.patch
if %errorlevel% neq 0 (
    echo ERROR: Patch failed!
    pause
    exit /b
)

echo.
echo [OK] Patch applied successfully!

REM Bước 2: Sửa AndroidManifest.xml
echo Thêm quyền POST_NOTIFICATIONS vào manifest...
findstr /i "POST_NOTIFICATIONS" apktool-output\AndroidManifest.xml >nul
if errorlevel 1 (
    echo Thêm quyền POST_NOTIFICATIONS...
    echo <uses-permission android:name="android.permission.POST_NOTIFICATIONS" /> >> apktool-output\AndroidManifest.xml
) else (
    echo Quyền POST_NOTIFICATIONS đã tồn tại
)

echo.
echo [OK] Manifest updated!

REM Bước 3: Build APK
echo Đang build APK...
apktool b apktool-output -o messengerlmv100modmenu_fixed.apk
if %errorlevel% neq 0 (
    echo ERROR: Build failed!
    pause
    exit /b
)

echo.
echo [OK] APK built successfully!

REM Bước 4: Sign APK (nếu có keystore)
if exist "keystore.jks" (
    echo Đang sign APK...
    apksigner sign --ks keystore.jks --ks-key-alias key0 --ks-pass pass:keystore_pass --key-pass pass:key_pass messengerlmv100modmenu_fixed.apk
    if %errorlevel% neq 0 (
        echo WARNING: Sign failed, APK chưa được sign
    ) else (
        echo [OK] APK signed successfully!
    )
) else (
    echo WARNING: keystore.jks không tìm thấy, APK chưa được sign
)

echo.
echo ==============================
@echo APK HOÀN TẤP: messengerlmv100modmenu_fixed.apk
@echo ==============================
@echo.
@echo Hãy cài đặt APK và test thông báo nền
@echo.
pause