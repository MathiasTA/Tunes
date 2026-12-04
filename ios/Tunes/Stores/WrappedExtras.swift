import Foundation

/// The newer Wrapped stories: Intro Track, Sound Status, Listening Place, Time Machine (year by year)
/// and Listening Receipts. All worked out from your own plays.
@MainActor
extension WrappedData {
    struct IntroTrack {
        let record: PlayRecord
        /// How many more times you played it in the period.
        let again: Int
    }

    struct SoundStatus {
        enum Kind: String, CaseIterable {
            case romantic = "Hopeless romantic"
            case steady = "Going steady"
            case dater = "Serial dater"
            case complicated = "It's complicated"
            case slowBurn = "Slow burn"
            case freeSpirit = "Free spirit"
        }
        let kind: Kind
        let blurb: String
        /// Three numbers that explain it: (big value, what it means).
        let reasons: [(String, String)]
    }

    struct PlaceResult {
        let place: ListeningPlace
        let songs: [StatsStore.SongStat]
    }

    struct YearRow: Identifiable {
        let year: Int
        let hours: Double
        let artist: String
        let genre: String?
        var id: Int { year }
    }

    /// A paper-receipt breakdown of how you listened to one song or artist.
    struct Receipt: Identifiable {
        let id = UUID()
        let title: String
        let subtitle: String
        let rows: [(String, String)]
        let bins: [(String, Double)]
        let binsTitle: String
        let total: String
    }

    // MARK: Intro Track

    static func introTrack(_ recs: [PlayRecord]) -> IntroTrack? {
        guard let first = recs.first(where: { $0.seconds >= StatsStore.playThreshold }) else { return nil }
        let again = recs.filter { $0.songID == first.songID && $0.seconds >= StatsStore.playThreshold && $0.id != first.id }.count
        return IntroTrack(record: first, again: again)
    }

    // MARK: Sound Status

    static func soundStatus(_ d: WrappedData) -> SoundStatus? {
        let recs = d.records.filter { $0.seconds >= StatsStore.playThreshold }
        guard recs.count >= 15 else { return nil }
        let threshold = d.range == .week ? 3 : (d.range == .month ? 5 : 10)
        var counts: [Int: Int] = [:]
        for r in recs { counts[r.songID, default: 0] += 1 }
        let repeatPlays = recs.filter { (counts[$0.songID] ?? 0) >= threshold }.count
        let repeatShare = Double(repeatPlays) / Double(recs.count)
        let topShare = (d.topArtists.first?.seconds ?? 0) / max(d.total, 1)
        let once = counts.values.filter { $0 == 1 }.count
        let novelty = Double(once) / Double(max(counts.count, 1))
        let spread = d.genres.filter { $0.share >= 0.1 }.count
        let short = d.records.filter { $0.seconds >= StatsStore.countThreshold && $0.seconds < StatsStore.playThreshold }.count
        let skipRate = Double(short) / Double(max(1, short + recs.count))

        var scores: [(SoundStatus.Kind, Double)] = [
            (.romantic, repeatShare / 0.35),
            (.steady, topShare / 0.3),
            (.dater, d.discoveries.count >= 3 ? novelty / 0.55 : novelty / 0.8),
            (.complicated, Double(spread) / 4),
            (.slowBurn, (d.albumsDone.isEmpty ? 0 : 0.55) + (skipRate < 0.08 ? 0.5 : 0)),
            (.freeSpirit, 0.85)
        ]
        scores.sort { $0.1 > $1.1 }
        let kind = scores[0].0
        let pct: (Double) -> String = { "\(max(1, Int(($0 * 100).rounded())))%" }
        let topSong = d.topSongs.first
        switch kind {
        case .romantic:
            var reasons: [(String, String)] = [(pct(repeatShare), "of your plays were songs you played \(threshold)+ times")]
            if let topSong { reasons.append(("\(topSong.plays)×", "\(topSong.title), the one you kept coming back to")) }
            if d.discoveries.isEmpty {
                reasons.append(("\(d.songCount)", "songs in total"))
            } else {
                reasons.append(("\(d.discoveries.count)", "new artists, so you did look around"))
            }
            return SoundStatus(kind: kind, blurb: "When you love a song, you really love it. Over and over.", reasons: reasons)
        case .steady:
            let a = d.topArtists.first
            return SoundStatus(kind: kind, blurb: "You found your artist, and you're sticking with them.", reasons: [
                (pct(topShare), "of your listening was \(a?.artist.name ?? "one artist")"),
                (Fmt.listening(a?.seconds ?? 0), "together"),
                ("\(d.artistCount)", "artists in total, but only one #1")
            ])
        case .dater:
            return SoundStatus(kind: kind, blurb: "Always on to the next one. So many artists, so little time.", reasons: [
                (pct(novelty), "of your songs you only played once"),
                ("\(d.discoveries.count)", d.discoveries.count == 1 ? "new artist" : "new artists"),
                ("\(d.artistCount)", "artists in total")
            ])
        case .complicated:
            let names = d.genres.prefix(2).map(\.name)
            var reasons: [(String, String)] = [("\(spread)", "genres you kept going back to")]
            if let first = names.first { reasons.append((first, names.count > 1 ? "and \(names[1]), at the same time" : "leading the way")) }
            reasons.append(("\(d.artistCount)", "artists in total"))
            return SoundStatus(kind: kind, blurb: "Your taste refuses to be just one thing.", reasons: reasons)
        case .slowBurn:
            return SoundStatus(kind: kind, blurb: "You take your time. Whole albums, hardly a skip.", reasons: [
                ("\(d.albumsDone.count)", d.albumsDone.count == 1 ? "album played front to back" : "albums played front to back"),
                (pct(skipRate), "of songs skipped"),
                (Fmt.listening(d.total / Double(max(d.daysListened, 1))), "a day, on days you listened")
            ])
        case .freeSpirit:
            return SoundStatus(kind: kind, blurb: "No rules, no routine. You play whatever feels right.", reasons: [
                ("\(d.artistCount)", "artists"),
                ("\(d.songCount)", "songs"),
                (pct(topShare), "for your top artist. Nobody took over.")
            ])
        }
    }

