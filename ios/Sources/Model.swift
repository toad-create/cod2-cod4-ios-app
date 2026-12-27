import SwiftUI

struct ServerProfile: Codable {
    var name: String
    var game: String
    var ip: String
    var port: String
    var pass: String
    var cachedMaps: [String] = []
}

struct Player: Identifiable {
    let id: String
    let score: String
    let ping: String
    let name: String
}

@MainActor
final class RconModel: ObservableObject {
    @Published var profiles: [ServerProfile] = []
    @Published var selected = -1
    @Published var serverName = ""
    @Published var game = "CoD 2"
    @Published var ip = ""
    @Published var port = "28960"
    @Published var pass = ""
    @Published var maps: [String] = defaultCod2Maps
    @Published var mapsFromServer = false
    @Published var selectedMap = defaultCod2Maps[0]
    @Published var selectedMode = "sd"
    @Published var command = ""
    @Published var console = ""
    @Published var players: [Player] = []
    @Published var busy = false
    @Published var lang: String {
        didSet { UserDefaults.standard.set(lang, forKey: "lang") }
    }

    init() {
        let system = Locale.preferredLanguages.first?.hasPrefix("hu") == true ? "hu" : "en"
        lang = UserDefaults.standard.string(forKey: "lang") ?? system
        if let data = UserDefaults.standard.data(forKey: "profiles"),
           let saved = try? JSONDecoder().decode([ServerProfile].self, from: data) {
            profiles = saved
        }
        if !profiles.isEmpty { select(0) }
    }

    func t(_ hu: String, _ en: String) -> String { lang == "hu" ? hu : en }

    private func persist() {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: "profiles")
        }
    }

    // MARK: profiles

    func select(_ index: Int) {
        selected = index
        guard profiles.indices.contains(index) else { return }
        let p = profiles[index]
        serverName = p.name
        game = p.game
        ip = p.ip
        port = p.port
        pass = p.pass
        players = []
        resetMaps()
    }

    func resetMaps() {
        let cached = profiles.indices.contains(selected) ? profiles[selected].cachedMaps : []
        setMaps(cached.isEmpty ? (game == "CoD 4" ? defaultCod4Maps : defaultCod2Maps) : cached,
                fromServer: !cached.isEmpty)
    }

    private func setMaps(_ codes: [String], fromServer: Bool) {
        maps = codes
        mapsFromServer = fromServer
        selectedMap = codes.first ?? ""
    }

    func save() {
        let host = ip.trimmingCharacters(in: .whitespaces)
        guard !host.isEmpty else {
            console = t("Add meg az IP címet!", "Enter IP address!")
            return
        }
        let trimmed = serverName.trimmingCharacters(in: .whitespaces)
        let name = trimmed.isEmpty ? "CoD Server" : trimmed
        let existing = profiles.firstIndex { $0.name == name }
        let profile = ServerProfile(name: name, game: game, ip: host, port: port.isEmpty ? "28960" : port,
                                    pass: pass, cachedMaps: existing.map { profiles[$0].cachedMaps } ?? [])
        if let i = existing {
            profiles[i] = profile
        } else {
            profiles.append(profile)
        }
        persist()
        select(existing ?? profiles.count - 1)
        console = t("Szerver elmentve", "Server saved")
    }

    func deleteSelected() {
        guard profiles.indices.contains(selected) else { return }
        profiles.remove(at: selected)
        persist()
        selected = -1
        serverName = ""
        ip = ""
        port = "28960"
        pass = ""
        players = []
        resetMaps()
        console = t("Szerver törölve", "Server deleted")
    }

    // MARK: RCON

    /// Sends the commands one after another and returns each reply.
    private func exchange(_ commands: [String]) async -> [String]? {
        let host = ip.trimmingCharacters(in: .whitespaces)
        let portNumber = Int(port.trimmingCharacters(in: .whitespaces)) ?? 28960
        let password = pass
        guard !host.isEmpty, !password.isEmpty else {
            console = t("Add meg az IP címet és az RCON jelszót!", "Enter IP and RCON password!")
            return nil
        }
        let noReply = t("(Parancs elküldve, nem érkezett válasz)", "(Command sent, no text response)")
        let errorLabel = t("Hiba", "Error")

        busy = true
        defer { busy = false }
        console = "> \(commands.joined(separator: " ; "))\n" + t("Küldés...", "Sending...")

        return await withCheckedContinuation { continuation in
            Rcon.queue.async {
                var replies: [String] = []
                for (i, command) in commands.enumerated() {
                    if i > 0 { Thread.sleep(forTimeInterval: 0.25) }
                    do {
                        let reply = try Rcon.send(host: host, port: portNumber, password: password, command: command)
                        replies.append(reply.isEmpty ? noReply : reply)
                    } catch {
                        replies.append("\(errorLabel): \(error)")
                    }
                }
                continuation.resume(returning: replies)
            }
        }
    }

    func run(_ commands: String...) {
        Task {
            guard let replies = await exchange(commands) else { return }
            console = zip(commands, replies).map { "> \($0)\n\($1)" }.joined(separator: "\n\n")
        }
    }

    func status() {
        Task {
            guard let reply = await exchange(["status"])?.first else { return }
            console = "> status\n\n\(reply)"
            players = Self.parsePlayers(reply)
        }
    }

    func fetchMaps() {
        let profileIndex = selected
        Task {
            guard let replies = await exchange(["sv_mapRotation", "sv_mapRotationCurrent", "dir maps/mp"]) else { return }
            let combined = replies.joined(separator: "\n")
            let regex = try! NSRegularExpression(pattern: "\\b(mp_[a-zA-Z0-9_-]+)\\b")
            var found: [String] = []
            for match in regex.matches(in: combined, range: NSRange(combined.startIndex..., in: combined)) {
                guard let range = Range(match.range(at: 1), in: combined) else { continue }
                let code = combined[range].lowercased()
                if !found.contains(code) { found.append(code) }
            }
            if found.isEmpty {
                console = t("Nem sikerült pályát kiolvasni. Szerver válasza:", "No maps detected. Server response:") + "\n\n" + combined
                return
            }
            setMaps(found, fromServer: true)
            if profiles.indices.contains(profileIndex) {
                profiles[profileIndex].cachedMaps = found
                persist()
            }
            console = t("Beolvasott pályák", "Fetched maps") + " (\(found.count)):\n" + found.joined(separator: ", ")
        }
    }

    static func parsePlayers(_ status: String) -> [Player] {
        let regex = try! NSRegularExpression(
            pattern: "^\\s*(\\d+)\\s+(-?\\d+)\\s+(\\d+)\\s+(?:\\S+\\s+)?(.+?)\\s+\\d+\\s+\\d+\\.\\d+\\s+\\d+.*$")
        return status.components(separatedBy: .newlines).compactMap { line in
            guard let m = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) else { return nil }
            func group(_ i: Int) -> String {
                Range(m.range(at: i), in: line).map { String(line[$0]) } ?? ""
            }
            return Player(id: group(1), score: group(2), ping: group(3),
                          name: group(4).trimmingCharacters(in: .whitespaces))
        }
    }
}

