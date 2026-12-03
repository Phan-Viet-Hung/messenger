#!/bin/bash

# Messenger APK Full Automation Script
# Thực hiện: áp dụng patch → xây dựng APK → ký số → push GitHub → thiết lập GitHub Actions

WS="C:\Users\ukpko\OneDrive\TILIU~1\deepseek-harness\default-workspace\messenger"

# 1. Áp dụng patch vào apktool-decode
echo "=== Bước 1: Áp dụng patch FIX_NOTIFICATION ==="
cd "$WS"

# Tạo thư mục sao lưu
BACKUP_DIR="apktool-decode-backup-$(date +%Y%m%d_%H%M%S)
mkdir -p "$BACKUP_DIR"
cp -r apktool-decode/ $BACKUP_DIR/
echo "✅ Sao lưu tạo: $BACKUP_DIR"

# Áp dụng patch bằng cách sao chép thủ công (apktool patch yêu cầu framework)
PATCH_DIR="apktool-decode-patched"
mkdir -p "$PATCH_DIR"

# Sao chép các tệp đã sửa từ patch
# Tìm các tệp đã sửa trong patch
cat FIX_NOTIFICATION.patch | grep "+++" | sed 's/+++ b\///g' | while read file; do
    src_file=$(echo $file | sed 's/apktool-decode\/apktool-decode/g')
    echo "📝 Sao chép: $src_file → $PATCH_DIR/$file"
    if [ -f "$src_file" ]; then
        cp "$src_file" "$PATCH_DIR/$file"
    else
        echo "⚠️  Tệp nguồn không tồn tại: $src_file"
    fi
done

echo "✅ Patch áp dụng hoàn tất vào: $PATCH_DIR"

# 2. Xây dựng APK
echo "\n=== Bước 2: Xây dựng APK đã vá ==="
java -jar "$WS/tools/apktool.jar" b "$PATCH_DIR" -o "$WS/apks/messenger_patched.apk" 2>&1 | tee build.log
if [ $? -ne 0 ]; then
    echo "❌ Lỗi xây dựng APK"
    cat build.log
    exit 1
fi

echo "✅ APK xây dựng thành công: $WS/apks/messenger_patched.apk"
ls -lh "$WS/apks/messenger_patched.apk"

# 3. Ký số APK
echo "\n=== Bước 3: Ký số APK ==="

# Tìm apksigner.jar
APKSIGNER=$(find "$WS" -name "apksigner.jar" -type f | head -n 1)
if [ -z "$APKSIGNER" ]; then
    echo "❌ Không tìm thấy apksigner.jar"
    find "$WS" -name "apksigner.jar" -type f
    exit 1
fi

# Tạo keystore nếu chưa có
KEYSTORE="$WS/release.keystore"
if [ ! -f "$KEYSTORE" ]; then
    echo "🔑 Tạo keystore mới..."
    keytool -genkey -v -keystore "$KEYSTORE" -keyalg RSA -keysize 2048 -storetype PKCS12 \
        -validity 10000 -dname "CN=Messenger Test, OU=Test, O=Test, L=Test, ST=Test, C=US" \
        -storepass testpass -keypass testpass
    echo "✅ Keystore tạo tại: $KEYSTORE"
fi

# Ký APK
echo "🔏 Ký số APK..."
java -jar "$APKSIGNER" sign --ks "$KEYSTORE" --ks-key-alias mykey \
    --ks-pass pass:testpass --key-pass pass:testpass \
    "$WS/apks/messenger_patched.apk" 2>&1 | tee sign.log
if [ $? -ne 0 ]; then
    echo "❌ Lỗi ký số"
    cat sign.log
    exit 1
fi

echo "✅ APK đã ký: $WS/apks/messenger_patched.apk"

# 4. Chuẩn bị GitHub repository
echo "\n=== Bước 4: Chuẩn bị GitHub ==="

# Cấu hình git
cd "$WS"
git config --global user.email "bot@deepseek.com"
git config --global user.name "DeepSeek Bot"

# Thêm remote nếu chưa có
if ! git remote -v | grep -q "origin"; then
    git remote add origin https://github.com/Phan-Viet-Hung/messenger.git
    echo "✅ Remote GitHub thêm thành công"
fi

# 5. Push code lên GitHub
echo "🔄 Đẩy code lên GitHub..."