    // MARK: Listening Place

    private enum GenreGroup { case rap, electronic, rock, alt, pop, rnb, calm, latin, other }

    private static func group(_ genre: String?) -> GenreGroup {
        guard let g = genre?.lowercased() else { return .other }
        if g.contains("rap") || g.contains("hip") { return .rap }
        if g.contains("electr") || g.contains("dance") || g.contains("house") || g.contains("techno") || g.contains("edm") { return .electronic }
        if g.contains("alternative") || g.contains("indie") { return .alt }
        if g.contains("rock") || g.contains("punk") || g.contains("metal") { return .rock }
        if g.contains("r&b") || g.contains("soul") || g.contains("rnb") { return .rnb }
        if g.contains("jazz") || g.contains("classical") || g.contains("acoustic") || g.contains("folk") || g.contains("singer") || g.contains("ambient") { return .calm }
        if g.contains("latin") || g.contains("reggae") || g.contains("afro") || g.contains("dancehall") { return .latin }
        if g.contains("pop") { return .pop }
        return .other
    }

    private struct Profile {
        var night = 0.0, morning = 0.0, evening = 0.0, day = 0.0, total = 0.0
        var eSum = 0.0, eW = 0.0
        var genres: [GenreGroup: Double] = [:]
        func g(_ x: GenreGroup) -> Double { total > 0 ? (genres[x] ?? 0) / total : 0 }
        var n: Double { total > 0 ? night / total : 0 }
        var m: Double { total > 0 ? morning / total : 0 }
        var ev: Double { total > 0 ? evening / total : 0 }
        var d: Double { total > 0 ? day / total : 0 }
        var energy: Double { eW > total * 0.15 && eW > 0 ? eSum / eW : 0.5 }
        mutating func add(_ o: Profile) {
            night += o.night; morning += o.morning; evening += o.evening; day += o.day; total += o.total
            eSum += o.eSum; eW += o.eW
            for (k, v) in o.genres { genres[k, default: 0] += v }
        }
    }

