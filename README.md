# Firefox Breeze Theme

A KDE Plasma **Breeze** look for Firefox, built with `userChrome.css`.
The project layout follows [firefox-gnome-theme](https://github.com/rafaelmardojai/firefox-gnome-theme),
and the look follows **Kondor Browser** and native Qt/Breeze widgets.

![Breeze Light](screenshots/light.png)

| Breeze Dark, tabs below the address bar | Main menu |
| --- | --- |
| ![Breeze Dark](screenshots/dark-tabs-below.png) | ![Menu](screenshots/menu.png) |

Settings, styled like Plasma System Settings:

![Settings](screenshots/settings.png)

New tab:

![New tab](screenshots/newtab.png)

- KWin's Breeze title bar (server-side decorations), with tabs on the Header colour
- Selected tab: light accent fill with a 1px accent frame; close button only on the selected or hovered tab
- Vertical tabs as a list like Dolphin's Places panel: 2px apart, 6px inset, framed pinned tiles, centred icons when collapsed
- Flat tool buttons with Breeze's accent hover frame
- Address bar as a Breeze line edit; results use solid Breeze selection
- Breeze menus, panels (30px rows), tooltips, find bar and sidebar
- Notification bars as KMessageWidgets: tinted fill and frame in the message colour
- Library window and tree views like Dolphin: solid accent selection, Window-coloured places panel
- PDF viewer like Okular: Breeze toolbar, neutral grey background
- Info pages (about:support, about:profiles…): Breeze table headers, 1px focus frames
- New tab page: Breeze line-edit search, flat framed tiles and widgets, accent instead of Firefox's violet
- Settings and Add-ons pages like Plasma System Settings: solid accent selection in the sidebar, flat framed cards, Breeze buttons and fields
- Breeze Light and Breeze Dark built in, following Firefox's light/dark setting
- Optional: **follow your current KDE colour scheme** (`kdeglobals`)
- Metrics from Breeze's `breezemetrics.h`: 5px frames, 3px tabs and buttons, 6px spacing

Tested on Firefox 162 (Nova UI) with Plasma 6.8.

## Install

```bash
git clone <this repo> && cd firefox-breeze-theme
./scripts/install.sh          # every profile
./scripts/install.sh -k       # …and follow the current KDE colour scheme
./scripts/install.sh -p default-release   # a single profile
```

Then restart Firefox. The script:

1. copies the theme to `<profile>/chrome/firefox-breeze-theme/`,
2. adds `@import` lines to `<profile>/chrome/userChrome.css` and `userContent.css`, leaving your own rules alone,
3. adds a marked block of prefs to `<profile>/user.js` (see `configuration/user.js`).

Uninstall with `./scripts/install.sh -u`.

Flatpak and Snap profile folders are detected automatically. Use `-f DIR` to point at another folder that holds `profiles.ini`.

## Following the KDE colour scheme

```bash
./scripts/sync-kde-colors.sh <profile>/chrome/firefox-breeze-theme/theme/colors/kde.css
```

Then set `breezeTheme.kdeColors` to `true` in `about:config` (`install.sh -k` does both).
Run it again after you change the colour scheme in System Settings.

## Options (`about:config`, Boolean prefs)

| Pref | Effect |
| --- | --- |
| `breezeTheme.kdeColors` | Use `theme/colors/kde.css`, generated from `kdeglobals` |
| `breezeTheme.systemAccent` | Use the system `AccentColor` (from GTK) instead of the scheme's selection colour |
| `breezeTheme.tabsBelowNavbar` | Kondor's "tabs below the address bar" layout |
| `breezeTheme.tabIndicatorLine` | Kate/Dolphin style: a 3px accent line under the selected tab instead of a frame |
| `breezeTheme.alwaysShowTabClose` | Show the close button on every tab |
| `breezeTheme.bookmarksAboveNavbar` | Put the bookmarks toolbar above the navigation toolbar |

## Customising

Put your own rules in `<profile>/chrome/firefox-breeze-theme/customChrome.css`
(browser UI) or `customContent.css` (pages). These files are never shipped,
so they are kept on update. All colours are `--breeze-*` custom properties
(see `theme/colors/`).

## Layout

```
userChrome.css / userContent.css   entry points
configuration/user.js              prefs the theme needs
theme/
  breeze-theme.css                 imports everything
  variables.css                    Breeze metrics
  colors/  light, dark, derived, kde (generated)
  parts/   firefox-tokens, toolbox, tabsbar, buttons, urlbar, popups,
           findbar, sidebar, csd, + optional parts
  pages/   about: pages, private browsing
  icons/   Breeze window-button glyphs (only used with Firefox's own title bar)
scripts/   install.sh, sync-kde-colors.sh
```

## Dark title bar

KWin draws the title bar using the system colour scheme. If Plasma uses a light
scheme and only Firefox is dark, add a window rule: *System Settings → Window
Management → Window Rules → Add New*, match window class `firefox`, then set
*Titlebar color scheme* to *Force → Breeze Dark*.

## Client-side title bar

The default is KWin's own title bar (`browser.tabs.inTitlebar = 0`), which is what
KDE apps use. If you turn on Firefox's title bar in *Customize Toolbar*, `parts/csd.css`
draws the window buttons as Breeze decoration buttons.
