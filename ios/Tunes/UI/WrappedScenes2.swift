import SwiftUI

private func px(_ size: CGFloat) -> Font { WrappedFonts.font(.pressStart, size: size) }
private func vt(_ size: CGFloat) -> Font { WrappedFonts.font(.vt323, size: size) }

// MARK: - Arcade

/// Your top artist as a boss fight. Its health bar is your hours together.
struct ArcadeBoss: View {
    let data: WrappedData
    let open: (StatsStore.ArtistStat) -> Void
    @Environment(\.wrapped) private var w

    private static let boss = [
        "...XX......XX...",
        "....XX....XX....",
        "...XXXXXXXXXX...",
        "..XXoXXXXXXoXX..",
        ".XXXooXXXXooXXX.",
        "XXXXXXXXXXXXXXXX",
        "XX.XXXXXXXXXX.XX",
        "XX.XX......XX.XX",
        "...XXX....XXX...",
        "..XX..XXXX..XX.."
    ]
    private static let ship = [
        ".....X.....",
        "....XXX....",
        "....XoX....",
        ".XXXXXXXXX.",
        "XXXXXXXXXXX",
        "XXXXXXXXXXX",
        "XX.XXXXX.XX"
    ]

    var body: some View {
        Bleed { size, top, bottom in
            if let a = data.topArtists.first {
                let hours = Int((a.seconds / 3600).rounded())
                let cap = max(50, Int((Double(hours) / 50).rounded(.up)) * 50)
                let song = data.topSongs.first { $0.artist.id == a.artist.id }
                VStack(alignment: .leading, spacing: 0) {
                    Text("BOSS · \(a.artist.name.uppercased())").font(px(8)).lineLimit(1).foregroundStyle(w.palette.ink)
                    ZStack(alignment: .leading) {
                        Rectangle().stroke(w.palette.ink, lineWidth: 3)
                        Rectangle().fill(w.palette.c)
                            .frame(width: max(4, (size.width - 58) * CGFloat(hours) / CGFloat(cap)))
                            .padding(5)
                    }
                    .frame(height: 22)
                    .padding(.top, 8)
                    Text("HP \(hours) / \(cap) HOURS").font(px(8)).foregroundStyle(w.palette.c)
                        .frame(maxWidth: .infinity, alignment: .trailing).padding(.top, 8)
                    TimelineView(.periodic(from: .now, by: 0.1)) { ctx in
                        let phase = Int(ctx.date.timeIntervalSinceReferenceDate * 10) % 30
                        let firing = phase < 7
                        ZStack {
                            Sprite(rows: Self.boss, pixel: 10, main: firing && phase % 2 == 0 ? w.palette.ink : w.palette.c, second: w.palette.bg)
                                .offset(x: firing ? (phase % 2 == 0 ? -4 : 4) : 0)
                                .offset(y: -90)
                            if firing {
                                Rectangle().fill(w.palette.b).frame(width: 4, height: 150).offset(x: -60, y: 20)
                                    .shadow(color: w.palette.b, radius: 6)
                            }
                            Sprite(rows: Self.ship, pixel: 5, main: w.palette.a, second: w.palette.b)
                                .offset(x: -60, y: 116)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .frame(height: 300)
                    Rectangle().fill(w.palette.ink.opacity(0.5)).frame(height: 2)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("A WILD TOP ARTIST APPEARS!").font(px(8)).foregroundStyle(w.palette.b)
                        Text("\(a.artist.name.uppercased()) USED \((song?.title ?? "EVERYTHING").uppercased())!").font(vt(26)).lineLimit(2)
                        Text("IT'S SUPER EFFECTIVE. \(song.map { "\($0.plays) PLAYS." } ?? "\(a.plays) PLAYS.")").font(vt(26))
                        HStack(spacing: 28) {
                            Button { open(a) } label: {
                                Text("> RECEIPT").font(px(8)).foregroundStyle(w.palette.ink)
                                    .padding(.vertical, 6).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Text("RUN").font(px(8)).foregroundStyle(w.palette.ink.opacity(0.35))
                        }
                        .padding(.top, 4)
                    }
                    .foregroundStyle(w.palette.ink)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.black.opacity(0.6))
                    .overlay(Rectangle().stroke(w.palette.ink, lineWidth: 4))
                    .padding(.top, 18)
                    .appear(0.3)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 24)
                .padding(.top, top + 10)
                .padding(.bottom, bottom + 20)
                .frame(width: size.width, height: size.height, alignment: .top)
            }
        }
    }
}

/// Your listening time on an LED board, and every day of the period as a dot: lit if you played music.
struct ArcadeDots: View {
    let data: WrappedData
    @State private var days: [Bool] = []
    @Environment(\.wrapped) private var w

    private static let glyphs: [Character: [String]] = [
        "0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"],
        "2": ["111", "001", "111", "100", "111"], "3": ["111", "001", "111", "001", "111"],
        "4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "111", "001", "111"],
        "6": ["111", "100", "111", "101", "111"], "7": ["111", "001", "010", "010", "010"],
        "8": ["111", "101", "111", "101", "111"], "9": ["111", "101", "111", "001", "111"]
    ]

    var body: some View {
        let amount = WAmount(data.total)
        let digits = Array(String(amount.value))
        Bleed { size, top, bottom in
            let width = size.width - 48
            let pitch = min(16, width / CGFloat(digits.count * 7 - 1))
            let cols = 19
            let rows = max(1, Int(ceil(Double(max(days.count, 1)) / Double(cols))))
            let fieldPitch = min(17, width / CGFloat(cols), max(6, (size.height - top - bottom - pitch * 10 - 230) / CGFloat(rows)))
            VStack(alignment: .leading, spacing: 14) {
                Text("LISTENING TIME").font(px(8)).foregroundStyle(w.palette.a)
                TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    Canvas { gc, csize in
                        drawDigits(&gc, csize, digits: digits, pitch: pitch, t: t)
                    }
                    .frame(width: width, height: pitch * 10)
                }
                Text(amount.unit.uppercased()).font(px(16)).foregroundStyle(w.palette.b)
                if !days.isEmpty {
                    TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                        let t = ctx.date.timeIntervalSinceReferenceDate
                        Canvas { gc, csize in
                            drawDays(&gc, csize, cols: cols, pitch: fieldPitch, t: t)
                        }
                        .frame(width: CGFloat(cols) * fieldPitch, height: CGFloat(rows) * fieldPitch)
                    }
                    .padding(.top, 8)
                    Text("\(days.filter { $0 }.count) OF \(days.count) DAYS WITH MUSIC").font(vt(24)).foregroundStyle(w.palette.ink)
                }
                Text("\(Int(data.total / 60).formatted()) MINUTES IN TOTAL").font(vt(24)).foregroundStyle(w.palette.ink.opacity(0.75))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.top, top + 10)
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
        .task {
            let cal = Calendar.current
            let end = cal.startOfDay(for: data.records.last?.start ?? .now)
            let first = cal.startOfDay(for: data.records.first?.start ?? .now)
            let start = max(first, cal.date(byAdding: .day, value: -365, to: end) ?? first)
            let listened = Set(data.records.map { cal.startOfDay(for: $0.start) })
            var out: [Bool] = []
            var d = start
            while d <= end && out.count < 400 {
                out.append(listened.contains(d))
                d = cal.date(byAdding: .day, value: 1, to: d) ?? end.addingTimeInterval(86_400)
            }
            days = out
        }
    }

    private func drawDigits(_ gc: inout GraphicsContext, _ s: CGSize, digits: [Character], pitch: CGFloat, t: Double) {
        var on = [Path](repeating: Path(), count: 4), off = Path()
        let dot = pitch * 0.72
        let center = CGPoint(x: s.width / 2, y: s.height / 2)
        for (di, ch) in digits.enumerated() {
            let g = Self.glyphs[ch] ?? Self.glyphs["0"]!
            for (gy, row) in g.enumerated() {
                for (gx, bit) in row.enumerated() {
                    for sy in 0..<2 {
                        for sx in 0..<2 {
                            let x = (CGFloat(di * 7 + gx * 2 + sx) + 0.5) * pitch
                            let y = (CGFloat(gy * 2 + sy) + 0.5) * pitch
                            let rect = CGRect(x: x - dot / 2, y: y - dot / 2, width: dot, height: dot)
                            if bit == "1" {
                                let dist = hypot(x - center.x, y - center.y) / pitch
                                let wave = 0.5 + 0.5 * sin(t * 3 - Double(dist) * 0.45)
                                on[min(3, Int(wave * 4))].addEllipse(in: rect)
                            } else {
                                off.addEllipse(in: rect)
                            }
                        }
                    }
                }
            }
        }
        gc.fill(off, with: .color(w.palette.ink.opacity(0.08)))
        for (i, p) in on.enumerated() {
            gc.fill(p, with: .color(w.palette.b.opacity(0.55 + Double(i) * 0.15)))
        }
    }

    private func drawDays(_ gc: inout GraphicsContext, _ s: CGSize, cols: Int, pitch: CGFloat, t: Double) {
        var lit = [Path](repeating: Path(), count: 4), dark = Path()
        let dot = pitch * 0.62
        let center = CGPoint(x: s.width / 2, y: s.height / 2)
        for (i, on) in days.enumerated() {
            let x = (CGFloat(i % cols) + 0.5) * pitch, y = (CGFloat(i / cols) + 0.5) * pitch
            let rect = CGRect(x: x - dot / 2, y: y - dot / 2, width: dot, height: dot)
            if on {
                let dist = hypot(x - center.x, y - center.y) / pitch
                let wave = 0.5 + 0.5 * sin(t * 2.6 - Double(dist) * 0.5)
                lit[min(3, Int(wave * 4))].addEllipse(in: rect)
            } else {
                dark.addEllipse(in: rect)
            }
        }
        gc.fill(dark, with: .color(w.palette.ink.opacity(0.12)))
        for (i, p) in lit.enumerated() { gc.fill(p, with: .color(w.palette.a.opacity(0.45 + Double(i) * 0.18))) }
    }
}

