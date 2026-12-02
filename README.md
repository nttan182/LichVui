# Lịch Vui 🌈 – app ghi lịch cho iPhone

App SwiftUI gồm:
- **Ghi lịch**: tên, emoji, màu, giờ bắt đầu/kết thúc (hoặc cả ngày), ghi chú.
- **Thông báo pop-up** trước giờ hẹn (đúng giờ / 5 / 15 / 30 phút / 1 giờ / 1 ngày). Banner hiện cả khi đang mở app.
- **Thẻ "Sắp tới"** đếm ngược ngay trên đầu màn hình chính của app.
- **Widget màn hình chính** (nhỏ / vừa / lớn) và **widget màn hình khoá** (chữ nhật, tròn, một dòng trên đồng hồ). Widget nhỏ cũng dùng được ở chế độ StandBy khi sạc nằm ngang.
- Tự đổi theo **chế độ Sáng/Tối**.

Cần có iPhone chạy **iOS 17 trở lên**, và **một trong hai**:
- **Máy Windows** → làm theo mục "Dùng máy Windows" ngay dưới đây.
- **Máy Mac + Xcode 15 trở lên** → làm theo Cách 1 hoặc Cách 2.

## Dùng máy Windows (GitHub build + Sideloadly)

1. Tạo tài khoản miễn phí ở github.com → **New repository** → tên `LichVui` → **Create**.
2. Trong repo vừa tạo, bấm **uploading an existing file** → kéo **toàn bộ nội dung** thư mục `LichVui` vào (cả thư mục ẩn `.github`; nếu Windows ẩn nó, bật *View → Hidden items* trong File Explorer) → **Commit changes**.
3. Vào tab **Actions** → chọn **Build IPA** → **Run workflow**. Chờ khoảng 5–10 phút đến khi có dấu ✅.
4. Bấm vào lần chạy đó → mục **Artifacts** → tải `LichVui-ipa` → giải nén ra `LichVui.ipa`.
5. Trên Windows cài **iTunes** và **iCloud** bản tải từ trang apple.com (không dùng bản Microsoft Store), rồi cài **Sideloadly** từ sideloadly.io.
6. Cắm iPhone vào máy bằng cáp, bấm **Tin cậy** trên iPhone. Mở Sideloadly → kéo `LichVui.ipa` vào → nhập Apple ID → **Start**.
7. Trên iPhone:
   - **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển** → bật → máy khởi động lại → xác nhận **Bật**.
   - **Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị** → chọn Apple ID của bạn → **Tin cậy**.
8. Mở app Lịch Vui → cho phép thông báo → thêm widget như hướng dẫn bên dưới.

Với Apple ID miễn phí, sau 7 ngày app sẽ không mở được: chỉ cần cắm máy và bấm Start lại trong Sideloadly với cùng file IPA (không xoá app để giữ dữ liệu).

```
LichVui/
├── App/       → app chính (giao diện, thông báo)
├── Widget/    → widget màn hình chính & màn hình khoá
├── Shared/    → mã dùng chung cho cả hai (model, lưu trữ, màu sắc)
└── project.yml→ cấu hình cho XcodeGen (cách 1)
```

---

## Cách 1 – Nhanh (dùng XcodeGen)

1. Mở `project.yml` và `Shared/EventStore.swift`, có thể đổi **`com.lichvui7k3q`** thành tên riêng của bạn (không bắt buộc). Nếu đổi thì hai file phải giống nhau.
2. Mở Terminal:
   ```bash
   brew install xcodegen
   cd đường/dẫn/tới/LichVui
   xcodegen
   open LichVui.xcodeproj
   ```
3. Trong Xcode, chọn từng target (**LichVui** và **LichVuiWidget**) → tab **Signing & Capabilities** → chọn **Team** của bạn.
4. Cắm iPhone, chọn iPhone ở thanh trên cùng → bấm ▶︎ Run.

## Cách 2 – Tạo tay trong Xcode

1. **File → New → Project → iOS App**. Tên: `LichVui`, Interface: SwiftUI, Language: Swift. Xoá file `ContentView.swift` và `LichVuiApp.swift` mà Xcode tự tạo.
2. Kéo thư mục **App** và **Shared** vào project, tick target **LichVui**.
3. **File → New → Target → Widget Extension**, tên `LichVuiWidget` (bỏ tick "Include Live Activity" và "Include Configuration App Intent"). Xoá các file mẫu Xcode tạo trong thư mục widget.
4. Kéo các file trong **Widget** vào target **LichVuiWidget**. Chọn từng file trong **Shared** → bảng bên phải (File Inspector) → tick **cả hai** target.
5. Với **cả hai target**: Signing & Capabilities → **+ Capability → App Groups** → thêm `group.com.lichvui7k3q.lichvui` (giống hệt dòng `appGroup` trong `Shared/EventStore.swift`).
6. Đặt Deployment Target = iOS 17.0 cho cả hai target → Run.

## Thêm widget lên iPhone

- **Màn hình chính**: giữ tay vào chỗ trống → nút **Sửa / +** góc trên → tìm "Lịch Vui" → chọn cỡ.
- **Màn hình khoá**: giữ tay ở màn hình khoá → **Tuỳ chỉnh** → Màn hình khoá → chạm vùng widget dưới đồng hồ (hoặc dòng chữ phía trên đồng hồ) → chọn "Lịch Vui".
- Lần đầu mở app, nhớ bấm **Cho phép** thông báo.

## Lưu ý

- **Tài khoản Apple ID miễn phí** chạy được app trên máy của bạn nhưng app hết hạn sau 7 ngày (chỉ cần Run lại từ Xcode). Tài khoản miễn phí có thể không bật được **App Groups**; khi đó app và thông báo vẫn chạy, nhưng widget sẽ báo "Rảnh rang" vì không đọc được dữ liệu. Tài khoản Apple Developer trả phí (99 USD/năm) thì không gặp giới hạn này và có thể đưa app lên TestFlight/App Store.
- iOS chỉ giữ tối đa 64 thông báo chờ; app tự lo việc này bằng cách luôn đặt nhắc cho ~60 lịch gần nhất.
- Widget được iOS làm mới ở mỗi lúc lịch bắt đầu/kết thúc và mỗi khi bạn sửa lịch. Dòng "Sau … phút" trên widget tự đếm ngược.
- Lịch **cả ngày** sẽ nhắc lúc 8:00 sáng (trừ đi thời gian báo trước bạn chọn).

## Gợi ý mở rộng sau này

- Lặp lại lịch (hằng ngày/tuần).
- **Live Activity / Dynamic Island**: hiện đếm ngược lịch sắp tới ngay trên màn hình khoá.
- Đồng bộ với Lịch của Apple (EventKit) hoặc iCloud.
