<div align="center">

# Classic Center Lyrics

**English** | [Русский](./README.ru.md)

Brings back Spotify Desktop's centered `/lyrics` view on mic click while keeping Canvas and album art visible on the right.

[![License: MIT](https://img.shields.io/badge/License-MIT-1DB954.svg)](./LICENSE)
[![CI](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml/badge.svg)](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Faboris1/spicetify-classic-center-lyrics?color=1DB954&label=Release)](https://github.com/Faboris1/spicetify-classic-center-lyrics/releases)
[![Spicetify](https://img.shields.io/badge/Spicetify-Extension-1DB954?logo=spotify&logoColor=white)](https://spicetify.app/)
[![Spotify](https://img.shields.io/badge/Spotify-1.3.13%2B-191414?logo=spotify&logoColor=1DB954)](#)

![Classic Center Lyrics](./assets/preview.png)

</div>

---

Recent Spotify Desktop builds (`1.3.13+`) hardcoded the new Now Playing lyrics behavior, so old experimental-flag tweaks like `enableLyricsVariationsInNPV` no longer work. The `/lyrics` route itself is still built into the client, though—this script simply points the mic button back to `/lyrics`, hides `[data-testid="lyrics-npv-section"]` and its loading skeleton on the right, and keeps `Shift + End` (or `Shift + Click`) mapped to Spotify's default view.

## Install

Requires standard desktop Spotify from [spotify.com](https://www.spotify.com/download/) (the Microsoft Store package is not supported by Spicetify).

### Spicetify Marketplace

1. Open **Marketplace** in Spotify and go to **Extensions**.
2. Switch the sort dropdown from **Stars** to **Newest** or **Last Updated** (Marketplace only fetches page 1 sorted by stars and filters already-loaded cards, so new extensions with few stars won't appear in search until you switch the sort order).
3. Find **Classic Center Lyrics** and click **Install**.

### Windows (PowerShell or `.bat`)

```powershell
iwr -useb https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1 | iex
```

Or grab `Install-Classic-Lyrics.bat` from the [Releases](https://github.com/Faboris1/spicetify-classic-center-lyrics/releases) page and double-click it. The script installs Spicetify if missing, copies `classicCenterLyrics.js`, and runs `spicetify apply`.

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.sh | sh
```

<details>
<summary>Manual install</summary>

1. Download [`classicCenterLyrics.js`](./classicCenterLyrics.js) (or get it from [Releases](https://github.com/Faboris1/spicetify-classic-center-lyrics/releases)).
2. Put it into your Spicetify `Extensions` folder (`spicetify path userdata`).
3. Enable and apply:
   ```bash
   spicetify config extensions classicCenterLyrics.js
   spicetify apply
   ```
   If Spotify just updated, run `spicetify backup apply` instead.

</details>

## Controls

| Input | What it does |
|---|---|
| **Click mic button** | Toggles Spotify's centered `/lyrics` page |
| **`Shift + End`** | Triggers Spotify's default lyrics view (ignored inside text inputs) |
| **`Shift + Click` mic** | Passes the click through to Spotify's default handler |

## After a Spotify update

Spotify overwrites patched files when it updates itself. Re-apply with:

```bash
spicetify backup apply
```

On Windows you can also run the installer and pick `[2] Re-apply after Spotify update`. If Spotify changes its DOM selectors or route in a future release, see [docs/UPDATING.md](./docs/UPDATING.md) — everything is grouped in the `CONFIG` object at the top of [`classicCenterLyrics.js`](./classicCenterLyrics.js).

## Uninstall

- **Windows PowerShell:**
  ```powershell
  iwr -useb https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1 -OutFile "$env:TEMP\ccl.ps1"; & "$env:TEMP\ccl.ps1" -Uninstall
  ```
- **macOS / Linux:**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.sh | sh -s -- --uninstall
  ```
- **Manual:**
  ```bash
  spicetify config extensions classicCenterLyrics.js-
  spicetify apply
  ```

## License

[MIT](./LICENSE) — Doni Moore ([@Faboris1](https://github.com/Faboris1))
