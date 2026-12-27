import SwiftUI

private let blue = Color(hex: 0x2B7DE9)
private let title = Color(hex: 0x4DA3FF)
private let orange = Color(hex: 0xE09132)
private let red = Color(hex: 0xD9534F)
private let gray = Color(hex: 0x2E3748)
private let panel = Color(hex: 0x1C212C)

struct ContentView: View {
    @StateObject private var model = RconModel()

    var body: some View {
        GeometryReader { screen in
            ScrollView {
                VStack(spacing: 8) {
                    header
                    serverForm
                    quickButtons
                    mapSection
                    playerSection
                    consoleSection
                    Text("by VTMK Geb").font(.caption2).foregroundColor(.gray)
                    Link("https://cod2.vtmk.hu", destination: URL(string: "https://cod2.vtmk.hu")!).font(.caption2).foregroundColor(title)
                }
                .padding(10)
                .frame(width: screen.size.width)
            }
        }
        .font(.footnote)
        .controlSize(.small)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .background(Color(hex: 0x12151C).ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text("CoD2 / CoD4 RCON Admin").font(.headline).foregroundColor(title)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text("by VTMK Geb").font(.caption2.bold()).foregroundColor(Color(hex: 0x7DFF9B))
                Link("https://cod2.vtmk.hu", destination: URL(string: "https://cod2.vtmk.hu")!).font(.caption2).foregroundColor(title)
            }
            Spacer()
            ForEach(["hu", "en"], id: \.self) { code in
                Button(code.uppercased()) { model.lang = code }
                    .buttonStyle(Filled(color: model.lang == code ? blue : gray, wide: false))
            }
        }
    }

    private var serverForm: some View {
        VStack(spacing: 8) {
            HStack {
                Picker("", selection: Binding(get: { model.selected }, set: { model.select($0) })) {
                    Text(model.t("Új szerver hozzáadása...", "Add new server...")).tag(-1)
                    ForEach(Array(model.profiles.enumerated()), id: \.offset) { i, p in
                        Text("[\(p.game)] \(p.name) (\(p.ip):\(p.port))").tag(i)
                    }
                }
                .pickerStyle(.menu)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .clipped()
                Button(model.t("Törlés", "Delete")) { model.deleteSelected() }
                    .buttonStyle(Filled(color: red, wide: false))
            }
            HStack {
                TextField(model.t("Szerver neve", "Server name"), text: $model.serverName)
                Picker("", selection: Binding(get: { model.game }, set: { model.game = $0; model.resetMaps() })) {
                    Text("CoD 2").tag("CoD 2")
                    Text("CoD 4").tag("CoD 4")
                }
            }
            HStack {
                TextField(model.t("IP cím", "IP address"), text: $model.ip)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                TextField("Port", text: $model.port)
                    .keyboardType(.numberPad)
                    .frame(width: 90)
            }
            SecureField(model.t("RCON Jelszó", "RCON Password"), text: $model.pass)
            Button(model.t("Szerver mentése / frissítése", "Save / Update Server")) { model.save() }
                .buttonStyle(Filled(color: gray))
        }
        .textFieldStyle(.roundedBorder)
    }

    private var quickButtons: some View {
        VStack(spacing: 8) {
            HStack {
                Button(model.t("Status + Játékosok", "Status + Players")) { model.status() }
                    .buttonStyle(Filled(color: blue))
                Button("Next Map") { model.run("map_rotate") }
                    .buttonStyle(Filled(color: blue))
            }
            HStack {
                Button("Fast Restart") { model.run("fast_restart") }
                    .buttonStyle(Filled(color: orange))
                Button("Map Restart") { model.run("map_restart") }
                    .buttonStyle(Filled(color: orange))
            }
        }
        .disabled(model.busy)
    }

    private var mapSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text(model.t("Pályák és játékmód:", "Maps & Game Mode:")).bold().foregroundColor(title)
                Spacer()
                Button(model.t("Pályák lekérése", "Fetch Maps")) { model.fetchMaps() }
                    .buttonStyle(Filled(color: Color(hex: 0x28A745), wide: false))
            }
            HStack {
                MapPreview(code: model.selectedMap,
                           game: model.game == "CoD 4" ? "CoD4" : "CoD2",
                           fromServer: model.mapsFromServer)
                VStack {
                    Picker("", selection: $model.selectedMap) {
                        ForEach(model.maps, id: \.self) { code in
                            Text("\(mapName(code)) (\(code))").tag(code)
                        }
                    }
                    Button(model.t("Csak pálya indítása", "Load Map Only")) { model.run("map \(model.selectedMap)") }
                        .buttonStyle(Filled(color: gray))
                }
                .frame(maxWidth: .infinity)
            }
            .padding(10)
            .background(panel)
            HStack {
                Picker("", selection: $model.selectedMode) {
                    ForEach(gameModes) { Text($0.label).tag($0.code) }
                }
                Spacer()
                Button(model.t("Csak mód", "Mode Only")) { model.run("g_gametype \(model.selectedMode)") }
                    .buttonStyle(Filled(color: gray, wide: false))
            }
            Button(model.t("Mód + Pálya indítása együtt", "Launch Mode + Map Together")) {
                model.run("g_gametype \(model.selectedMode)", "map \(model.selectedMap)")
            }
            .buttonStyle(Filled(color: blue))
        }
        .disabled(model.busy)
    }

    private var playerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(model.t("Online játékosok:", "Online Players:")).bold().foregroundColor(title)
            if model.players.isEmpty {
                Text(model.t("Nincs online játékos (nyomj a Status + Játékosok gombra).", "No online players (press Status + Players)."))
                    .font(.footnote).foregroundColor(.gray)
            }
            ForEach(model.players) { player in
                HStack {
                    Text("#\(player.id)  \(player.name)  (Score: \(player.score) | Ping: \(player.ping))")
                        .font(.footnote)
                    Spacer()
                    Button("Kick") { model.run("clientkick \(player.id)") }
                        .buttonStyle(Filled(color: orange, wide: false))
                    Button("Ban") { model.run("banClient \(player.id)") }
                        .buttonStyle(Filled(color: red, wide: false))
                }
                .padding(8)
                .background(panel)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .disabled(model.busy)
    }

    private var consoleSection: some View {
        VStack(spacing: 10) {
            HStack {
                TextField(model.t("Egyéni parancs...", "Custom command..."), text: $model.command)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .onSubmit(sendCustom)
                Button(model.t("Küldés", "Send"), action: sendCustom)
                    .buttonStyle(Filled(color: blue, wide: false))
                    .disabled(model.busy)
            }
            Text(model.console.isEmpty ? model.t("Készen áll...", "Ready...") : model.console)
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(Color(hex: 0x7DFF9B))
                .textSelection(.enabled)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 140, alignment: .topLeading)
                .background(Color(hex: 0x0D1016))
        }
    }

    private func sendCustom() {
        let cmd = model.command.trimmingCharacters(in: .whitespaces)
        guard !cmd.isEmpty, !model.busy else { return }
        model.run(cmd)
        model.command = ""
    }
}

private struct Filled: ButtonStyle {
    let color: Color
    var wide = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.bold())
            .foregroundColor(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: wide ? .infinity : nil)
            .background(color.opacity(configuration.isPressed ? 0.6 : 1))
            .cornerRadius(6)
    }
}
