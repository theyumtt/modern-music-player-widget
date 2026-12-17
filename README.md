# Minimal Music Player (KDE Plasma 6)

Minimalist MPRIS2 media player widget for KDE Plasma 6 with panel and desktop views.

<p>
  <img width="500" height="200" alt="Panel view 1" src="https://github.com/user-attachments/assets/87cc0850-5b8f-44a8-8588-69c0c17fef60" />
  <img width="500" height="200" alt="Panel view 2" src="https://github.com/user-attachments/assets/026e1cd1-f67f-42fa-bfde-93f1d18388fc" />
</p>
<p>
  <img width="500" height="500" alt="Card view 1" src="https://github.com/user-attachments/assets/fd9c9fd0-f012-4bd1-b279-3b0a01bf8ae6" />
  <img width="500" height="500" alt="Card view 2" src="https://github.com/user-attachments/assets/2254d4b2-e187-4116-ba5a-c976f8240faf" />
</p>
<p>
  <img width="500" alt="Horizontal card view" src="screenshots/horizontal-card.jpg" />
  <img width="500" alt="Live synced lyrics view" src="screenshots/lyrics-view.jpg" />
</p>

## Features (v1.1.0)

- **Panel & Desktop Views:** Fixed-size, centered panel strip and card layouts (*Vertical*, *Horizontal*, and *Wide* via scale `80%–140%`).
- **Live Synced Lyrics (LRCLIB):** Inline synced (LRC) and plain lyrics view with smooth animated transitions and click-to-seek.
- **Adaptive Accent Color:** Automatically extracts a vibrant accent color from the current album cover.
- **Minimal Equalizer Animation:** 3-bar playing indicator with *Theme*, *Adaptive (album art)*, and *Custom* color modes.
- **Customizable Appearance:** Transparent background with opacity slider (`0%–100%`), blurred album art background, adjustable corner radius, font scale (`80%–140%`), custom text color, and text drop shadow.
- **Playback & Multi-Player:** Seekable progress bar, optional Shuffle / Repeat / Volume slider, mouse wheel actions, multi-player switcher, ignored players filter, and auto-hide when idle.
- **Bilingual UI:** Built-in English and Turkish interface.

## Install

Download from the [KDE Store](https://store.kde.org/p/2355380/) or search **Minimal Music Player** in Plasma's **Add or Manage Widgets → Get New Widgets**.

Or install the release archive via terminal:

```bash
kpackagetool6 -t Plasma/Applet --install minimal-music-player-v1.1.0.zip
```

To upgrade an existing installation:

```bash
kpackagetool6 -t Plasma/Applet --upgrade minimal-music-player-v1.1.0.zip
```

## Requirements

- KDE Plasma 6
- Any MPRIS2 media player (for `mpv`, install `mpv-mpris`; also works with KDE Connect)

## License

[GPL-3.0](LICENSE)
