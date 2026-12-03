import AVFoundation
import SwiftUI

/// Plays ~20 seconds of a YouTube video's audio while you pick which version of a song to download.
/// Your music pauses meanwhile and carries on afterwards. Nothing is downloaded or counted in stats.
@MainActor @Observable
final class VersionPreview {
    static let shared = VersionPreview()

    private(set) var playingID: String?
    private(set) var loadingID: String?
    /// Videos that couldn't be previewed (age restricted, blocked network…).
    private(set) var failed: Set<String> = []

    @ObservationIgnored private let player = AVPlayer()
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var resumeMusic = false

    func toggle(_ v: VideoCandidate, songLength: Double) {
        if playingID == v.id || loadingID == v.id { stop(); return }
        stop(resume: false)
        let app = AppModel.shared
        guard app.network.isOnline, !app.prefs.data.offline else { app.show("You're offline."); return }
        if app.network.onMobileData && !app.prefs.data.previewsOnCellular {
            app.show("Previews are off on mobile data (Settings › Mobile data).")
            return
        }
        if app.player.isPlaying { app.player.pause(); resumeMusic = true }
        app.player.stopPreview()
        loadingID = v.id
        let length = v.duration ?? (songLength > 0 ? songLength : 180)
        task = Task {
            do {
                let urls = try await YouTubeMedia.previewURLs(videoID: v.id, allowRemote: app.prefs.data.allowRemoteExtraction)
                guard !Task.isCancelled else { return }
                try? AVAudioSession.sharedInstance().setActive(true)
                var started = false
                for url in urls {
                    let item = AVPlayerItem(url: url)
                    player.replaceCurrentItem(with: item)
                    // Start about a third in, where the chorus usually is.
                    await player.seek(to: CMTime(seconds: length * 0.33, preferredTimescale: 600))
                    player.play()
                    // Wait for it to really play, or fail (YouTube sometimes refuses one kind of file).
                    for _ in 0..<40 {
                        if Task.isCancelled { return }
                        if item.status == .failed { break }
                        if item.status == .readyToPlay && player.timeControlStatus == .playing { started = true; break }
                        try? await Task.sleep(for: .milliseconds(200))
                    }
                    if started { break }
                }
                guard started else { throw YouTubeError.noAudio }
                loadingID = nil
                playingID = v.id
                try? await Task.sleep(for: .seconds(20))
                if !Task.isCancelled { stop() }
            } catch {
                if Task.isCancelled { return }
                failed.insert(v.id)
                stop()
            }
        }
    }

    func stop(resume: Bool = true) {
        task?.cancel()
        task = nil
        player.pause()
        player.replaceCurrentItem(with: nil)
        playingID = nil
        loadingID = nil
        if resume && resumeMusic { AppModel.shared.player.resume() }
        if resume { resumeMusic = false }
    }
}

/// The little play/stop button on a version row.
struct VersionPreviewButton: View {
    let video: VideoCandidate
    let songLength: Double
    @Environment(\.look) private var look
    private var preview: VersionPreview { .shared }

    var body: some View {
        let id = video.id
        Button { preview.toggle(video, songLength: songLength) } label: {
            SwiftUI.Group {
                if preview.loadingID == id {
                    ProgressView()
                } else if preview.failed.contains(id) {
                    Text("Can't preview").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                        .fixedSize()
                } else {
                    Image(systemName: preview.playingID == id ? "stop.circle.fill" : "play.circle.fill")
                        .font(.title2).foregroundStyle(look.accent)
                }
            }
            .frame(minWidth: 34, minHeight: 34)
        }
        .buttonStyle(.borderless)
        .disabled(preview.failed.contains(id))
        .accessibilityLabel(preview.playingID == id ? "Stop preview" : "Preview")
    }
}
