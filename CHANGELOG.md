# Changelog

## 2.5.0 – 2026-12-26

### Changed
- Crossfade for Mac no longer needs Chrome, Edge or Brave. It is an app of its own, built on the web engine in macOS, and only its own icon is in the Dock.
- The Mac app remembers where the music is, so tracks do not need access again after it is reopened.
- The library of the Mac app is stored in a new place. Playlists made in 2.4.0 are not carried over.

### Added
- Media keys and Now Playing on the Mac.

## 2.4.0 – 2026-12-26

### Added
- Crossfade for Mac: an app with its own icon that opens the player in a window of Chrome, Edge or Brave. Clicking it again brings the open window to the front.
- The Mac app has its own browser profile and turns on folder access in it, which Brave has off by default.
- `mac/build.sh` builds the app for Apple silicon and Intel.

## 2.3.1 – 2026-12-15

### Fixed
- Some blends were off by half a beat. In parts of many house tracks the bass plays between the kicks, and the beat measured around a blend could lock onto it. The analysis now finds where the beat is in most of the track, and every measurement at a blend is held to that. Tested on 61 blends of 30 tracks from different genres: 77 % of the 4-bar stretches within 20 ms, against 68 % before. The library is analyzed again once.
- The beat is first measured right around the blend, and further away only if it is not clear there.

## 2.3.0 – 2026-12-15

### Changed
- After a beatmatched blend the incoming track slides back to its own tempo over 32 beats, instead of keeping the matched tempo to its end.
- Beatmatching is used only for tracks with a steady beat (a clear, even kick in at least a quarter of the track). Other tracks, such as old recordings played live, get a plain crossfade of the length set by the Crossfade slider. The library is analyzed again once.
- The track list shows the key also for tracks without a steady beat.

### Fixed
- Two tracks without a steady beat were "beatmatched" anyway, sped up and blended in 2 seconds, and sounded far off.

## 2.2.2 – 2026-12-15

### Changed
- The browser no longer offers to translate the app or translates it on its own.

## 2.2.1 – 2026-12-15

### Fixed
- Beats of two tracks still clashed at many blends, off by up to 150 ms. The beat grid from the analysis is one tempo for the whole track and drifts from the real beat towards the end, where a blend happens. Before each blend the app now measures where the kicks of both tracks really fall around the blend and lines them up from that. On the tested tracks the kicks of both tracks lie within 10 ms of each other.
- The time-stretch keeps kicks tighter: a stretched track is never more than 6 ms off its own beat.

## 2.2.0 – 2026-12-15

### Added
- At the top, the app shows how many tracks are analyzed, for example "Analyzing tracks: 37 of 201". Tracks are beatmatched once both are analyzed. The whole library is analyzed in the background, not just what is open.
- Shuffle picks the next track among the next few by a similar mood (loudness, bass, vocals, brightness, major or minor), a tempo that can be beatmatched and, with Mind the key on, a key that fits.

### Changed
- With Beatmatch on, the Crossfade length is not used. The length of each blend is worked out for the two tracks, from 2 to 32 bars: as long as the outro and intro allow without two vocals at once.
- A beatmatched track keeps the matched tempo until its end, so nothing speeds up or slows down outside a blend. The pitch stays the same. A track whose tempo is more than 8 % away plays at its own tempo.

### Fixed
- Beatmatching was off by tens of milliseconds, so the kicks of two tracks "flammed". The browser's player starts MP3s only on whole MP3 frames and reports a different position than it plays. Tracks now play decoded, through Web Audio, and start exactly on the planned sample.
- The incoming track is lined up by comparing the rhythm of both tracks band by band (kick with kick, claps with claps, hi-hats with hi-hats), not only by the beat grid from the analysis.

## 2.1.0 – 2026-12-15

### Added
- Beatmatching. The player detects the tempo, beats and bars of every track. During a transition it brings the next track to the tempo of the one playing, starts it on a bar exactly on a bar of the one playing, and blends over whole bars. After the blend the tempo slides back to the track's own over 16 bars. The pitch stays the same.
- Vocals do not overlap. For every bar the player estimates how much is going on in the vocal range. It moves the blend to bars where at most one of the two tracks has vocals, for example the drum intro of an extended mix over the outro of the previous track.
- Key detection, shown in the Camelot notation, for example 8A.
- Two new switches: Beatmatch, and Mind the key. With Mind the key on, shuffle picks a next track in a key that fits, and two clashing keys get only a one-bar blend. With it off, keys are ignored.
- Each track in the list shows its tempo and key. The line with the next track shows whether it will be beatmatched and how much its tempo changes.
- The MP3 export mixes with beatmatching too.

### Changed
- Tracks analyzed by an older version are analyzed again, so they get their tempo and key.

## 2.0.0 – 2026-12-15

### Changed
- The app is now called Crossfade and is fully in English: all texts, buttons, hints, the README and this changelog.
- Exported parts and tracklists are named "part" instead of "časť".
- The desktop shortcut and icon carry the new name.

Playlists, history and settings saved under the old name stay.

## 1.2.2 – 2026-12-14

### Fixed
- File names with broken accents, such as "S╠îtedry╠ü vec╠îer", are shown correctly as "Štedrý večer". A program that reads the encoding wrong while unpacking a ZIP archive breaks them like this. The files on disk stay unchanged.

## 1.2.1 – 2026-12-14

### Fixed
- Tracklists are saved as UTF-8 with a BOM and Windows line endings, so accented letters show correctly in Notepad, the browser and other programs.

### Added
- Exported MP3s carry a tag with the mix name, part number and album, accents included. Players and Windows show what the file is instead of an empty title.

## 1.2.0 – 2026-12-14

### Added
- The exported mix can be split into several files by length, for example one-hour mixes. It is always split between tracks, so no track is cut off. Every part is a mix of its own: its last track plays to the end and the next part starts with a new track.
- Every part has its own tracklist with times from the start of that part.
- The parts are saved straight to a folder you choose.
- Before exporting, the app shows an estimate of the mix length and the number of parts.

## 1.1.0 – 2026-12-14

### Changed
- MP3 export is about 8 times faster. Encoding runs on several processor cores at once, and the next track loads while the previous one is mixed. An hour-long mix takes about a minute.
- Export does not slow down when the app window is in the background or minimized.

## 1.0.1 – 2026-12-14

### Fixed
- Export no longer fails when a track has been moved, renamed or removed from the disk in the meantime. The player tries to load it again, and if that fails, it skips the track and finishes the mix. The finished mix says how many tracks were skipped.

## 1.0.0 – 2026-12-13

### Added
- Automatic crossfading. The player finds where the music really starts and where it starts to fade, so it skips silence at the start and long fade-outs at the end. Quiet passages in the middle of a track do not trigger the crossfade.
- Loudness evened out between tracks.
- Bass swap during the crossfade.
- A queue that moves along. What is playing now is always on top, with what comes next below it.
- Playlists with adding files and whole folders, and reordering tracks.
- Play history split by day.
- Search in every list.
- Export of a playlist mix to one MP3 (320 kbps) with a tracklist.
- Logo, icon and the author's signature at the bottom.
