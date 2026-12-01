# Configuration Editor

Ứng dụng iOS (SwiftUI, iOS 16+) để mở, sửa, tạo và xuất file cấu hình:
`.plist`, `.mobileconfig`, `.voicecontrolcommands`.

## Build (cần Mac + Xcode)
```
brew install xcodegen
cd ConfigurationEditor
xcodegen generate
open ConfigurationEditor.xcodeproj
```
Chọn Team ở Signing & Capabilities rồi Run lên thiết bị.

## Tính năng
- Mở file qua trình duyệt tài liệu (Files), sửa trực tiếp, tự lưu.
- Cây dữ liệu: thêm/xóa/sắp xếp, đổi tên key, đổi kiểu (Dictionary, Array, String, Number, Boolean, Date, Data).
- Mẫu tạo mới: Plist trống, Configuration Profile, Voice Control Commands; thêm payload Wi-Fi / Web Clip.
- Nút "Xuất file": .mobileconfig, .voicecontrolcommands, .plist XML, .plist Binary.
- Xem và sửa mã nguồn XML.
- Mở được .mobileconfig đã ký (phần chữ ký bị bỏ khi lưu lại).

## Lưu ý
- Mẫu Voice Control là khung tự đặt; hãy xuất 1 lệnh thật từ
  Cài đặt > Trợ năng > Điều khiển bằng giọng nói > Tuỳ chỉnh lệnh,
  mở bằng app này để đối chiếu đúng tên key.
- .mobileconfig không ký sẽ hiện cảnh báo "Chưa được ký" khi cài.
