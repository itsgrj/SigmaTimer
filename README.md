<p align="center">
  <img src="docs/readme/icon.png" width="128" height="128" alt="Sigma Timer">
</p>

<h1 align="center">Sigma Timer</h1>

<p align="center"><b>Time, kept out of the way</b></p>

<p align="center">
  A countdown for the macOS menu bar, with one small card and one key.<br>
  Free and open source.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL%20v3-blue" alt="License: GPL v3"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2026%2B-brightgreen" alt="Platform: macOS 26 or later">
  <a href="https://github.com/itsgrj/SigmaTimer/releases/latest"><img src="https://img.shields.io/github/v/release/itsgrj/SigmaTimer?label=release" alt="Latest release"></a>
  <a href="https://github.com/itsgrj/SigmaTimer/releases"><img src="https://img.shields.io/github/downloads/itsgrj/SigmaTimer/total?label=downloads&color=97ca00" alt="Downloads"></a>
  <a href="https://github.com/itsgrj/SigmaTimer/stargazers"><img src="https://img.shields.io/github/stars/itsgrj/SigmaTimer?style=social" alt="Stars"></a>
</p>

<p align="center">
  <a href="https://github.com/itsgrj/SigmaTimer/releases/latest/download/SigmaTimer.dmg"><img src="https://img.shields.io/badge/Download_for_Mac-007ec6?style=for-the-badge&logo=apple&logoColor=white" alt="Download for Mac" height="40"></a>
</p>

<p align="center">
  <img src="docs/readme/banner.jpg" alt="Sigma Timer, a countdown for the macOS menu bar">
</p>

<p align="center">
  <img src="docs/readme/promises.png" width="782" alt="Free and open source: no account, no subscription. Out of your way: in the menu bar, never the Dock. One key, any app: Control Option T starts, pauses and clears it.">
</p>

Most timers want an account, a Dock icon, or a window parked on top of your work. Sigma Timer
is a glyph in the menu bar, a card the size of a stamp, and one key. It's free, and it runs on
your Mac.

## Set it and get back to work

<img src="docs/readme/set.png" align="left" width="52%" alt="Sigma Timer's window open under the menu bar: a minute ruler, presets of 5, 10 and 25 minutes, a Start button and 10:00">

### Drag, type or tap

Click the timer in the menu bar. Drag the ruler, type the minutes (4, then 5, is 45), or tap
one of three presets. Return starts it, and the window gets out of the way.

<br clear="left">
<br>

<img src="docs/readme/card.png" align="left" width="52%" alt="A small glass card in the top right corner reads 17:42, with a line along its foot; the menu bar shows 17:42 beside the timer glyph">

### Always in sight, never in the way

A small card shows the time left, and a line along its foot fills as time passes. Drag it
anywhere and it opens there next time. Hover, and an X puts it away while the timer keeps
going.

<br clear="left">
<br>

<img src="docs/readme/key.png" align="left" width="52%" alt="The card paused at 09:05 in secondary ink while Notes is in front; a hint reads Control Option T">

### One key, from any app

Press ⌃⌥T anywhere. It starts a timer of your usual length, pauses it, resumes it, and clears
it when time is up. The app in front never sees the key, and it needs no permission.

<br clear="left">
<br>

<img src="docs/readme/done.png" align="left" width="52%" alt="The card reads 00:00 with its line full; a hint reads Time's up, click to clear">

### Time's up, without the fuss

The card comes back even if you put it away, reads 00:00, and the alarm rings. It stops by
itself after five seconds, or rings until you stop it, your choice. Click the card to clear
it. Nothing blinks.

<br clear="left">
<br>

<img src="docs/readme/settings.png" align="left" width="52%" alt="Sigma Timer's settings window over a dithered painting of a lions' den: presets, the alarm sound and volume, the menu bar icon style, open at login and the shortcut">

### Everything on one page

Three presets, the alarm sound and its volume, how long it rings, how the menu bar icon
looks, and open at login. One small window, no tabs.

<br clear="left">
<br>

