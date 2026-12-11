<div align="center">

# Classic Center Lyrics

**English** | [Русский](./README.ru.md)

Restore Spotify Desktop's **classic centered `/lyrics` view**, keep **Canvas & album artwork** visible in the right sidebar without a duplicate lyrics box, and still access Spotify's new lyrics view anytime with `Shift + End`.

[![License: MIT](https://img.shields.io/badge/License-MIT-1DB954.svg)](./LICENSE)
[![CI](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml/badge.svg)](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml)
[![Spicetify](https://img.shields.io/badge/Spicetify-Extension-1DB954?logo=spotify&logoColor=white)](https://spicetify.app/)
[![Tested on Spotify](https://img.shields.io/badge/Spotify-1.3.13%2B-191414?logo=spotify&logoColor=1DB954)](#)

![Classic Center Lyrics Preview](./assets/preview.png)

</div>

---

## Why this exists

Recent Spotify Desktop updates replaced the classic centered lyrics page with a right-sidebar lyrics card / forced cinema takeover — hiding your **Canvas** and album artwork when you just want to read lyrics in the center.

> **Why flag-based fixes stopped working:** Older tools that flip the experimental flag `enableLyricsVariationsInNPV` to `"CONTROL"` no longer work on modern Spotify builds (`1.3.13+`), where the new Now Playing View lyrics card and button behavior are hardcoded.
>
> **How Classic Center Lyrics solves it:** Spotify's native `/lyrics` center route is still alive inside the client. This lightweight Spicetify extension routes the mic button back to `/lyrics`, cleanly hides the duplicate right-panel lyrics preview (`[data-testid="lyrics-npv-section"]`) with zero layout gaps, and leaves a shortcut (`Shift + End`) for the new default view.

---

## Features

- **Classic centered `/lyrics` view** on clicking the microphone button (click again to return to the previous page).
- **Zero duplicate lyrics:** hides the lyrics preview card and its loading skeleton in the right Now Playing panel.
- **Canvas & album cover stay visible** on the right while reading lyrics in the center.
- **Instant fallback to Spotify's new mode** via `Shift + End` (or `Shift + Click` on the mic button).
- **Zero external servers or bloat:** ~250 lines of vanilla JS using Spotify's own native `/lyrics` component and colors.
- **Easy to maintain:** every route, selector, and shortcut lives in a single `CONFIG` block at the top of [`classicCenterLyrics.js`](./classicCenterLyrics.js).

---

## Installation

> **Requirement:** Standard desktop Spotify from [spotify.com](https://www.spotify.com/download/) (not the Microsoft Store version).

### Option 1: Spicetify Marketplace (1 click inside Spotify)

1. Open **Marketplace** in Spotify (via [Spicetify](https://spicetify.app/)).
2. Search for **Classic Center Lyrics** in the **Extensions** tab.
3. Click **Install**.

### Option 2: Windows (Double-Click or 1-Line PowerShell)

**One-line PowerShell** (installs Spicetify automatically if needed, downloads the extension, and patches Spotify):

```powershell
iwr -useb https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1 | iex
```

Or download [`Install-Classic-Lyrics.bat`](./Install-Classic-Lyrics.bat) from the repository / Releases and **double-click** it.

### Option 3: macOS / Linux (1-Line Terminal)

```bash
curl -fsSL https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.sh | sh
```

<details>
<summary>Manual installation (any OS)</summary>

1. Download [`classicCenterLyrics.js`](./classicCenterLyrics.js).
2. Place it into your Spicetify `Extensions` folder (run `spicetify path userdata` to find it).
3. Register and apply:
   ```bash
   spicetify config extensions classicCenterLyrics.js
   spicetify apply
   ```
   *(If Spotify recently updated, run `spicetify backup apply` instead.)*

</details>

---

## Controls

| Action | Behavior |
|---|---|
| **Click Mic button** | Opens / closes Spotify's native centered `/lyrics` page |
| **`Shift + End`** | Opens Spotify's standard (new) lyrics view *(ignored while typing in search/inputs)* |
| **`Shift + Click` Mic button** | Same as `Shift + End` — passes click to Spotify's standard handler |

---

## Updating After a Spotify Update

When Spotify updates itself, Spicetify needs one command to re-apply patches:

```bash
spicetify backup apply
```

*(On Windows you can also run the installer and choose **`[2] Re-apply after Spotify update`**.)*

If a future Spotify update changes UI selectors, check [`docs/UPDATING.md`](./docs/UPDATING.md) — updating takes seconds via the `CONFIG` block in [`classicCenterLyrics.js`](./classicCenterLyrics.js).

---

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

---

## Author & License

Created by **Doni Moore** ([@Faboris1](https://github.com/Faboris1)).  
Released under the [MIT License](./LICENSE).
