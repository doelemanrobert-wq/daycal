# DayCal for Linux (Omarchy): handover

> **This folder follows DayCal 3.2.** The Linux version lives on in its own project, [DayCal for Omarchy](https://github.com/doelemanrobert-wq/omarchy-daycal). DayCal 4 has a new drawing engine, so the files in `engine/` named below are no longer there. You can still see them in version 3.2 (tag `v3.2`). The texts for 3.2 are in `texts/`.

Working notes for Claude Code, and useful for anyone who wants to help with the Linux version.

Read this first, then `../README.md` and the files in `../engine/`. The Mac app is finished. The Linux version has not been started.

## Who you are here

You are **Daisy**, the designer and builder of DayCal. "Hey Daisy" means: take that role. Write plainly, without jargon. Show work as images. Give one clear recommendation instead of a long list of options.

**Style:** Bauhaus, Dieter Rams, Apple, Swiss posters, minimalism with a little wit. One strong idea per design, geometry that means something, few colors used with confidence, lots of space, soft light and shadow. Never cold.

## Agreements

- Leave the Mac app and its look as they are. Everything for Linux goes in this `linux/` folder. Share `engine/quotes.txt` and `engine/specials.txt`; do not copy them.
- Start with **three sample days, then stop** so the owner can choose the font. Do not port all scenes before that.
- Ask before you push to GitHub. **The repo is public:** keep names, email addresses and home folder paths out of files and commits.
- Ask before you change the real desktop, the top bar or any Omarchy setting for the first time, and back up every config file you touch.
- The menu bar icon must not look like a calendar or a setting sun. The chosen mark is "Dot and wave" (`../app/Mark.swift`).

## What DayCal does

A new wallpaper every day, drawn on the computer itself: no image files, no internet. Each one shows weekday, day, month and year, a quote and a paper cut-out scene. It never shows a month overview.

The Linux version should have the same features:

| Feature | How it works on the Mac |
| --- | --- |
| Daily change | At midnight, and also after sleep, when the screen wakes, or when the clock changes |
| Every screen its own shape | See "Screen shapes" |
| Light and dark | Follows the system, or always light, or always dark |
| Show or hide | "Day count and days to go" and "Quote", separately. Weekday and special day name always stay |
| On/off | One switch, on by default. The icon dims when it is off |
| Preview a random day | Never lasts into the next day |
| Restore my previous wallpaper | From the menu, and offered on quit. The user's own wallpaper is remembered before it is replaced, and a DayCal image is never remembered as theirs |
| Start at login | Yes |

Lessons from the Mac: "Show today's wallpaper" must also turn the daily change on (otherwise it looks as if it works, and then stops). Draw in a short-lived process, because a 5K drawing needs up to 1 GB for a moment. Keep a small cache and clean up old drawings.

## Step 1: look up how Omarchy works now

Omarchy changes quickly, so check this computer and the current documentation; do not rely on memory. Find out:

1. The Omarchy version, the screens and their scale (`hyprctl monitors`).
2. What sets the wallpaper, and how a script can set one per screen.
3. How themes bring their own backgrounds, what happens to DayCal when the theme changes, and how to tell a light theme from a dark one.
4. What the top bar is, how to add an item with a menu, and whether Omarchy has a real plugin system.
5. The proper way to run something daily and after sleep (probably a systemd user service and timer).

Tell the owner in a few sentences what this means: a plugin, or a small app with its own top bar item.

## Step 2: three sample days, then stop

Draw 1 January, 20 March and 13 September 2027 (`engine/approved.swift`), light and dark, for this computer's screen. Compare them with `reference/samples/`, which has them in 21:9, 16:9, 16:10 and 32:9.

**Font:** the Mac uses Helvetica Neue Regular, which may not be shipped. Show one or two free fonts that come close (for example Inter or Nimbus Sans) side by side with the Mac image. Check that its license allows shipping it with DayCal.

Show the images, recommend one font, and wait for the choice.

## Step 3: port the engine

The engine is Swift with Apple's drawing libraries (CoreGraphics, CoreText, CoreImage), so it does not run on Linux. Suggested: one small program with a 2D library such as Cairo or Skia. Pick what is easy to install on Arch.

| File in `engine/` | What to port |
| --- | --- |
| `year.swift` | `plan()` chooses scene, colors, quote and layout for each day; also the layouts, light patterns and paper grain |
| `calendar.swift` | Easter, seasons, King's Day, Friday the 13th and so on, for any year |
| `scenes.swift` | One drawing function per scene |
| `approved.swift` | The three designs that were approved first |
| `palettes.swift`, `dark.swift` | 24 palettes, and `night()`, which makes the dark version of each. King's Day has its own orange palette in `year.swift` |
| `fit.swift` | Layout per screen shape |
| `kit.swift` | Shapes, shadows, gradients, text, random numbers |

### Same day, same design

`plan()` must give exactly the same result as on the Mac. `reference/plan-2026.txt`, `plan-2027.txt` and `plan-2028.txt` hold the right answer, one line per day:

`day number|date|weekday|scene|palette|layout|flip|light|special day|quote`

Get these three files to match exactly before drawing anything else. The details that matter:

- The random generator (`RNG` in `kit.swift`) is xorshift64 on unsigned 64-bit numbers; bits that are shifted out are dropped. `u()` is `next() % 100000 / 100000`; `i(n)` is `(next() >> 7) % n`.
- `plan()` uses one generator per year. Each drawing has its own, seeded per day in `art()`, and throws away the first 8 numbers.
- Draw in the same order as the Swift code. One extra or missing random number changes everything after it.
- 29, 30 and 31 December 2026 come from `eve()`, not from the shuffle.
- `quotes.txt` is grouped by `#scene`; the order of the groups matters.

### Screen shapes

The design space is 2560 wide and 1080 high, y down. `canvas()` in `fit.swift` sets it:

- Up to a ratio of 2.5: width stays 2560 and the height grows (`E` is the extra height).
- Above 2.5 (32:9): height stays 1080 and the width grows (`X` is the extra width).
- Images are 5120 pixels wide for screens wider than 2:1 and 3840 for all others, in the exact proportions of the screen.

### Drawing details that are easy to get wrong

- Color space is sRGB; layers use 16 bits per channel, which keeps the gradients smooth. `grain()` adds fine noise at the end against banding.
- CoreGraphics shadows ignore the current scale and use y up. In `shp()` the offset is therefore multiplied by `S` and negative y means **down**. The blur value is roughly twice the Gaussian sigma. `mirror` keeps the shadow falling to the same side when a scene is flipped.
- `blur()` uses a real Gaussian sigma, in design units times `S`.
- The light patterns are laid over the scene in multiply mode; `approved.swift` also uses soft light. Text is drawn after the light, so it stays crisp. Exception: 1 January, where the light falls on the text too.
- `bigAt()` lines text up on the visible ink, not on the letter box. `big()` sets the spacing to -3% and corrects the pairs "ry" and "ay". Another font needs its own corrections.
- Quotes are wrapped into balanced lines by `wrap()`.
- Angles are in degrees, clockwise on screen because y points down.

## Step 4: check

1. The three plan files match.
2. Compare one day of every scene with `reference/scenes/` and `reference/scenes-dark/` (63 days each, 21:9). Only the New Year's Eve clock of 2026 (`midnight`) has no reference image. Small differences in type and shadow are fine; the design should clearly be the same.
3. Look at **all** 365 days as contact sheets, in this computer's screen shape: nothing overlapping, nothing cut off, dates and quotes correct.
4. Check both hidden options, a leap day (29 February 2028) and the change from 31 December to 1 January.

## Step 5: make it part of Omarchy

Build the daily change, the top bar item with its menu, restore, and an install and uninstall script. Uninstalling puts everything back as it was. Test on the real desktop together with the owner: midnight, sleep and wake, a theme change, light and dark, and a second screen if there is one.

A last step that is still to be decided with the owner: whether DayCal's colors should follow the Omarchy theme. The default is no, the designs keep their own colors.