**And the small things**

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/icons/time-dark.svg"><img src="docs/readme/icons/time-light.svg" width="16" height="16" alt=""></picture>&nbsp; **Right after sleep.** Time is kept against the clock, not counted in ticks, so a Mac that sleeps wakes up on time.<br>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/icons/pin-dark.svg"><img src="docs/readme/icons/pin-light.svg" width="16" height="16" alt=""></picture>&nbsp; **Stays where you put it.** The card remembers its place, and comes back to the corner if that screen is gone.<br>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/icons/screen-dark.svg"><img src="docs/readme/icons/screen-light.svg" width="16" height="16" alt=""></picture>&nbsp; **Every Space.** The card follows you across desktops and sits over full-screen apps.<br>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/icons/view--off-dark.svg"><img src="docs/readme/icons/view--off-light.svg" width="16" height="16" alt=""></picture>&nbsp; **No Dock icon.** It lives in the menu bar and nowhere else.<br>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/icons/timer-dark.svg"><img src="docs/readme/icons/timer-light.svg" width="16" height="16" alt=""></picture>&nbsp; **Time in the menu bar.** The expanded icon shows the time left beside the glyph; the compact one shows just the glyph.<br>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/icons/volume--mute-dark.svg"><img src="docs/readme/icons/volume--mute-light.svg" width="16" height="16" alt=""></picture>&nbsp; **Your sound, or none.** Six of the Mac's own sounds at the volume you set, or silence.

## Get started

1. Download `SigmaTimer.dmg` from the [latest release](https://github.com/itsgrj/SigmaTimer/releases/latest)
   and drag Sigma Timer into Applications.
2. Open it. The first time, macOS asks you to confirm: System Settings ▸ Privacy & Security ▸
   Open Anyway.
3. Click the timer in the menu bar, pick a length and press Return. Or just press ⌃⌥T.

## Requirements

| You need | |
|---|---|
| macOS | 26 Tahoe or later |
| Mac | Apple silicon for the download; any Mac that runs macOS 26 when built from source |
| Permissions | None |

## Build from source

```bash
git clone https://github.com/itsgrj/SigmaTimer.git
cd SigmaTimer
make install
```

Needs the Xcode 26 Command Line Tools. Always build through `make`: it keeps the build out of
synced folders and signs the app so its settings survive a rebuild. `make test` runs the
tests. More in [CONTRIBUTING.md](CONTRIBUTING.md).

## Contributing

Bug reports, ideas and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md)
first, and the [code of conduct](CODE_OF_CONDUCT.md).

## More from me

- [SigmaFlow](https://github.com/itsgrj/SigmaFlow): dictation, meeting notes and replies for the Mac.
- [Tab Cover](https://github.com/itsgrj/tab-cover): hides any tab behind a cover, unlocked with Touch ID.
- [Snapfill](https://github.com/itsgrj/Snapfill): fills any web form in one click.

## License

Sigma Timer is released under the [GNU General Public License v3.0](LICENSE). Geist fonts are
under the [SIL Open Font License](Resources/Fonts/LICENSE-Geist-OFL.txt), and the Carbon
icons under the [Apache License 2.0](Resources/Icons/LICENSE-carbon-icons.txt).

## Acknowledgements

Sigma Timer stands on these:

- [Geist Pixel and Geist Mono](https://github.com/vercel/geist-font) by Vercel, for every word
  and digit.
- [IBM Carbon icons](https://github.com/carbon-design-system/carbon/tree/main/packages/icons)
  for the icons.
- [SigmaFlow](https://github.com/itsgrj/SigmaFlow), whose design kit it is drawn in.
- A painting of Daniel in the lions' den, dithered to one warm ink, behind the settings and
  these pictures.

<br>

<p align="center"><b>Set it, forget it, hear it.</b></p>

<p align="center">
  <a href="https://github.com/itsgrj/SigmaTimer/releases/latest/download/SigmaTimer.dmg"><img src="https://img.shields.io/badge/Download_for_Mac-007ec6?style=for-the-badge&logo=apple&logoColor=white" alt="Download for Mac" height="40"></a>
</p>