/// Your genres stacked up as falling blocks, more rows for the genres you played most. Tap one to hear it.
struct ArcadeBlocks: View {
    let data: WrappedData
    let playing: String?
    let play: (String) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        let genres = Array(data.genres.prefix(5))
        let colors = [w.palette.a, w.palette.b, w.palette.c, w.palette.ink, w.palette.a.opacity(0.6)]
        Bleed { size, top, bottom in
            let wellH = min(440, size.height - top - bottom - 250)
            let cell = min(22, (wellH - 6) / 20, (size.width * 0.62) / 10).rounded(.down)
            HStack(alignment: .top, spacing: 18) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("YOUR GENRES").font(px(16)).foregroundStyle(w.palette.b)
                    TimelineView(.periodic(from: .now, by: 0.35)) { ctx in
                        let step = Int(ctx.date.timeIntervalSinceReferenceDate / 0.35)
                        Canvas { gc, _ in drawWell(&gc, cell: cell, step: step, genres: genres, colors: colors) }
                            .frame(width: cell * 10, height: cell * 20)
                    }
                    .padding(3)
                    .overlay(Rectangle().stroke(w.palette.a, lineWidth: 3))
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(genres.enumerated()), id: \.offset) { i, g in
                            Button { play(g.name) } label: {
                                HStack(spacing: 8) {
                                    Rectangle().fill(colors[i]).frame(width: 12, height: 12)
                                    Text("\(g.name.uppercased()) \(Int((g.share * 100).rounded()))%").font(px(8)).lineLimit(1)
                                    if playing == g.name { Text("♪").font(vt(22)).modifier(Blink(period: 0.6)) }
                                }
                                .foregroundStyle(w.palette.ink)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        Text("TAP A GENRE TO HEAR IT").font(px(8)).foregroundStyle(w.palette.ink.opacity(0.5)).padding(.top, 4)
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    stat("SONGS", "\(data.songCount)")
                    stat("ARTISTS", "\(data.artistCount)")
                    stat("TOP", genres.first?.name.uppercased() ?? "-")
                }
                .padding(.top, 40)
            }
            .padding(.horizontal, 22)
            .padding(.top, top + 10)
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
    }

    private func stat(_ k: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(k).font(px(8)).foregroundStyle(w.palette.a)
            Text(v).font(vt(28)).foregroundStyle(w.palette.ink).lineLimit(2).minimumScaleFactor(0.6)
        }
    }

    private func drawWell(_ gc: inout GraphicsContext, cell: CGFloat, step: Int, genres: [(name: String, share: Double)], colors: [Color]) {
        let total = max(genres.reduce(0) { $0 + $1.share }, 0.01)
        var row = 19
        func block(_ x: Int, _ y: Int, _ color: Color) {
            let r = CGRect(x: CGFloat(x) * cell, y: CGFloat(y) * cell, width: cell - 1, height: cell - 1)
            gc.fill(Path(r), with: .color(color))
            gc.fill(Path(CGRect(x: r.minX, y: r.minY, width: r.width, height: 3)), with: .color(.white.opacity(0.35)))
            gc.fill(Path(CGRect(x: r.minX, y: r.maxY - 3, width: r.width, height: 3)), with: .color(.black.opacity(0.3)))
        }
        for (i, g) in genres.enumerated() {
            let rows = max(1, Int((g.share / total * 14).rounded()))
            for r in 0..<rows where row >= 6 {
                let gap = r == rows - 1 ? (i * 7 + 3) % 10 : -1
                for x in 0..<10 where x != gap { block(x, row, colors[i]) }
                row -= 1
            }
        }
        // A T piece falling into the space above the stack.
        let room = max(1, row - 1)
        let y = step % room
        for (dx, dy) in [(3, 0), (4, 0), (5, 0), (4, 1)] { block(dx, y + dy, w.palette.ink) }
    }
}

/// The last slide as a game over screen that isn't really over.
struct ArcadeOver: View {
    let data: WrappedData
    let share: () -> Void
    @State private var start = Date.now
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            VStack(spacing: 0) {
                Text("GAME\nOVER?").font(px(32)).multilineTextAlignment(.center).lineSpacing(10)
                    .foregroundStyle(w.palette.c).shadow(color: w.palette.b, radius: 0, x: 4, y: 4)
                    .padding(.top, top + 20)
                Text("NOT EVEN CLOSE.").font(px(8)).foregroundStyle(w.palette.a).padding(.top, 18)
                VStack(spacing: 14) {
                    row("HOURS", "\(Int((data.total / 3600).rounded()))", w.palette.b)
                    row("TOP ARTIST", data.topArtists.first?.artist.name ?? "-", w.palette.c)
                    row("TOP SONG", data.topSongs.first?.title ?? "-", w.palette.a)
                    row("TOP GENRE", data.genres.first?.name ?? "-", w.palette.ink)
                    if data.streak.days > 1 { row("STREAK", "\(data.streak.days) DAYS", w.palette.b) }
                }
                .padding(16)
                .overlay(Rectangle().stroke(w.palette.ink, lineWidth: 3))
                .padding(.top, 30)
                .appear(0.2)
                Text("CONTINUE?").font(px(16)).foregroundStyle(w.palette.ink).padding(.top, 34)
                TimelineView(.periodic(from: .now, by: 1)) { ctx in
                    Text("\(max(0, 9 - Int(ctx.date.timeIntervalSince(start))))").font(px(32)).foregroundStyle(w.palette.b)
                }
                .padding(.top, 12)
                Spacer(minLength: 12)
                Button(action: share) {
                    Text("SHARE").font(px(16)).foregroundStyle(wOn(w.palette.c))
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(w.palette.c)
                        .background(w.palette.ink.offset(x: 5, y: 5))
                }
                .buttonStyle(PressStyle())
                .padding(.bottom, bottom + 28)
            }
            .padding(.horizontal, 28)
            .frame(width: size.width, height: size.height)
        }
        .onAppear { start = .now }
    }

    private func row(_ k: String, _ v: String, _ c: Color) -> some View {
        HStack {
            Text(k).font(px(8)).foregroundStyle(w.palette.ink)
            Spacer(minLength: 12)
            Text(v.uppercased()).font(vt(24)).foregroundStyle(c).lineLimit(1)
        }
    }
}

// MARK: - Night Drive

/// A retro desktop: Windows-style dialogs.
private struct Win95: View {
    let title: String
    var accent: Color
    let content: AnyView

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title).font(vt(20)).foregroundStyle(.white)
                Spacer()
                Text("×").font(vt(20)).foregroundStyle(.black)
                    .frame(width: 20, height: 18)
                    .background(Self.bevel(raised: true))
            }
            .padding(.horizontal, 6).padding(.vertical, 3)
            .background(LinearGradient(colors: [accent, Color(hex: "#3A0CA3")], startPoint: .leading, endPoint: .trailing))
            content
                .foregroundStyle(.black)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(3)
        .background(Self.bevel(raised: true))
        .shadow(color: .black.opacity(0.35), radius: 0, x: 5, y: 5)
    }

    static func bevel(raised: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(raised ? Color(hex: "#404040") : .white)
            Rectangle().fill(raised ? .white : Color(hex: "#404040")).padding(.bottom, 2).padding(.trailing, 2)
            Rectangle().fill(Color(hex: "#C0C0C0")).padding(2)
        }
    }
}

