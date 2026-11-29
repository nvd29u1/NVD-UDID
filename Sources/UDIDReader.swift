import Foundation
import Darwin
import IOKit
import CryptoKit

/// Đọc các định danh thiết bị bằng MobileGestalt và IOKit.
///
/// Chạy trong LiveContainer với tư cách guest: không có entitlement
/// com.apple.private.MobileGestalt.AllowedProtectedKeys nên các khóa
/// phần cứng bị bảo vệ có thể trả về null. Mọi kết quả đều hiển thị
/// trung thực: có giá trị thì hiện, không có thì ghi "không đọc được".
enum UDIDReader {

    static let mgKeys = [
        "UniqueDeviceID",
        "InverseDeviceID",
        "SerialNumber",
        "UniqueChipID",
        "WifiAddress",
        "BluetoothAddress",
        "ChipID",
        "ProductType",
    ]

    // MARK: - MobileGestalt qua dlopen/dlsym

    private typealias MGCopyAnswerFn = @convention(c) (CFString) -> Unmanaged<CFTypeRef>?

    private static var mgCopyAnswer: MGCopyAnswerFn? = {
        guard let handle = dlopen("/usr/lib/libMobileGestalt.dylib", RTLD_NOW) else { return nil }
        guard let sym = dlsym(handle, "MGCopyAnswer") else { return nil }
        return unsafeBitCast(sym, to: MGCopyAnswerFn.self)
    }()

    /// Trả về giá trị thô (String hoặc NSNumber) hoặc nil.
    static func gestaltValue(_ key: String) -> Any? {
        guard let fn = mgCopyAnswer else { return nil }
        guard let unmanaged = fn(key as CFString) else { return nil }
        return unmanaged.takeRetainedValue()
    }

    // MARK: - IOKit

    static func ioPlatformValue(_ key: String) -> Any? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPlatformExpertDevice"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }
        guard let unmanaged = IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0) else { return nil }
        return unmanaged.takeRetainedValue()
    }

    // MARK: - Chuẩn hoá giá trị

    static func asString(_ value: Any?) -> String? {
        switch value {
        case let s as String: return s
        case let n as NSNumber: return n.stringValue
        default: return nil
        }
    }

    static func asUInt64(_ value: Any?) -> UInt64? {
        switch value {
        case let n as NSNumber: return n.uint64Value
        case let s as String: return UInt64(s, radix: 16) ?? UInt64(s)
        default: return nil
        }
    }

    // MARK: - Tính UDID

    /// Trả về (udid, nguồn) nếu tính được từ bất kỳ phương pháp nào, ngược lại nil.
    /// Thứ tự ưu tiên: UniqueDeviceID trực tiếp > InverseDeviceID đảo ngược >
    /// ChipID + ECID (định dạng mới, từ iPhone XS/XR) > SHA1 (định dạng cũ).
    static func computeUDID(values: [String: Any?]) -> (udid: String, source: String)? {
        if let direct = asString(values["UniqueDeviceID"]), !direct.isEmpty {
            return (direct, "UniqueDeviceID")
        }
        if let inv = asString(values["InverseDeviceID"]), !inv.isEmpty {
            return (String(inv.reversed()), "InverseDeviceID đảo ngược")
        }
        let chipID = asUInt64(values["ChipID"])
        let ecid = asUInt64(values["UniqueChipID"]) ?? asUInt64(values["IOKitECID"])
        if let chip = chipID, let ec = ecid {
            let udid = String(format: "%08llX-%016llX", chip, ec)
            return (udid, "ChipID + ECID")
        }
        if let serial = asString(values["SerialNumber"]),
           let ec = ecid,
           let wifi = asString(values["WifiAddress"]),
           let bt = asString(values["BluetoothAddress"]),
           !serial.isEmpty, !wifi.isEmpty, !bt.isEmpty {
            let input = serial + String(ec) + wifi.lowercased() + bt.lowercased()
            let digest = Insecure.SHA1.hash(data: Data(input.utf8))
            let udid = digest.map { String(format: "%02x", $0) }.joined()
            return (udid, "SHA1 (số sê-ri + ECID + Wi-Fi + Bluetooth)")
        }
        return nil
    }
}
