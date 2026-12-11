# Updating Classic Center Lyrics for New Spotify Builds

Every selector, route, and shortcut used by this extension lives in the `CONFIG` object at the top of [`classicCenterLyrics.js`](../classicCenterLyrics.js).

## 1. Spotify just updated and Spicetify disappeared

Spotify overwrites `Apps\xpui` on auto-update. Re-apply Spicetify with:

```bash
spicetify backup apply
```

## 2. How to inspect what changed in DevTools

1. Enable DevTools in Spicetify (once):
   ```bash
   spicetify enable-devtools
   spicetify apply
   ```
2. Open Spotify and press `Ctrl + Shift + I` (`Cmd + Option + I` on macOS).
3. In the Console tab, check the runtime helper:
   ```js
   window.__classicCenterLyrics
   ```
4. To enable verbose logging temporarily in DevTools:
   ```js
   window.__classicCenterLyrics.config.debug = true
   ```

## 3. What to update in `CONFIG` if Spotify changes the UI

| `CONFIG` key | Purpose | What to look for in DevTools Elements |
|---|---|---|
| `lyricsRoute` | Native center lyrics URL path | Check if `Spicetify.Platform.History.push("/lyrics")` still opens center lyrics |
| `lyricsButtonSelector` | Bottom bar microphone button | Inspect the mic icon button (`data-testid` or `aria-label`) |
| `rightPanelLyricsSectionSelector` | Right-sidebar lyrics preview card | Inspect the lyrics card inside the right Now Playing panel (`data-testid`) |
| `rightPanelLyricsSkeletonInnerClass` | Optional loading skeleton class | Set to `""` if Spotify renamed the minified class or if it is no longer needed |
| `nativeShortcut` | Shortcut for Spotify's default view | Change `key` / `shiftKey` / `ctrlKey` / `altKey` / `metaKey` as desired |

After editing `classicCenterLyrics.js`, run:

```bash
spicetify apply
```