/// Your listening time as a pop-up on an old desktop.
struct DriveDesktop: View {
    let data: WrappedData
    @State private var progress: CGFloat = 0
    @Environment(\.wrapped) private var w

    var body: some View {
        let amount = WAmount(data.total)
        let minutes = Int(data.total / 60)
        Bleed { size, top, bottom in
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [RGBA.mix(w.palette.a, w.palette.b, 0.55), w.palette.a, w.palette.x(1, w.palette.a)],
                               startPoint: .top, endPoint: .bottomTrailing)
                Circle().fill(RadialGradient(colors: [.white.opacity(0.7), w.palette.a.opacity(0.4), .clear], center: .init(x: 0.35, y: 0.3), startRadius: 0, endRadius: 170))
                    .frame(width: 320, height: 320)
                    .offset(x: size.width * 0.3, y: size.height * 0.42)
                VStack(spacing: 22) {
                    icon("opticaldisc", "wrapped.exe")
                    icon("folder.fill", "my music")
                    icon("trash.fill", "skips")
                }
                .offset(x: 14, y: top + 24)
                Win95(title: "minutes.exe", accent: w.palette.a, content: AnyView(
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 30)).foregroundStyle(.yellow)
                                .shadow(color: .black, radius: 0, x: 1, y: 1)
                            Text("You listened to a lot of music \(data.periodName).").font(vt(22)).fixedSize(horizontal: false, vertical: true)
                        }
                        Text(minutes.formatted()).font(vt(74)).foregroundStyle(Color(hex: "#3A0CA3")).lineLimit(1).minimumScaleFactor(0.5)
                        Text("MINUTES").font(vt(24))
                        HStack(spacing: 8) {
                            Spacer()
                            Text("Keep going").font(vt(20)).padding(.horizontal, 10).padding(.vertical, 2).background(Win95.bevel(raised: true))
                            Text("OK").font(vt(20)).padding(.horizontal, 18).padding(.vertical, 2).background(Win95.bevel(raised: true))
                        }
                    }
                ))
                .frame(width: size.width - 96)
                .offset(x: 74, y: top + 30)
                .appear(0.2)
                Win95(title: "stats.txt", accent: w.palette.x(1, w.palette.a), content: AnyView(
                    Text("\(amount.value) \(amount.unit) over \(Fmt.plural(data.daysListened, "day")).\n\(Fmt.plural(data.songCount, "song")), \(Fmt.plural(data.artistCount, "artist")).")
                        .font(vt(21)).fixedSize(horizontal: false, vertical: true)
                ))
                .frame(width: size.width * 0.62)
                .offset(x: 22, y: size.height * 0.58)
                .appear(0.7)
                Win95(title: "progress", accent: w.palette.a, content: AnyView(
                    VStack(alignment: .leading, spacing: 6) {
                        Text(progress < 1 ? "Adding up your year…" : "Done.").font(vt(20))
                        GeometryReader { g in
                            HStack(spacing: 2) {
                                ForEach(0..<Int(max(0, (g.size.width - 4) / 12) * progress), id: \.self) { _ in
                                    Rectangle().fill(Color(hex: "#3A0CA3")).frame(width: 10)
                                }
                            }
                            .padding(2)
                        }
                        .frame(height: 20)
                        .background(Win95.bevel(raised: false))
                    }
                ))
                .frame(width: size.width * 0.58)
                .offset(x: size.width * 0.36, y: size.height * 0.72)
                .appear(1.1)
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "music.note")
                        Text("Start").font(vt(22)).bold()
                    }
                    .padding(.horizontal, 8).padding(.vertical, 1)
                    .background(Win95.bevel(raised: true))
                    Spacer()
                    Text(Date.now.formatted(date: .numeric, time: .omitted)).font(vt(20))
                        .padding(.horizontal, 8).padding(.vertical, 1)
                        .background(Win95.bevel(raised: false))
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 6).padding(.top, 5).padding(.bottom, bottom + 4)
                .frame(width: size.width)
                .background(Color(hex: "#C0C0C0").overlay(alignment: .top) { Rectangle().fill(.white).frame(height: 2) })
                .frame(width: size.width, height: size.height, alignment: .bottom)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
        .task {
            try? await Task.sleep(for: .milliseconds(1300))
            for i in 1...20 {
                try? await Task.sleep(for: .milliseconds(70))
                progress = CGFloat(i) / 20
            }
        }
    }

    private func icon(_ symbol: String, _ name: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol).font(.system(size: 26)).foregroundStyle(.white)
                .shadow(color: .black.opacity(0.5), radius: 0, x: 1, y: 1)
            Text(name).font(vt(16)).foregroundStyle(.white)
        }
        .frame(width: 60)
    }
}

/// Your top songs on a VHS tape: #1 playing, the rest as the next channels.
struct DriveTape: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @State private var start = Date.now
    @State private var band = false
    @Environment(\.wrapped) private var w

    var body: some View {
        let songs = Array(data.topSongs.prefix(5))
        Bleed { size, top, bottom in
            ZStack {
                LinearGradient(colors: [Color(hex: "#1B0838"), Color(hex: "#05030F")], startPoint: .top, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        ZStack {
                            Text("PLAY ▶").foregroundStyle(Color(hex: "#FF0050")).offset(x: -2)
                            Text("PLAY ▶").foregroundStyle(Color(hex: "#00D0FF")).offset(x: 2)
                            Text("PLAY ▶").foregroundStyle(.white)
                        }
                        .font(vt(44))
                        Spacer()
                        TimelineView(.periodic(from: .now, by: 1)) { ctx in
                            let s = Int(ctx.date.timeIntervalSince(start))
                            Text(String(format: "SP 0:%02d:%02d", s / 60, s % 60)).font(vt(28)).foregroundStyle(.white)
                        }
                    }
                    if let s = songs.first {
                        Button { open(s) } label: {
                            ZStack {
                                wArt(s, size.width - 52)
                                    .saturation(1.3).contrast(1.08)
                                LinearGradient(colors: [Color(hex: "#FF0050").opacity(0.25), .clear, .clear, Color(hex: "#00D0FF").opacity(0.25)],
                                               startPoint: .leading, endPoint: .trailing).blendMode(.screen)
                                Rectangle().fill(.white.opacity(0.18)).frame(height: 10).blur(radius: 2)
                                    .offset(y: band ? (size.width - 52) / 2 : -(size.width - 52) / 2)
                            }
                            .frame(width: size.width - 52, height: (size.width - 52) * 0.62)
                            .clipped()
                        }
                        .buttonStyle(.plain)
                        .appear(0.2)
                        Text("CH 01 · YOUR #1 SONG").font(vt(22)).foregroundStyle(w.palette.x(1, w.palette.a))
                        ZStack(alignment: .leading) {
                            Text(s.title.uppercased()).foregroundStyle(Color(hex: "#FF0050")).offset(x: -2)
                            Text(s.title.uppercased()).foregroundStyle(Color(hex: "#00D0FF")).offset(x: 2)
                            Text(s.title.uppercased()).foregroundStyle(.white)
                        }
                        .font(vt(58)).lineLimit(2).minimumScaleFactor(0.5)
                        .appear(0.35)
                        Text("\(s.artist.name.uppercased()) · \(s.plays) PLAYS").font(vt(24)).foregroundStyle(w.palette.a)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(songs.dropFirst().enumerated()), id: \.element.id) { i, s in
                            Button { open(s) } label: {
                                HStack(spacing: 10) {
                                    Text(String(format: "CH %02d", i + 2)).foregroundStyle(w.palette.x(1, w.palette.a))
                                    Text(s.title.uppercased()).lineLimit(1)
                                    Spacer(minLength: 6)
                                    Text("\(s.plays)").foregroundStyle(.white.opacity(0.6))
                                }
                                .font(vt(24)).foregroundStyle(.white)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .appear(0.5 + Double(i) * 0.1)
                        }
                    }
                    .padding(.top, 6)
                    Spacer(minLength: 0)
                    HStack {
                        Text("◀◀ REW   ▶ PLAY   ▶▶ FF").font(vt(22)).foregroundStyle(.white.opacity(0.85))
                        Spacer()
                        Text("● REC").font(vt(22)).foregroundStyle(Color(hex: "#FF4060")).modifier(Blink())
                    }
                }
                .padding(.horizontal, 26)
                .padding(.top, top + 6)
                .padding(.bottom, bottom + 26)
                Canvas { gc, s in
                    var lines = Path()
                    var y: CGFloat = 0
                    while y < s.height { lines.addRect(CGRect(x: 0, y: y, width: s.width, height: 1)); y += 3 }
                    gc.fill(lines, with: .color(.black.opacity(0.22)))
                }
                .allowsHitTesting(false)
            }
            .frame(width: size.width, height: size.height)
        }
        .onAppear {
            start = .now
            withAnimation(.linear(duration: 3.2).repeatForever(autoreverses: false)) { band = true }
        }
    }
}

