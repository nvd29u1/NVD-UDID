# NVD UDID

Công cụ nhẹ hiển thị UDID của iPhone ngay trên máy. Cài qua LiveContainer (guest) hoặc TrollStore.

A lightweight tool that shows the iPhone UDID on-device. Install as a LiveContainer guest app or via TrollStore.

## Tính năng / Features

- Hiển thị UDID lớn, kèm nguồn của giá trị (UniqueDeviceID, InverseDeviceID đảo ngược, ChipID + ECID, hoặc SHA1).
- Shows the UDID prominently, labelled with its source (UniqueDeviceID, reversed InverseDeviceID, ChipID + ECID, or SHA1).
- Nút **Sao chép** copy UDID vào clipboard. / A **Copy** button copies the UDID to the clipboard.
- Liệt kê mọi giá trị đã thử (MobileGestalt + IOKit), giá trị nào không đọc được thì ghi rõ "không đọc được".
- Lists every value attempted (MobileGestalt + IOKit); unreadable values are shown honestly as "không đọc được".
- Hiển thị dòng máy (ProductType) và phiên bản iOS làm ngữ cảnh.
- Shows device model (ProductType) and iOS version as context.
- Chỉ đọc và hiển thị trên máy, không gửi dữ liệu đi đâu.
- Reads and displays on-device only; sends no data anywhere.

## Cài đặt / Install

1. Tải file IPA ở mục Releases.
2. Mở IPA bằng LiveContainer → cài làm guest app (hoặc cài qua TrollStore).
3. Mở app **NVD UDID** là thấy UDID.

1. Download the IPA from Releases.
2. Open it with LiveContainer → install as a guest app (or install via TrollStore).
3. Open **NVD UDID** to see the UDID.

## Lưu ý / Notes

- App guest trong LiveContainer không có entitlement `com.apple.private.MobileGestalt.AllowedProtectedKeys`, nên một số khóa phần cứng bị bảo vệ (UniqueDeviceID, SerialNumber, WifiAddress, BluetoothAddress…) có thể trả về null. App thử mọi phương pháp (MobileGestalt qua `MGCopyAnswer`, IOKit, tính lại từ ChipID + ECID hoặc SHA1) và hiển thị trung thực từng kết quả.
- A LiveContainer guest app has no `com.apple.private.MobileGestalt.AllowedProtectedKeys` entitlement, so some protected hardware keys (UniqueDeviceID, SerialNumber, WifiAddress, BluetoothAddress…) may return null. The app tries every method (MobileGestalt via `MGCopyAnswer`, IOKit, recomputing from ChipID + ECID or SHA1) and reports each result honestly.
- Định dạng UDID: máy từ iPhone XS/XR trở đi dùng `ChipID (8 ký tự hex) - ECID (16 ký tự hex)`; máy cũ hơn dùng SHA1(số sê-ri + ECID thập phân + MAC Wi-Fi + MAC Bluetooth).
- UDID format: iPhone XS/XR and newer use `ChipID (8 hex) - ECID (16 hex)`; older devices use SHA1(serial + decimal ECID + Wi-Fi MAC + Bluetooth MAC).

## Thông tin / Info

- Phiên bản / Version: 1.0 (build 1)
- Bundle ID: `com.NVD.udid`
- iOS hỗ trợ / Supported iOS: 15.0 trở lên / 15.0+
- Ngôn ngữ / Language: tiếng Việt / Vietnamese

## Giấy phép / License

MIT — xem file `LICENSE`.
