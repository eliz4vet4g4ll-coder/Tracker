import UIKit

// MARK: - Constants
private enum Constants {
    static let maxColorValue: CGFloat = 255   // максимум канала цвета (0...255)
    static let hexRadix = 16   // hex — шестнадцатеричная система
}

extension UIColor {

    // UIColor → "FD4C49"
    var hexString: String {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        // min/max — на случай цветов из широкой палитры, где значение может выйти за 0...1
        func toInt(_ value: CGFloat) -> Int { Int(min(max(value, 0), 1) * Constants.maxColorValue) }
        return String(format: "%02X%02X%02X", toInt(red), toInt(green), toInt(blue))
    }

    // "FD4C49" → UIColor
    convenience init?(hex: String) {
        guard let value = UInt64(hex, radix: Constants.hexRadix) else { return nil }
        self.init(
            red: CGFloat((value >> 16) & 0xFF) / Constants.maxColorValue,
            green: CGFloat((value >> 8) & 0xFF) / Constants.maxColorValue,
            blue: CGFloat(value & 0xFF) / Constants.maxColorValue,
            alpha: 1
        )
    }
}