/// Your top artist arriving on a sunset beach, in chrome letters.
struct DriveArrival: View {
    let data: WrappedData
    let open: (StatsStore.ArtistStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let a = data.topArtists.first {
                VStack(alignment: .leading, spacing: 14) {
                    Text("NOW ARRIVING · YOUR TOP ARTIST").font(vt(24)).foregroundStyle(w.palette.x(1, w.palette.a))
                        .shadow(color: w.palette.x(1, w.palette.a).opacity(0.7), radius: 8).appear(0.1)
                    Text(a.artist.name.uppercased())
                        .font(WrappedFonts.font(.orbitron, size: 54, weight: 900))
                        .lineLimit(2).minimumScaleFactor(0.4)
                        .foregroundStyle(LinearGradient(stops: [
                            .init(color: Color(hex: "#E0F7FF"), location: 0), .init(color: Color(hex: "#7EC8FF"), location: 0.46),
                            .init(color: Color(hex: "#2B1055"), location: 0.5), .init(color: Color(hex: "#FF9DE2"), location: 0.64),
                            .init(color: .white, location: 1)], startPoint: .top, endPoint: .bottom))
                        .shadow(color: Color(hex: "#2B1055"), radius: 0, x: 0, y: 4)
                        .shadow(color: w.palette.a.opacity(0.6), radius: 18)
                        .transformEffect(CGAffineTransform(a: 1, b: 0, c: -0.16, d: 1, tx: 10, ty: 0))
                        .appear(0.25)
                    HStack(spacing: 16) {
                        a.artist.picture(84)
                            .overlay(Circle().stroke(w.palette.a, lineWidth: 3))
                            .shadow(color: w.palette.a, radius: 12)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Fmt.listening(a.seconds).uppercased())
                                .font(WrappedFonts.font(.orbitron, size: 28, weight: 800))
                                .foregroundStyle(.white).shadow(color: w.palette.a, radius: 10)
                            Text("\(a.plays) plays · \(max(1, Int(a.seconds / max(data.total, 1) * 100)))% of everything")
                                .font(vt(24)).foregroundStyle(.white.opacity(0.9))
                        }
                    }
                    .appear(0.5)
                    HStack {
                        Spacer()
                        ReceiptButton { open(a) }.foregroundStyle(.white)
                    }
                    .appear(0.8)
                }
                .padding(.horizontal, 26)
                .padding(.top, top + 10)
                .frame(width: size.width, height: size.height * 0.68, alignment: .topLeading)
                .frame(width: size.width, height: size.height, alignment: .top)
            }
        }
    }
}

// MARK: - Lava

private struct Trapezoid: Shape {
    var topInset: CGFloat
    var bottomInset: CGFloat
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: r.minX + r.width * topInset, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX - r.width * topInset, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX - r.width * bottomInset, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX + r.width * bottomInset, y: r.maxY))
            p.closeSubpath()
        }
    }
}

/// Your listening time glowing inside a lava lamp.
struct LavaLamp: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w
    private let brass = [Color(hex: "#5B3A1E"), Color(hex: "#C9965A"), Color(hex: "#F1D3A1"), Color(hex: "#5B3A1E")]

    var body: some View {
        let amount = WAmount(data.total)
        Bleed { size, top, bottom in
            let lampW = min(220, size.width * 0.56)
            let glassH = min(380, size.height * 0.42)
            VStack(spacing: 0) {
                Kicker(text: "You listened for").padding(.bottom, 14).appear(0.1)
                ZStack {
                    Circle().fill(RadialGradient(colors: [w.palette.a.opacity(0.45), .clear], center: .center, startRadius: 0, endRadius: lampW))
                        .frame(width: lampW * 2, height: lampW * 2)
                    VStack(spacing: 0) {
                        Trapezoid(topInset: 0.32, bottomInset: 0.2)
                            .fill(LinearGradient(colors: brass, startPoint: .leading, endPoint: .trailing))
                            .frame(width: lampW * 0.72, height: 40)
                        ZStack {
                            Trapezoid(topInset: 0.22, bottomInset: 0).fill(RGBA.mix(w.palette.bg, w.palette.b, 0.35))
                            TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                                Goo(t: ctx.date.timeIntervalSinceReferenceDate, colors: [w.palette.c, w.palette.a, w.palette.b])
                            }
                            .clipShape(Trapezoid(topInset: 0.22, bottomInset: 0))
                            Trapezoid(topInset: 0.22, bottomInset: 0)
                                .fill(LinearGradient(colors: [.clear, .white.opacity(0.22), .clear, .clear], startPoint: .leading, endPoint: .trailing))
                            VStack(spacing: 0) {
                                Text("\(amount.value)").font(WrappedFonts.font(.fraunces, size: 66, weight: 800)).monospacedDigit()
                                    .lineLimit(1).minimumScaleFactor(0.5)
                                Text(amount.unit).font(WrappedFonts.font(.fraunces, size: 22, weight: 600))
                            }
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.45), radius: 8, y: 2)
                            .padding(.horizontal, lampW * 0.24)
                        }
                        .frame(width: lampW, height: glassH)
                        Trapezoid(topInset: 0, bottomInset: 0.22)
                            .fill(LinearGradient(colors: brass, startPoint: .leading, endPoint: .trailing))
                            .frame(width: lampW, height: 96)
                    }
                }
                .frame(height: glassH + 136)
                .appear(0.2)
                Text("\(Int(data.total / 60).formatted()) minutes of slow, warm listening, over \(Fmt.plural(data.daysListened, "day")).")
                    .wFont(.title3).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16).padding(.horizontal, 30)
                    .appear(1.0)
                Spacer(minLength: 0)
            }
            .padding(.top, top + 6)
            .frame(width: size.width, height: size.height)
        }
    }

    /// Wax blobs inside the glass, merging and splitting as they rise and fall.
    private struct Goo: View {
        let t: Double
        let colors: [Color]
        var body: some View {
            Canvas { gc, s in
                var rects: [CGRect] = []
                for i in 0..<5 {
                    let k = Double(i)
                    let ph = (t / (16 + k * 3.7) + k * 0.23).truncatingRemainder(dividingBy: 1)
                    let rise = 0.5 - 0.5 * cos(ph * 2 * .pi)
                    let r = s.width * (0.16 + 0.05 * sin(k * 2.3))
                    let x = s.width * (0.35 + 0.3 * sin(k * 1.9 + t * 0.1))
                    let y = s.height * (1.02 - 1.0 * rise)
                    rects.append(CGRect(x: x - r, y: y - r * 1.15, width: r * 2, height: r * 2.3))
                }
                rects.append(CGRect(x: -s.width * 0.1, y: s.height - s.width * 0.18, width: s.width * 1.2, height: s.width * 0.4))
                gc.drawLayer { outer in
                    outer.drawLayer { goo in
                        goo.addFilter(.alphaThreshold(min: 0.5, color: .white))
                        goo.addFilter(.blur(radius: 12))
                        goo.drawLayer { l in for r in rects { l.fill(Path(ellipseIn: r), with: .color(.white)) } }
                    }
                    outer.blendMode = .sourceIn
                    outer.fill(Path(CGRect(origin: .zero, size: s)),
                               with: .linearGradient(Gradient(colors: colors), startPoint: .zero, endPoint: CGPoint(x: s.width * 0.4, y: s.height)))
                }
            }
        }
    }
}

