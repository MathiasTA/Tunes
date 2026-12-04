import SwiftUI

// MARK: - Data

struct WrappedData {
    struct Personality { let title: String; let blurb: String; let icon: String }

    let range: StatsRange
    let total: Double
    let plays: Int
    let artistCount: Int
    let songCount: Int
    let daysListened: Int
    let topArtists: [StatsStore.ArtistStat]
    let topSongs: [StatsStore.SongStat]
    let genres: [(name: String, share: Double)]
    let biggest: (day: Date, seconds: Double, topSong: PlayRecord?)?
    let hourly: [Double]
    let peakHour: Int
    let streak: (days: Int, start: Date?)
    let discoveries: [StatsStore.ArtistStat]
    let averageYear: Int?
    let oldest: PlayRecord?
    let personality: Personality
    let records: [PlayRecord]
    /// A specific period (recaps) instead of the range, with its name.
    var customName: String?
    // Little stories (nil when there's not enough to tell).
    var binge: StatsStore.SongFact?
    var rideOrDie: StatsStore.SongFact?
    var comeback: StatsStore.SongFact?
    var skipped: StatsStore.SongFact?
    /// The #1 song's rank over the period (#1 at the end, hopefully).
    var journey: [(date: Date, rank: Int?)] = []
    /// The same length of time just before, for comparing.
    var previousTotal: Double = 0
    var previousPlays = 0
    var previousName = "the period before"
    /// Albums you played start to finish, and (for All time) your very first song.
    var albumsDone: [Album] = []
    var firstSong: StatsStore.SongFact?
    var firstDate: Date?
    // 2026 additions.
    var introTrack: IntroTrack?
    var soundStatus: SoundStatus?
    var place: PlaceResult?
    var years: [YearRow] = []
    /// Short periods (a week) get a short Wrapped.
    var isShort: Bool { range == .week || (records.last?.start ?? .now).timeIntervalSince(records.first?.start ?? .now) < 9 * 86_400 }

    var periodName: String {
        if let customName { return customName }
        switch range {
        case .week: return "this week"
        case .month: return "the last 30 days"
        case .year: return "this year"
        case .all: return "all time"
        }
    }

    @MainActor
    init(range: StatsRange, stats: StatsStore, interval: DateInterval? = nil, name: String? = nil, previousName: String? = nil) {
        self.range = range
        customName = name
        let recs = interval.map { stats.records(in: $0) } ?? stats.records(range)
        records = recs
        total = stats.total(recs)
        plays = stats.plays(recs)
        artistCount = Set(recs.flatMap { $0.allArtists.map(\.id) }).count
        songCount = Set(recs.map(\.songID)).count
        let cal = Calendar.current
        daysListened = Set(recs.map { cal.startOfDay(for: $0.start) }).count
        topArtists = stats.topArtists(recs, limit: 10)
        topSongs = stats.topSongs(recs, limit: 20)
        genres = stats.topGenres(recs, limit: 5)
        biggest = stats.biggestDay(recs)
        let hours = stats.hourly(recs)
        hourly = hours
        peakHour = hours.indices.max { hours[$0] < hours[$1] } ?? 20
        streak = stats.longestStreak(recs)

        // Artists first heard inside the period (for all time: in the last 90 days).
        var first: [Int: Date] = [:]
        for r in stats.records { for a in r.allArtists where first[a.id] == nil { first[a.id] = r.start } }
        let since = interval?.start ?? (range == .all ? Date.now.addingTimeInterval(-90 * 86_400) : (range.interval?.start ?? .distantPast))
        discoveries = stats.topArtists(recs, limit: 200).filter { (first[$0.artist.id] ?? .distantPast) >= since }.prefix(5).map { $0 }

        let years = recs.compactMap { r -> (Int, Double)? in r.releaseYear.map { ($0, r.seconds) } }.filter { $0.0 > 1900 }
        let weight = years.reduce(0) { $0 + $1.1 }
        averageYear = weight > 0 ? Int((years.reduce(0) { $0 + Double($1.0) * $1.1 } / weight).rounded()) : nil
        oldest = recs.filter { ($0.releaseYear ?? 0) > 1900 && $0.seconds >= 30 }.min { ($0.releaseYear ?? 0) < ($1.releaseYear ?? 0) }

        albumsDone = stats.albumsCompleted(recs, library: AppModel.shared.library)
        if range == .all && interval == nil, let f = stats.firstSong {
            firstSong = StatsStore.SongFact(f, value: 0)
            firstDate = f.start
        }
        binge = stats.binge(recs)
        rideOrDie = stats.rideOrDie(recs)
        comeback = stats.comeback(recs)
        skipped = stats.mostSkipped(recs)
        let periodStart = interval?.start ?? range.interval?.start ?? recs.first?.start ?? .now
        let periodEnd = min(interval?.end ?? .now, .now)
        if let top = topSongs.first {
            journey = stats.journey(of: top.songID, from: periodStart, to: periodEnd, samples: 10)
        }
        if range != .all || interval != nil {
            let span = periodEnd.timeIntervalSince(periodStart)
            let prev = stats.records(in: DateInterval(start: periodStart.addingTimeInterval(-span), end: periodStart))
            previousTotal = stats.total(prev)
            previousPlays = stats.plays(prev)
        }
        if let previousName { self.previousName = previousName } else {
            switch range {
            case .week: self.previousName = "the week before"
            case .month: self.previousName = "the 30 days before"
            case .year: self.previousName = "last year, same time"
            case .all: break
            }
        }

        let topShare = (topArtists.first?.seconds ?? 0) / max(total, 1)
        let repeatRatio = Double(plays) / Double(max(songCount, 1))
        let hour = peakHour
        if topShare > 0.3 {
            personality = .init(title: "The Devotee", blurb: "One artist has your heart, and you're not hiding it.", icon: "heart.circle.fill")
        } else if artistCount >= 60 {
            personality = .init(title: "The Explorer", blurb: "\(Fmt.plural(artistCount, "artist")). You never stop digging for something new.", icon: "safari.fill")
        } else if hour >= 22 || hour <= 3 {
            personality = .init(title: "The Night Owl", blurb: "Your music comes alive after dark.", icon: "moon.stars.fill")
        } else if hour >= 5 && hour <= 9 {
            personality = .init(title: "The Early Bird", blurb: "You start every day with a soundtrack.", icon: "sunrise.fill")
        } else if repeatRatio > 6 {
            personality = .init(title: "The Replayer", blurb: "When you love a song, you really love it.", icon: "repeat.circle.fill")
        } else {
            personality = .init(title: "The All-Rounder", blurb: "A bit of everything, any time of day.", icon: "circle.hexagongrid.fill")
        }
        introTrack = Self.introTrack(recs)
        soundStatus = Self.soundStatus(self)
        place = Self.listeningPlace(self)
        if range == .all && interval == nil { self.years = Self.years(stats) }
    }
}

// MARK: - Slides

enum WrappedSlide: Int, CaseIterable, Identifiable {
    case intro, introTrack, guessTime, minutes, whereItBegan, biggestDay, quiz, guessArtist, topArtist, topSongs, journey, obsessed,
         genres, discoveries, frontToBack, rideOrDie, clock, soundStatus, place, comeback, timeMachine, streak, years, compare, skipped, summary
    var id: Int { rawValue }
    var duration: Double {
        switch self {
        case .topSongs, .summary, .years: 11
        case .place, .soundStatus: 10
        default: 8
        }
    }
    /// Slides you answer before they move on.
    var waitsForAnswer: Bool { self == .quiz || self == .guessTime || self == .guessArtist }
}

struct WrappedTheme {
    let colors: [Color]
    let ink: Color

    static let all: [WrappedTheme] = [
        .init(colors: [Color(hex: "#7C3AED"), Color(hex: "#EC4899"), Color(hex: "#F59E0B")], ink: .white),
        .init(colors: [Color(hex: "#0EA5E9"), Color(hex: "#22D3EE"), Color(hex: "#A7F3D0")], ink: Color(hex: "#082F49")),
        .init(colors: [Color(hex: "#111827"), Color(hex: "#34D399"), Color(hex: "#065F46")], ink: .white),
        .init(colors: [Color(hex: "#F97316"), Color(hex: "#FACC15"), Color(hex: "#FB7185")], ink: Color(hex: "#3B0A0A")),
        .init(colors: [Color(hex: "#1E1B4B"), Color(hex: "#6366F1"), Color(hex: "#C084FC")], ink: .white),
        .init(colors: [Color(hex: "#84CC16"), Color(hex: "#FDE047"), Color(hex: "#14532D")], ink: Color(hex: "#052E16")),
        .init(colors: [Color(hex: "#BE123C"), Color(hex: "#FB923C"), Color(hex: "#4C0519")], ink: .white),
        .init(colors: [Color(hex: "#F5F5F4"), Color(hex: "#F9A8D4"), Color(hex: "#93C5FD")], ink: Color(hex: "#1C1917"))
    ]
}

// MARK: - Wrapped player

/// Random: one theme for the whole Wrapped. Shuffle: a new theme on every slide. Or one you picked.
enum ThemeChoice: Equatable {
    case random, shuffle
    case fixed(WrappedStyle)
}

/// The little bars at the top. Only these redraw as a slide's time runs.
private struct ProgressBars: View {
    let count: Int
    let index: Int
    let clock: WrappedClock
    let ink: Color

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<count, id: \.self) { i in
                GeometryReader { geo in
                    Capsule().fill(ink.opacity(0.3))
                        .overlay(alignment: .leading) {
                            Capsule().fill(ink)
                                .frame(width: geo.size.width * (i < index ? 1 : (i == index ? clock.progress : 0)))
                        }
                }
                .frame(height: 3)
            }
        }
    }
}

/// The slide timer, kept apart so only the progress bars redraw 30 times a second, not the whole Wrapped.
@Observable
final class WrappedClock {
    var progress: Double = 0
}