    /// Listening per song: when you played it, its genre and how energetic it is. Worked out once per song.
    private static func profiles(_ recs: [PlayRecord]) -> [Int: Profile] {
        let cal = Calendar.current
        var out: [Int: Profile] = [:]
        var energy: [Int: Double] = [:]
        let lib = AppModel.shared.library
        for r in recs where r.seconds >= StatsStore.playThreshold {
            var p = out[r.songID] ?? Profile()
            let w = r.seconds
            p.total += w
            switch cal.component(.hour, from: r.start) {
            case 22...23, 0...4: p.night += w
            case 5...11: p.morning += w
            case 17...21: p.evening += w
            default: p.day += w
            }
            p.genres[group(r.genre), default: 0] += w
            if energy[r.songID] == nil {
                energy[r.songID] = lib.entry(r.songID) != nil ? MoodIndex.shared.rank(r.songID, fallback: -1) : -1
            }
            if let e = energy[r.songID], e >= 0 { p.eSum += e * w; p.eW += w }
            out[r.songID] = p
        }
        return out
    }

    private static func score(_ place: ListeningPlace, _ p: Profile) -> Double {
        let e = p.energy, calm = 1 - p.energy
        let night = p.n, morning = p.m, evening = p.ev, day = p.d
        switch place {
        case .platform: return night * 1.2 + calm * 0.8 + p.g(.alt) * 0.5
        case .rooftop: return evening * 1.2 + p.g(.pop) * 0.6 + p.g(.rnb) * 0.7 + (1 - abs(e - 0.55)) * 0.3
        case .club: return p.g(.electronic) * 1.5 + e * 1.0 + night * 0.3
        case .roadTrip: return day * 0.8 + p.g(.rock) * 1.1 + p.g(.pop) * 0.4 + e * 0.4
        case .cafe: return morning * 1.4 + p.g(.calm) * 1.3 + calm * 0.6
        case .neonCity: return night * 0.9 + p.g(.rap) * 1.2 + e * 0.6
        case .field: return calm * 1.0 + p.g(.calm) * 0.9 + day * 0.3 + p.g(.alt) * 0.3
        case .bedroom: return night * 0.8 + calm * 0.8 + p.g(.alt) * 0.5 + p.g(.rnb) * 0.4
        case .bonfire: return evening * 0.8 + p.g(.latin) * 1.3 + p.g(.pop) * 0.4 + e * 0.4
        case .cityWalk: return day * 0.9 + p.g(.pop) * 0.9 + e * 0.6
        }
    }

    static func listeningPlace(_ d: WrappedData) -> PlaceResult? {
        let recs = d.records.filter { $0.seconds >= StatsStore.playThreshold }
        guard recs.count >= 20, d.total >= 3600 else { return nil }
        let per = profiles(recs)
        var all = Profile()
        for p in per.values { all.add(p) }
        let ranked = ListeningPlace.allCases.map { ($0, score($0, all)) }.sorted { $0.1 > $1.1 }
        guard let best = ranked.first, best.1 > 0.7 else { return nil }
        // The songs that fit the place best, from your most played.
        let fits = d.topSongs.prefix(20).map { s in (s, per[s.songID].map { score(best.0, $0) } ?? 0) }.sorted { $0.1 > $1.1 }
        return PlaceResult(place: best.0, songs: Array(fits.prefix(3).map(\.0)))
    }

    // MARK: Time Machine, year by year

    @MainActor
    static func years(_ stats: StatsStore) -> [YearRow] {
        let cal = Calendar.current
        var byYear: [Int: [PlayRecord]] = [:]
        for r in stats.records where r.seconds >= StatsStore.countThreshold {
            byYear[cal.component(.year, from: r.start), default: []].append(r)
        }
        return byYear.keys.sorted().suffix(8).compactMap { y in
            let recs = byYear[y]!
            guard let top = stats.topArtists(recs, limit: 1).first else { return nil }
            return YearRow(year: y, hours: stats.total(recs) / 3600, artist: top.artist.name, genre: stats.topGenres(recs, limit: 1).first?.name)
        }
    }

