import SwiftUI

extension Color {
    static let crema = Color(red: 255 / 255, green: 249 / 255, blue: 240 / 255)
    static let carbon = Color(red: 34 / 255, green: 34 / 255, blue: 34 / 255)
    static let verdeTaco = Color(red: 39 / 255, green: 103 / 255, blue: 73 / 255)
    static let naranjaTaco = Color(red: 232 / 255, green: 139 / 255, blue: 54 / 255)
    static let blanco = Color(red: 255 / 255, green: 255 / 255, blue: 255 / 255)
}

// Igual que los colores de Assets: permite escribir .foregroundStyle(.verdeTaco)
extension ShapeStyle where Self == Color {
    static var crema: Color { Color.crema }
    static var carbon: Color { Color.carbon }
    static var verdeTaco: Color { Color.verdeTaco }
    static var naranjaTaco: Color { Color.naranjaTaco }
    static var blanco: Color { Color.blanco }
}