struct WrappedView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var range: StatsRange = .year
    @State private var data: WrappedData?
    @State private var slides: [WrappedSlide] = []
    @State private var index = 0
    @State private var clock = WrappedClock()
    @State private var loaded = false
    /// Held down (after a moment, so quick taps don't stutter the music) or paused with the button.
    @State private var held = false
    @State private var pinned = false
    @State private var pressStart: Date?
    @State private var pressTask: Task<Void, Never>?
    @State private var forward = true
    @State private var songFor: [WrappedSlide: Int] = [:]
    /// Each genre's songs, most played first, for the "Your sound" slide.
    @State private var genreSongs: [String: [Int]] = [:]
    @State private var answered: Set<WrappedSlide> = []
    @State private var showShare = false
    @State private var muted = false
    @State private var choice: ThemeChoice = .random
    /// One theme, color variation and scene per slide (mood slides keep their own colors; Shuffle changes the theme too).
    @State private var styles: [WrappedStyle] = []
    @State private var palettes: [WPalette] = []
    @State private var scenes: [Int] = []
    @State private var baseStyle: WrappedStyle = WrappedStyle.allCases.randomElement() ?? .classic
    @State private var pickerOpen = false
    @State private var receipt: WrappedData.Receipt?
    @State private var playingGenre: String?
    /// Bumped by Remix, so the artwork rearranges itself too.
    @State private var remixes = 0
    /// Set when Wrapped was opened as a recap for a specific week or month.
    @State private var request: AppModel.WrappedRequest?

    private var slide: WrappedSlide { slides.indices.contains(index) ? slides[index] : .intro }
    private var style: WrappedStyle { styles.indices.contains(index) ? styles[index] : baseStyle }
    private var palette: WPalette { palettes.indices.contains(index) ? palettes[index] : style.variations[0] }
    private var scene: Int { scenes.indices.contains(index) ? scenes[index] : 0 }
    private var look: WrappedLook { WrappedLook(style: style, palette: palette, scene: scene) }
    private var place: ListeningPlace? { slide == .place ? data?.place?.place : nil }
    private var ink: Color { place != nil ? Color(hex: "#F0F9FF") : palette.ink }
    private var paused: Bool { held || pinned }
    private var audioPaused: Bool { held || pinned || showShare }
    private var bespoke: Bool { place == nil && ThemedSlides.isBespoke(style, slide) }
    private var deck: VinylDeck.Size? {
        guard style == .vinyl, place == nil else { return nil }
        return VinylDeck.full.contains(slide) ? .full : .compact
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            stage
                .contentShape(Rectangle())
                .gesture(pressGesture)

            if loaded && style == .arcade && place == nil {
                ArcadeScreen().ignoresSafeArea().allowsHitTesting(false)
            }

            VStack(spacing: 10) {
                progressBars
                HStack(spacing: 2) {
                    Button { muted.toggle(); app.wrappedAudio.muted = muted } label: {
                        Image(systemName: muted ? "speaker.slash.fill" : "speaker.wave.2.fill").frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(muted ? "Unmute" : "Mute")
                    Button { pinned.toggle(); app.haptic(.light) } label: {
                        Image(systemName: paused ? "play.fill" : "pause.fill")
                            .contentTransition(.symbolEffect(.replace))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(paused ? "Play" : "Pause")
                    Button { remix() } label: {
                        Label("Remix", systemImage: "wand.and.stars").font(.subheadline.weight(.bold)).padding(.horizontal, 10).frame(height: 32)
                            .background(.quaternary, in: Capsule())
                    }
                    .padding(.leading, 6)
                    .accessibilityHint("New songs and colors")
                    Spacer()
                    Button { close() } label: { Image(systemName: "xmark").font(.headline).frame(width: 44, height: 44) }
                        .accessibilityLabel("Close")
                }
                .foregroundStyle(ink)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            if let receipt {
                ReceiptOverlay(receipt: receipt) {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { self.receipt = nil }
                }
                .transition(.opacity)
                .zIndex(5)
            }

            if pickerOpen {
                ThemePanel(choice: choice, current: style, pick: { setChoice($0) }) {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.88)) { pickerOpen = false }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(6)
            }
        }
        .environment(\.wrapped, look)
        .animation(.spring(response: 0.55, dampingFraction: 0.86), value: index)
        .animation(.easeInOut(duration: 0.6), value: loaded)
        .animation(.easeInOut(duration: 0.25), value: paused)
        .statusBarHidden()
        .onAppear {
            app.bump("wrappedOpened")
            app.player.pause()
            if let req = app.wrappedRequest {
                app.wrappedRequest = nil
                request = req
                load(.week)
            } else {
                load(.year)
            }
        }
        .onDisappear { pressTask?.cancel(); app.wrappedAudio.stop() }
        .task { await tick() }
        .sheet(isPresented: $showShare) {
            if let data { ShareCardEditor(data: data).environment(app) }
        }
        .onChange(of: audioPaused) { _, on in app.wrappedAudio.setPaused(on) }
    }

    /// The background, the slide and the theme's own pieces around it (Vinyl's record).
    @ViewBuilder
    private var stage: some View {
        ZStack {
            if loaded {
                WrappedStyleBackground(look: look, layout: index + remixes * 1000, place: place,
                                       still: bespoke && ThemedSlides.coversScreen(style, slide))
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
            if loaded, let deck, let d = data {
                VinylDeck(size: deck, ring: deckRing(slide, d), art: deckArt(slide, d), label: palette.a)
                    .transition(.opacity)
            }
            if let data, loaded {
                slideView(data)
                    .id("\(index)-\(style.rawValue)-slide")
                    .transition(WrappedTransitions.forStyle(style, forward: forward))
                    .foregroundStyle(ink)
                    .padding(.top, bespoke ? 0 : contentTop)
                    .padding(.horizontal, bespoke ? 0 : 26)
                    .padding(.bottom, bespoke ? 0 : (place == nil ? style.contentBottom : 40))
            }
        }
    }

    /// Where a slide's text starts, below whatever the theme draws at the top.
    private var contentTop: CGFloat {
        if place != nil { return 70 }
        if let deck { return deck == .full ? VinylDeck.contentTop : 182 }
        if slide == .intro { return 70 }
        if style == .shapes && scene == 2 { return 70 }
        if style == .shapes && scene == 1 { return 250 }
        return style.contentTop
    }

    // MARK: Slide content

    @ViewBuilder
    private func slideView(_ d: WrappedData) -> some View {
        if bespoke {
            ThemedSlides(style: style, slide: slide, data: d, playingGenre: playingGenre,
                         songReceipt: { openReceipt(d.receipt(song: $0)) },
                         artistReceipt: { openReceipt(d.receipt(artist: $0)) },
                         playGenre: { playGenre($0) },
                         share: { showShare = true })
        } else {
            standardSlide(d)
        }
    }

    @ViewBuilder
    private func standardSlide(_ d: WrappedData) -> some View {
        switch slide {
        case .intro:
            IntroSlide(data: d, range: range, choice: choice, style: style,
                       pick: { r in request = nil; load(r) },
                       openThemes: { withAnimation(.spring(response: 0.42, dampingFraction: 0.88)) { pickerOpen = true } })
        case .introTrack: IntroTrackSlide(data: d)
        case .guessTime:
            let hours = d.total / 3600
            let useHours = hours >= 3
            let real = useHours ? Int(hours.rounded()) : Int(d.total / 60)
            let unit = useHours ? "hours" : "minutes"
            GuessSlide(kicker: "Guess first", question: "How long did you listen \(d.periodName)?",
                       options: Self.guessOptions(real).map { "\($0) \(unit)" }, correct: "\(real) \(unit)",
                       reveal: { right in right ? "Right on." : "It was \(real) \(unit)." },
                       answered: binding(.guessTime))
        case .guessArtist:
            let names = Array(d.topArtists.prefix(4).map(\.artist.name))
            GuessSlide(kicker: "Guess first", question: "Who was your top artist \(d.periodName)?",
                       options: names.shuffled(), correct: names.first ?? "",
                       reveal: { right in right ? "You got it." : "Not this time. Here's who it was." },
                       answered: binding(.guessArtist))
        case .minutes: MinutesSlide(data: d)
        case .biggestDay: BiggestDaySlide(data: d)
        case .quiz: QuizSlide(data: d, answered: binding(.quiz))
        case .topArtist: TopArtistSlide(data: d) { openReceipt(d.receipt(artist: $0)) }
        case .topSongs: TopSongsSlide(data: d) { openReceipt(d.receipt(song: $0)) }
        case .genres: GenresSlide(data: d, playing: playingGenre) { playGenre($0) }
        case .discoveries: DiscoveriesSlide(data: d)
        case .clock: ClockSlide(data: d, ink: ink)
        case .soundStatus: SoundStatusSlide(data: d)
        case .place: PlaceSlide(data: d)
        case .timeMachine: TimeMachineSlide(data: d)
        case .streak: StreakSlide(data: d)
        case .years: YearsSlide(data: d)
        case .journey: JourneySlide(data: d)
        case .obsessed: FactSlide(kicker: "Obsessed", fact: d.binge, big: { "\($0.value) times in a row" },
                                  line: { "\($0.title) by \($0.artist), back to back." })
        case .rideOrDie: FactSlide(kicker: "Ride or die", fact: d.rideOrDie, big: { $0.title },
                                   line: { "By \($0.artist). You played it on \($0.value) different days." })
        case .comeback: FactSlide(kicker: "The comeback", fact: d.comeback, big: { $0.title },
                                  line: { "You went \($0.value) days without it, then came back." })
        case .skipped: FactSlide(kicker: "Skipped, sorry", fact: d.skipped, big: { $0.title },
                                 line: { "By \($0.artist). You skipped it \($0.value) times." })
        case .compare: CompareSlide(data: d)
        case .whereItBegan: FactSlide(kicker: "Where it began", fact: d.firstSong, big: { $0.title },
                                      line: { f in "By \(f.artist). The first song you played in Tunes\(d.firstDate.map { ", on \(Fmt.day($0))" } ?? "")." })
        case .frontToBack: FrontToBackSlide(data: d)
        case .summary: SummarySlide(data: d) { showShare = true }
        }
    }

    private func binding(_ s: WrappedSlide) -> Binding<Bool> {
        Binding(get: { answered.contains(s) }, set: { if $0 { answered.insert(s) } else { answered.remove(s) } })
    }

    /// The real answer plus two believable wrong ones, in a mixed order.
    static func guessOptions(_ real: Int) -> [Int] {
        func nice(_ v: Double) -> Int {
            let x = max(1, Int(v.rounded()))
            if x >= 100 { return (x / 10) * 10 }
            if x >= 20 { return (x / 5) * 5 }
            return x
        }
        var opts = [real]
        for f in [0.62, 1.48, 0.8, 1.25] where opts.count < 3 {
            let v = nice(Double(real) * f)
            if !opts.contains(v) && v != real { opts.append(v) }
        }
        while opts.count < 3 { opts.append((opts.max() ?? 1) + 3) }
        return opts.shuffled()
    }

    private var progressBars: some View {
        ProgressBars(count: slides.count, index: index, clock: clock, ink: ink)
    }

    // MARK: Control

    private var pressGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                guard receipt == nil, pressStart == nil else { return }
                pressStart = .now
                // Only a real hold pauses, so a quick tap doesn't make the music stutter.
                pressTask?.cancel()
                pressTask = Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(220))
                    if !Task.isCancelled { held = true }
                }
            }
            .onEnded { v in
                pressTask?.cancel()
                let holdTime = Date.now.timeIntervalSince(pressStart ?? .now)
                pressStart = nil
                held = false
                guard receipt == nil else { return }
                if v.translation.height > 120 { close(); return }
                if holdTime < 0.3 && abs(v.translation.width) < 20 {
                    let width = UIScreen.main.bounds.width
                    if v.location.x < width * 0.3 { go(-1) } else { go(1) }
                } else if v.translation.width < -60 {
                    go(1)
                } else if v.translation.width > 60 {
                    go(-1)
                }
            }
    }

    private func tick() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(33))
            guard data != nil, !paused, !showShare, receipt == nil, !pickerOpen else { continue }
            // While you're listening to a genre, the slide waits for you.
            if playingGenre != nil {
                if app.wrappedAudio.isPlaying { continue }
                playingGenre = nil
            }
            if slide.waitsForAnswer && !answered.contains(slide) { continue }
            if slide == .summary && clock.progress >= 1 { continue }
            clock.progress = min(1, clock.progress + 0.033 / slide.duration)
            if clock.progress >= 1 && slide != .summary { go(1) }
        }
    }

    private func go(_ step: Int) {
        let target = index + step
        if target < 0 { clock.progress = 0; return }
        if target >= slides.count { close(); return }
        forward = step > 0
        pickerOpen = false
        clock.progress = 0
        playingGenre = nil
        withAnimation(.spring(response: 0.55, dampingFraction: 0.86)) {
            index = target
        }
        app.haptic(.selection)
        playSong()
    }

    private func close() {
        app.wrappedAudio.stop()
        dismiss()
    }

    private func openReceipt(_ r: WrappedData.Receipt) {
        app.haptic(.light)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) { receipt = r }
    }

    private func load(_ r: StatsRange) {
        range = r
        let d = WrappedData(range: r, stats: app.stats, interval: request?.interval, name: request?.name, previousName: request?.previousName)
        data = d
        slides = Self.slides(for: d)
        index = 0
        clock.progress = 0
        answered = []
        playingGenre = nil
        pickPalettes()
        pickSongs(remix: false)
        playSong()
        if !loaded { withAnimation(.easeInOut(duration: 0.6)) { loaded = true } }
    }

    /// Which slides each period gets: a week stays short, all time looks at the big picture.
    /// After the "which song" quiz, your top songs come straight away, then your top artist.
    static func slides(for d: WrappedData) -> [WrappedSlide] {
        var list: [WrappedSlide] = [.intro]
        let short = d.isShort
        let all = d.range == .all && d.customName == nil
        let year = d.range == .year && d.customName == nil
        func add(_ s: WrappedSlide, _ ok: Bool) { if ok { list.append(s) } }
        if all {
            add(.whereItBegan, d.firstSong != nil)
        } else {
            add(.introTrack, !short && d.introTrack != nil)
        }
        add(.guessTime, d.total >= 600)
        list.append(.minutes)
        add(.biggestDay, d.biggest != nil)
        add(.quiz, !short && d.topSongs.count >= 4)
        add(.topSongs, !d.topSongs.isEmpty)
        add(.guessArtist, !short && d.topArtists.count >= 4)
        add(.topArtist, !d.topArtists.isEmpty)
        add(.journey, !short && !all && d.journey.compactMap(\.rank).count >= 3)
        add(.obsessed, !short && d.binge != nil)
        add(.genres, !short && !d.genres.isEmpty)
        add(.discoveries, !short && !all && !d.discoveries.isEmpty)
        add(.frontToBack, !short && !d.albumsDone.isEmpty)
        add(.rideOrDie, !short && d.rideOrDie != nil)
        add(.clock, !all && d.total > 0)
        add(.soundStatus, !short && d.soundStatus != nil)
        add(.place, (year || all) && d.place != nil)
        add(.comeback, !short && d.comeback != nil)
        add(.timeMachine, (year || all) && d.averageYear != nil)
        add(.streak, (year || all) && d.streak.days >= 2)
        add(.years, all && d.years.count >= 2)
        add(.compare, !all && d.previousTotal > 0)
        add(.skipped, !short && d.skipped != nil)
        list.append(.summary)
        return list
    }

    /// Picks a theme, a color variation and a scene for every slide. Mood slides keep their colors in every theme;
    /// the rest get a random variation, never the same twice in a row. With `keepStyles` (Remix) the themes stay put.
    private func pickPalettes(keepStyles: Bool = false) {
        guard let d = data else { return }
        let before = palettes
        var outStyles: [WrappedStyle] = []
        var out: [WPalette] = []
        var outScenes: [Int] = []
        var lastStyle: WrappedStyle?
        var last: WPalette?
        for (i, s) in slides.enumerated() {
            let st: WrappedStyle
            if keepStyles && styles.indices.contains(i) {
                st = styles[i]
            } else {
                switch choice {
                case .random: st = baseStyle
                case .fixed(let f): st = f
                case .shuffle: st = WrappedStyle.allCases.filter { $0 != lastStyle }.randomElement() ?? baseStyle
                }
            }
            outStyles.append(st)
            outScenes.append(ThemedSlides.scene(st, s, position: i))
            if st != lastStyle { last = nil }
            lastStyle = st
            if let mood = Self.mood(s, d) {
                let p = st.palette(for: mood)
                out.append(p)
                last = p
                continue
            }
            var vars = st.variations
            if let light = ThemedSlides.wantsLight(st, s) {
                let fitting = vars.filter { $0.isLight == light }
                if !fitting.isEmpty { vars = fitting }
            }
            var options = vars.filter { $0 != last }
            // Remix always changes the colors of the slide you're on.
            if keepStyles && i == index && before.indices.contains(i) { options = options.filter { $0 != before[i] } }
            let p = options.randomElement() ?? vars.randomElement() ?? st.variations[0]
            out.append(p)
            last = p
        }
        styles = outStyles
        palettes = out
        scenes = outScenes
    }

    private static func mood(_ s: WrappedSlide, _ d: WrappedData) -> WMood? {
        switch s {
        case .soundStatus: d.soundStatus?.kind == .romantic ? .romantic : nil
        case .timeMachine, .years: .violet
        case .guessTime, .guessArtist: .gold
        case .place: .night
        default: nil
        }
    }

    private func setChoice(_ c: ThemeChoice) {
        if c == .random && choice != .random { baseStyle = WrappedStyle.allCases.filter { $0 != style }.randomElement() ?? .classic }
        choice = c
        pickPalettes()
        app.haptic(.light)
    }

    /// Remix: different songs (the slide you're on always gets a new one), new colors and a new arrangement.
    private func remix() {
        remixes += 1
        pickSongs(remix: true)
        pickPalettes(keepStyles: true)
        playingGenre = nil
        playSong()
        app.haptic(.medium)
    }

    private func playSong() {
        let id = songFor[slide]
        app.wrappedAudio.play(id.flatMap { app.library.entry($0) })
    }

    /// Tapping a genre plays your most played song in it. The slide waits while it plays.
    private func playGenre(_ name: String) {
        let lib = app.library
        guard let id = (genreSongs[name] ?? []).first(where: { lib.isDownloaded($0) }), let entry = lib.entry(id) else {
            app.show("No downloaded \(name) songs to play")
            return
        }
        if playingGenre == name {
            // Tapping it again goes back to the slide's own song.
            playingGenre = nil
            playSong()
            return
        }
        playingGenre = name
        app.wrappedAudio.play(entry)
        app.haptic(.light)
    }

    /// One song per slide: the song the slide is about. If another slide needs that song more, it plays another
    /// song shown on the slide, or else one by the same artist. No song plays twice.
    private func pickSongs(remix: Bool) {
        guard let d = data else { return }
        let lib = app.library
        let previous = songFor
        let present = Set(slides)
        var used = Set<Int>()
        var map: [WrappedSlide: Int] = [:]
        let top = d.topSongs.map(\.songID)

        // One pass over the plays: each song's artist and genre, in order of plays.
        var artistOf: [Int: Int] = [:]
        var genreOrder: [String: [Int]] = [:]
        var seenGenre = Set<Int>()
        for s in d.topSongs { artistOf[s.songID] = s.artist.id }
        for r in d.records {
            if artistOf[r.songID] == nil { artistOf[r.songID] = r.artist.id }
            if let g = r.genre, seenGenre.insert(r.songID).inserted { genreOrder[g, default: []].append(r.songID) }
        }
        let rank = Dictionary(top.enumerated().map { ($1, $0) }, uniquingKeysWith: { a, _ in a })
        var genres: [String: [Int]] = [:]
        for (g, ids) in genreOrder {
            genres[g] = ids.sorted { (rank[$0] ?? Int.max) < (rank[$1] ?? Int.max) }
        }
        genreSongs = genres

        var artistCache: [Int: [Int]] = [:]
        func byArtist(_ id: Int?) -> [Int] {
            guard let id else { return [] }
            if let hit = artistCache[id] { return hit }
            let list = d.topSongs.filter { $0.artist.id == id }.map(\.songID) + lib.songs(byArtist: id).map(\.id)
            artistCache[id] = list
            return list
        }
        func artist(of song: Int?) -> Int? { song.flatMap { artistOf[$0] } }

        func assign(_ s: WrappedSlide, _ candidates: [Int]) {
            guard present.contains(s) else { return }
            var seen = Set<Int>()
            var list = candidates.filter { lib.isDownloaded($0) && !used.contains($0) && seen.insert($0).inserted }
            let avoid = remix ? previous[s] : nil
            if let avoid { list = list.filter { $0 != avoid }.shuffled() }
            var pick = list.first
            if pick == nil {
                let pool = top.filter { lib.isDownloaded($0) && !used.contains($0) && $0 != avoid }
                pick = remix ? pool.randomElement() : pool.first
            }
            if pick == nil {
                pick = lib.entries.map(\.id).filter { !used.contains($0) && $0 != avoid }.randomElement()
            }
            if pick == nil { pick = top.first(where: { lib.isDownloaded($0) && $0 != avoid }) }
            if let pick { used.insert(pick); map[s] = pick }
        }
        func fact(_ f: StatsStore.SongFact?) -> [Int] {
            guard let f else { return [] }
            return [f.songID] + byArtist(artistOf[f.songID])
        }

        // Songs the slide is about come first; slides that only need some music come last.
        assign(.topSongs, Array(top.prefix(5)))
        assign(.skipped, fact(d.skipped))
        assign(.introTrack, [d.introTrack?.record.songID].compactMap { $0 } + byArtist(d.introTrack?.record.artist.id))
        assign(.whereItBegan, fact(d.firstSong))
        assign(.biggestDay, [d.biggest?.topSong?.songID].compactMap { $0 } + byArtist(d.biggest?.topSong?.artist.id))
        assign(.obsessed, fact(d.binge))
        assign(.rideOrDie, fact(d.rideOrDie))
        assign(.comeback, fact(d.comeback))
        assign(.timeMachine, [d.oldest?.songID].compactMap { $0 } + byArtist(d.oldest?.artist.id))
        if let p = d.place { assign(.place, p.songs.map(\.songID) + byArtist(p.songs.first?.artist.id)) }
        if let st = d.soundStatus {
            switch st.kind {
            case .romantic: assign(.soundStatus, Array(top.prefix(3)) + byArtist(artist(of: top.first)))
            case .steady: assign(.soundStatus, byArtist(d.topArtists.first?.artist.id))
            case .dater: assign(.soundStatus, d.discoveries.flatMap { byArtist($0.artist.id).prefix(2) })
            case .complicated: assign(.soundStatus, d.genres.prefix(2).flatMap { (genres[$0.name] ?? []).prefix(3) })
            case .slowBurn: assign(.soundStatus, albumSongs(d.albumsDone.first?.id) + Array(top.dropFirst(5)))
            case .freeSpirit: assign(.soundStatus, Array(top.dropFirst(5)))
            }
        }
        assign(.genres, d.genres.flatMap { (genres[$0.name] ?? []).prefix(4) })
        assign(.discoveries, d.discoveries.flatMap { byArtist($0.artist.id).prefix(3) })
        assign(.frontToBack, d.albumsDone.prefix(6).flatMap { albumSongs($0.id) })
        assign(.topArtist, byArtist(d.topArtists.first?.artist.id))
        assign(.journey, [top.first].compactMap { $0 } + byArtist(artist(of: top.first)))
        let guessIDs = Set(d.topArtists.prefix(4).map(\.artist.id))
        assign(.guessArtist, top.dropFirst(5).filter { !guessIDs.contains(artistOf[$0] ?? -1) })
        assign(.quiz, Array(top.dropFirst(4)))
        if let last = d.years.last, let id = d.records.last(where: { $0.artist.name == last.artist })?.artist.id {
            assign(.years, byArtist(id))
        }
        assign(.intro, Array(top.dropFirst(5).prefix(10)))
        assign(.guessTime, Array(top.dropFirst(6)))
        assign(.minutes, Array(top.dropFirst(1).prefix(4)))
        let cal = Calendar.current
        assign(.clock, d.records.filter { cal.component(.hour, from: $0.start) == d.peakHour }.map(\.songID))
        assign(.streak, Array(top.dropFirst(2)))
        assign(.compare, Array(top.prefix(12)))
        assign(.summary, Array(top.prefix(8)))
        songFor = map
    }

    private func albumSongs(_ id: Int?) -> [Int] {
        guard let id else { return [] }
        return app.library.entries.filter { $0.song.album?.id == id }.map(\.song.id)
    }

    // MARK: Vinyl

    /// The words that run round the record's label.
    private func deckRing(_ s: WrappedSlide, _ d: WrappedData) -> String {
        switch s {
        case .intro: return "TUNES WRAPPED · \(d.periodName.uppercased())"
        case .introTrack: return "INTRO TRACK · \(d.introTrack?.record.title.uppercased() ?? "")"
        case .whereItBegan: return "WHERE IT BEGAN · \(d.firstSong?.title.uppercased() ?? "")"
        case .minutes: return "\(Int(d.total / 60)) MINUTES · \(d.daysListened) DAYS"
        case .biggestDay: return "BIGGEST DAY · \(d.biggest.map { Fmt.day($0.day).uppercased() } ?? "")"
        case .topArtist: return "YOUR TOP ARTIST · \(d.topArtists.first?.artist.name.uppercased() ?? "")"
        case .obsessed: return "OBSESSED · \(d.binge?.title.uppercased() ?? "")"
        case .rideOrDie: return "RIDE OR DIE · \(d.rideOrDie?.title.uppercased() ?? "")"
        case .comeback: return "THE COMEBACK · \(d.comeback?.title.uppercased() ?? "")"
        case .skipped: return "SKIPPED · \(d.skipped?.title.uppercased() ?? "")"
        case .timeMachine: return "TIME MACHINE · \(d.averageYear.map { String($0) } ?? "")"
        case .soundStatus: return "SOUND STATUS · \(d.soundStatus?.kind.rawValue.uppercased() ?? "")"
        case .guessTime: return "GUESS FIRST · HOW LONG?"
        case .compare: return "THIS TIME VS \(d.previousName.uppercased())"
        case .genres: return "YOUR SOUND · \(d.genres.first?.name.uppercased() ?? "")"
        default: return "TUNES WRAPPED · SIDE \(index % 2 == 0 ? "A" : "B")"
        }
    }

    /// What sits on the label: the artist's picture on artist slides, otherwise the cover of the song playing.
    private func deckArt(_ s: WrappedSlide, _ d: WrappedData) -> VinylDeck.Art? {
        if s == .topArtist, let a = d.topArtists.first?.artist {
            return .init(url: a.pictureURL, local: a.localPictureURL, seed: a.id)
        }
        guard let id = songFor[s], let song = app.library.entry(id)?.song else { return nil }
        return .init(url: song.artworkURL, local: song.localArtworkURL, seed: song.id)
    }
}

