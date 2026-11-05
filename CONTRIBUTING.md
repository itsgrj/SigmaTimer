# Contributing to Sigma Timer

Thanks for helping. Sigma Timer does one thing, a countdown, and means to stay that small. A
short talk first saves you work.

## Report a bug

Open an [issue](https://github.com/itsgrj/SigmaTimer/issues) with what you did, what you
expected, and what happened. Your macOS version and Mac model help.

## Suggest something

Open an issue before you write code. A quick yes saves a wasted pull request.

## Build it

```bash
make install   # release build, sign, copy to /Applications, open
```

Other targets: `make build`, `make app`, `make run`, `make dmg`, `make test`, `make clean`.

Build through `make`, not a bare `swift build`. The Makefile builds under
`~/Library/Caches/SigmaTimerBuild`, because a synced folder (Desktop and Documents on many
Macs) changes files mid-build and breaks the signature. It also signs with a stable identity
when you have one, so macOS keeps the app's settings across rebuilds.

To see the windows without clicking through them:

```bash
~/Library/Caches/SigmaTimerBuild/SigmaTimer.app/Contents/MacOS/SigmaTimer --snapshot-dir /tmp/snaps
```

## Tests

```bash
make test
```

The tests cover the timer model, how the time is written, and how typed minutes add up. They
run with the Command Line Tools alone; GitHub runs them on every push.

## House rules

- Every colour, size and duration is a token in `Sources/SigmaTimer/UI/DesignSystem.swift`.
  Views carry no literal values.
- The app is monochrome, with sharp edges, no gradients, and nothing that blinks.
- Geist Pixel is the only face; icons come from IBM Carbon.
- One change per pull request, with a plain description of what it does for the person using
  Sigma Timer.

By sending a pull request you agree that your work is released under the
[GPL v3](LICENSE), like the rest of Sigma Timer, and that you follow the
[code of conduct](CODE_OF_CONDUCT.md).
