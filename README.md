# DayCal for Omarchy

> **DayCal for Omarchy has moved** to its own project: **[omarchy-daycal](https://github.com/doelemanrobert-wq/omarchy-daycal)**. Install it from there. This branch is the first version and is no longer updated.

**A new calendar wallpaper every day.** DayCal is a plugin for the [Omarchy](https://omarchy.org) bar. Each day has its own wallpaper with the date, a quote and a paper cut-out scene, somewhere between Swiss posters and Bauhaus.

![Eight of the wallpapers](linux/docs/preview-light.jpg)
![The same days in dark mode](linux/docs/preview-dark.jpg)

## What it does

- Shows a new wallpaper just after midnight, or when your computer wakes up or you log in
- Has a light and a dark version of every day, and follows your Omarchy theme
- Keeps going every year: each year is shuffled differently, and Easter, the seasons, King's Day and leap days land on the right date
- Draws each wallpaper on your computer, so it works offline
- Fits the shape of your screen, from 16:10 to 32:9 ultrawide
- Remembers your own wallpaper for each theme and can put it back

## The menu

Click the DayCal icon in the bar to turn the daily change on or off, choose light or dark, hide the day count or the quote, preview a random day, or go back to your own wallpaper.

![The DayCal menu in the Omarchy bar](linux/docs/menu.jpg)

## Install

Follow the steps in [omarchy-daycal](https://github.com/doelemanrobert-wq/omarchy-daycal#install). If you installed DayCal from this branch, uninstall it first, as described below.

## Uninstall this first version

This puts your own wallpaper back and removes DayCal. The packages you installed for it stay.

```bash
./daycal/linux/uninstall.sh
```

## Good to know

- **More than one screen:** Omarchy shows the same wallpaper on every screen. DayCal draws it for the largest one, so a screen with another shape shows part of it.
- **Changing themes:** Omarchy first shows the theme's own background for a moment, then DayCal takes over.

## How it is organized

| Folder | What is in it |
| --- | --- |
| `linux/plugin/` | The bar icon, the menu and the `daycal` helper that sets the wallpaper |
| `linux/engine/` | The program that draws the wallpapers |
| `linux/system/` | The daily timer and the theme script |
| `engine/quotes.txt` | The quotes, grouped by scene |
| `engine/specials.txt` | Special days, with their own scene, colors and quote |
| `app/` and the rest of `engine/` | The original Mac app, which the Omarchy version is based on |

Raise `version` in `linux/plugin/daycal` when you change a design, so older drawings are not reused.

## Test it

This builds the drawing program and tests the plugin in a temporary home folder, without changing your desktop:

```bash
./daycal/linux/build.sh && ./daycal/linux/test.sh
```

## Looking for the Mac app?

DayCal started as a macOS menu bar app. You can still get it from the [releases page](https://github.com/doelemanrobert-wq/daycal/releases/latest).

## Contribute

Everyone is welcome to use DayCal, change it, share it and help make it better. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Free for everyone, but **don't turn it into a business**:

- **Code:** [PolyForm Noncommercial 1.0.0](LICENSE.md). Use, change and share it for any noncommercial purpose.
- **Quotes, designs and images, including the wallpapers it draws:** [CC BY-NC-SA 4.0](LICENSE-ARTWORK.txt). Share and adapt them noncommercially, give credit, and share your version under the same license.

The source is open for everyone to read and improve. Because commercial use is not allowed, this is formally called "source available" and not "open source" as the Open Source Initiative defines it.
