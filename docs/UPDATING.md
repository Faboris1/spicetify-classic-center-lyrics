# Updating selectors after a Spotify build change

All routes, selectors, and keybindings are in the `CONFIG` object at the top of [`classicCenterLyrics.js`](../classicCenterLyrics.js).

## 1. Spicetify stopped loading after an update

Spotify replaces `Apps\xpui` when it updates. Re-apply with:

```bash
spicetify backup apply
```

## 2. Inspecting the UI in DevTools

1. Enable DevTools once:
   ```bash
   spicetify enable-devtools
   spicetify apply
   ```
2. Press `Ctrl + Shift + I` (`Cmd + Option + I` on macOS) inside Spotify.
3. In Console, inspect `window.__classicCenterLyrics` or turn on debug logging temporarily:
   ```js
   window.__classicCenterLyrics.config.debug = true
   ```

## 3. `CONFIG` fields

| Key | What to check in DevTools |
|---|---|
| `lyricsRoute` | Whether `Spicetify.Platform.History.push("/lyrics")` still opens center lyrics |
| `lyricsButtonSelector` | Mic button selector in the bottom bar (`data-testid` or `aria-label`) |
| `rightPanelLyricsSectionSelector` | Lyrics preview card inside the right Now Playing panel (`data-testid`) |
| `rightPanelLyricsSkeletonInnerClass` | Minified class on the loading skeleton inside the right panel (set `""` to disable) |
| `nativeShortcut` | Shortcut object (`key`, `shiftKey`, `ctrlKey`, `altKey`, `metaKey`) |

After editing `classicCenterLyrics.js`, run `spicetify apply`.
