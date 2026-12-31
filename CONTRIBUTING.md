# Contributing

Ideas, bug reports, new quotes, new scenes and ports are all welcome.

- **Found a bug or have an idea?** Open an issue. For a bug, add your macOS version, your screen's resolution and, if you can, a screenshot.
- **Want to change something?** Fork the repo, make your change and open a pull request. For something big, open an issue first, so we can agree on the direction.

## Good to know

- **Style:** flat Bauhaus shapes and Swiss posters. One clear idea per wallpaper, few colors, lots of space, hardly any shadow. The date and the image should carry about equal weight.
- **Quotes** must be your own. No quotes from other people, books or songs.
- **Facts** need a reliable source. Add it to `engine/facts-sources.md`, use your own words, and leave out facts that can go out of date.
- **No network code.** Only the version check in `app/Updates.swift` goes online, and the build fails if anything else tries to.
- **Do not change everyone's year by accident.** Each year depends on a fixed series of random numbers. If a change gives people different wallpapers, say so in the pull request.
- Raise `Painter.version` in `app/Painter.swift` when a design changes.
- Run the tests from the README, and look at your change in light and dark and on more than one screen shape.

## License

By contributing, you agree that your code is shared under [LICENSE.md](LICENSE.md) and your quotes, designs and images under [LICENSE-ARTWORK.txt](LICENSE-ARTWORK.txt), the same as the rest of the project.