/// Your top songs as bubbles, bigger the more you played them.
struct LavaBubbles: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        let songs = Array(data.topSongs.prefix(5))
        let most = Double(max(songs.first?.plays ?? 1, 1))
        Bleed { size, top, bottom in
            let regionTop = top + 10, regionBottom = size.height - bottom - 150
            let h = max(200, regionBottom - regionTop)
            let scale = min(1, h / 560)
            let xs: [CGFloat] = [0.33, 0.7, 0.28, 0.68, 0.36]
            let ys: [CGFloat] = [0.78, 0.56, 0.36, 0.18, 0.02]
            ZStack(alignment: .topLeading) {
                ForEach(Array(songs.enumerated()), id: \.element.id) { i, s in
                    let d = (104 + 96 * CGFloat(Double(s.plays) / most)) * scale
                    let color = [w.palette.a, w.palette.b, w.palette.c, w.palette.a, w.palette.b][i]
                    Button { open(s) } label: {
                        VStack(spacing: 2) {
                            Text("#\(i + 1)").font(WrappedFonts.font(.fraunces, size: d * 0.2, weight: 800))
                            Text(s.title).font(WrappedFonts.font(.manrope, size: max(11, d * 0.085), weight: 700)).lineLimit(2)
                                .multilineTextAlignment(.center)
                            Text("\(s.plays) plays").font(WrappedFonts.font(.manrope, size: max(10, d * 0.07), weight: 500)).opacity(0.85)
                        }
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.3), radius: 4)
                        .padding(d * 0.14)
                        .frame(width: d, height: d)
                        .background(
                            Circle().fill(RadialGradient(colors: [.white.opacity(0.55), color, RGBA.mix(color, .black, 0.45)],
                                                         center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: d * 0.75))
                        )
                        .shadow(color: color.opacity(0.6), radius: 22)
                    }
                    .buttonStyle(.plain)
                    .modifier(Bob(amount: 7, duration: 2.2 + Double(i) * 0.37))
                    .position(x: size.width * xs[i], y: regionTop + h * ys[i] + d / 2)
                    .appear(0.2 + Double(4 - i) * 0.15)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Big(text: "Your top songs rose to the top", size: 38).appear(0.1)
                    Text("The more you played it, the bigger it got. Tap one for its receipt.").wFont(.subheadline).opacity(0.85).appear(0.3)
                }
                .padding(.horizontal, 26)
                .frame(width: size.width, height: size.height - bottom - 30, alignment: .bottomLeading)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
    }
}

// MARK: - Poster

/// Your top artist on a movie poster.
struct PosterMovie: View {
    let data: WrappedData
    let open: (StatsStore.ArtistStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let a = data.topArtists.first {
                let others = data.topArtists.dropFirst().prefix(4).map { $0.artist.name.uppercased() }
                let songs = data.topSongs.prefix(2).map { $0.title.uppercased() }
                ZStack(alignment: .top) {
                    Artwork(url: a.artist.pictureURL, local: a.artist.localPictureURL, size: max(size.width, size.height * 0.64), seed: a.artist.id)
                        .clipShape(Rectangle())
                        .frame(width: size.width, height: size.height * 0.64)
                        .clipped()
                        .overlay(LinearGradient(colors: [w.palette.bg.opacity(0.35), .clear, w.palette.bg], startPoint: .top, endPoint: .bottom))
                    VStack(spacing: 8) {
                        Text("TUNES PICTURES PRESENTS").font(WrappedFonts.font(.anton, size: 16)).tracking(5)
                        Text("\(Fmt.listening(a.seconds)). One artist.").font(WrappedFonts.font(.fraunces, size: 15, weight: 500)).italic()
                        Spacer()
                        Text("STARRING").font(WrappedFonts.font(.anton, size: 18)).tracking(6)
                        Text(a.artist.name.uppercased()).font(WrappedFonts.font(.anton, size: 96)).lineLimit(1).minimumScaleFactor(0.3)
                            .appear(0.2)
                        Text("YOUR TOP ARTIST · \(data.periodName.uppercased())").font(WrappedFonts.font(.anton, size: 20)).tracking(2)
                            .foregroundStyle(w.palette.a)
                        Text("RUNTIME \(Fmt.listening(a.seconds).uppercased()) · \(a.plays) PLAYS").font(WrappedFonts.font(.spaceMono, size: 12)).padding(.top, 4)
                        Text(credits(others: Array(others), songs: Array(songs)))
                            .font(WrappedFonts.font(.anton, size: 11)).tracking(0.5).opacity(0.6)
                            .multilineTextAlignment(.center).scaleEffect(x: 1, y: 1.35)
                            .padding(.top, 14).padding(.horizontal, 10)
                        HStack {
                            Text("NOW PLAYING").font(WrappedFonts.font(.anton, size: 22)).tracking(4).foregroundStyle(w.palette.a)
                            Spacer()
                            ReceiptButton { open(a) }
                        }
                        .padding(.top, 12)
                    }
                    .multilineTextAlignment(.center)
                    .foregroundStyle(w.palette.ink)
                    .padding(.horizontal, 22)
                    .padding(.top, top)
                    .padding(.bottom, bottom + 18)
                }
                .frame(width: size.width, height: size.height)
                .background(w.palette.bg)
            }
        }
    }

    private func credits(others: [String], songs: [String]) -> String {
        var parts: [String] = []
        if !others.isEmpty { parts.append("WITH " + others.joined(separator: "   ")) }
        if !songs.isEmpty { parts.append("MUSIC FROM " + songs.joined(separator: " · ")) }
        parts.append("FILMED ON LOCATION IN YOUR HEADPHONES")
        return parts.joined(separator: "  ·  ")
    }
}

/// Your top songs as a festival lineup poster.
struct PosterLineup: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            VStack(spacing: 6) {
                Text("LIVE IN YOUR HEADPHONES · \(data.periodName.uppercased())").font(WrappedFonts.font(.spaceMono, size: 11)).tracking(1.5)
                Text("YOUR TOP 5").font(WrappedFonts.font(.anton, size: 52)).foregroundStyle(w.palette.a).padding(.vertical, 2)
                Rectangle().frame(width: 160, height: 2).padding(.bottom, 10)
                ForEach(Array(data.topSongs.prefix(5).enumerated()), id: \.element.id) { i, s in
                    Button { open(s) } label: {
                        VStack(spacing: 2) {
                            Text(s.title.uppercased()).font(WrappedFonts.font(.anton, size: [50, 40, 34, 31, 28][i]))
                                .lineLimit(1).minimumScaleFactor(0.4)
                                .foregroundStyle(i % 2 == 1 ? w.palette.a : w.palette.ink)
                            Text("\(s.artist.name.uppercased()) · \(s.plays) PLAYS").font(WrappedFonts.font(.spaceMono, size: 11)).tracking(1.5)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 8)
                    .appear(0.2 + Double(i) * 0.12)
                }
                Rectangle().frame(width: 160, height: 2).padding(.top, 2)
                Text("ADMIT ONE · TAP AN ACT FOR ITS RECEIPT").font(WrappedFonts.font(.anton, size: 15)).tracking(2).padding(.top, 8)
            }
            .foregroundStyle(w.palette.ink)
            .padding(.horizontal, 30)
            .padding(.vertical, 26)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(Rectangle().stroke(w.palette.ink, lineWidth: 3).padding(12))
            .overlay(Rectangle().stroke(w.palette.ink, lineWidth: 1).padding(19))
            .padding(.top, top - 10)
            .padding(.bottom, bottom + 4)
            .padding(.horizontal, 4)
            .frame(width: size.width, height: size.height)
        }
    }
}

