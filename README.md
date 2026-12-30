# Daily Wallpaper 2027

A small macOS menu bar app that gives you a new wallpaper every day of 2027 (and the last three days of 2026). Each one shows the date, a quote and its own paper cut-out scene, somewhere between Swiss posters and Bauhaus.

![Eight of the wallpapers](docs/preview.jpg)
![The same days in dark mode](docs/preview-dark.jpg)

## What it does

- Draws each wallpaper on your Mac, so there are no image files in the app and it works offline
- Fits the shape of every connected screen: 5120 pixels wide for ultrawide, 3840 pixels wide for 16:9, 16:10 and MacBook screens
- Has a light and a dark version of every day, and follows the Mac's appearance
- Updates all open Spaces
- Can hide the day count and the quote
- Remembers your own wallpaper and can put it back, from the menu or when you quit

## Build it

You need Apple's command line tools (`xcode-select --install`).

```bash
./app/build.sh
```

This makes `Daily Wallpaper 2027.app` in this folder. Drag it to Applications and open it. The app is signed for local use only and is not notarized, so on another Mac macOS will warn before opening it.

It was made and tested on macOS 27.

## Good to know

macOS can only set the wallpaper of the Space in view. To update the others, the app edits macOS's own wallpaper settings file and restarts the wallpaper process (`app/Spaces.swift`). That file is undocumented, so a macOS update could break this part. The app makes a backup first, changes nothing if the file looks unfamiliar, and then updates each Space when you switch to it.

## How it is organized

| Folder | What is in it |
| --- | --- |
| `app/` | The menu bar app: setting, restoring and caching wallpapers |
| `engine/` | The drawing engine: scenes, palettes, dark mode, layout per screen shape |
| `engine/quotes.txt` | The quotes, grouped by scene |
| `engine/specials.txt` | Special days, with their own scene, colors and quote |

Raise `Painter.version` in `app/Painter.swift` when you change a design, so older drawings are not reused.

## Test it

These do not change your desktop:

```bash
"Daily Wallpaper 2027.app/Contents/MacOS/DailyWallpaper" --day-test
```

```bash
"Daily Wallpaper 2027.app/Contents/MacOS/DailyWallpaper" --selftest /tmp
```