// MARK: - Background

struct WrappedBackground: View {
    let theme: WrappedTheme
    let seed: Int

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            Canvas { gc, size in
                gc.fill(Path(CGRect(origin: .zero, size: size)), with: .color(theme.colors[0]))
                for i in 0..<5 {
                    let k = Double(i + seed)
                    let x = size.width * (0.5 + 0.42 * sin(t * 0.21 + k * 1.7))
                    let y = size.height * (0.5 + 0.4 * cos(t * 0.17 + k * 2.3))
                    let r = size.width * (0.45 + 0.15 * sin(t * 0.3 + k))
                    let color = theme.colors[(i % (theme.colors.count - 1)) + 1]
                    gc.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(color.opacity(0.75)))
                }
            }
            .blur(radius: 60)
        }
        .background(theme.colors[0])
    }
}

// MARK: - Slide views

/// How things arrive on a slide, different for every theme: Poster slams in, Vinyl swings round, Arcade blinks on,
/// Collage drops in like a sticker, Night Drive rushes toward you, Lava comes into focus…
struct Appear: ViewModifier {
    let delay: Double
    @State private var shown = false
    @Environment(\.wrapped) private var w

    func body(content: Content) -> some View {
        let h = !shown
        switch w.style {
        case .classic:
            content.opacity(h ? 0 : 1).offset(y: h ? 24 : 0)
                .onAppear { show(.spring(response: 0.6, dampingFraction: 0.8)) }
        case .terrain:
            content.opacity(h ? 0 : 1).blur(radius: h ? 8 : 0).offset(y: h ? 14 : 0)
                .onAppear { show(.easeOut(duration: 0.7)) }
        case .aurora:
            content.opacity(h ? 0 : 1).blur(radius: h ? 14 : 0).scaleEffect(h ? 1.06 : 1, anchor: .leading)
                .onAppear { show(.easeOut(duration: 0.9)) }
        case .shapes:
            content.opacity(h ? 0 : 1).scaleEffect(h ? 0.6 : 1, anchor: .bottomLeading).rotationEffect(.degrees(h ? -6 : 0), anchor: .bottomLeading)
                .onAppear { show(.spring(response: 0.55, dampingFraction: 0.62)) }
        case .vinyl:
            content.opacity(h ? 0 : 1).rotationEffect(.degrees(h ? -10 : 0), anchor: .bottomLeading).offset(x: h ? -20 : 0)
                .onAppear { show(.spring(response: 0.7, dampingFraction: 0.75)) }
        case .riso:
            content.opacity(h ? 0 : 1).offset(x: h ? 6 : 0, y: h ? -3 : 0)
                .onAppear { show(.spring(response: 0.5, dampingFraction: 0.82)) }
        case .drive:
            content.opacity(h ? 0 : 1).scaleEffect(h ? 0.5 : 1).blur(radius: h ? 6 : 0)
                .onAppear { show(.easeOut(duration: 0.6)) }
        case .lava:
            content.opacity(h ? 0 : 1).blur(radius: h ? 16 : 0).offset(y: h ? 20 : 0)
                .onAppear { show(.easeOut(duration: 1.0)) }
        case .poster:
            content.opacity(h ? 0 : 1).scaleEffect(h ? 1.4 : 1, anchor: .leading)
                .onAppear { show(.spring(response: 0.32, dampingFraction: 0.9)) }
        case .arcade:
            content.opacity(h ? 0 : 1).scaleEffect(x: 1, y: h ? 0.05 : 1)
                .onAppear { show(.easeOut(duration: 0.12)) }
        case .collage:
            content.opacity(h ? 0 : 1).offset(y: h ? -50 : 0).rotationEffect(.degrees(h ? 8 : 0))
                .onAppear { show(.spring(response: 0.55, dampingFraction: 0.62)) }
        }
    }