/// Your biggest day as a newspaper front page.
struct PosterNews: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let b = data.biggest {
                let dayRecords = data.records.filter { Calendar.current.isDate($0.start, inSameDayAs: b.day) }
                let songs = Set(dayRecords.map(\.songID)).count
                let artists = Set(dayRecords.map(\.artist.id)).count
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("VOL. \(String(Calendar.current.component(.year, from: b.day)))")
                        Spacer()
                        Text(b.day.formatted(.dateTime.weekday(.wide).day().month(.wide)).uppercased())
                        Spacer()
                        Text("FREE")
                    }
                    .font(WrappedFonts.font(.courierPrime, size: 10))
                    .padding(.bottom, 4)
                    .overlay(alignment: .bottom) { Rectangle().frame(height: 1) }
                    Text("The Daily Tunes").font(WrappedFonts.font(.fraunces, size: 38, weight: 900)).frame(maxWidth: .infinity)
                    Text("ALL THE MUSIC THAT'S FIT TO PLAY").font(WrappedFonts.font(.courierPrime, size: 10)).tracking(2)
                        .frame(maxWidth: .infinity).padding(.vertical, 3)
                        .overlay(alignment: .top) { Rectangle().frame(height: 3) }
                        .overlay(alignment: .bottom) { Rectangle().frame(height: 1) }
                    Text(headline(b.seconds)).font(WrappedFonts.font(.fraunces, size: 40, weight: 900)).tracking(-0.5)
                        .lineLimit(3).minimumScaleFactor(0.6).padding(.top, 6)
                        .appear(0.2)
                    Text("\(b.day.formatted(.dateTime.weekday(.wide))) was your biggest day of music \(data.periodName)")
                        .font(WrappedFonts.font(.fraunces, size: 17, weight: 600)).italic()
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            if let s = b.topSong {
                                Artwork(url: s.artworkURL, local: Paths.songArtwork(s.songID), size: 150, seed: s.songID)
                                    .clipShape(Rectangle())
                                    .saturation(0).contrast(1.25)
                                Text("\(s.title) by \(s.artist.name) was on repeat.")
                                    .font(WrappedFonts.font(.courierPrime, size: 9)).italic().frame(width: 150, alignment: .leading)
                            }
                        }
                        Text("TUNES — You listened for \(Int(b.seconds / 60)) minutes that day: \(Fmt.plural(songs, "song")) by \(Fmt.plural(artists, "artist")). \(b.topSong.map { "The song you played most was \($0.title)." } ?? "") It's the most music you played on a single day \(data.periodName).")
                            .font(WrappedFonts.font(.courierPrime, size: 11.5)).lineSpacing(2)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.top, 6)
                    .appear(0.45)
                    HStack(spacing: 0) {
                        box("MINUTES", "\(Int(b.seconds / 60))")
                        box("SONGS", "\(songs)")
                        box("ARTISTS", "\(artists)")
                    }
                    .overlay(alignment: .top) { Rectangle().frame(height: 1) }
                    .padding(.top, 8)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(w.palette.ink)
                .padding(.horizontal, 20)
                .padding(.top, top)
                .frame(width: size.width, height: size.height, alignment: .top)
            }
        }
    }

    private func headline(_ seconds: Double) -> String {
        let h = Int(seconds / 3600), m = Int(seconds / 60) % 60
        if h == 0 { return "\(m) MINUTES OF MUSIC IN ONE DAY" }
        return m >= 10 ? "\(h) HOURS \(m) MINUTES OF MUSIC IN ONE DAY" : "\(h) HOUR\(h == 1 ? "" : "S") OF MUSIC IN ONE DAY"
    }

    private func box(_ k: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(k).font(WrappedFonts.font(.courierPrime, size: 10)).tracking(1.5)
            Text(v).font(WrappedFonts.font(.fraunces, size: 26, weight: 900))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 6)
    }
}

/// Your longest streak as an old motivational poster.
struct PosterDedication: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            VStack(spacing: 18) {
                Summit()
                    .padding(10)
                    .overlay(Rectangle().stroke(w.palette.ink, lineWidth: 2))
                    .frame(height: min(size.width * 1.1, size.height * 0.48))
                    .appear(0.15)
                Text("DEDICATION").font(WrappedFonts.font(.fraunces, size: 40, weight: 500)).tracking(9)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .appear(0.4)
                Text("\(data.streak.days) days in a row with music.").font(WrappedFonts.font(.fraunces, size: 19, weight: 400)).italic()
                    .multilineTextAlignment(.center)
                    .appear(0.6)
                Spacer(minLength: 0)
                if let s = data.streak.start {
                    let end = Calendar.current.date(byAdding: .day, value: max(0, data.streak.days - 1), to: s) ?? s
                    Text("LONGEST STREAK · \(Fmt.day(s, wide: false).uppercased()) – \(Fmt.day(end, wide: false).uppercased())")
                        .font(WrappedFonts.font(.spaceMono, size: 11)).tracking(1.5).opacity(0.6)
                        .padding(.bottom, bottom + 26)
                }
            }
            .foregroundStyle(w.palette.ink)
            .padding(.horizontal, 30)
            .padding(.top, top + 6)
            .frame(width: size.width, height: size.height)
        }
    }

    /// A mountain at dusk with a flag on top.
    private struct Summit: View {
        @Environment(\.wrapped) private var w
        var body: some View {
            Canvas { gc, s in
                let horizon = s.height * 0.62
                gc.fill(Path(CGRect(x: 0, y: 0, width: s.width, height: horizon)),
                        with: .linearGradient(Gradient(colors: [Color(hex: "#0D1B3A"), Color(hex: "#2A4A7A"), w.palette.a]),
                                              startPoint: .zero, endPoint: CGPoint(x: 0, y: horizon)))
                var rng = SeededRNG(seed: 11)
                var stars = Path()
                for _ in 0..<30 {
                    stars.addEllipse(in: CGRect(x: Double.random(in: 0...1, using: &rng) * s.width, y: Double.random(in: 0...0.4, using: &rng) * s.height, width: 1.6, height: 1.6))
                }
                gc.fill(stars, with: .color(.white.opacity(0.7)))
                let peak = CGPoint(x: s.width * 0.56, y: s.height * 0.3)
                var back = Path()
                back.move(to: CGPoint(x: 0, y: s.height * 0.7))
                back.addLine(to: CGPoint(x: s.width * 0.22, y: s.height * 0.48))
                back.addLine(to: CGPoint(x: s.width * 0.36, y: s.height * 0.56))
                back.addLine(to: peak)
                back.addLine(to: CGPoint(x: s.width * 0.78, y: s.height * 0.5))
                back.addLine(to: CGPoint(x: s.width, y: s.height * 0.6))
                back.addLine(to: CGPoint(x: s.width, y: s.height)); back.addLine(to: CGPoint(x: 0, y: s.height)); back.closeSubpath()
                gc.fill(back, with: .color(Color(hex: "#1A1210")))
                var snow = Path()
                snow.move(to: peak)
                snow.addLine(to: CGPoint(x: peak.x + s.width * 0.07, y: peak.y + s.height * 0.07))
                snow.addLine(to: CGPoint(x: peak.x + s.width * 0.02, y: peak.y + s.height * 0.06))
                snow.addLine(to: CGPoint(x: peak.x - s.width * 0.02, y: peak.y + s.height * 0.08))
                snow.addLine(to: CGPoint(x: peak.x - s.width * 0.06, y: peak.y + s.height * 0.06))
                snow.closeSubpath()
                gc.fill(snow, with: .color(.white.opacity(0.85)))
                var pole = Path(); pole.move(to: peak); pole.addLine(to: CGPoint(x: peak.x, y: peak.y - 30))
                gc.stroke(pole, with: .color(.white), lineWidth: 2)
                var flag = Path()
                flag.move(to: CGPoint(x: peak.x, y: peak.y - 30)); flag.addLine(to: CGPoint(x: peak.x + 22, y: peak.y - 24))
                flag.addLine(to: CGPoint(x: peak.x, y: peak.y - 18)); flag.closeSubpath()
                gc.fill(flag, with: .color(w.palette.a))
            }
        }
    }
}

/// Your most skipped song on a WANTED poster.
struct PosterWanted: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let f = data.skipped {
                ZStack {
                    RadialGradient(colors: [Color(hex: "#F3E2B8"), Color(hex: "#D9BD83"), Color(hex: "#A9824B")],
                                   center: UnitPoint(x: 0.4, y: 0.35), startRadius: 40, endRadius: size.height * 0.75)
                    VStack(spacing: 8) {
                        Text("WANTED").font(WrappedFonts.font(.anton, size: 84)).tracking(6).lineLimit(1).minimumScaleFactor(0.5)
                            .appear(0.1)
                        Text("YOUR MOST SKIPPED SONG").font(WrappedFonts.font(.courierPrime, size: 14)).tracking(3)
                        Artwork(url: f.artworkURL, local: Paths.songArtwork(f.songID), size: min(220, size.height * 0.27), seed: f.songID)
                            .clipShape(Rectangle())
                            .saturation(0).colorMultiply(Color(hex: "#D9B57A")).contrast(1.15)
                            .overlay(Rectangle().stroke(Color(hex: "#2B1A0E"), lineWidth: 4))
                            .padding(.vertical, 10)
                            .appear(0.3)
                        Text(f.title.uppercased()).font(WrappedFonts.font(.anton, size: 38)).lineLimit(2).minimumScaleFactor(0.5)
                            .multilineTextAlignment(.center)
                        Text("by \(f.artist)").font(WrappedFonts.font(.fraunces, size: 18, weight: 500)).italic()
                        Text("Skipped \(f.value) times.").font(WrappedFonts.font(.fraunces, size: 22, weight: 700)).padding(.top, 6)
                        Spacer(minLength: 0)
                        Text("REWARD: ONE FULL LISTEN").font(WrappedFonts.font(.anton, size: 26)).tracking(2)
                            .padding(.bottom, bottom + 26)
                    }
                    .foregroundStyle(Color(hex: "#2B1A0E"))
                    .padding(.horizontal, 26)
                    .padding(.top, top)
                }
                .frame(width: size.width, height: size.height)
            }
        }
    }
}

