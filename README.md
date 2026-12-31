# DayCal

**A calendar daily wallpaper app.** A small macOS menu bar app that gives you a new wallpaper every day: the date, a quote or a fact, and a flat, playful design inspired by Bauhaus and Swiss posters. Your Mac makes its own year, so hardly anyone has the same wallpaper as you.

![Nine of the wallpapers](docs/preview.jpg)
![The same days in dark mode](docs/preview-dark.jpg)

## What it does

- **Your own year:** DayCal combines scenes, patterns, colors and layouts at random on your Mac. Special days, such as Easter, King's Day and the first day of spring, stay on the right date
- **Not your taste today?** Choose **Shuffle today's wallpaper**, as often as you like. **Previous wallpaper** takes you one step back
- **Eight fonts:** Helvetica Neue, Questrial, Plus Jakarta Sans, Montserrat, Ubuntu, Lora, Merriweather and Poiret One
- **Quotes, facts, both or none.** Every fact was [checked against a source](engine/facts-sources.md)
- **Show or hide** the day, the date and the day count. Choose **Clean** to hide all text at once, so the drawing fills the whole screen, or **Full** to show everything
- Has a light and a dark version of every day, and follows the Mac's appearance
- Fits the shape of every connected screen, from MacBook to 32:9 ultrawide, and updates all open Spaces
- Remembers your own wallpaper and can put it back, from the menu or when you quit

**Private by design.** DayCal works on your Mac. No tracking, no account. It only goes online to check once a day if there is a new version, and you can switch that off. It never downloads or installs anything itself.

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
| `app/` | The menu bar app: menu, setting, restoring and caching wallpapers |
| `app/Updates.swift` | The version check, the only part that goes online. `app/check-network.sh` makes the build fail if any other part tries to |
| `engine/figures.swift`, `figures2.swift` | The drawings, including the special days |
| `engine/patterns.swift` | The repeating patterns |
| `engine/canvas.swift` | The full-screen scenes, for when all text is hidden |
| `engine/palettes.swift`, `fonts.swift` | The color sets, light and dark, and the fonts |
| `engine/compose.swift` | Puts together the random year and lays out each day for every screen shape |
| `engine/quotes.txt`, `facts.txt` | The quotes and facts, grouped by subject |
| `engine/specials.txt`, `calendar.swift` | The special days, and how to find them in any year |
| `linux/` | The first Linux version, based on DayCal 3.2. It now has its own project: [DayCal for Omarchy](https://github.com/doelemanrobert-wq/omarchy-daycal) |

Raise `Painter.version` in `app/Painter.swift` when you change a design, so older drawings are not reused.

## Test it

These do not change your desktop:

```bash
./DayCal.app/Contents/MacOS/DayCal --day-test
```

```bash
./DayCal.app/Contents/MacOS/DayCal --selftest /tmp
```

```bash
./DayCal.app/Contents/MacOS/DayCal --update-test
```

And the drawing engine, which checks random years for repeats and draws every day in every shape:

```bash
cd engine && swiftc -O *.swift -o /tmp/render && /tmp/render --check && /tmp/render --draw-all 1
```

## Contribute

Everyone is welcome to use DayCal, change it, share it and help make it better. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Free for everyone, but **don't turn it into a business**:

- **Code:** [PolyForm Noncommercial 1.0.0](LICENSE.md). Use, change and share it for any noncommercial purpose.
- **Quotes, designs and images, including the wallpapers it draws:** [CC BY-NC-SA 4.0](LICENSE-ARTWORK.txt). Share and adapt them noncommercially, give credit, and share your version under the same license.
- **Fonts:** the font files in `engine/fonts/` keep their own licenses, which are next to them: the SIL Open Font License, and the Ubuntu Font Licence for Ubuntu. Helvetica Neue is part of macOS and not included.

The source is open for everyone to read and improve. Because commercial use is not allowed, this is formally called "source available" and not "open source" as the Open Source Initiative defines it.
