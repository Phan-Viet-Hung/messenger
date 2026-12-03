@echo off
@echo ==============================
@echo PUSH CODE LÊN GITHUB
@echo ==============================

REM Kiểm tra git
if not exist .git (
    echo ERROR: Git repository chưa được khởi tạo!
    echo Hãy chạy: git init
    pause
    exit /b
)

REM Thêm tất cả file
cd ..
git add .
if %errorlevel% neq 0 (
    echo ERROR: Git add failed!
    pause
    exit /b
)

REM Commit changes
git commit -m "Fix lỗi thông báo nền - Thêm POST_NOTIFICATIONS permission và Channel ID"
if %errorlevel% neq 0 (
    echo ERROR: Git commit failed!
    pause
    exit /b
)

REM Push lên GitHub
git remote add origin https://github.com/Phan-Viet-Hung/messenger.git 2>nul
git remote set-url origin https://github.com/Phan-Viet-Hung/messenger.git

git push origin master
if %errorlevel% neq 0 (
    echo ERROR: Git push failed!
    echo Hãy kiểm tra:
    echo 1. Tài khoản GitHub đã login
    echo 2. Repository tồn tại
    echo 3. Quyền push được cấu hình
    pause
    exit /b
)

echo.
echo ==============================
@echo ✅ PUSH THÀNH CÔNG!
@echo ==============================
@echo.
@echo 📋 BƯỚC TIẾP THEO:
@echo 1. Vào GitHub → Actions → Workflow build-release.yml
@echo 2. Chờ GitHub tự động build và phát hành APK
@echo 3. Kiểm tra Releases để download APK
@echo.
pause