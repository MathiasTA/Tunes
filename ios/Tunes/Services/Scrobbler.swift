import CryptoKit
import Foundation

/// Sends what you listen to in Tunes to Last.fm and ListenBrainz ("scrobbling"): "now playing" when a song
/// starts, and a scrobble once you've heard half of it or 4 minutes. Scrobbles made offline wait in a queue.
/// Nothing is sent while Private listening is on.
@MainActor @Observable
final class Scrobbler {
    static let shared = Scrobbler()

    struct Item: Codable, Hashable {
        var artist: String
        var track: String
        var album: String?
        var start: Date
        var duration: Double
        var lastfm: Bool
        var listenBrainz: Bool
    }

    private(set) var queue: [Item] = Store.load([Item].self, "scrobbles.json") ?? []
    private(set) var lastSent: Date?
    private(set) var lastError: String?
    private var sending = false

    private var prefs: PrefsData { AppModel.shared.prefs.data }
    var lastfmReady: Bool { !prefs.lastfmKey.isEmpty && !prefs.lastfmSecret.isEmpty && !prefs.lastfmSession.isEmpty }
    var listenBrainzReady: Bool { !prefs.listenBrainzToken.isEmpty }
    private var lastfmActive: Bool { lastfmReady && prefs.lastfmOn }
    private var listenBrainzActive: Bool { listenBrainzReady && prefs.listenBrainzOn }

    // MARK: Hooks from the player

    func nowPlaying(_ s: Song) {
        guard !AppModel.shared.prefs.isPrivate, AppModel.shared.network.isOnline else { return }
        let lf = lastfmActive, lb = listenBrainzActive
        guard lf || lb else { return }
        Task {
            if lf {
                var p = ["method": "track.updateNowPlaying", "artist": s.artist.name, "track": s.title]
                if let a = s.album?.title { p["album"] = a }
                if s.duration > 0 { p["duration"] = String(Int(s.duration)) }
                _ = try? await lastfmCall(p)
            }
            if lb {
                _ = try? await lbSubmit(type: "playing_now", [lbListen(artist: s.artist.name, track: s.title, album: s.album?.title, start: nil, duration: s.duration)])
            }
        }
    }

    /// A play ended: scrobble it if you heard enough (Last.fm's rule: half the song or 4 minutes, songs over 30 s).
    func finished(_ s: Song, start: Date, listened: Double) {
        guard !AppModel.shared.prefs.isPrivate else { return }
        let lf = lastfmActive, lb = listenBrainzActive
        guard lf || lb else { return }
        let length = s.duration > 0 ? s.duration : 0
        guard length == 0 || length > 30 else { return }
        let needed = length > 0 ? min(length / 2, 240) : 120
        guard listened >= needed else { return }
        queue.append(Item(artist: s.artist.name, track: s.title, album: s.album?.title, start: start, duration: length, lastfm: lf, listenBrainz: lb))
        save()
        send()
    }

    // MARK: Sending

    func send() {
        guard !sending, !queue.isEmpty, AppModel.shared.network.isOnline, !AppModel.shared.prefs.data.offline else { return }
        sending = true
        Task {
            defer { sending = false }
            // Last.fm takes 50 at a time.
            let lfItems = queue.filter(\.lastfm)
            for chunk in stride(from: 0, to: lfItems.count, by: 50).map({ Array(lfItems[$0..<min($0 + 50, lfItems.count)]) }) {
                var p = ["method": "track.scrobble"]
                for (i, it) in chunk.enumerated() {
                    p["artist[\(i)]"] = it.artist
                    p["track[\(i)]"] = it.track
                    p["timestamp[\(i)]"] = String(Int(it.start.timeIntervalSince1970))
                    if let a = it.album { p["album[\(i)]"] = a }
                    if it.duration > 0 { p["duration[\(i)]"] = String(Int(it.duration)) }
                }
                do {
                    _ = try await lastfmCall(p)
                    mark(chunk, lastfm: true)
                    lastSent = .now
                    lastError = nil
                } catch {
                    lastError = "Last.fm: \(error.localizedDescription)"
                    break
                }
            }
            let lbItems = queue.filter(\.listenBrainz)
            if !lbItems.isEmpty {
                for chunk in stride(from: 0, to: lbItems.count, by: 500).map({ Array(lbItems[$0..<min($0 + 500, lbItems.count)]) }) {
                    do {
                        try await lbSubmit(type: chunk.count == 1 ? "single" : "import",
                                           chunk.map { lbListen(artist: $0.artist, track: $0.track, album: $0.album, start: $0.start, duration: $0.duration) })
                        mark(chunk, lastfm: false)
                        lastSent = .now
                        lastError = nil
                    } catch {
                        lastError = "ListenBrainz: \(error.localizedDescription)"
                        break
                    }
                }
            }
        }
    }

