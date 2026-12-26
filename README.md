# Crossfade

A music player that crossfades tracks on its own. It first analyzes every track: where the music starts, when it starts to fade and where it really ends. So the next track never comes in over silence.

![Crossfade playing a track, with the next one planned as a beatmatched blend](docs/screenshots/now-playing.png)

## Running it

### Mac

Download `Crossfade-<version>-mac.zip` from [Releases](https://github.com/davidbabjarcik/crossfade/releases), unzip it and move Crossfade to Applications. It needs macOS 13 or later and no browser: the player runs on the web engine built into macOS.

The app is not signed with an Apple certificate, so macOS blocks it the first time. Try to open it once, then go to System Settings > Privacy & Security and choose Open Anyway.

The Mac app remembers where your music is, so the tracks are ready after it is reopened. The media keys work too. When you add music from Documents, Downloads or another drive, macOS asks once whether Crossfade may read it, and may ask again after an update.

To build the app yourself, install the Xcode command line tools and run `mac/build.sh`. The result is in `dist`.

### Windows and other systems

Open `index.html` in Chrome or Edge. To run it as a window of its own:

```
chrome.exe --app="file:///<path to the folder>/index.html"
```

## Features

- Queue: the track that is playing is always on top, with the ones coming up below it.
- Playlists, saved in the browser.
- Play history with date and time.
- Skips silence at the start and long fade-outs at the end of a track.
- Bass swap during the crossfade.
- Evens out loudness between tracks.
- Beatmatching: matches the tempo (pitch stays the same), before each blend measures where the kicks of both tracks really fall and lines them up, and places the blend so the vocals of two tracks do not overlap. The blend length is worked out for each pair, from 2 to 32 bars; after the blend the track slides back to its own tempo. Only tracks with a steady beat are beatmatched; the Crossfade slider is used for the others.
- Key detection (Camelot). With Mind the key on, clashing keys get only a short blend.
- Shuffle picks the next track by a similar mood, a tempo that can be beatmatched and a key that fits.
- The top of the app shows how many tracks are analyzed so far.
- Exports a playlist to MP3 with a tracklist: as one file, or split into parts, for example one hour each. It is always split between tracks and every part is a mix of its own. The parts are saved to a folder you choose.

![A playlist with tempo and key of every track](docs/screenshots/playlist.png)

![Export options for a playlist](docs/screenshots/export.png)

In a browser, the tracks need access again after the app is reopened, or you choose the music folder, because the browser does not remember the files by itself.

## Changes

The list of changes by version is in [CHANGELOG.md](CHANGELOG.md).

## Libraries

MP3 export uses [LAME](https://lame.sourceforge.io/) in the form of [lamejs](https://github.com/zhuker/lamejs) (file `lame.min.js`, LGPL-3.0 license, unmodified).

Made by **DejvoLD** © 2026
