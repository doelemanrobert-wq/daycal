# DayCal for Omarchy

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

1. Install the font (Nimbus Sans) and what is needed to build DayCal:

   ```bash
   omarchy pkg add gsfonts gcc pkgconf cairo freetype2 harfbuzz libjpeg-turbo jq
   ```

2. Download DayCal:

   ```bash
   git clone --branch linux-omarchy https://github.com/doelemanrobert-wq/daycal.git
   ```

3. Build and install it:

   ```bash
   ./daycal/linux/install.sh
   ```

Today's wallpaper appears and the DayCal icon is added to the right side of your bar. Keep the `daycal` folder: you need it to update or uninstall.

**What the installer changes:** it adds the plugin, a daily timer and a small script that runs when you change themes. All of it is in your home folder. It keeps a copy of your bar settings from before the first install.

DayCal is new on Omarchy and has only been tested on Omarchy 4.6.3. If something goes wrong, please [open an issue](https://github.com/doelemanrobert-wq/daycal/issues) with your Omarchy version and screen resolution.

## Update

```bash
git -C daycal pull && ./daycal/linux/install.sh
```

## Uninstall

This puts your own wallpaper back and removes DayCal. The packages from step 1 stay.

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
