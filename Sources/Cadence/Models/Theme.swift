import SwiftUI

enum CadenceThemeID: String, CaseIterable, Identifiable, Codable, Sendable {
    case atelierAstra
    case kyotoSlate
    case serikaDark
    case alpineDawn
    case nordicFrost
    case midnightCedar
    case orbitalViolet

    var id: String { rawValue }
}

struct CadenceTheme: Identifiable, Sendable {
    let id: CadenceThemeID
    let name: String
    let tagline: String
    let baseTop: Color
    let baseMid: Color
    let baseBottom: Color
    let accent: Color
    let secondaryAccent: Color
    let errorColor: Color
    let correctText: Color
    let untypedText: Color

    static let all: [CadenceTheme] = [
        CadenceTheme(
            id: .atelierAstra,
            name: "Atelier Astra",
            tagline: "Holo cyan & warm studio lamp",
            baseTop: Color(red: 7.0/255.0, green: 11.0/255.0, blue: 18.0/255.0),
            baseMid: Color(red: 11.0/255.0, green: 22.0/255.0, blue: 34.0/255.0),
            baseBottom: Color(red: 9.0/255.0, green: 13.0/255.0, blue: 24.0/255.0),
            accent: Color(red: 63.0/255.0, green: 242.0/255.0, blue: 1.0),
            secondaryAccent: Color(red: 1.0, green: 180.0/255.0, blue: 94.0/255.0),
            errorColor: Color(red: 1.0, green: 90.0/255.0, blue: 100.0/255.0),
            correctText: Color(red: 196.0/255.0, green: 244.0/255.0, blue: 1.0),
            untypedText: Color(red: 143.0/255.0, green: 179.0/255.0, blue: 194.0/255.0)
        ),
        CadenceTheme(
            id: .kyotoSlate,
            name: "Kyoto Slate",
            tagline: "Slate glass & lantern mist",
            baseTop: Color(red: 0.055, green: 0.075, blue: 0.115),
            baseMid: Color(red: 0.070, green: 0.095, blue: 0.145),
            baseBottom: Color(red: 0.035, green: 0.048, blue: 0.078),
            accent: Color(red: 0.56, green: 0.80, blue: 0.96),
            secondaryAccent: Color(red: 0.96, green: 0.74, blue: 0.44),
            errorColor: Color(red: 0.96, green: 0.44, blue: 0.46),
            correctText: Color(red: 0.95, green: 0.97, blue: 1.0),
            untypedText: Color(red: 0.52, green: 0.60, blue: 0.70)
        ),
        CadenceTheme(
            id: .serikaDark,
            name: "Serika Dark",
            tagline: "Classic warm gold & obsidian",
            baseTop: Color(red: 0.115, green: 0.120, blue: 0.132),
            baseMid: Color(red: 0.145, green: 0.150, blue: 0.165),
            baseBottom: Color(red: 0.082, green: 0.086, blue: 0.095),
            accent: Color(red: 0.89, green: 0.72, blue: 0.08),
            secondaryAccent: Color(red: 0.96, green: 0.84, blue: 0.42),
            errorColor: Color(red: 0.86, green: 0.34, blue: 0.37),
            correctText: Color(red: 0.91, green: 0.90, blue: 0.86),
            untypedText: Color(red: 0.44, green: 0.45, blue: 0.48)
        ),
        CadenceTheme(
            id: .alpineDawn,
            name: "Alpine Dawn",
            tagline: "Rose-gold alpenglow",
            baseTop: Color(red: 0.095, green: 0.068, blue: 0.105),
            baseMid: Color(red: 0.135, green: 0.090, blue: 0.125),
            baseBottom: Color(red: 0.055, green: 0.042, blue: 0.072),
            accent: Color(red: 0.97, green: 0.68, blue: 0.54),
            secondaryAccent: Color(red: 0.82, green: 0.68, blue: 0.96),
            errorColor: Color(red: 0.98, green: 0.42, blue: 0.52),
            correctText: Color(red: 0.98, green: 0.95, blue: 0.96),
            untypedText: Color(red: 0.58, green: 0.50, blue: 0.56)
        ),
        CadenceTheme(
            id: .nordicFrost,
            name: "Nordic Frost",
            tagline: "Arctic teal & glacier glass",
            baseTop: Color(red: 0.048, green: 0.082, blue: 0.105),
            baseMid: Color(red: 0.062, green: 0.110, blue: 0.135),
            baseBottom: Color(red: 0.032, green: 0.054, blue: 0.072),
            accent: Color(red: 0.45, green: 0.88, blue: 0.82),
            secondaryAccent: Color(red: 0.66, green: 0.84, blue: 0.98),
            errorColor: Color(red: 0.95, green: 0.46, blue: 0.48),
            correctText: Color(red: 0.93, green: 0.98, blue: 0.98),
            untypedText: Color(red: 0.44, green: 0.58, blue: 0.62)
        ),
        CadenceTheme(
            id: .midnightCedar,
            name: "Midnight Cedar",
            tagline: "Smoked cedar & ember warmth",
            baseTop: Color(red: 0.092, green: 0.062, blue: 0.048),
            baseMid: Color(red: 0.128, green: 0.084, blue: 0.062),
            baseBottom: Color(red: 0.055, green: 0.036, blue: 0.028),
            accent: Color(red: 0.96, green: 0.66, blue: 0.36),
            secondaryAccent: Color(red: 0.98, green: 0.82, blue: 0.54),
            errorColor: Color(red: 0.96, green: 0.40, blue: 0.40),
            correctText: Color(red: 0.98, green: 0.94, blue: 0.89),
            untypedText: Color(red: 0.56, green: 0.46, blue: 0.40)
        ),
        CadenceTheme(
            id: .orbitalViolet,
            name: "Orbital Violet",
            tagline: "Starlight & ultraviolet aurora",
            baseTop: Color(red: 0.064, green: 0.054, blue: 0.125),
            baseMid: Color(red: 0.088, green: 0.074, blue: 0.172),
            baseBottom: Color(red: 0.038, green: 0.032, blue: 0.082),
            accent: Color(red: 0.68, green: 0.60, blue: 1.0),
            secondaryAccent: Color(red: 0.46, green: 0.88, blue: 0.92),
            errorColor: Color(red: 0.98, green: 0.44, blue: 0.56),
            correctText: Color(red: 0.95, green: 0.95, blue: 1.0),
            untypedText: Color(red: 0.50, green: 0.48, blue: 0.66)
        )
    ]

    static func forID(_ id: CadenceThemeID) -> CadenceTheme {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}
