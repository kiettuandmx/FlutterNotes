# AGENT_GUIDE — Hướng dẫn kết nối Firebase Realtime Database, kiểm tra & sửa lỗi (`Flutter Ghi Chu`)

> File này dùng cho lập trình viên hoặc AI Agent khi clone dự án **Flutter Ghi Chu** (Bài tập vận dụng 6 – Slide 26) sang máy tính khác (Windows / Linux / macOS) để hiểu rõ cơ chế kết nối Firebase Realtime Database, kiểm tra nhanh và xử lý lỗi khi app không đồng bộ dữ liệu.

---

## 1. Thông tin dự án & Firebase đang kết nối

- **Mục tiêu:** Ứng dụng **Quản lý Ghi chú** sử dụng **Firebase Realtime Database** (thêm, hiển thị realtime, xóa ghi chú).
- **Package Flutter:** `flutter_ghi_chu`
- **Firebase Project đang kết nối:**
  - **Project ID:** `flutter-firebase-9a892` (`FLutter Firebase`)
  - **Project Number:** `640199222884`
  - **Realtime Database URL:** `https://flutter-firebase-9a892-default-rtdb.asia-southeast1.firebasedatabase.app`
  - **Android `applicationId`:** `com.example.flutter_ghi_chu`
  - **Android Firebase App ID:** `1:640199222884:android:e8d89c866c4c860d3ee171`
- **Nền tảng đã cấu hình trong `lib/firebase_options.dart`:** `android`, `ios`, `macos`, `web` *(chưa cấu hình desktop `windows`/`linux`)*.
- **Cấu trúc dữ liệu Realtime Database (cây JSON):**
  ```json
  {
    "notes": {
      "<push_key>": {
        "title": "Tiêu đề ghi chú",
        "content": "Nội dung ghi chú"
      }
    }
  }
  ```

---

## 2. Cơ chế kết nối realtime với Firebase trong dự án này

1. **File định danh kết nối:**
   - `lib/firebase_options.dart` (do `flutterfire configure` sinh ra) và `android/app/google-services.json` chứa `projectId`, `apiKey`, `appId`, và `databaseURL`.
2. **Khởi tạo lúc chạy app (`lib/main.dart`):**
   - `WidgetsFlutterBinding.ensureInitialized();`
   - `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);`
3. **Kênh đồng bộ 2 chiều (WebSocket):**
   - Tham chiếu nhánh dữ liệu: `final DatabaseReference _notesRef = FirebaseDatabase.instance.ref('notes');`
   - **Đọc realtime:** `StreamBuilder<DatabaseEvent>` lắng nghe `_notesRef.onValue` — mọi thay đổi từ app hoặc trực tiếp trên Firebase Console đều tự động đẩy về UI ngay lập tức.
   - **Ghi / Xóa:** `_notesRef.push().set({'title': ..., 'content': ...})` và `_notesRef.child(id).remove()`.
   - **Kiểm tra trạng thái kết nối sống (tùy chọn debug):** lắng nghe nhánh đặc biệt `FirebaseDatabase.instance.ref('.info/connected').onValue` (`true` = đang online với server Firebase, `false` = mất kết nối).

---

## 3. Quy trình kiểm tra & chạy dự án trên máy mới (Windows / Linux)

### Bước 1: Kiểm tra file cấu hình & cài gói
1. Đảm bảo sau khi `git clone` có đủ 2 file:
   - `lib/firebase_options.dart` (kiểm tra đúng `projectId: 'flutter-firebase-9a892'` và có trường `databaseURL`)
   - `android/app/google-services.json` (kiểm tra đúng `"package_name": "com.example.flutter_ghi_chu"` và `"firebase_url"`)
2. Chạy cài dependencies và kiểm tra tĩnh:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   ```

### Bước 2: Chạy đúng nền tảng hỗ trợ
**Không chạy `flutter run -d windows` hoặc `-d linux`** vì `firebase_database` không hỗ trợ desktop Windows/Linux và `firebase_options.dart` chưa cấu hình các nền tảng đó. Hãy chạy bằng:
- **Android Emulator / Điện thoại Android:**
  ```bash
  flutter run
  ```
- **Hoặc Chrome (Web):**
  ```bash
  flutter run -d chrome
  ```

### Bước 3: Kiểm tra Rules trên Firebase Console (`flutter-firebase-9a892`)
Mở `https://console.firebase.google.com/project/flutter-firebase-9a892/database/flutter-firebase-9a892-default-rtdb/rules`:
- Trong môi trường phát triển / học tập (Test mode), Rules cần cho phép đọc/ghi:
  ```json
  {
    "rules": {
      ".read": true,
      ".write": true
    }
  }
  ```
- *(Lưu ý: Test mode mặc định của Firebase có ngày hết hạn sau 30 ngày dạng `now < <timestamp>`. Nếu quá hạn, chỉ cần sửa lại thành `true` hoặc gia hạn timestamp rồi bấm **Publish**).*

### Bước 4: Nếu cần kết nối lại hoặc đổi sang Firebase Project khác
```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=<PROJECT_ID_MOI> --platforms=android,ios,macos,web --yes -f
```
*(Đảm bảo đã kích hoạt **Realtime Database** trên project mới trước khi chạy `flutterfire configure` để file `lib/firebase_options.dart` có sẵn `databaseURL`).*

---

## 4. Bảng chẩn đoán lỗi thường gặp cho Agent

| Hiện tượng / Lỗi | Nguyên nhân | Cách khắc phục |
|---|---|---|
| App chạy được nhưng thêm ghi chú không thấy trên web Firebase | 1) Mở nhầm project khác trên web (ví dụ `flutter-app-hat` hoặc `flutter-firebase-d0511`) hoặc mở nhầm tab **Firestore** thay vì **Realtime Database**.<br>2) Rules hết hạn 30 ngày hoặc bị đặt `false` (`permission_denied`). | Mở đúng URL `https://console.firebase.google.com/project/flutter-firebase-9a892/database/flutter-firebase-9a892-default-rtdb/data` và kiểm tra tab **Rules** ở Bước 3. |
| `UnsupportedError: DefaultFirebaseOptions have not been configured for windows/linux` | Chạy `flutter run -d windows` hoặc `-d linux`. | Chạy trên Android Emulator (`flutter run`) hoặc Chrome (`flutter run -d chrome`). |
| `No Firebase App '[DEFAULT]' has been created` hoặc lỗi thiếu `databaseURL` | Thiếu `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` hoặc `firebase_options.dart` không có `databaseURL`. | Kiểm tra `lib/firebase_options.dart` phải có `databaseURL` và `lib/main.dart` có `WidgetsFlutterBinding.ensureInitialized()` trước `Firebase.initializeApp(...)`. |
| Màn hình đỏ `A TextEditingController was used after being disposed` khi đóng dialog | Gọi `controller.dispose()` ngay sau `await showDialog(...)` trong khi animation đóng dialog chưa xong. | Dự án đã xử lý bằng cách tách `_AddNoteDialog` thành `StatefulWidget` riêng và `dispose()` trong `State.dispose()` (giữ nguyên cấu trúc này khi sửa code). |
