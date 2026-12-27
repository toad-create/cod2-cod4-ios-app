import SwiftUI

struct MapMeta {
    let name: String
    let tag: String
    let primary: UInt32
    let accent: UInt32
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

let knownMaps: [String: MapMeta] = [
    "mp_toujane": MapMeta(name: "Toujane, Tunisia", tag: "DESERT / URBAN", primary: 0x8C6239, accent: 0xE6B87D),
    "mp_carentan": MapMeta(name: "Carentan, France", tag: "NORMANDY TOWN", primary: 0x4B5D44, accent: 0xA3B899),
    "mp_burgundy": MapMeta(name: "Burgundy, France", tag: "VILLAGE", primary: 0x5C4B3B, accent: 0xC7B299),
    "mp_matmata": MapMeta(name: "Matmata, Tunisia", tag: "NORTH AFRICA", primary: 0x9E7142, accent: 0xF2C98A),
    "mp_dawnville": MapMeta(name: "St. Mere Eglise", tag: "NIGHT / TOWN", primary: 0x2B3A4A, accent: 0x7FA3C7),
    "mp_trainstation": MapMeta(name: "Caen Trainstation", tag: "RAILWAY", primary: 0x3E444B, accent: 0x9AA5B1),
    "mp_breakout": MapMeta(name: "Villers-Bocage", tag: "RUINS", primary: 0x525848, accent: 0xB0B8A2),
    "mp_decoy": MapMeta(name: "El Alamein", tag: "DESERT BASE", primary: 0x8A6D43, accent: 0xE0C088),
    "mp_downtown": MapMeta(name: "Moscow Downtown", tag: "WINTER CITY", primary: 0x3B4A59, accent: 0x9BB4CC),
    "mp_farmhouse": MapMeta(name: "Beltot, France", tag: "COUNTRYSIDE", primary: 0x48593E, accent: 0x9EB590),
    "mp_harbor": MapMeta(name: "Rostov Harbor", tag: "DOCKS / WINTER", primary: 0x334452, accent: 0x8CA6BD),
    "mp_leningrad": MapMeta(name: "Leningrad", tag: "CITY RUINS", primary: 0x444950, accent: 0xA2AAB5),
    "mp_railyard": MapMeta(name: "Stalingrad Railyard", tag: "INDUSTRIAL", primary: 0x4A4642, accent: 0xB3ABA3),
    "mp_rhine": MapMeta(name: "Wallendar, Germany", tag: "RHINE RIVER", primary: 0x3D4F49, accent: 0x91B0A6),
    "mp_crash": MapMeta(name: "Crash", tag: "HELI WRECK / DESERT", primary: 0x7D5A3C, accent: 0xE0A96D),
    "mp_crash_snow": MapMeta(name: "Winter Crash", tag: "WINTER / HOLIDAY", primary: 0x2F485E, accent: 0x99C7EB),
    "mp_strike": MapMeta(name: "Strike", tag: "MIDDLE EAST TOWN", primary: 0x8A6B46, accent: 0xE8C48E),
    "mp_backlot": MapMeta(name: "Backlot", tag: "CONSTRUCTION", primary: 0x6E5844, accent: 0xD4B08C),
    "mp_crossfire": MapMeta(name: "Crossfire", tag: "MAIN STREET", primary: 0x7A6248, accent: 0xDFC09B),
    "mp_vacant": MapMeta(name: "Vacant", tag: "RUSSIAN OFFICE", primary: 0x394856, accent: 0x8DA7BE),
    "mp_shipment": MapMeta(name: "Shipment", tag: "CONTAINERS", primary: 0x2F4F4F, accent: 0x7FBFBF),
    "mp_overgrown": MapMeta(name: "Overgrown", tag: "RURAL VALLEY", primary: 0x3E5438, accent: 0x98BA8E),
    "mp_citystreets": MapMeta(name: "District", tag: "MARKET STREETS", primary: 0x6B533B, accent: 0xCFA87E),
    "mp_bog": MapMeta(name: "Bog", tag: "NIGHT SWAMP", primary: 0x29382E, accent: 0x7AA387),
    "mp_bloc": MapMeta(name: "Bloc", tag: "PRIPYAT APARTMENTS", primary: 0x3E454D, accent: 0x98A4B3),
    "mp_broadcast": MapMeta(name: "Broadcast", tag: "TV STATION", primary: 0x3B4D5E, accent: 0x8FB3D4),
    "mp_cargoship": MapMeta(name: "Wet Work", tag: "RAIN / SHIP", primary: 0x26394A, accent: 0x78A2C7),
    "mp_convoy": MapMeta(name: "Ambush", tag: "DESERT HIGHWAY", primary: 0x856642, accent: 0xE3BF91),
    "mp_countdown": MapMeta(name: "Countdown", tag: "LAUNCH PAD", primary: 0x424A52, accent: 0x9BA8B5),
    "mp_creek": MapMeta(name: "Creek", tag: "FOREST RAVINE", primary: 0x364D35, accent: 0x8AB588),
    "mp_farm": MapMeta(name: "Downpour", tag: "RAINY FARM", primary: 0x35473A, accent: 0x85A88F),
    "mp_killhouse": MapMeta(name: "Killhouse", tag: "TRAINING WAREHOUSE", primary: 0x594E3E, accent: 0xC4B299),
    "mp_pipeline": MapMeta(name: "Pipeline", tag: "RAIL FACTORY", primary: 0x3D464F, accent: 0x96A7B8),
    "mp_showdown": MapMeta(name: "Showdown", tag: "DESERT ARENA", primary: 0x8C6843, accent: 0xE8C092),
]

let defaultCod2Maps = ["mp_toujane", "mp_carentan", "mp_burgundy", "mp_matmata", "mp_dawnville", "mp_trainstation", "mp_breakout"]
let defaultCod4Maps = ["mp_crash", "mp_strike", "mp_backlot", "mp_crossfire", "mp_vacant", "mp_shipment", "mp_overgrown", "mp_citystreets"]

struct GameMode: Identifiable {
    let code: String
    let label: String
    var id: String { code }
}

let gameModes: [GameMode] = [
    GameMode(code: "sd", label: "Search & Destroy (sd)"),
    GameMode(code: "tdm", label: "Team Deathmatch (tdm)"),
    GameMode(code: "dm", label: "Free-for-All / DM (dm)"),
    GameMode(code: "ctf", label: "Capture the Flag (ctf)"),
    GameMode(code: "dom", label: "Domination (dom)"),
    GameMode(code: "hq", label: "Headquarters (hq)"),
    GameMode(code: "sab", label: "Sabotage (sab)")
]

func mapName(_ code: String) -> String {
    if let known = knownMaps[code] { return known.name }
    let words = code.replacingOccurrences(of: "mp_", with: "").split(separator: "_")
    return words.map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
}

struct MapPreview: View {
    let code: String
    let game: String
    let fromServer: Bool

    var body: some View {
        let known = knownMaps[code]
        let hue = Double(code.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0xFFFFFF } % 360) / 360
        let primary = known.map { Color(hex: $0.primary) } ?? Color(hue: hue, saturation: 0.45, brightness: 0.48)
        let accent = known.map { Color(hex: $0.accent) } ?? Color(hue: hue, saturation: 0.35, brightness: 0.88)
        let tag = known?.tag ?? (fromServer ? "SERVER / CUSTOM MAP" : "CUSTOM MAP")

        ZStack {
            LinearGradient(colors: [primary, Color(hex: 0x10141D)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().stroke(accent.opacity(0.5), lineWidth: 1).frame(width: 36).offset(x: 30, y: -4)
            VStack(alignment: .leading) {
                Text("\(fromServer ? "SERVER" : game) - \(tag)")
                    .font(.system(size: 7, weight: .bold, design: .monospaced))
                    .foregroundColor(accent)
                Spacer()
                Text(mapName(code)).font(.system(size: 10, weight: .bold)).foregroundColor(.white)
                Text(code).font(.system(size: 8, design: .monospaced)).foregroundColor(.gray)
            }
            .lineLimit(1)
            .padding(6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(width: 115, height: 76)
        .clipped()
    }
}
