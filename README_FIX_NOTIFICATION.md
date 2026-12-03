# Hướng dẫn Fix Lỗi Thông Báo Messenger

## 📋 Tổng quan
File này chứa hướng dẫn chi tiết để fix lỗi thông báo nền cho bản Messenger đã sửa đổi.

## 🐛 Vấn đề đã xác định
- Thiếu quyền `POST_NOTIFICATIONS` trong AndroidManifest.xml
- Không thiết lập Channel ID cho thông báo nền
- BroadcastReceiver chỉ đăng ký trong Activity, không phải Application

## 🔧 Các bước thực hiện

### 1. Áp dụng patch smali
```bash
# Sử dụng git apply
cd messenger
git apply FIX_NOTIFICATION.patch

# Hoặc áp dụng thủ công bằng apktool
apktool d messengerlmv100modmenu.apk -o unpacked
# Copy các tệp đã sửa đổi vào thư mục unpacked/smali/...
# Sau đó build lại: apktool b unpacked -o messengerlmv100modmenu_fixed.apk
```

### 2. Sửa AndroidManifest.xml
Thêm đoạn mã sau vào file `apktool-output/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

### 3. Đăng ký BroadcastReceiver trong Application
Tìm lớp `Application` (thường là `com.facebook.messenger.MessengerApplication`) và thêm:
```java
public class MessengerApplication extends Application {
    @Override
    public void onCreate() {
        super.onCreate();
        // Đăng ký receiver
        IntentFilter filter = new IntentFilter("com.facebook.orca.chatheads.ACTION_NEW_MESSAGE_NOTIFICATION");
        registerReceiver(mMessageReceiver, filter);
    }
}
```

### 4. Build và test
```bash
# Build APK đã sửa đổi
apktool b apktool-output -o messengerlmv100modmenu_fixed.apk

# Sign APK (nếu cần)
apksigner sign --ks keystore.jks --ks-key-alias key0 --ks-pass pass:keystore_pass --key-pass pass:key_pass messengerlmv100modmenu_fixed.apk
```

## 📱 Kiểm tra
1. Cài đặt APK đã fix
2. Tắt app hoàn toàn
3. Mở lại và kiểm tra thông báo nền
4. Thử gửi tin nhắn khi app đóng

## 🚀 Phát hành
1. Tạo release trên GitHub
2. Tải lên APK đã sign
3. Ghi chú phiên bản: "Fix lỗi thông báo nền - Thêm POST_NOTIFICATIONS permission"
```