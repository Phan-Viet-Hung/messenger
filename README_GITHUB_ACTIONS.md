# 🚀 Thiết lập GitHub Actions tự động build và phát hành APK

## 📋 Những gì bạn cần làm

### 1. Tạo keystore (nếu chưa có)
```bash
# Tạo keystore debug (dùng cho testing)
keytool -genkey -v -keystore keystore.jks -keyalg RSA -keysize 2048 -storetype JKS -keyalg RSA -sigalg SHA256withRSA -validity 10000
# Bạn sẽ được hỏi:
#   keystore password: <password>
#   what is your first and last name?: <tên bạn>
#   what is the name of your organizational unit?: <đơn vị>
#   what is the name of your organization?: <tổ chức>
#   what is the name of your city or locality?: <thành phố>
#   what is the name of your state or province?: <tỉnh>
#   what is the two-letter country code?: <country code>
```

### 2. Thêm secrets vào GitHub
Vào: Repository → Settings → Secrets and variables → Actions

Thêm các secret:
- `KEYSTORE_PASSWORD` - password keystore
- `KEY_PASSWORD` - password key (dùng cho key alias)
- `KEYSTORE_FILE` - nội dung file keystore (base64 encoded)

**Cách encode keystore:**
```bash
base64 keystore.jks > keystore.b64
# Copy nội dung keystore.b64 vào KEYSTORE_FILE
```

### 3. Cấu hình workflow
File `.github/workflows/build-release.yml` đã được tạo sẵn

### 4. Cách push lên GitHub
```bash
cd messenger
git add .
git commit -m "Fix lỗi thông báo nền"
git push origin master
```

## 🚀 Tự động build khi push code
Khi bạn push code lên GitHub:
1. ✅ GitHub sẽ tự động chạy workflow
2. ✅ Build APK từ source
3. ✅ Sign APK với keystore của bạn
4. ✅ Tạo release với tag và mô tả
5. ✅ Tải lên file APK đính kèm
6. ✅ Gửi email thông báo cho followers

## 📱 Người dùng cài đặt APK
Vào Releases → Download file APK đính kèm
Cài đặt trên Android device (không cần unlock bootloader)

## 🔧 Nếu workflow lỗi
Kiểm tra:
- ✅ Keystore password đúng
- ✅ File keystore tồn tại
- ✅ Gradle build thành công
- ✅ APK tìm thấy trong thư mục release

## 🎯 Chạy thủ công
Nếu muốn test ngay:
Vào GitHub → Actions → Chọn workflow → Run workflow

**Mọi thứ đã sẵn sàng! Chỉ cần push code và GitHub sẽ tự động làm phần còn lại!**