    private func show(_ a: Animation) {
        withAnimation(a.delay(delay)) { shown = true }
    }
}

/// How one slide replaces the next, per theme.
enum WrappedTransitions {
    static func forStyle(_ style: WrappedStyle, forward: Bool) -> AnyTransition {
        let lead: Edge = forward ? .trailing : .leading, trail: Edge = forward ? .leading : .trailing
        switch style {
        case .classic:
            return .asymmetric(insertion: .move(edge: lead).combined(with: .opacity).combined(with: .scale(scale: 0.96)),
                               removal: .move(edge: trail).combined(with: .opacity))
        case .terrain, .aurora, .lava:
            return .asymmetric(insertion: .opacity.combined(with: .scale(scale: 1.04)), removal: .opacity.combined(with: .scale(scale: 0.94)))
        case .riso, .arcade:
            return .opacity
        case .shapes, .collage:
            return .asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .move(edge: .top).combined(with: .opacity))
        case .drive:
            return .asymmetric(insertion: .scale(scale: 0.6).combined(with: .opacity), removal: .scale(scale: 1.5).combined(with: .opacity))
        case .poster:
            return .push(from: lead)
        case .vinyl:
            return .asymmetric(insertion: .modifier(active: Spin(angle: forward ? 25 : -25, o: 0), identity: Spin(angle: 0, o: 1)),
                               removal: .modifier(active: Spin(angle: forward ? -25 : 25, o: 0), identity: Spin(angle: 0, o: 1)))
        }
    }

    private struct Spin: ViewModifier {
        let angle: Double
        let o: Double
        func body(content: Content) -> some View {
            content.rotationEffect(.degrees(angle), anchor: UnitPoint(x: 1.4, y: -0.2)).opacity(o)
        }
    }
}