/// Your listening time as a vintage coffee ad.
struct PosterCoffee: View {
    let data: WrappedData
    @State private var steam = false
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            ZStack {
                AngularGradient(gradient: Gradient(stops: sunburst), center: UnitPoint(x: 0.5, y: 0.42))
                VStack(spacing: 6) {
                    Text("Fresh brewed").font(WrappedFonts.font(.caveat, size: 58, weight: 700)).foregroundStyle(w.palette.a)
                        .shadow(color: w.palette.ink, radius: 0, x: 3, y: 3)
                        .appear(0.1)
                    ZStack {
                        HStack(spacing: 20) {
                            ForEach(0..<2, id: \.self) { i in
                                Capsule().fill(w.palette.ink.opacity(0.35)).frame(width: 5, height: 46)
                                    .offset(y: steam ? -10 : 6).opacity(steam ? 0.2 : 0.8)
                                    .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true).delay(Double(i) * 0.5), value: steam)
                            }
                        }
                        .offset(y: -92)
                        Cup(accent: w.palette.a, ink: w.palette.ink)
                            .frame(width: 170, height: 140)
                    }
                    .frame(height: 220)
                    .appear(0.25)
                    Text("\(Int(data.total / 60).formatted()) MINUTES").font(WrappedFonts.font(.anton, size: 62)).lineLimit(1).minimumScaleFactor(0.5)
                        .appear(0.4)
                    Text("OF MUSIC, \(data.periodName.uppercased())").font(WrappedFonts.font(.anton, size: 22)).tracking(2).foregroundStyle(w.palette.a)
                    Text("\(Fmt.plural(data.songCount, "song")) and \(Fmt.plural(data.artistCount, "artist")) in every cup. Best served loud.")
                        .font(WrappedFonts.font(.spaceMono, size: 13)).multilineTextAlignment(.center).padding(.top, 8).padding(.horizontal, 10)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(w.palette.ink)
                .padding(.horizontal, 24)
                .padding(.top, top)
                .padding(.bottom, bottom + 20)
            }
            .frame(width: size.width, height: size.height)
        }
        .onAppear { steam = true }
    }

    private var sunburst: [Gradient.Stop] {
        let a = w.palette.bg, b = RGBA.mix(w.palette.bg, w.palette.a, 0.12)
        var stops: [Gradient.Stop] = []
        for i in 0..<36 {
            let c = i % 2 == 0 ? a : b
            stops.append(.init(color: c, location: Double(i) / 36))
            stops.append(.init(color: c, location: Double(i + 1) / 36))
        }
        return stops
    }

    private struct Cup: View {
        let accent: Color
        let ink: Color
        var body: some View {
            ZStack {
                Circle().stroke(Color.white, lineWidth: 14).frame(width: 64, height: 64).offset(x: 72, y: -6)
                UnevenRoundedRectangle(bottomLeadingRadius: 70, bottomTrailingRadius: 70).fill(.white)
                    .frame(width: 150, height: 120)
                    .overlay(alignment: .top) {
                        Ellipse().fill(Color(hex: "#6B3A1E")).frame(width: 134, height: 22).padding(.top, 6)
                    }
                    .overlay { Text("♫").font(.system(size: 34, weight: .bold)).foregroundStyle(accent).offset(y: 14) }
                Capsule().fill(ink).frame(width: 190, height: 10).offset(y: 66)
            }
        }
    }
}

// MARK: - Collage

private struct Tape: View {
    var width: CGFloat = 90
    var body: some View {
        Rectangle().fill(Color(hex: "#F0E6BE").opacity(0.78)).frame(width: width, height: 24)
            .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
    }
}

/// Your top artist as a concert ticket stub stuck in a scrapbook.
struct CollageTicket: View {
    let data: WrappedData
    let open: (StatsStore.ArtistStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let a = data.topArtists.first {
                let ticket = RGBA.mix(w.palette.a, .white, 0.55)
                let year = Calendar.current.component(.year, from: data.records.last?.start ?? .now)
                ZStack(alignment: .topLeading) {
                    Artwork(url: a.artist.pictureURL, local: a.artist.localPictureURL, size: min(230, size.width * 0.58), seed: a.artist.id)
                        .clipShape(Rectangle())
                        .saturation(0.25)
                        .padding(8).background(.white)
                        .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
                        .rotationEffect(.degrees(-7))
                        .offset(x: 18, y: top + 10)
                        .appear(0.1)
                    Text("\(Fmt.listening(a.seconds)) of \(a.artist.name)")
                        .font(WrappedFonts.font(.caveat, size: 26, weight: 700))
                        .padding(12)
                        .frame(width: 150, alignment: .leading)
                        .background(Color(hex: "#FEF3A8"))
                        .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                        .rotationEffect(.degrees(5))
                        .offset(x: size.width - 172, y: top + 30)
                        .appear(0.3)
                    HStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("TUNES PRESENTS · YOUR TOP ARTIST").font(WrappedFonts.font(.courierPrime, size: 10)).tracking(1)
                            Text(a.artist.name.uppercased()).font(WrappedFonts.font(.anton, size: 48)).lineLimit(1).minimumScaleFactor(0.4)
                            Text("THE \(Fmt.listening(a.seconds).uppercased()) TOUR · \(String(year))").font(WrappedFonts.font(.courierPrime, size: 12))
                            Spacer(minLength: 6)
                            HStack(spacing: 18) {
                                seat("PLAYS", "\(a.plays)")
                                seat("ROW", "01")
                                seat("SEAT", "A1")
                            }
                        }
                        .padding(16)
                        Rectangle().fill(.clear).frame(width: 1)
                            .overlay(Rectangle().stroke(style: StrokeStyle(lineWidth: 2, dash: [5, 4])).foregroundStyle(Color(hex: "#1C1917")))
                        VStack(spacing: 6) {
                            Text("ADMIT ONE").font(WrappedFonts.font(.anton, size: 20)).fixedSize().rotationEffect(.degrees(-90)).frame(width: 30, height: 110)
                        }
                        .frame(width: 66)
                    }
                    .foregroundStyle(Color(hex: "#1C1917"))
                    .frame(width: size.width - 40, height: 190)
                    .background(ticket)
                    .shadow(color: .black.opacity(0.3), radius: 14, y: 8)
                    .rotationEffect(.degrees(-3))
                    .offset(x: 20, y: size.height * 0.5)
                    .appear(0.5)
                    Tape(width: 100).rotationEffect(.degrees(-14)).offset(x: size.width * 0.45, y: size.height * 0.5 - 10)
                    Tape(width: 80).rotationEffect(.degrees(22)).offset(x: size.width - 110, y: size.height * 0.5 + 168)
                    HStack {
                        Text("no. 1, easily").font(WrappedFonts.font(.caveat, size: 30, weight: 700)).foregroundStyle(w.palette.a)
                            .rotationEffect(.degrees(-3))
                        Spacer()
                        ReceiptButton { open(a) }
                    }
                    .padding(.horizontal, 26)
                    .frame(width: size.width, height: size.height - bottom - 30, alignment: .bottom)
                }
                .frame(width: size.width, height: size.height, alignment: .topLeading)
            }
        }
    }

    private func seat(_ k: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(k).font(WrappedFonts.font(.courierPrime, size: 9))
            Text(v).font(WrappedFonts.font(.anton, size: 18))
        }
    }
}