    private func mark(_ sent: [Item], lastfm: Bool) {
        let set = Set(sent)
        queue = queue.compactMap { it in
            guard set.contains(it) else { return it }
            var n = it
            if lastfm { n.lastfm = false } else { n.listenBrainz = false }
            return (n.lastfm || n.listenBrainz) ? n : nil
        }
        save()
    }

    private func save() { Store.save(queue, "scrobbles.json") }

    // MARK: Last.fm

    enum ScrobbleError: LocalizedError {
        case service(String)
        var errorDescription: String? { if case .service(let m) = self { return m }; return nil }
    }

    /// Signs in once with your Last.fm username and password; only the session it returns is kept.
    func lastfmSignIn(user: String, password: String) async throws {
        let json = try await lastfmCall(["method": "auth.getMobileSession", "username": user, "password": password], session: false)
        guard let session = (json["session"] as? [String: Any]), let key = session["key"] as? String else {
            throw ScrobbleError.service("Last.fm didn't return a session.")
        }
        AppModel.shared.prefs.data.lastfmSession = key
        AppModel.shared.prefs.data.lastfmUser = (session["name"] as? String) ?? user
    }

    func lastfmSignOut() {
        AppModel.shared.prefs.data.lastfmSession = ""
        AppModel.shared.prefs.data.lastfmUser = ""
    }