extension View {
    func appear(_ delay: Double) -> some View { modifier(Appear(delay: delay)) }
}

/// The small heading above each slide, in the theme's style.
struct Kicker: View {
    let text: String
    @Environment(\.wrapped) private var w

    var body: some View {
        let t = w.style.type
        let label = Text(text.uppercased())
            .font(WrappedFonts.font(t.kicker, size: t.kickerSize, weight: t.kickerWeight))
            .tracking(w.style == .arcade ? 0.5 : 1.6)
        switch w.style {
        case .collage:
            label.foregroundStyle(w.palette.bg)
                .padding(.horizontal, 9).padding(.vertical, 5)
                .background(w.palette.ink)
                .rotationEffect(.degrees(-2))
        case .drive:
            label.foregroundStyle(w.palette.a).shadow(color: w.palette.a, radius: 8)
        case .poster:
            VStack(alignment: .leading, spacing: 6) {
                Rectangle().frame(width: 40, height: 3)
                label
            }
        case .riso:
            label.foregroundStyle(w.palette.b)
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(w.palette.bg)
        case .arcade:
            label.foregroundStyle(w.palette.a)
        case .aurora:
            label.foregroundStyle(w.palette.a).shadow(color: w.palette.a.opacity(0.6), radius: 8)
        default:
            label.opacity(0.8)
        }
    }
}

/// Big display text in the theme's display font: misprinted ink for Riso, neon glow for Night Drive.
struct Big: View {
    let text: String
    var size: CGFloat = 44
    @Environment(\.wrapped) private var w

    var body: some View {
        let t = w.style.type
        let shown = t.uppercase ? text.uppercased() : text
        let base = Text(shown)
            .font(WrappedFonts.font(t.display, size: size * t.displayScale, weight: t.displayWeight))
            .tracking(t.tracking)
            .lineSpacing(w.style == .arcade ? 8 : 0)
            .lineLimit(w.style == .arcade ? 4 : 3)
            .minimumScaleFactor(0.5)
        switch w.style {
        case .riso:
            // Two inks, a little out of register, printed on a paper label so the dots behind don't get in the way.
            base.foregroundStyle(w.palette.a)
                .overlay(base.foregroundStyle(w.palette.b).offset(x: 2, y: 1.5).blendMode(.multiply).opacity(0.5))
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(w.palette.bg.opacity(0.92))
        case .drive:
            base.foregroundStyle(.white)
                .shadow(color: .black.opacity(0.55), radius: 6, y: 2)
                .shadow(color: w.palette.a, radius: 14)
        case .arcade:
            base.foregroundStyle(w.palette.a).shadow(color: w.palette.a.opacity(0.8), radius: 8)
        case .aurora:
            base.shadow(color: w.palette.a.opacity(0.55), radius: 18)
        case .lava:
            base.shadow(color: .black.opacity(0.35), radius: 10, y: 3)
        default:
            base
        }
    }
}

/// Big numbers, in the theme's display font.
private struct BigNumber: ViewModifier {
    let size: CGFloat
    @Environment(\.wrapped) private var w
    func body(content: Content) -> some View {
        let t = w.style.type
        content.font(WrappedFonts.font(t.display, size: size * t.displayScale, weight: t.displayWeight))
    }
}

extension View {
    func wDisplay(_ size: CGFloat) -> some View { modifier(BigNumber(size: size)) }
}

private struct IntroSlide: View {
    let data: WrappedData
    let range: StatsRange
    let choice: ThemeChoice
    let style: WrappedStyle
    let pick: (StatsRange) -> Void
    let openThemes: () -> Void
    @Environment(AppModel.self) private var app
    @Environment(\.wrapped) private var w

