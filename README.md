<img src="dmg/icon.png" alt="RonClock icon" width="160">

# RonClock

A large, semi-transparent digital clock that floats above your other windows on macOS, for when the clock in the menu bar is too small to read.

- Drag it anywhere. It remembers its position, separately for one screen and for several.
- When you plug in another monitor, it moves to the lower-left corner of the rightmost screen.
- It shows 12-hour or 24-hour time.

**[Download RonClock](https://www.ronklogan.com/ronclock)** (requires macOS 12 or later)

## Controlling it

RonClock has no Dock icon or settings window. You control it with links, which you can open from a browser or from Terminal:

```sh
open ronclock://reset
```

| Link | What it does |
| --- | --- |
| `ronclock://reset` | Moves to the lower-left corner of the rightmost screen and picks a size to suit it |
| `ronclock://bottom` | Moves to the same corner without changing size |
| `ronclock://center` | Centers the clock on its current screen |
| `ronclock://small` | Half size |
| `ronclock://large` | Full size |
| `ronclock://12` | 12-hour time |
| `ronclock://24` | 24-hour time |
| `ronclock://quit` | Quits RonClock |

## Building it

Open `RonClock.xcodeproj` in Xcode and run the `RonClock` scheme. To make a release build, choose your own team under Signing & Capabilities first.

The `dmg` folder has the scripts for the disk image:

- `make-icon.swift` draws the disk image icon.
- `make-dmg` builds, signs and notarizes the disk image. It expects a signed `RonClock.app` in the `dmg` folder, [appdmg](https://github.com/LinusU/node-appdmg), a Developer ID certificate and a saved `notarytool` profile named `NOTARY_PROFILE`. The signing identity is set in `create-dmg.json`.

## License

RonClock is available under the [MIT License](LICENSE).

The clock font is [DSEG7 Classic](https://www.keshikan.net/fonts-e.html) by keshikan. It is licensed separately under the [SIL Open Font License 1.1](RonClock/Fonts/DSEG7%20Classic/DSEG-LICENSE.txt).
