# 🎵 Tunes

**A music app for iPhone that's yours.** Search any song or artist, download music to play offline, and every song stays linked to the real artist and album. So your stats, top artists and Wrapped are actually accurate.

### 👉 [How to install Tunes (step-by-step guide)](INSTALL.md)

### 📲 [Download the latest version](https://github.com/MathiasTA/Tunes/releases/latest)

Free. No account. No ads. Everything stays on your phone.

---

## Features

**Your music, properly linked**
- Search any song, artist or album and preview it before downloading
- Downloads play offline and keep the real cover, artist and album
- Every play counts for the right artist, even songs you import yourself from YouTube or your own files

**Discover**
- Charts from around the world, trending songs and new releases
- Artist pages with popular songs, full discography, similar artists, upcoming shows and a bio
- Daily mixes and other auto playlists that update themselves, like new releases from your artists, most played, forgotten favorites and similar artists

**Playlists**
- Make your own, with your own cover photos
- Import playlists from Spotify. Songs are matched to the real versions.
- Export playlists to share them

**Listening**
- Synced lyrics
- Music videos
- Queue, shuffle, repeat and sleep timer
- AirPods, Bluetooth and AirPlay
- 10-band equalizer, with separate sound for your phone speaker, headphones and speakers
- Volume leveling, true gapless playback, crossfade and beat-matched smart transitions

**Stats & Wrapped**
- Your top artists, songs, genres and listening time, for any period
- A listening calendar showing every day you played music
- Your charts: a personal weekly top 20 and a rank race of your favorite songs
- Weekly and monthly recaps, song of the day, and "on this day" memories
- Daily music games built from your own library, like Tunedle, Connections, Earworm, Song Blitz, Lyric Line and Song Detective, with lifelines, streaks and badges
- An animated Wrapped in 15 themes, with music playing along, guess-first quizzes, listening receipts, your sound status and listening place
- A shareable Wrapped card you can design yourself
- Import your Spotify, Last.fm or ListenBrainz history, so your stats go back years
- Scrobble to Last.fm and ListenBrainz

**Make it yours**
- A Home screen you arrange yourself: pick which sections show, in what order, and how each one looks
- Player styles, including a vinyl record you can spin back by hand, a cassette with turning reels, and a lyrics-first player
- Progress bar and mini player styles, fonts, and any accent color
- Over 40 themes, including animated ones and alive themes that change by themselves: with the song that's playing, the sky, the weather outside, the seasons and holidays, the music's energy, tonight's moon, your battery and your listening streak
- Playlist covers: your own photo, album collages, gradients or emoji
- 12 app icons
- Badges to earn in bronze, silver and gold, which you can show off on your Home screen and which unlock special medal themes
- A dice button on Home that plays a random song from your library, favorites, an artist or a playlist
- Private listening, offline mode and automatic backups to iCloud Drive

## Where the music comes from

| What | From |
|---|---|
| Song, artist and album info, charts and covers | Deezer |
| Audio and music videos | YouTube |
| Lyrics | LRCLIB |
| Artist bios | Wikipedia |
| Upcoming shows | Ticketmaster (optional, needs a free key you add in Settings → Connections) |

There's no Tunes server. Everything runs on your iPhone.

## Good to know

- Tunes is a personal project, not in the App Store, and it comes with no guarantees.
- Downloads depend on YouTube. If YouTube changes something, downloads can stop working until Tunes is updated.
- Brand-new songs sometimes reach Spotify a few days before they're in Tunes' catalog. Until then, you can import them from YouTube.
- Music videos play in standard quality.
- Google Home and Nest speakers work over Bluetooth after pairing them in the Google Home app.

---

<details>
<summary>For developers</summary>

SwiftUI app for iOS 17+. The Xcode project is generated with XcodeGen, and GitHub Actions builds an unsigned `.ipa` on every push to `main`, published under Releases as version `1.<build number>`.

```
ios/project.yml            XcodeGen spec
ios/Tunes/App              App entry, root view, navigation
ios/Tunes/Core             Models, settings, storage, network status
ios/Tunes/Services         Catalog, YouTube, lyrics, charts, imports, audio analysis
ios/Tunes/Stores           Library, playlists, stats, backups
ios/Tunes/Playback         Audio engine (gapless, crossfade, EQ) and player
ios/Tunes/UI               Every screen
ios/Tunes/Assets.xcassets  App icons and colors
```
</details>