    private var themeLabel: String {
        switch choice {
        case .random: "Random · \(style.title)"
        case .shuffle: "Shuffle"
        case .fixed(let s): s.title
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer()
            Kicker(text: app.prefs.displayName.isEmpty ? "Hey you" : "Hey \(app.prefs.displayName)").appear(0.1)
            Big(text: "Let's look back at \(data.periodName).", size: 46).appear(0.25)
            Text("Tap to go on. Hold to pause.").wFont(.body).opacity(0.8).appear(0.45)
            Spacer()
            HStack(spacing: 6) {
                ForEach([StatsRange.week, .month, .year, .all]) { r in
                    Button { pick(r) } label: {
                        Text(r == .week ? "7 days" : (r == .month ? "30 days" : (r == .year ? "This year" : "All time")))
                            .wFont(.subheadline, weight: 700)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity).frame(height: 40)
                            .foregroundStyle(r == range ? w.palette.bg : w.palette.ink)
                            .background(r == range ? AnyShapeStyle(w.palette.ink) : AnyShapeStyle(w.palette.ink.opacity(0.16)), in: Capsule())
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .appear(0.6)
            Button(action: openThemes) {
                HStack(spacing: 10) {
                    Image(systemName: "paintpalette.fill")
                    Text("Theme").wFont(.subheadline, weight: 600).opacity(0.75)
                    Text(themeLabel).wFont(.subheadline, weight: 700).lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.up").font(.caption.weight(.bold))
                }
                .padding(.horizontal, 14).frame(height: 46)
                .background(w.palette.ink.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(PressStyle())
            .appear(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Every theme as a live preview, in a panel that slides up over the intro.
private struct ThemePanel: View {
    let choice: ThemeChoice
    let current: WrappedStyle
    let pick: (ThemeChoice) -> Void
    let close: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.45).ignoresSafeArea()
                .onTapGesture(perform: close)
            VStack(spacing: 14) {
                Capsule().fill(.white.opacity(0.35)).frame(width: 40, height: 5)
                HStack {
                    Text("Theme").font(.title2.weight(.bold))
                    Spacer()
                    Button("Done", action: close).font(.headline)
                }
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 14) {
                        tile(.random, title: "Random", blurb: "One theme, picked for you") {
                            special(icon: "dice.fill", colors: ["#F472B6", "#60A5FA", "#FACC15"])
                        }
                        tile(.shuffle, title: "Shuffle", blurb: "A new theme every slide") {
                            special(icon: "shuffle", colors: ["#34D399", "#A78BFA", "#FB923C"])
                        }
                        ForEach(WrappedStyle.allCases) { s in
                            tile(.fixed(s), title: s.title, blurb: s.blurb) {
                                WrappedStyleBackground(look: WrappedLook(style: s, palette: s.variations[0]), layout: 3, still: choice != .fixed(s))
                            }
                        }
                    }
                    .padding(.bottom, 12)
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, 18).padding(.top, 10)
            .frame(maxWidth: .infinity)
            .frame(height: UIScreen.main.bounds.height * 0.78)
            .background(Color(hex: "#141417"), in: UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous))
            .foregroundStyle(.white)
            .environment(\.colorScheme, .dark)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private func special(icon: String, colors: [String]) -> some View {
        ZStack {
            LinearGradient(colors: colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: icon).font(.system(size: 30, weight: .bold)).foregroundStyle(.white)
        }
    }

    private func tile<P: View>(_ c: ThemeChoice, title: String, blurb: String, @ViewBuilder preview: () -> P) -> some View {
        let selected = c == choice
        return Button {
            pick(c)
            close()
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                preview()
                    .frame(height: 118)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(selected ? Color.white : Color.white.opacity(0.12), lineWidth: selected ? 3 : 1)
                    }
                    .overlay(alignment: .topTrailing) {
                        if selected {
                            Image(systemName: "checkmark.circle.fill").font(.title3).foregroundStyle(.white, .black.opacity(0.5)).padding(8)
                        }
                    }
                Text(title).font(.headline).lineLimit(1)
                Text(blurb).font(.caption).foregroundStyle(.white.opacity(0.65)).lineLimit(2, reservesSpace: true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct MinutesSlide: View {
    let data: WrappedData
    @State private var value = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "You listened for").appear(0.1)
            Text("\(value)")
                .wDisplay(92)
                .contentTransition(.numericText(value: Double(value)))
                .minimumScaleFactor(0.4).lineLimit(1)
            Big(text: "minutes", size: 40).appear(0.2)
            Text("That's \(Fmt.listening(data.total)) over \(data.daysListened) day\(data.daysListened == 1 ? "" : "s"), across \(data.songCount) songs.")
                .wFont(.title3).appear(1.4)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            withAnimation(.easeOut(duration: 1.6).delay(0.3)) { value = Int(data.total / 60) }
        }
    }
}

private struct BiggestDaySlide: View {
    let data: WrappedData
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "Your biggest day").appear(0.1)
            if let b = data.biggest {
                Big(text: Fmt.day(b.day, weekday: true)).appear(0.25)
                Text("\(Int(b.seconds / 60)) minutes of music in one day.").wFont(.title2).appear(0.5)
                if let s = b.topSong {
                    HStack(spacing: 14) {
                        Artwork(url: s.artworkURL, local: Paths.songArtwork(s.songID), size: 64, seed: s.songID)
                        VStack(alignment: .leading) {
                            Text("On repeat that day").wFont(.caption, weight: 700).opacity(0.75)
                            Text(s.title).wFont(.headline)
                            Text(s.artist.name).opacity(0.8)
                        }
                    }
                    .appear(0.8)
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct QuizSlide: View {
    let data: WrappedData
    @Binding var answered: Bool
    @State private var options: [StatsStore.SongStat] = []
    @State private var picked: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer()
            Kicker(text: "Quick quiz").appear(0.1)
            Big(text: "Which song did you play the most?", size: 36).appear(0.2)
            ForEach(Array(options.enumerated()), id: \.element.id) { i, s in
                Button {
                    guard picked == nil else { return }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { picked = s.songID; answered = true }
                    AppModel.shared.haptic(s.songID == data.topSongs.first?.songID ? .success : .warning)
                } label: {
                    HStack(spacing: 12) {
                        Artwork(url: s.artworkURL, local: Paths.songArtwork(s.songID), size: 44, seed: s.songID)
                        VStack(alignment: .leading) {
                            Text(s.title).wFont(.headline).lineLimit(1)
                            Text(s.artist.name).wFont(.caption).opacity(0.8)
                        }
                        Spacer()
                        if let picked {
                            if s.songID == data.topSongs.first?.songID {
                                Image(systemName: "checkmark.circle.fill").font(.title2).transition(.scale)
                            } else if s.songID == picked {
                                Image(systemName: "xmark.circle.fill").font(.title2).transition(.scale)
                            }
                        }
                    }
                    .padding(10)
                    .background(.primary.opacity(background(s)), in: RoundedRectangle(cornerRadius: 14))
                    .scaleEffect(picked != nil && s.songID == data.topSongs.first?.songID ? 1.04 : 1)
                }
                .buttonStyle(PressStyle())
                .appear(0.35 + Double(i) * 0.1)
            }
            if let picked {
                Text(picked == data.topSongs.first?.songID ? "Right, it was this one." : "Not this one. The answer's next.")
                    .wFont(.headline).transition(.opacity)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            if options.isEmpty { options = Array(data.topSongs.prefix(4)).shuffled() }
        }
    }

    private func background(_ s: StatsStore.SongStat) -> Double {
        guard let picked else { return 0.18 }
        if s.songID == data.topSongs.first?.songID { return 0.45 }
        return s.songID == picked ? 0.08 : 0.12
    }
}

private struct TopArtistSlide: View {
    let data: WrappedData
    let receipt: (StatsStore.ArtistStat) -> Void
    @State private var spin = false
    @Environment(\.wrapped) private var w
    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Kicker(text: "Your top artist").appear(0.1)
            if let a = data.topArtists.first {
                if w.style != .vinyl {
                    a.artist.picture(210)
                        .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
                        .rotationEffect(.degrees(spin ? 0 : -8))
                        .scaleEffect(spin ? 1 : 0.6)
                        .onAppear { withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) { spin = true } }
                }
                Big(text: a.artist.name).multilineTextAlignment(.center).appear(0.5)
                Text("\(Fmt.listening(a.seconds)) together · \(Fmt.plural(a.plays, "play"))").wFont(.title3).appear(0.7)
                if data.total > 0 {
                    Text("That's \(max(1, Int(a.seconds / data.total * 100)))% of everything you played.").wFont(.body).opacity(0.85).appear(0.9)
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottomTrailing) {
            if let a = data.topArtists.first { ReceiptButton { receipt(a) }.appear(1.1) }
        }
    }
}

/// The little receipt icon in the corner: opens a Listening Receipt.
struct ReceiptButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "scroll")
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 46, height: 46)
                .background(.quaternary, in: Circle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Listening receipt")
    }
}

private struct TopSongsSlide: View {
    let data: WrappedData
    let receipt: (StatsStore.SongStat) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Spacer()
            Kicker(text: "Your top songs").appear(0.1)
            Text("Tap a song for its receipt").wFont(.caption, weight: 600).opacity(0.65).appear(0.15)
            ForEach(Array(data.topSongs.prefix(5).enumerated()), id: \.element.id) { i, s in
                Button { receipt(s) } label: {
                HStack(spacing: 12) {
                    Text("\(i + 1)").wDisplay(i == 0 ? 40 : 28).frame(width: 40)
                    Artwork(url: s.artworkURL, local: Paths.songArtwork(s.songID), size: i == 0 ? 72 : 52, seed: s.songID)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(s.title).wFont(i == 0 ? .title3 : .headline, weight: i == 0 ? 800 : nil).lineLimit(1)
                        Text("\(s.artist.name) · \(Fmt.plural(s.plays, "play"))").wFont(.caption).opacity(0.8).lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .appear(0.25 + Double(4 - i) * 0.25)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct GenresSlide: View {
    let data: WrappedData
    let playing: String?
    let play: (String) -> Void
    @State private var grow = false
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer()
            Kicker(text: "Your sound").appear(0.1)
            if let g = data.genres.first { Big(text: g.name).appear(0.2) }
            Text("Tap one to hear it").wFont(.caption, weight: 600).opacity(0.65).appear(0.25)
            ForEach(Array(data.genres.enumerated()), id: \.offset) { i, g in
                Button { play(g.name) } label: {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Image(systemName: playing == g.name ? "speaker.wave.2.fill" : "play.circle.fill")
                            .symbolEffect(.variableColor.iterative, isActive: playing == g.name)
                        Text(g.name).wFont(.headline)
                        Spacer()
                        Text("\(Int(g.share * 100))%").wFont(.headline).monospacedDigit()
                    }
                    GeometryReader { geo in
                        Capsule().fill(.quaternary)
                            .overlay(alignment: .leading) {
                                Capsule().fill(.primary).frame(width: grow ? geo.size.width * g.share : 0)
                            }
                    }
                    .frame(height: 10)
                }
                .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .appear(0.3 + Double(i) * 0.12)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { withAnimation(.spring(response: 1.1, dampingFraction: 0.8).delay(0.5)) { grow = true } }
    }
}

private struct DiscoveriesSlide: View {
    let data: WrappedData
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer()
            Kicker(text: "New discoveries").appear(0.1)
            Big(text: "You found \(data.discoveries.count == 5 ? "lots of" : "\(data.discoveries.count)") new artist\(data.discoveries.count == 1 ? "" : "s")", size: 36).appear(0.2)
            ForEach(Array(data.discoveries.enumerated()), id: \.element.id) { i, a in
                HStack(spacing: 12) {
                    a.artist.picture(52)
                    VStack(alignment: .leading) {
                        Text(a.artist.name).wFont(.headline)
                        Text(Fmt.listening(a.seconds)).wFont(.caption).opacity(0.8)
                    }
                }
                .appear(0.4 + Double(i) * 0.12)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ClockSlide: View {
    let data: WrappedData
    let ink: Color
    @State private var grow = false

    private var peakLabel: String {
        let h = data.peakHour
        switch h {
        case 5..<12: return "mornings"
        case 12..<17: return "afternoons"
        case 17..<22: return "evenings"
        default: return "late nights"
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Kicker(text: "Your listening clock").appear(0.1)
            ZStack {
                let maxV = max(data.hourly.max() ?? 1, 1)
                ForEach(0..<24, id: \.self) { h in
                    let v = data.hourly[h] / maxV
                    Capsule()
                        .fill(ink.opacity(h == data.peakHour ? 1 : 0.55))
                        .frame(width: 8, height: grow ? 10 + 80 * v : 6)
                        .offset(y: -60 - (grow ? 40 * v : 3))
                        .rotationEffect(.degrees(Double(h) / 24 * 360))
                }
                VStack {
                    Text(String(format: "%02d:00", data.peakHour)).wDisplay(30)
                    Text("peak hour").wFont(.caption, weight: 700).opacity(0.75)
                }
            }
            .frame(width: 300, height: 300)
            Big(text: "Mostly \(peakLabel).", size: 32).multilineTextAlignment(.center).appear(0.8)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .onAppear { withAnimation(.spring(response: 1.2, dampingFraction: 0.7).delay(0.3)) { grow = true } }
    }
}

private struct TimeMachineSlide: View {
    let data: WrappedData
    @State private var year = 2026
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "Time machine").appear(0.1)
            Text("Your music's average year").wFont(.title3).appear(0.2)
            Text(String(year))
                .wDisplay(96)
                .contentTransition(.numericText(value: Double(year)))
            if let o = data.oldest, let y = o.releaseYear {
                Text("Oldest favorite: \(o.title) by \(o.artist.name), from \(String(y)).").wFont(.headline).appear(1.4)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            year = Calendar.current.component(.year, from: .now)
            withAnimation(.easeInOut(duration: 1.4).delay(0.3)) { year = data.averageYear ?? year }
        }
    }
}

private struct StreakSlide: View {
    let data: WrappedData
    @State private var lit = 0
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "Longest streak").appear(0.1)
            Big(text: "\(Fmt.plural(data.streak.days, "day")) in a row", size: 48).appear(0.2)
            if let s = data.streak.start {
                Text("From \(Fmt.day(s)), music every single day.").wFont(.title3).appear(0.4)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(22), spacing: 6), count: 10), alignment: .leading, spacing: 6) {
                ForEach(0..<min(data.streak.days, 60), id: \.self) { i in
                    RoundedRectangle(cornerRadius: 5).fill(.primary.opacity(i < lit ? 0.95 : 0.18)).frame(width: 22, height: 22)
                }
            }
            .padding(.top, 8)
            if data.streak.days > 60 {
                Text("+ \(Fmt.plural(data.streak.days - 60, "more day"))").wFont(.headline).opacity(lit >= 60 ? 0.85 : 0)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task {
            for i in 1...max(1, min(data.streak.days, 60)) {
                try? await Task.sleep(for: .milliseconds(40))
                withAnimation(.easeOut(duration: 0.2)) { lit = i }
            }
        }
    }
}

private struct SummarySlide: View {
    let data: WrappedData
    let share: () -> Void
    @Environment(\.wrapped) private var w
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "That was \(data.periodName)").appear(0.1)
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Top artists").wFont(.caption, weight: 800).opacity(0.75)
                    ForEach(Array(data.topArtists.prefix(5).enumerated()), id: \.offset) { i, a in
                        Text("\(i + 1) \(a.artist.name)").wFont(.subheadline, weight: 700).lineLimit(1)
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Top songs").wFont(.caption, weight: 800).opacity(0.75)
                    ForEach(Array(data.topSongs.prefix(5).enumerated()), id: \.offset) { i, s in
                        Text("\(i + 1) \(s.title)").wFont(.subheadline, weight: 700).lineLimit(1)
                    }
                }
            }
            .appear(0.25)
            HStack(spacing: 24) {
                VStack(alignment: .leading) { Text("Minutes").wFont(.caption, weight: 800).opacity(0.75); Text("\(Int(data.total / 60))").wDisplay(28) }
                if let g = data.genres.first {
                    VStack(alignment: .leading) { Text("Top genre").wFont(.caption, weight: 800).opacity(0.75); Text(g.name).wDisplay(22).lineLimit(1) }
                }
            }
            .appear(0.45)
            Spacer()
            Button(action: share) {
                Label("Share your Wrapped", systemImage: "square.and.arrow.up")
                    .wFont(.headline).frame(maxWidth: .infinity).frame(height: 54)
                    .background(w.palette.ink, in: Capsule()).foregroundStyle(w.palette.bg)
            }
            .buttonStyle(PressStyle())
            .appear(0.65)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


// MARK: - Newer slides

/// One song with a little story about it (Obsessed, Ride or die, The comeback, Skipped).
private struct FactSlide: View {
    let kicker: String
    let fact: StatsStore.SongFact?
    let big: (StatsStore.SongFact) -> String
    let line: (StatsStore.SongFact) -> String
    @Environment(\.wrapped) private var w

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: kicker).appear(0.1)
            if let f = fact {
                if w.style != .vinyl {
                    Artwork(url: f.artworkURL, local: Paths.songArtwork(f.songID), size: 200, seed: f.songID)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
                        .rotationEffect(.degrees(-3))
                        .appear(0.3)
                }
                Big(text: big(f), size: 40).appear(0.5)
                Text(line(f)).wFont(.title3).appear(0.8)
            }
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Your #1 song's rank over the period: a smooth line with a soft fill, its best moment marked,
/// and a caption that says what the line actually did.
private struct JourneySlide: View {
    let data: WrappedData
    @State private var drawn: CGFloat = 0
    @Environment(\.wrapped) private var wl

    /// What happened, in one sentence, from the real ranks.
    static func caption(_ ranks: [Int]) -> String {
        guard let start = ranks.first, let end = ranks.last, let best = ranks.min(), let worst = ranks.max() else { return "" }
        if worst == 1 { return "It was #1 the whole way." }
        if start == 1 && end == 1 { return "It slipped to #\(worst), then fought its way back to #1." }
        if start == 1 { return "It started on top, dipped to #\(worst), and finished at #\(end)." }
        if end == 1 && best == 1 { return "It started at #\(start) and climbed all the way to the top." }
        if best == 1 { return "It climbed from #\(start) to #1, then settled at #\(end)." }
        return "It peaked at #\(best), and still came out on top overall."
    }

    var body: some View {
        let points = data.journey.compactMap { p in p.rank.map { (date: p.date, rank: $0) } }
        let worst = max(points.map(\.rank).max() ?? 5, 5)
        VStack(alignment: .leading, spacing: 14) {
            Spacer()
            Kicker(text: "Your #1's journey").appear(0.1)
            Big(text: data.topSongs.first?.title ?? "", size: 38).lineLimit(2).minimumScaleFactor(0.6).appear(0.3)
            Text(Self.caption(points.map(\.rank))).wFont(.title3).appear(0.5)
            GeometryReader { g in
                let left: CGFloat = 40, right: CGFloat = 16, top: CGFloat = 14, bottom: CGFloat = 14
                let w = max(1, g.size.width - left - right), h = max(1, g.size.height - top - bottom)
                let y: (Int) -> CGFloat = { r in top + h * CGFloat(r - 1) / CGFloat(worst - 1) }
                let pts: [CGPoint] = points.enumerated().map { i, p in
                    CGPoint(x: left + (points.count > 1 ? w * CGFloat(i) / CGFloat(points.count - 1) : w / 2), y: y(p.rank))
                }
                let line = Self.smooth(pts)
                let peak = points.indices.min { points[$0].rank < points[$1].rank }
                ZStack(alignment: .topLeading) {
                    // Guide lines for #1 and the lowest rank.
                    ForEach([1, worst], id: \.self) { r in
                        Path { p in p.move(to: CGPoint(x: left, y: y(r))); p.addLine(to: CGPoint(x: left + w, y: y(r))) }
                            .stroke(style: StrokeStyle(lineWidth: 1, dash: [3, 5])).opacity(0.3)
                        Text("#\(r)").wFont(.caption, weight: 800).opacity(0.7)
                            .position(x: 16, y: y(r))
                    }
                    // Soft fill under the line.
                    if let f = pts.first, let l = pts.last {
                        Path { p in
                            p.addPath(line)
                            p.addLine(to: CGPoint(x: l.x, y: top + h))
                            p.addLine(to: CGPoint(x: f.x, y: top + h))
                            p.closeSubpath()
                        }
                            .fill(LinearGradient(colors: [wl.palette.ink.opacity(0.35), wl.palette.ink.opacity(0)], startPoint: .top, endPoint: .bottom))
                            .opacity(drawn >= 1 ? 1 : 0)
                    }
                    line.trim(from: 0, to: drawn)
                        .stroke(style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    if drawn >= 1 {
                        if let pk = peak, pk != pts.count - 1 {
                            Circle().frame(width: 10, height: 10).position(pts[pk]).transition(.scale)
                        }
                        if let last = pts.last {
                            Circle().fill(wl.palette.ink).frame(width: 16, height: 16)
                                .overlay(Circle().stroke(wl.palette.ink.opacity(0.4), lineWidth: 6).scaleEffect(1.6))
                                .position(last).transition(.scale)
                        }
                    }
                }
                .animation(.easeOut(duration: 0.5), value: drawn)
            }
            .frame(height: 210)
            .appear(0.6)
            if let f = points.first, let l = points.last {
                HStack {
                    Text(Fmt.shortDate(f.date))
                    Spacer()
                    Text(Fmt.shortDate(l.date))
                }
                .wFont(.caption, weight: 700).opacity(0.7)
                .padding(.leading, 40).padding(.trailing, 16)
                .appear(0.7)
            }
            Spacer()
        }
        .onAppear { withAnimation(.easeInOut(duration: 2.6).delay(0.8)) { drawn = 1 } }
    }

    /// A smooth curve through the points (Catmull-Rom), so the line flows instead of zig-zagging.
    static func smooth(_ pts: [CGPoint]) -> Path {
        Path { p in
            guard let first = pts.first else { return }
            p.move(to: first)
            guard pts.count > 1 else { return }
            for i in 0..<(pts.count - 1) {
                let p0 = pts[max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[min(pts.count - 1, i + 2)]
                let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
                let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
                p.addCurve(to: p2, control1: c1, control2: c2)
            }
        }
    }
}

/// How this period compares with the one before.
private struct CompareSlide: View {
    let data: WrappedData

    var body: some View {
        let change = data.previousTotal > 0 ? (data.total - data.previousTotal) / data.previousTotal : 0
        let pct = Int((change * 100).rounded())
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "Compared with \(data.previousName)").appear(0.1)
            Big(text: pct >= 0 ? "+\(pct)%" : "\(pct)%", size: 72).appear(0.3)
            Text(pct >= 5 ? "More music than \(data.previousName)." : pct <= -5 ? "A bit less than \(data.previousName)." : "About the same as \(data.previousName).")
                .wFont(.title3).appear(0.5)
            VStack(alignment: .leading, spacing: 10) {
                row("Minutes", now: Int(data.total / 60), before: Int(data.previousTotal / 60))
                row("Plays", now: data.plays, before: data.previousPlays)
            }
            .padding(18)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 18))
            .appear(0.8)
            Spacer()
        }
    }

