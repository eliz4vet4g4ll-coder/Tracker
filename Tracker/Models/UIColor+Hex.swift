import UIKit

extension UIColor {

    // UIColor → "FD4C49"
    var hexString: String {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        // min/max — на случай цветов из широкой палитры, где значение может выйти за 0...1
        func toInt(_ value: CGFloat) -> Int { Int(min(max(value, 0), 1) * 255) }
        return String(format: "%02X%02X%02X", toInt(red), toInt(green), toInt(blue))
    }

    // "FD4C49" → UIColor
    convenience init?(hex: String) {
        guard let value = UInt64(hex, radix: 16) else { return nil }
        self.init(
            red: CGFloat((value >> 16) & 0xFF) / 255,
            green: CGFloat((value >> 8) & 0xFF) / 255,
            blue: CGFloat(value & 0xFF) / 255,
            alpha: 1
        )
    }
}
