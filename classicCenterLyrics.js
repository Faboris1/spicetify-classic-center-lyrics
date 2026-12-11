// NAME: Classic Center Lyrics
// AUTHOR: Doni Moore (Faboris1)
// VERSION: 1.0.0
// REPOSITORY: https://github.com/Faboris1/spicetify-classic-center-lyrics
// DESCRIPTION: Restores Spotify's classic centered /lyrics view on mic button click, hides the duplicate right-sidebar lyrics preview (keeping Canvas & cover art), and opens the default lyrics view via Shift + End.

(function classicCenterLyrics() {
  "use strict";

  if (window.__classicCenterLyrics?.initialized) {
    return;
  }

  /**
   * Central configuration block.
   * If a future Spotify update renames a selector, route, or skeleton class,
   * update only the values in this object.
   */
  const CONFIG = {
    // Spotify's native center-panel lyrics route
    lyricsRoute: "/lyrics",

    // Fallback route when browser history cannot go back
    fallbackRoute: "/",

    // Selector for the microphone (Lyrics) button in the bottom now-playing bar
    lyricsButtonSelector: '[data-testid="lyrics-button"]',

    // Selector for the duplicate lyrics preview card in the right Now Playing panel
    rightPanelLyricsSectionSelector: '[data-testid="lyrics-npv-section"]',

    // Selectors for the right-sidebar container (used to scope loading skeleton hiding)
    rightPanelContainerSelector: ".Root__right-sidebar, #Desktop_PanelContainer_Id",

    // Optional minified inner class of the right-panel lyrics loading skeleton (Spotify 1.3.13.2972).
    // If this class changes in a future build, update it or set it to "" to disable skeleton hiding.
    rightPanelLyricsSkeletonInnerClass: "Ehah0qCGNQ9sQwFbS5aj",

    // Keyboard shortcut to trigger Spotify's standard (new) lyrics behavior
    nativeShortcut: {
      key: "End",
      shiftKey: true,
      ctrlKey: false,
      altKey: false,
      metaKey: false,
    },

    // Allow Shift + Click on the microphone button to trigger the standard Spotify behavior
    allowShiftClickNative: true,

    // Hide the duplicate lyrics preview card and its skeleton in the right Now Playing panel
    hideRightPanelLyricsPreview: true,

    // Enable verbose console logging for troubleshooting
    debug: false,
  };

  const VERSION = "1.0.0";
  const STYLE_ID = "classic-center-lyrics-style";
  let allowNativeClickOnce = false;
  let lastNonLyricsPath = CONFIG.fallbackRoute;
  let clickHandlerRef = null;
  let keydownHandlerRef = null;
  let unlistenHistoryRef = null;

  function log(...args) {
    if (CONFIG.debug) {
      console.log("[ClassicCenterLyrics]", ...args);
    }
  }

  /**
   * Polls until Spicetify.Platform.History is available.
   */
  function waitForSpicetify(timeoutMs = 15000) {
    return new Promise((resolve, reject) => {
      const start = Date.now();

      function check() {
        const history = window.Spicetify?.Platform?.History;
        if (history && typeof history.push === "function" && history.location) {
          resolve(history);
          return;
        }
        if (Date.now() - start >= timeoutMs) {
          reject(new Error("Timed out waiting for Spicetify.Platform.History"));
          return;
        }
        setTimeout(check, 100);
      }

      check();
    });
  }

  /**
   * Injects or removes CSS rules hiding the right-panel lyrics preview and its loading skeleton.
   */
  function injectStyles() {
    let styleEl = document.getElementById(STYLE_ID);
    if (!CONFIG.hideRightPanelLyricsPreview) {
      if (styleEl) styleEl.remove();
      return;
    }

    const rules = [
      `${CONFIG.rightPanelLyricsSectionSelector} { display: none !important; }`,
    ];

    if (CONFIG.rightPanelLyricsSkeletonInnerClass) {
      rules.push(
        `:is(${CONFIG.rightPanelContainerSelector}) div:has(> .${CONFIG.rightPanelLyricsSkeletonInnerClass}) { display: none !important; }`
      );
    }

    if (!styleEl) {
      styleEl = document.createElement("style");
      styleEl.id = STYLE_ID;
      document.head.appendChild(styleEl);
    }
    styleEl.textContent = rules.join("\n");
  }

  function getPathname(locationLike) {
    return locationLike?.pathname || "";
  }

  function isLyricsPathname(pathname) {
    return (
      pathname === CONFIG.lyricsRoute ||
      pathname.startsWith(CONFIG.lyricsRoute + "/")
    );
  }

  function isOnLyricsPage(history) {
    return isLyricsPathname(getPathname(history.location));
  }

  function updateLastNonLyricsPath(locationLike) {
    const pathname = getPathname(locationLike);
    if (pathname && !isLyricsPathname(pathname)) {
      lastNonLyricsPath = pathname + (locationLike?.search || "");
    }
  }

  function navigateBackFromLyrics(history) {
    const canGoBack =
      (typeof history.index === "number" && history.index > 0) ||
      (Array.isArray(history.entries) && history.entries.length > 1);

    if (canGoBack && typeof history.goBack === "function") {
      log("Navigating back from /lyrics via history.goBack()");
      history.goBack();
      return;
    }

    const fallback = lastNonLyricsPath || CONFIG.fallbackRoute;
    log("Navigating back from /lyrics to fallback:", fallback);
    history.push(fallback);
  }

  function openCenterLyrics(history) {
    if (!isOnLyricsPage(history)) {
      log("Opening center lyrics route:", CONFIG.lyricsRoute);
      history.push(CONFIG.lyricsRoute);
    }
  }

  function isButtonDisabled(btn) {
    return (
      Boolean(btn.disabled) || btn.getAttribute("aria-disabled") === "true"
    );
  }

  function isEditableTarget(target) {
    if (!(target instanceof Element)) return false;
    return (
      target.matches(
        "input, textarea, select, [contenteditable=''], [contenteditable='true']"
      ) || Boolean(target.closest("[contenteditable=''], [contenteditable='true']"))
    );
  }

  function matchesShortcut(event, shortcut) {
    if (!event.key || !shortcut.key) return false;
    return (
      event.key.toLowerCase() === shortcut.key.toLowerCase() &&
      Boolean(event.shiftKey) === Boolean(shortcut.shiftKey) &&
      Boolean(event.ctrlKey) === Boolean(shortcut.ctrlKey) &&
      Boolean(event.altKey) === Boolean(shortcut.altKey) &&
      Boolean(event.metaKey) === Boolean(shortcut.metaKey)
    );
  }

  /**
   * Invokes Spotify's native microphone button handler once without interception.
   */
  function triggerNativeLyrics(history) {
    const btn = document.querySelector(CONFIG.lyricsButtonSelector);
    if (!btn || isButtonDisabled(btn)) {
      log("Native lyrics trigger skipped: button missing or disabled");
      return false;
    }

    if (isOnLyricsPage(history)) {
      navigateBackFromLyrics(history);
    }

    allowNativeClickOnce = true;
    try {
      btn.click();
    } finally {
      setTimeout(() => {
        allowNativeClickOnce = false;
      }, 0);
    }
    log("Triggered standard Spotify lyrics view");
    return true;
  }

  function attachListeners(history) {
    updateLastNonLyricsPath(history.location);
    if (typeof history.listen === "function") {
      const maybeUnlisten = history.listen((location) => {
        updateLastNonLyricsPath(location);
      });
      if (typeof maybeUnlisten === "function") {
        unlistenHistoryRef = maybeUnlisten;
      }
    }

    clickHandlerRef = (event) => {
      const target = event.target;
      const btn = target?.closest?.(CONFIG.lyricsButtonSelector);
      if (!btn || isButtonDisabled(btn)) return;

      if (allowNativeClickOnce) {
        allowNativeClickOnce = false;
        return;
      }

      if (CONFIG.allowShiftClickNative && event.shiftKey) {
        log("Shift+Click detected: passing through to native handler");
        return;
      }

      event.preventDefault();
      event.stopImmediatePropagation();

      if (isOnLyricsPage(history)) {
        navigateBackFromLyrics(history);
      } else {
        openCenterLyrics(history);
      }
    };

    keydownHandlerRef = (event) => {
      if (event.repeat || isEditableTarget(event.target)) return;
      if (!matchesShortcut(event, CONFIG.nativeShortcut)) return;

      event.preventDefault();
      event.stopPropagation();
      triggerNativeLyrics(history);
    };

    document.addEventListener("click", clickHandlerRef, true);
    document.addEventListener("keydown", keydownHandlerRef, true);
  }

  function destroy() {
    if (clickHandlerRef) {
      document.removeEventListener("click", clickHandlerRef, true);
      clickHandlerRef = null;
    }
    if (keydownHandlerRef) {
      document.removeEventListener("keydown", keydownHandlerRef, true);
      keydownHandlerRef = null;
    }
    if (typeof unlistenHistoryRef === "function") {
      unlistenHistoryRef();
      unlistenHistoryRef = null;
    }

    const styleEl = document.getElementById(STYLE_ID);
    if (styleEl) {
      styleEl.remove();
    }

    allowNativeClickOnce = false;
    if (window.__classicCenterLyrics) {
      window.__classicCenterLyrics.initialized = false;
    }
    log("Destroyed cleanly");
  }

  async function init() {
    injectStyles();
    const history = await waitForSpicetify();
    attachListeners(history);

    window.__classicCenterLyrics = {
      version: VERSION,
      initialized: true,
      config: CONFIG,
      openCenterLyrics: () => openCenterLyrics(history),
      triggerNativeLyrics: () => triggerNativeLyrics(history),
      reinjectStyles: injectStyles,
      destroy,
    };

    log("Initialized successfully");
  }

  init().catch((err) => {
    console.warn("[ClassicCenterLyrics] Failed to initialize:", err);
  });
})();