    private func row(_ label: String, now: Int, before: Int) -> some View {
        HStack {
            Text(label).wFont(.headline)
            Spacer()
            Text("\(before)").opacity(0.6)
            Image(systemName: "arrow.right").wFont(.caption, weight: 700).opacity(0.6)
            Text("\(now)").wFont(.title3, weight: 800)
        }
    }
}


/// Albums you played start to finish.
private struct FrontToBackSlide: View {
    let data: WrappedData

    var body: some View {
        let albums = Array(data.albumsDone.prefix(6))
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "Front to back").appear(0.1)
            Big(text: albums.count == 1 ? "1 album, every song" : "\(data.albumsDone.count) albums, every song", size: 40).appear(0.3)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(Array(albums.enumerated()), id: \.element.id) { i, a in
                    Artwork(url: a.coverURL, size: 100, seed: a.id)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
                        .appear(0.5 + Double(i) * 0.12)
                }
            }
            Text(albums.count == 1 ? "You played \(albums[0].title) all the way through." : "You played these all the way through, start to finish.")
                .wFont(.title3).appear(1.2)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


// MARK: - 2026 slides

/// The first song of the period.
private struct IntroTrackSlide: View {
    let data: WrappedData
    @State private var pulse = false
    @Environment(\.wrapped) private var w

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "Intro track").appear(0.1)
            if let t = data.introTrack {
                Text("\(Fmt.day(t.record.start)), \(t.record.start.formatted(date: .omitted, time: .shortened))")
                    .wFont(.subheadline, weight: 600).opacity(0.8).appear(0.2)
                HStack(spacing: 18) {
                    if w.style != .vinyl {
                        Artwork(url: t.record.artworkURL, local: Paths.songArtwork(t.record.songID), size: 118, seed: t.record.songID)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .shadow(color: .black.opacity(0.4), radius: 24, y: 14)
                            .scaleEffect(pulse ? 1.03 : 1)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Big(text: t.record.title, size: 40)
                        Text(t.record.artist.name).wFont(.title3).opacity(0.8)
                    }
                }
                .appear(0.35)
                Text("The first song you played \(data.periodName).")
                    .wFont(.title2).appear(0.7)
                if t.again > 0 {
                    Text("You came back to it \(Fmt.plural(t.again, "more time")).").wFont(.title3).opacity(0.7).appear(0.9)
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) { pulse = true } }
    }
}

