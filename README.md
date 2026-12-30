# DayCal

**A calendar daily wallpaper app.** A small macOS menu bar app that gives you a new wallpaper every day. Each one shows the date, a quote and its own paper cut-out scene, somewhere between Swiss posters and Bauhaus.

![Eight of the wallpapers](docs/preview.jpg)
![The same days in dark mode](docs/preview-dark.jpg)

## What it does

- Keeps going every year: each year is shuffled differently, and Easter, the seasons, King's Day and leap days land on the right date
- Draws each wallpaper on your Mac, so there are no image files in the app and it works offline
- Fits the shape of every connected screen: 5120 pixels wide for 21:9 and 32:9 ultrawide, 3840 pixels wide for 16:9, 16:10 and MacBook screens
- Has a light and a dark version of every day, and follows the Mac's appearance
- Updates all open Spaces
- Can hide the day count and the quote
- Remembers your own wallpaper and can put it back, from the menu or when you quit

## Download

**[Download DayCal for Mac](https://github.com/doelemanrobert-wq/daycal/releases/latest/download/DayCal.zip)** (macOS 14 Sonoma or later, Apple silicon and Intel)

1. Open the zip file and drag **DayCal** to your Applications folder.
2. Open DayCal. macOS says it can't check the app. Click **Done**.
3. Go to **System Settings > Privacy & Security**, scroll down and click **Open Anyway** next to DayCal. You only do this once. On macOS 14, hold Control, click DayCal and choose **Open**.

DayCal then lives in the menu bar, at the top right of your screen.

**Why the warning?** DayCal is a free hobby project and has not been checked ("notarized") by Apple, which requires a paid developer account. Only open it if you downloaded it from this page. If you would rather not, you can read the code and build it yourself.

So far DayCal has only been tested on macOS 27. If something goes wrong on an older version, please [open an issue](https://github.com/doelemanrobert-wq/daycal/issues).

## Build it yourself

You need Apple's command line tools (`xcode-select --install`).

```bash
./app/build.sh
```

This makes `DayCal.app` in this folder. Drag it to Applications and open it.

DayCal replaces Daily Wallpaper 2027 (version 2.3 and earlier). On first start it stops that app and takes over its settings and the wallpapers it remembered.

## Good to know

macOS can only set the wallpaper of the Space in view. To update the others, the app edits macOS's own wallpaper settings file and restarts the wallpaper process (`app/Spaces.swift`). That file is undocumented, so a macOS update could break this part. The app makes a backup first, changes nothing if the file looks unfamiliar, and then updates each Space when you switch to it.

## How it is organized

| Folder | What is in it |
| --- | --- |
| `app/` | The menu bar app: setting, restoring and caching wallpapers |
| `engine/` | The drawing engine: scenes, palettes, dark mode, layout per screen shape |
| `linux/` | The Linux version, a plugin for Omarchy. See [DayCal for Omarchy](https://github.com/doelemanrobert-wq/daycal/tree/linux-omarchy) |
| `engine/quotes.txt` | The quotes, grouped by scene |
| `engine/calendar.swift` | Finds the special days of any year |
| `engine/specials.txt` | Special days, with their own scene, colors and quote |

Raise `Painter.version` in `app/Painter.swift` when you change a design, so older drawings are not reused.

## Test it

These do not change your desktop:

```bash
./DayCal.app/Contents/MacOS/DayCal --day-test
```

```bash
./DayCal.app/Contents/MacOS/DayCal --selftest /tmp
```

## Contribute

Everyone is welcome to use DayCal, change it, share it and help make it better. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Free for everyone, but **don't turn it into a business**:

- **Code:** [PolyForm Noncommercial 1.0.0](LICENSE.md). Use, change and share it for any noncommercial purpose.
- **Quotes, designs and images, including the wallpapers it draws:** [CC BY-NC-SA 4.0](LICENSE-ARTWORK.txt). Share and adapt them noncommercially, give credit, and share your version under the same license.

The source is open for everyone to read and improve. Because commercial use is not allowed, this is formally called "source available" and not "open source" as the Open Source Initiative defines it.