    @discardableResult
    private func lastfmCall(_ params: [String: String], session: Bool = true) async throws -> [String: Any] {
        var p = params
        p["api_key"] = prefs.lastfmKey
        if session { p["sk"] = prefs.lastfmSession }
        let sigBase = p.keys.sorted().map { $0 + p[$0]! }.joined() + prefs.lastfmSecret
        p["api_sig"] = Insecure.MD5.hash(data: Data(sigBase.utf8)).map { String(format: "%02x", $0) }.joined()
        p["format"] = "json"
        var req = URLRequest(url: URL(string: "https://ws.audioscrobbler.com/2.0/")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.httpBody = Self.form(p).data(using: .utf8)
        let (data, _) = try await URLSession.shared.data(for: req)
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        if let msg = json["message"] as? String, json["error"] != nil { throw ScrobbleError.service(msg) }
        return json
    }

    /// Plain ASCII letters, digits and -._~ stay as they are; everything else is percent-encoded (as UTF-8).
    static let unreserved = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")

    private static func form(_ p: [String: String]) -> String {
        let allowed = unreserved
        return p.map { "\($0.key.addingPercentEncoding(withAllowedCharacters: allowed)!)=\($0.value.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")" }
            .joined(separator: "&")
    }

    /// Your whole Last.fm history (for importing into your stats), newest first, page by page.
    func lastfmHistory(progress: @escaping (Int, Int) -> Void) async throws -> [HistoryPlay] {
        let user = prefs.lastfmUser, key = prefs.lastfmKey
        guard !user.isEmpty, !key.isEmpty else { throw ScrobbleError.service("Sign in to Last.fm first.") }
        var out: [HistoryPlay] = []
        var page = 1, pages = 1
        repeat {
            try Task.checkCancellation()
            let q = "method=user.getrecenttracks&user=\(user.addingPercentEncoding(withAllowedCharacters: Self.unreserved) ?? user)&api_key=\(key)&format=json&limit=200&page=\(page)"
            let (data, _) = try await URLSession.shared.data(from: URL(string: "https://ws.audioscrobbler.com/2.0/?\(q)")!)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { break }
            if let msg = json["message"] as? String { throw ScrobbleError.service(msg) }
            guard let rt = json["recenttracks"] as? [String: Any] else { break }
            if let attr = rt["@attr"] as? [String: Any], let tp = attr["totalPages"] as? String, let n = Int(tp) { pages = max(1, n) }
            let tracks = (rt["track"] as? [[String: Any]]) ?? []
            for t in tracks {
                guard let date = t["date"] as? [String: Any], let uts = date["uts"] as? String, let ts = Double(uts),
                      let name = t["name"] as? String, let artist = (t["artist"] as? [String: Any])?["#text"] as? String else { continue }
                out.append(HistoryPlay(title: name, artist: artist, start: Date(timeIntervalSince1970: ts), seconds: 0))
            }
            progress(page, pages)
            page += 1
            if page <= pages { try await Task.sleep(for: .milliseconds(220)) } // stay well under Last.fm's rate limit
        } while page <= pages
        return out
    }

    // MARK: ListenBrainz

    func listenBrainzConnect(token: String) async throws {
        var req = URLRequest(url: URL(string: "https://api.listenbrainz.org/1/validate-token")!)
        req.setValue("Token \(token)", forHTTPHeaderField: "Authorization")
        let (data, _) = try await URLSession.shared.data(for: req)
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        guard json["valid"] as? Bool == true, let name = json["user_name"] as? String else {
            throw ScrobbleError.service("That token wasn't accepted. Copy it again from your ListenBrainz settings.")
        }
        AppModel.shared.prefs.data.listenBrainzToken = token
        AppModel.shared.prefs.data.listenBrainzUser = name
    }

    func listenBrainzDisconnect() {
        AppModel.shared.prefs.data.listenBrainzToken = ""
        AppModel.shared.prefs.data.listenBrainzUser = ""
    }

    private func lbListen(artist: String, track: String, album: String?, start: Date?, duration: Double) -> [String: Any] {
        var meta: [String: Any] = ["artist_name": artist, "track_name": track]
        if let album { meta["release_name"] = album }
        var info: [String: Any] = ["submission_client": "Tunes", "media_player": "Tunes"]
        if duration > 0 { info["duration_ms"] = Int(duration * 1000) }
        meta["additional_info"] = info
        var l: [String: Any] = ["track_metadata": meta]
        if let start { l["listened_at"] = Int(start.timeIntervalSince1970) }
        return l
    }

    private func lbSubmit(type: String, _ listens: [[String: Any]]) async throws {
        var req = URLRequest(url: URL(string: "https://api.listenbrainz.org/1/submit-listens")!)
        req.httpMethod = "POST"
        req.setValue("Token \(prefs.listenBrainzToken)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["listen_type": type, "payload": listens])
        let (data, resp) = try await URLSession.shared.data(for: req)
        if let http = resp as? HTTPURLResponse, http.statusCode >= 400 {
            let msg = ((try? JSONSerialization.jsonObject(with: data)) as? [String: Any])?["error"] as? String
            throw ScrobbleError.service(msg ?? "Error \(http.statusCode)")
        }
    }

    /// Your whole ListenBrainz history, newest first.
    func listenBrainzHistory(progress: @escaping (Int, Int) -> Void) async throws -> [HistoryPlay] {
        let user = prefs.listenBrainzUser
        guard !user.isEmpty else { throw ScrobbleError.service("Connect ListenBrainz first.") }
        var out: [HistoryPlay] = []
        var maxTs: Int?
        var batch = 0
        while true {
            try Task.checkCancellation()
            var s = "https://api.listenbrainz.org/1/user/\(user.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? user)/listens?count=1000"
            if let maxTs { s += "&max_ts=\(maxTs)" }
            var req = URLRequest(url: URL(string: s)!)
            req.setValue("Token \(prefs.listenBrainzToken)", forHTTPHeaderField: "Authorization")
            let (data, _) = try await URLSession.shared.data(for: req)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let payload = json["payload"] as? [String: Any], let listens = payload["listens"] as? [[String: Any]], !listens.isEmpty else { break }
            for l in listens {
                guard let ts = l["listened_at"] as? Int, let meta = l["track_metadata"] as? [String: Any],
                      let artist = meta["artist_name"] as? String, let track = meta["track_name"] as? String else { continue }
                let ms = ((meta["additional_info"] as? [String: Any])?["duration_ms"] as? Int) ?? 0
                out.append(HistoryPlay(title: track, artist: artist, start: Date(timeIntervalSince1970: Double(ts)), seconds: Double(ms) / 1000))
            }
            batch += 1
            progress(batch, 0)
            let oldest = listens.compactMap { $0["listened_at"] as? Int }.min() ?? 0
            if oldest == 0 || oldest == maxTs { break }
            maxTs = oldest
        }
        return out
    }
}