/// Guess before the reveal: pick one, then the answer shows.
private struct GuessSlide: View {
    let kicker: String
    let question: String
    let options: [String]
    let correct: String
    let reveal: (Bool) -> String
    @Binding var answered: Bool
    @State private var picked: String?
    /// The order is fixed the first time the slide shows, so the buttons don't move around.
    @State private var shown: [String] = []
    @Environment(\.wrapped) private var w

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer()
            Kicker(text: kicker).appear(0.1)
            Big(text: question, size: 38).appear(0.2)
            VStack(spacing: 10) {
                ForEach(Array(shown.enumerated()), id: \.offset) { i, o in
                    Button {
                        guard picked == nil else { return }
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { picked = o; answered = true }
                        AppModel.shared.haptic(o == correct ? .success : .warning)
                    } label: {
                        HStack {
                            Text(o).wFont(.title3, weight: 800).lineLimit(1).minimumScaleFactor(0.7)
                            Spacer()
                            if picked != nil && o == correct { Image(systemName: "checkmark.circle.fill").font(.title2).transition(.scale) }
                            else if picked == o { Image(systemName: "xmark.circle.fill").font(.title2).transition(.scale) }
                        }
                        .padding(.horizontal, 18).frame(height: 58)
                        .background(fill(o), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .foregroundStyle(picked != nil && o == correct ? w.palette.bg : w.palette.ink)
                        .scaleEffect(picked != nil && o == correct ? 1.03 : 1)
                    }
                    .buttonStyle(PressStyle())
                    .appear(0.35 + Double(i) * 0.1)
                }
            }
            if let picked {
                Text(reveal(picked == correct)).wFont(.title3).transition(.opacity.combined(with: .move(edge: .bottom)))
            } else {
                Text("Tap one. The real answer comes next.").wFont(.subheadline).opacity(0.7).appear(0.7)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            if shown.isEmpty { shown = options }
            if answered && picked == nil { picked = correct }
        }
    }

    private func fill(_ o: String) -> AnyShapeStyle {
        guard let picked else { return AnyShapeStyle(.quaternary) }
        if o == correct { return AnyShapeStyle(w.palette.ink) }
        return o == picked ? AnyShapeStyle(.quinary) : AnyShapeStyle(.quaternary)
    }
}

/// How you listen, as a relationship status.
private struct SoundStatusSlide: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kicker(text: "Your sound status").appear(0.1)
            if let st = data.soundStatus {
                Big(text: st.kind.rawValue, size: 58).appear(0.25)
                Text(st.blurb).wFont(.title3).fixedSize(horizontal: false, vertical: true).appear(0.45)
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(st.reasons.enumerated()), id: \.offset) { i, r in
                        HStack(alignment: .firstTextBaseline, spacing: 14) {
                            Text(r.0).wDisplay(26).lineLimit(1).minimumScaleFactor(0.5).frame(width: 92, alignment: .leading)
                            Text(r.1).wFont(.subheadline).opacity(0.85).fixedSize(horizontal: false, vertical: true)
                        }
                        .appear(0.7 + Double(i) * 0.15)
                    }
                }
                .padding(.top, 6)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Where your music sounds like it's playing. The scene is drawn by the background.
private struct PlaceSlide: View {
    let data: WrappedData

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Spacer()
            Spacer()
            if let p = data.place {
                Text("YOUR LISTENING PLACE").font(.system(size: 13, weight: .heavy)).tracking(2).foregroundStyle(Color(hex: "#7DD3FC")).appear(0.3)
                Text(p.place.title).font(.system(size: 36, weight: .black)).lineLimit(3).minimumScaleFactor(0.6).appear(0.45)
                Text(p.place.line).font(.system(size: 17)).opacity(0.85).appear(0.6)
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(p.songs.enumerated()), id: \.element.id) { i, s in
                        HStack(spacing: 12) {
                            Artwork(url: s.artworkURL, local: Paths.songArtwork(s.songID), size: 44, seed: s.songID)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(s.title).font(.system(size: 16, weight: .bold)).lineLimit(1)
                                Text(s.artist.name).font(.system(size: 13)).opacity(0.7).lineLimit(1)
                            }
                        }
                        .appear(0.8 + Double(i) * 0.12)
                    }
                }
                .padding(.top, 6)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// All time: one row per year, its top artist, genre and hours.
private struct YearsSlide: View {
    let data: WrappedData
    @State private var grow = false
    @Environment(\.wrapped) private var w

    var body: some View {
        let rows = data.years
        let maxH = max(rows.map(\.hours).max() ?? 1, 0.01)
        VStack(alignment: .leading, spacing: 14) {
            Spacer()
            Kicker(text: "Time machine · All time").appear(0.1)
            Big(text: "\(rows.count) years, \(rows.count) soundtracks.", size: 40).appear(0.25)
            if let f = rows.first, let l = rows.last {
                Text(f.artist == l.artist ? "\(l.artist) has been there from \(String(f.year)) to now." : "From \(f.artist) to \(l.artist).")
                    .wFont(.title3).opacity(0.85).appear(0.4)
            }
            VStack(spacing: 14) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { i, r in
                    let isLast = i == rows.count - 1
                    HStack(alignment: .center, spacing: 14) {
                        Text(String(r.year)).wDisplay(17).frame(width: 52, alignment: .leading)
                            .foregroundStyle(isLast ? w.palette.a : w.palette.ink)
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(r.artist).wFont(.headline).lineLimit(1)
                                Spacer()
                                Text([r.genre, "\(Int(r.hours.rounded())) h"].compactMap { $0 }.joined(separator: " · ")).wFont(.caption).opacity(0.7).lineLimit(1)
                            }
                            GeometryReader { g in
                                Capsule().fill(.quaternary)
                                    .overlay(alignment: .leading) {
                                        Capsule().fill(isLast ? w.palette.a : w.palette.b).frame(width: grow ? g.size.width * r.hours / maxH : 0)
                                    }
                            }
                            .frame(height: 8)
                        }
                    }
                    .appear(0.5 + Double(i) * 0.12)
                }
            }
            .padding(.top, 8)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { withAnimation(.spring(response: 1.2, dampingFraction: 0.85).delay(0.7)) { grow = true } }
    }
}

/// A Listening Receipt: a slightly tilted paper receipt that slides up.
private struct ReceiptOverlay: View {
    let receipt: WrappedData.Receipt
    let close: () -> Void
    @State private var shown = false
    private let paper = Color(hex: "#FAFAF7")
    private let ink = Color(hex: "#1C1917")

    var body: some View {
        ZStack {
            Color.black.opacity(shown ? 0.45 : 0).ignoresSafeArea()
                .onTapGesture { close() }
            VStack(spacing: 12) {
                VStack(spacing: 2) {
                    Text("TUNES · RECEIPT").font(WrappedFonts.font(.jetBrainsMono, size: 13, weight: 800)).tracking(3)
                    Text(Date.now.formatted(date: .abbreviated, time: .shortened).uppercased()).font(mono(10.5)).opacity(0.6)
                }
                dashed
                VStack(alignment: .leading, spacing: 0) {
                    Text(receipt.title).font(WrappedFonts.font(.interTight, size: 24, weight: 900)).lineLimit(2)
                    Text(receipt.subtitle).font(mono(12)).opacity(0.65)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                dashed
                VStack(spacing: 4) {
                    ForEach(Array(receipt.rows.enumerated()), id: \.offset) { _, r in
                        HStack(alignment: .top) {
                            Text(r.0.uppercased())
                            Spacer(minLength: 12)
                            Text(r.1).fontWeight(.heavy).multilineTextAlignment(.trailing).lineLimit(2)
                        }
                        .font(mono(12))
                    }
                }
                dashed
                VStack(alignment: .leading, spacing: 6) {
                    Text(receipt.binsTitle).font(mono(10.5)).opacity(0.65)
                    let m = max(receipt.bins.map(\.1).max() ?? 1, 1)
                    HStack(alignment: .bottom, spacing: 3) {
                        ForEach(Array(receipt.bins.enumerated()), id: \.offset) { _, b in
                            VStack(spacing: 3) {
                                RoundedRectangle(cornerRadius: 1.5).fill(ink).frame(height: max(2, 60 * b.1 / m))
                                Text(b.0).font(mono(8.5)).lineLimit(1).fixedSize()
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 74, alignment: .bottom)
                }
                dashed
                HStack { Text("TOTAL"); Spacer(); Text(receipt.total) }.font(WrappedFonts.font(.jetBrainsMono, size: 15, weight: 800))
                HStack(spacing: 2) {
                    ForEach(0..<44, id: \.self) { i in Rectangle().fill(ink).frame(width: CGFloat(1 + (i * 7) % 3), height: 32) }
                }
                Text("THANK YOU FOR LISTENING").font(mono(10.5)).opacity(0.6)
            }
            .foregroundStyle(ink)
            .padding(.horizontal, 22).padding(.vertical, 24)
            .background(paper)
            .mask(ZigzagEdge())
            .shadow(color: .black.opacity(0.4), radius: 30, y: 16)
            .rotationEffect(.degrees(shown ? -2 : 4))
            .offset(y: shown ? 0 : 700)
            .padding(.horizontal, 30)
            .onTapGesture { close() }
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.78)) { shown = true } }
    }

    private func mono(_ size: CGFloat) -> Font { WrappedFonts.font(.jetBrainsMono, size: size, weight: 500) }
    private var dashed: some View {
        Line().stroke(style: StrokeStyle(lineWidth: 1.3, dash: [4, 3])).frame(height: 1).opacity(0.5)
    }

    private struct Line: Shape {
        func path(in r: CGRect) -> Path { Path { p in p.move(to: CGPoint(x: 0, y: r.midY)); p.addLine(to: CGPoint(x: r.width, y: r.midY)) } }
    }
}

/// A torn, zig-zag bottom edge for the receipt.
private struct ZigzagEdge: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: .zero)
        p.addLine(to: CGPoint(x: r.width, y: 0))
        p.addLine(to: CGPoint(x: r.width, y: r.height - 6))
        let teeth = Int(r.width / 12)
        for i in stride(from: teeth, through: 0, by: -1) {
            let x = r.width * CGFloat(i) / CGFloat(teeth)
            p.addLine(to: CGPoint(x: x, y: i % 2 == 0 ? r.height - 6 : r.height))
        }
        p.closeSubpath()
        return p
    }
}
