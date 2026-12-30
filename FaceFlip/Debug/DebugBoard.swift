#if DEBUG
import UIKit

struct DebugPerson: Identifiable {
    let id: UUID
    let displayName: String
    let imageData: Data
}

/// A ready-made board of 24 generated initials avatars, for playing without
/// Contacts or Photos. IDs are the same on every launch, so saved games keep working.
@MainActor
enum DebugBoard {
    static let id = stableID(0)

    static let people: [DebugPerson] = names.enumerated().map { index, name in
        DebugPerson(
            id: stableID(index + 1),
            displayName: name,
            imageData: avatar(for: name, hue: CGFloat(index) / CGFloat(names.count))
        )
    }

    // Includes shared first names, a long name and Hebrew names on purpose.
    private static let names = [
        "Noa Levi", "Dan Cohen", "Dan Mizrahi", "Maya Peretz",
        "Alexandria Friedman", "Omer Katz", "Yael Shapiro", "Tom Baker",
        "Lily Chen", "Amir Haddad", "Sara Goldberg", "Ben Adler",
        "נועה כהן", "איתי לוי", "תמר ברק", "יונתן שלו",
        "Emma Wilson", "Lucas Martin", "Priya Patel", "Oscar Nilsson",
        "Zoe Carter", "Hugo Rossi", "Ines Silva", "Kai Tanaka",
    ]

    private static func stableID(_ number: Int) -> UUID {
        UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", number))!
    }

    private static func avatar(for name: String, hue: CGFloat) -> Data {
        let size = CGSize(width: 600, height: 600)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true

        let initials = name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
        let text = NSAttributedString(
            string: initials,
            attributes: [
                .font: UIFont.systemFont(ofSize: 240, weight: .semibold),
                .foregroundColor: UIColor.white,
            ]
        )
        let textSize = text.size()

        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { context in
            UIColor(hue: hue, saturation: 0.65, brightness: 0.6, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            text.draw(at: CGPoint(
                x: (size.width - textSize.width) / 2,
                y: (size.height - textSize.height) / 2
            ))
        }
    }
}
#endif