    // MARK: Receipts

    func receipt(song s: StatsStore.SongStat) -> Receipt {
        let recs = records.filter { $0.songID == s.songID && $0.seconds >= StatsStore.countThreshold }
        return makeReceipt(title: s.title, subtitle: s.artist.name, recs: recs, plays: s.plays, seconds: s.seconds, extra: [])
    }

    func receipt(artist a: StatsStore.ArtistStat) -> Receipt {
        let recs = records.filter { r in r.seconds >= StatsStore.countThreshold && r.allArtists.contains { $0.id == a.artist.id } }
        var songs: [String: Int] = [:]
        for r in recs where r.seconds >= StatsStore.playThreshold { songs[r.title, default: 0] += 1 }
        let top = songs.max { $0.value < $1.value }
        var extra: [(String, String)] = [("Songs played", "\(songs.count)")]
        if let top { extra.append(("Most played", top.key)) }
        return makeReceipt(title: a.artist.name, subtitle: "Your #1 artist", recs: recs, plays: a.plays, seconds: a.seconds, extra: extra)
    }

    private func makeReceipt(title: String, subtitle: String, recs: [PlayRecord], plays: Int, seconds: Double, extra: [(String, String)]) -> Receipt {
        let cal = Calendar.current
        var rows: [(String, String)] = [("Plays", "\(plays)"), ("Time listened", Fmt.listening(seconds))]
        rows += extra
        if let f = recs.first { rows.append(("First play", Fmt.shortDate(f.start))) }
        if let l = recs.last { rows.append(("Last play", Fmt.shortDate(l.start))) }
        // Longest run of plays in a row (by the whole history, not just this song's plays).
        var bestRun = 0, bestDate: Date?
        var run = 0
        let ids = Set(recs.map(\.id))
        for r in records where r.seconds >= StatsStore.playThreshold {
            if ids.contains(r.id) { run += 1; if run > bestRun { bestRun = run; bestDate = r.start } } else { run = 0 }
        }
        if bestRun >= 2, let bestDate { rows.append(("Longest binge", "\(bestRun) in a row · \(Fmt.shortDate(bestDate))")) }
        var hours = [Double](repeating: 0, count: 24)
        for r in recs { hours[cal.component(.hour, from: r.start)] += r.seconds }
        if let h = hours.indices.max(by: { hours[$0] < hours[$1] }), hours[h] > 0 { rows.append(("Favorite hour", String(format: "%02d:00", h))) }
        // Plays over the period: by month for long periods, by day for short ones.
        let span = (records.last?.start ?? .now).timeIntervalSince(records.first?.start ?? .now)
        var bins: [(String, Double)] = []
        var binsTitle = "PLAYS PER MONTH"
        if range == .week || span < 40 * 86_400 {
            binsTitle = "PLAYS PER DAY"
            let start = cal.startOfDay(for: records.first?.start ?? .now)
            let days = min(31, max(1, Int(span / 86_400) + 1))
            bins = (0..<days).map { i in
                let d = cal.date(byAdding: .day, value: i, to: start) ?? start
                let n = recs.filter { cal.isDate($0.start, inSameDayAs: d) }.count
                return (i % 7 == 0 ? d.formatted(.dateTime.day()) : "", Double(n))
            }
        } else if range == .all && span > 400 * 86_400 {
            binsTitle = "PLAYS PER YEAR"
            var y: [Int: Double] = [:]
            for r in recs { y[cal.component(.year, from: r.start), default: 0] += 1 }
            bins = y.keys.sorted().suffix(8).map { ("'" + String(String($0).suffix(2)), y[$0]!) }
        } else {
            var m = [Double](repeating: 0, count: 12)
            for r in recs { m[cal.component(.month, from: r.start) - 1] += 1 }
            let letters = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
            bins = (0..<12).map { (letters[$0], m[$0]) }
        }
        return Receipt(title: title, subtitle: subtitle, rows: rows, bins: bins, binsTitle: binsTitle, total: Fmt.listening(seconds))
    }
}
