# Crossfade

A music player that crossfades tracks on its own. It first analyzes every track: where the music starts, when it starts to fade and where it really ends. So the next track never comes in over silence.

## Running it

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
- Beatmatching: matches the tempo, lines up beats and bars, and places the blend so the vocals of two tracks do not overlap.
- Key detection (Camelot). With Mind the key on, shuffle prefers a next track in a key that fits, and clashing keys get only a short blend.
- Exports a playlist to MP3 with a tracklist: as one file, or split into parts, for example one hour each. It is always split between tracks and every part is a mix of its own. The parts are saved to a folder you choose.

After the app is reopened, the tracks need access again, or you choose the music folder, because the browser does not remember the files by itself.

## Changes

The list of changes by version is in [CHANGELOG.md](CHANGELOG.md).

## Libraries

MP3 export uses [LAME](https://lame.sourceforge.io/) in the form of [lamejs](https://github.com/zhuker/lamejs) (file `lame.min.js`, LGPL-3.0 license, unmodified).

Made by **DejvoLD** © 2026