/// Your top songs as polaroids taped down.
struct CollagePolaroids: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        let songs = Array(data.topSongs.prefix(5))
        Bleed { size, top, bottom in
            let card = min(160, size.width * 0.41, (size.height - top - bottom) * 0.24)
            let spots: [(CGFloat, CGFloat, Double)] = [(0.06, 0.0, -6), (0.5, 0.06, 7), (0.08, 0.36, 5), (0.52, 0.42, -8), (0.28, 0.7, -2)]
            let area = size.height - top - bottom - card - 70
            ZStack(alignment: .topLeading) {
                ForEach(Array(songs.enumerated()), id: \.element.id) { i, s in
                    let spot = spots[i]
                    Button { open(s) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            wArt(s, card - 16).clipShape(Rectangle())
                            Text("#\(i + 1) \(s.title)").font(WrappedFonts.font(.caveat, size: 20, weight: 700)).lineLimit(1)
                                .foregroundStyle(Color(hex: "#1C1917"))
                        }
                        .padding(8).padding(.bottom, 6)
                        .frame(width: card)
                        .background(Color(hex: "#FBFAF6"))
                        .shadow(color: .black.opacity(0.3), radius: 10, y: 6)
                    }
                    .buttonStyle(.plain)
                    .rotationEffect(.degrees(spot.2))
                    .offset(x: size.width * spot.0, y: top + area * spot.1)
                    .appear(0.15 + Double(i) * 0.12)
                    Tape(width: 70).rotationEffect(.degrees(spot.2 * 2 - 10))
                        .offset(x: size.width * spot.0 + card * 0.3, y: top + area * spot.1 - 10)
                        .appear(0.25 + Double(i) * 0.12)
                }
                Text("top 5 songs").font(WrappedFonts.font(.caveat, size: 36, weight: 700))
                    .rotationEffect(.degrees(6))
                    .foregroundStyle(w.palette.a)
                    .frame(width: size.width - 40, height: size.height - bottom - 26, alignment: .bottomTrailing)
                    .appear(0.9)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
    }
}

/// Your sound status as a ransom note cut from magazine letters.
struct CollageRansom: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let st = data.soundStatus {
                VStack(alignment: .leading, spacing: 18) {
                    Text("YOUR SOUND STATUS").font(WrappedFonts.font(.courierPrime, size: 13)).tracking(2)
                        .padding(.horizontal, 8).padding(.vertical, 4).background(.white)
                        .rotationEffect(.degrees(-1.5))
                        .appear(0.1)
                    WFlow(spacing: 3, lineSpacing: 8) {
                        ForEach(Array(letters(st.kind.rawValue).enumerated()), id: \.offset) { i, ch in
                            if ch == " " {
                                Color.clear.frame(width: 14, height: 10)
                            } else {
                                cut(ch, i)
                            }
                        }
                    }
                    .appear(0.25)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(st.blurb).font(WrappedFonts.font(.courierPrime, size: 15)).fontWeight(.bold)
                        ForEach(Array(st.reasons.enumerated()), id: \.offset) { _, r in
                            Text("— \(r.0) \(r.1)").font(WrappedFonts.font(.courierPrime, size: 14))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .foregroundStyle(Color(hex: "#1C1917"))
                    .padding(16)
                    .background(.white)
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                    .rotationEffect(.degrees(1.5))
                    .overlay(alignment: .top) { Tape(width: 90).offset(y: -12) }
                    .appear(0.5)
                    if let s = data.topSongs.first {
                        HStack(alignment: .center, spacing: 16) {
                            wArt(s, 120).clipShape(Rectangle())
                                .padding(6).background(.white)
                                .rotationEffect(.degrees(-5))
                                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
                            Text("evidence:\n\(s.title), \(s.plays) plays").font(WrappedFonts.font(.caveat, size: 24, weight: 700))
                                .foregroundStyle(w.palette.a)
                                .rotationEffect(.degrees(3))
                        }
                        .appear(0.75)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 24)
                .padding(.top, top + 6)
                .frame(width: size.width, height: size.height, alignment: .topLeading)
            }
        }
    }

    private func letters(_ s: String) -> [Character] { Array(s.uppercased()) }

    private func cut(_ ch: Character, _ i: Int) -> some View {
        let fonts: [WFamily] = [.anton, .fraunces, .courierPrime, .bricolage, .spaceMonoBold, .caveat]
        let pairs: [(Color, Color)] = [(.white, Color(hex: "#111111")), (w.palette.a, wOn(w.palette.a)), (Color(hex: "#111111"), .white),
                                      (w.palette.b, wOn(w.palette.b)), (Color(hex: "#F2C14E"), Color(hex: "#111111")), (Color(hex: "#E7D9B8"), Color(hex: "#111111"))]
        let pair = pairs[(i * 5 + 2) % pairs.count]
        let family = fonts[(i * 7 + 3) % fonts.count]
        let size: CGFloat = 36 + CGFloat((i * 11) % 16)
        return Text(String(ch))
            .font(WrappedFonts.font(family, size: size, weight: 800))
            .foregroundStyle(pair.1)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(pair.0)
            .rotationEffect(.degrees(Double((i * 13) % 11) - 5))
            .shadow(color: .black.opacity(0.25), radius: 2, x: 1, y: 2)
    }
}

/// Your listening time as a till receipt taped down.
struct CollageReceipt: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w
    private let ink = Color(hex: "#1C1917")

    var body: some View {
        Bleed { size, top, bottom in
            let artists = Array(data.topArtists.prefix(5))
            let named = artists.reduce(0) { $0 + $1.seconds }
            let rest = data.total - named
            ZStack(alignment: .topLeading) {
                if let s = data.topSongs.dropFirst().first {
                    wArt(s, 170).clipShape(Rectangle())
                        .rotationEffect(.degrees(11))
                        .offset(x: size.width - 150, y: top + 50)
                        .opacity(0.9)
                }
                VStack(spacing: 6) {
                    Text("TUNES MUSIC CO.").font(WrappedFonts.font(.courierPrime, size: 18)).fontWeight(.bold)
                    Text(data.periodName.uppercased()).font(WrappedFonts.font(.courierPrime, size: 11))
                    dashes
                    ForEach(artists) { a in
                        line(a.artist.name, Fmt.listening(a.seconds))
                    }
                    if rest > 60 { line("everything else", Fmt.listening(rest)) }
                    dashes
                    HStack {
                        Text("TOTAL").fontWeight(.bold)
                        Spacer()
                        Text(Fmt.listening(data.total)).fontWeight(.bold)
                    }
                    .font(WrappedFonts.font(.courierPrime, size: 17))
                    line("in minutes", Int(data.total / 60).formatted())
                    line("songs", "\(data.songCount)")
                    dashes
                    Text("THANK YOU FOR LISTENING").font(WrappedFonts.font(.courierPrime, size: 11))
                    HStack(spacing: 1.5) {
                        ForEach(0..<40, id: \.self) { i in Rectangle().fill(ink).frame(width: CGFloat(1 + (i * 5) % 3), height: 32) }
                    }
                    .padding(.top, 4)
                }
                .foregroundStyle(ink)
                .padding(.horizontal, 18).padding(.top, 20).padding(.bottom, 26)
                .frame(width: min(290, size.width - 70))
                .background(Color(hex: "#F7F5EE"))
                .mask(Zigzag())
                .shadow(color: .black.opacity(0.3), radius: 14, y: 8)
                .rotationEffect(.degrees(-3))
                .overlay(alignment: .top) { Tape(width: 110).rotationEffect(.degrees(4)).offset(y: -12) }
                .offset(x: 34, y: top + 20)
                .appear(0.15)
                Text(days)
                    .font(WrappedFonts.font(.caveat, size: 26, weight: 700))
                    .padding(12).frame(width: 150, alignment: .leading)
                    .background(Color(hex: "#FEF3A8"))
                    .rotationEffect(.degrees(-8))
                    .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
                    .foregroundStyle(ink)
                    .frame(width: size.width - 20, height: size.height - bottom - 40, alignment: .bottomTrailing)
                    .appear(0.7)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
    }

    private var days: String {
        let d = data.total / 86_400
        return d >= 1.5 ? "That's \(Int(d.rounded())) full days of music." : "\(Fmt.plural(data.daysListened, "day")) with music."
    }

    private var dashes: some View {
        Rectangle().fill(.clear).frame(height: 1)
            .overlay(Rectangle().stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 3])).foregroundStyle(ink.opacity(0.6)))
            .padding(.vertical, 4)
    }

    private func line(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).lineLimit(1)
            Spacer(minLength: 8)
            Text(v)
        }
        .font(WrappedFonts.font(.courierPrime, size: 13))
    }

    private struct Zigzag: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: .zero)
            p.addLine(to: CGPoint(x: r.width, y: 0))
            p.addLine(to: CGPoint(x: r.width, y: r.height - 7))
            let teeth = max(2, Int(r.width / 12))
            for i in stride(from: teeth, through: 0, by: -1) {
                p.addLine(to: CGPoint(x: r.width * CGFloat(i) / CGFloat(teeth), y: i % 2 == 0 ? r.height - 7 : r.height))
            }
            p.closeSubpath()
            return p
        }
    }
}
