<p align="center">
  <img src="docs/banner.svg" width="100%" alt="Tunes: your music, your stats, your Wrapped">
</p>

<p align="center">
  <a href="https://github.com/MathiasTA/Tunes/releases/latest"><img src="https://img.shields.io/github/v/release/MathiasTA/Tunes?label=latest&color=34D399&style=for-the-badge" alt="Latest version"></a>
  <img src="https://img.shields.io/badge/iPhone-iOS%2017%2B-1C1F22?style=for-the-badge&logo=apple&logoColor=white" alt="iOS 17 or newer">
  <img src="https://img.shields.io/badge/price-free-1C1F22?style=for-the-badge" alt="Free">
</p>

<p align="center">
  <a href="https://github.com/MathiasTA/Tunes/releases/latest"><b>Download</b></a> &nbsp;·&nbsp;
  <a href="INSTALL.md"><b>Install guide</b></a> &nbsp;·&nbsp;
  <a href="#features"><b>Features</b></a>
</p>

Tunes is a music player for iPhone. Search for any song, download it and play it offline. Every song is linked to its real artist and album, so your stats, charts and Wrapped are actually right.

There's no account, no ads and no Tunes server. Everything stays on your phone.

## Get it

Tunes isn't on the App Store. You install it with SideStore, a free app that installs apps using your own Apple Account.

1. **Set up SideStore.** You do this once. It takes about 30 minutes and needs a computer.
2. **Download `Tunes.ipa`** from the [latest release](https://github.com/MathiasTA/Tunes/releases/latest) on your iPhone.
3. **Open it in SideStore** and tap install.

The [install guide](INSTALL.md) walks through every step.

## Features

### Listen
- Search any song, artist or album, and preview it before you download
- Downloads play offline, with the real cover, artist and album
- Synced lyrics, music videos, queue, shuffle, repeat and a sleep timer
- Gapless playback, crossfade and beat-matched transitions
- 10-band equalizer, with separate settings for speaker, headphones and Bluetooth

### Discover
- Charts from around the world, new releases and trending songs
- Artist pages with top songs, the full discography, similar artists and upcoming shows
- Daily mixes and playlists that update themselves

### Your stats
- Top artists, songs and genres for any week, month, year or all time
- A listening calendar, a personal weekly top 20 and a rank race of your favorites
- Daily music games made from your own library, like Tunedle, Connections and Song Blitz
- Import your history from Spotify, Last.fm or ListenBrainz, and scrobble to Last.fm and ListenBrainz

### Wrapped
Your year (or week, or month) as a story, with your own songs playing along. Guess your top artist before it's revealed, open a receipt for any song, and pick a theme.

<p align="center">
  <img src="docs/wrapped-themes.svg" width="100%" alt="Wrapped themes: Classic, Terrain, Aurora, Shapes, Vinyl, Riso, Night Drive, Lava, Poster, Arcade and Collage">
</p>

### Make it yours
- Arrange your Home screen the way you like it
- Player styles, including a vinyl record you can scratch and a cassette with turning reels
- Over 40 app themes, some of which change with the weather, the seasons, the moon or your battery
- Your own playlist covers, 12 app icons, and badges to earn
- Automatic backups to iCloud Drive

## Where the music comes from

| What | From |
|---|---|
| Song, artist and album info, charts and covers | Deezer |
| Audio and music videos | YouTube |
| Lyrics | LRCLIB |
| Artist bios | Wikipedia |
| Upcoming shows | Ticketmaster (optional, add a free key in Settings → Connections) |

## Good to know

- Tunes is a personal project. It isn't on the App Store and comes with no guarantees.
- Downloads depend on YouTube. If YouTube changes something, downloads can stop until Tunes is updated.
- Brand-new songs can take a few days to show up in search. Until then, you can import them from YouTube.
- Apps installed with a free Apple Account need a refresh in SideStore every 7 days. Nothing is lost if you forget.

<details>
<summary><b>For developers</b></summary>
<br>

A SwiftUI app for iOS 17 and newer. The Xcode project is generated with XcodeGen, and GitHub Actions builds an unsigned `.ipa` and publishes it under Releases as version `1.<build number>`. You don't need a Mac: fork the repo, enable Actions and run **Build IPA**.

```
ios/project.yml            XcodeGen spec
ios/Tunes/App              App entry, root view, navigation
ios/Tunes/Core             Models, settings, storage, fonts
ios/Tunes/Services         Catalog, YouTube, lyrics, charts, imports, scrobbling
ios/Tunes/Stores           Library, playlists, stats, backups
ios/Tunes/Playback         Audio engine (gapless, crossfade, EQ) and player
ios/Tunes/UI               Every screen, including Wrapped and its themes
ios/Tunes/Resources        Bundled fonts (SIL Open Font License)
```
</details>
