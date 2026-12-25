# RDM

RDM is a small macOS menu bar app for switching the resolution and refresh rate of any
connected display, including modes that System Settings doesn't offer.

![RDM menu showing the available resolutions for each display](https://cloud.githubusercontent.com/assets/3484242/7100316/255a7d74-dff0-11e4-9bf9-16e726336e29.png)

- Lists every mode macOS reports for each display, not just Apple's short selection.
- Marks HiDPI (Retina) modes with ⚡️.
- Can also be used from the command line and in scripts.
- Built for Apple Silicon and Intel Macs with macOS 11 or later. Version 2.3 has been tested on
  macOS 27 on Apple Silicon; [reports from other setups](#reporting-problems) are welcome.

## Install

1. Download the latest `RDM-….zip` from the [Releases page](https://github.com/olgv/RDM/releases/latest)
   and unzip it.
2. Move `RDM.app` to your Applications folder, replacing any older version.
3. Open it. RDM isn't notarized by Apple, so macOS blocks it the first time. Close the message, go to
   **System Settings ➡ Privacy & Security**, scroll down and click **Open Anyway**.

You only need to approve each version once. If you'd rather not, [build it yourself](#for-developers).

RDM 2.2 and earlier were Intel-only and don't open on Apple Silicon Macs without Rosetta.

To start RDM automatically, add it in **System Settings ➡ General ➡ Login Items**.

## Use

Click the display icon in the menu bar. Each display has its own section showing its current
resolution and, where the display reports one, its refresh rate. Open either submenu to pick another.

**Which mode should I choose?** Prefer the ones marked ⚡️. They draw everything with twice the
pixels in each direction, so text stays sharp. Unmarked modes can give you more space, but
text is smaller and may look softer.

Changes apply immediately, without a confirmation, and macOS remembers them. Some modes may not
look right on your display; if so, pick another one from the menu.

**No icon in the menu bar?** Check that RDM is allowed in **System Settings ➡ Menu Bar** (on
recent macOS versions), and that the icon isn't hidden behind the notch.

## Command line

The app's executable also accepts options. Without any, it starts the menu bar app.

    alias rdm=/Applications/RDM.app/Contents/MacOS/SetResX

    rdm -ld                        # list displays
    rdm -d 1 -lm                   # list all modes of display 1
    rdm -d 1 -lm -s 2              # list only its HiDPI modes
    rdm -d 1 -w 1512 -h 982 -s 2   # switch display 1 to 1512 × 982 HiDPI

| Option | Meaning |
| --- | --- |
| `-ld`, `--displays` | List displays |
| `-lm`, `--modes` | List modes, filtered by any of the options below |
| `-d`, `--display` | Display number as shown by `-ld`, starting at 0 (default: main display) |
| `-w`, `--width` | Width |
| `-h`, `--height` | Height (not help) |
| `-s`, `--scale` | `2` for HiDPI, `1` for standard (default when switching: current scale) |
| `-b`, `--bits` | Bits per pixel (default when switching: current value) |

The refresh rate can't be chosen here: RDM uses the first mode that matches. Use the menu for that.

## Reporting problems

Check the [existing issues](https://github.com/olgv/RDM/issues) first, then
[open a new one](https://github.com/olgv/RDM/issues/new) if yours isn't there. Please include:

- what you did, what you expected and what happened instead
- your RDM version (**About RDM** in the menu) and macOS version
- your Mac model and the displays connected to it
- the output of this command, if it runs:

      /Applications/RDM.app/Contents/MacOS/SetResX -ld

## For developers

RDM is plain Objective-C++ and AppKit, built with a Makefile. There is no Xcode project and there
are no dependencies beyond Apple's command line tools (`xcode-select --install`).

    git clone https://github.com/olgv/RDM.git
    cd RDM
    make
    open RDM.app

All build targets:

    make        # RDM.app, universal (arm64 + x86_64)
    make zip    # zipped app, as attached to releases
    make pkg    # installer package
    make dmg    # disk image containing the package
    make clean  # remove everything that was built

`make pkg` and `make dmg` move `RDM.app` into `pkgroot/`; run `make` again if you need it back.

| File | Purpose |
| --- | --- |
| `main.mm` | Entry point: command line if there are arguments, otherwise the app |
| `SRApplicationDelegate.mm` | Menu bar icon and menu |
| `ResMenuItem.mm` | One display mode as a menu item, including sorting |
| `cmdline.mm` | Command line options |
| `utils.h`, `utils.mm` | Private display calls and the mode structure they fill in |

### Private APIs

Public CoreGraphics calls leave out some modes, so RDM uses private `CGS…` functions, declared in
`utils.h`. Apple doesn't document them and can change them in any release. If a macOS update breaks
RDM, first check that the `modes_D4` structure still matches: `-ld` should agree with
`system_profiler SPDisplaysDataType`. For the same reason, RDM isn't suitable for the Mac App Store.

### Signing

Builds, including the released ones, are signed ad-hoc. They open normally on the Mac that made them,
but downloaded copies need the **Open Anyway** step. Avoiding that takes a build signed with a
Developer ID certificate and notarized by Apple. Notarization also requires the hardened runtime
and a secure timestamp, which the Makefile doesn't enable yet.

    make SIGN_IDENTITY="Developer ID Application: ..."

### Releasing

1. In `Info.plist`, set the version (`CFBundleShortVersionString`) and build number (`CFBundleVersion`,
   a whole number that goes up with every release). The About window shows them as `2.3 (2)`.
2. For a new version, add a line to `Resources/Credits.rtf`, which the About window also shows. Then
   commit and push.
3. Run `make clean zip` and check that the app in the zip opens.
4. Tag and publish:
   `gh release create v2.3-2 RDM-2.3-2.zip --latest --title "RDM 2.3 (2)" --notes "…"`

### Contributing

Pull requests are welcome at [olgv/RDM](https://github.com/olgv/RDM). Please say which macOS version,
Mac and displays you tested with, as results depend on all three.

## History and credits

RDM is now maintained here by [Oliviu L.Ghenciu](https://github.com/olgv). It continues
[avibrazil/RDM](https://github.com/avibrazil/RDM) by Avi Alkalay, which is archived.
Thanks to everyone who built RDM:

- **[Paul Griffin](https://phoenix-dev.com)** – original version (0.2). The early work was
  shared in 2012 on [Reddit](https://www.reddit.com/r/apple/comments/vi9yf/set_your_retina_macbook_pros_resolution_to/)
  and on Gareth Jenkins' blog (garethjenkins.com, no longer reachable).
- **[Avi Alkalay](https://github.com/avibrazil)** – put the code on GitHub and maintained it: build
  system, installer packages, icon and menu sorting
  ([his article](https://avi.alkalay.net/2016/10/rdm-tweaks-macos-display.html)).
- **[Arya McCarthy](https://github.com/aryamccarthy)** – Dark Mode and Retina support for the interface (2.2).
- **[Oliviu L.Ghenciu](https://github.com/olgv)** – Apple Silicon and macOS 27 support (2.3), current maintainer.

## License

The licensing isn't fully settled. The app's `Info.plist` says GNU GPL v3.0, but the repository has no
license file, and Avi Alkalay noted that the original code came without a stated license.

RDM is provided without any warranty.