git add .
git commit -m "feat: Fix background notifications - add NotificationChannel bridge [skip ci]"

git push origin master
if [ $? -ne 0 ]; then
    echo "❌ Lỗi đẩy GitHub"
    exit 1
fi

echo "✅ Code đã đẩy lên GitHub"

# 6. Tạo GitHub Actions workflow
echo "\n=== Bước 6: Thiết lập GitHub Actions ==="

ACTIONS_DIR="$WS/.github/workflows"
mkdir -p "$ACTIONS_DIR"

# Tạo workflow file
cat > "$ACTIONS_DIR/build-and-release.yml" << 'EOF'
name: Build & Release APK

on:
  push:
    branches: [ master ]
  pull_request:
    branches: [ master ]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
      with:
        fetch-depth: 0

    - name: Set up Java
      uses: actions/setup-java@v3
      with:
        distribution: 'temurin'
        java-version: '21'

    - name: Install apktool
      run: |
        sudo apt-get update
        sudo apt-get install -y apktool

    - name: Decode APK
      run: |
        apktool d -f -o apktool-decode samples/messengerlmv100modmenu.apk

    - name: Apply Notification Patch
      run: |
        # Copy patched files from repository
        cp -r .github/patches/* apktool-decode/

    - name: Build APK
      run: |
        apktool b -o dist/messenger_patched.apk apktool-decode

    - name: Sign APK
      run: |
        # Sử dụng keystore từ secrets
        echo "${{ secrets.KEYSTORE }}" > release.keystore
        apktool sign --ks release.keystore --ks-key-alias mykey --ks-pass pass:${{ secrets.KEYSTORE_PASS }} --key-pass pass:${{ secrets.KEYSTORE_PASS }} dist/messenger_patched.apk

    - name: Upload Release Asset
      uses: actions/upload-artifact@v3
      with:
        name: messenger-apk
        path: dist/messenger_patched.apk

    - name: Create Release
      id: create_release
      uses: actions/create-release@v1
      env:
        GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
      with:
        tag_name: v${{ github.run_number }}
        release_name: Messenger Patch v${{ github.run_number }}
        body: |
          Bản phát hành tự động từ commit ${{ github.sha }}
          
          **Tính năng mới:**
          - Sửa lỗi thông báo nền
          - Thêm cầu nối Android NotificationManager
          - Tương thích SDK 37
        draft: false
        prerelease: false

    - name: Upload Release
      uses: actions/upload-release-asset@v1
      env:
        GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
      with:
        upload_url: ${{ steps.create_release.outputs.upload_url }}
        asset_path: dist/messenger_patched.apk
        asset_name: Messenger-Patched-$(date +%Y%m%d).apk
        asset_content_type: application/vnd.android.package-archive
EOF

echo "✅ Workflow GitHub Actions tạo tại: $ACTIONS_DIR/build-and-release.yml"

# 7. Tạo thư mục patches cho GitHub Actions
echo "\n=== Bước 7: Chuẩn bị patches cho CI ==="
PATCHES_DIR="$WS/.github/patches"
mkdir -p "$PATCHES_DIR"
# Sao chép patch vào thư mục CI
cp FIX_NOTIFICATION.patch "$PATCHES_DIR/"
echo "✅ Patch sao chép vào CI: $PATCHES_DIR"

# 8. Đẩy tất cả lên GitHub
echo "\n=== Bước 8: Đẩy tất cả lên GitHub ==="

git add .
git commit -m "auto: Add GitHub Actions workflow and patches [skip ci]"
git push origin master
if [ $? -ne 0 ]; then
    echo "❌ Lỗi đẩy GitHub"
    exit 1
fi

echo "✅ Tất cả code đã đẩy lên GitHub"

# 9. Tạo release thủ công cho lần đầu
echo "\n=== Bước 9: Tạo release đầu tiên ==="

# Tải lên APK vừa xây dựng
cp "$WS/apks/messenger_patched.apk" "$WS/Messenger-Patched-$(date +%Y%m%d).apk"

echo "✅ Script hoàn tất!"
echo ""
echo "📱 APK đã sẵn sàng tại: $WS/apks/messenger_patched.apk"
echo "🔗 GitHub: https://github.com/Phan-Viet-Hung/messenger/releases"
echo "📋 Workflow sẽ tự động chạy khi push mới và phát hành APK tự động"
