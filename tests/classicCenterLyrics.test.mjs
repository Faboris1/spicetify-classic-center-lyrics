import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";

const EXTENSION_PATH = path.resolve("classicCenterLyrics.js");
const EXTENSION_CODE = fs.readFileSync(EXTENSION_PATH, "utf8");

function createMockEnvironment(initialPath = "/playlist/123") {
  const listeners = {
    document: new Map(),
  };
  const headChildren = [];
  let currentIndex = 0;
  const entries = [{ pathname: initialPath, search: "" }];
  let historyListener = null;

  class MockElement {
    constructor(tagName, attrs = {}) {
      this.tagName = tagName.toUpperCase();
      this.id = attrs.id || "";
      this.disabled = Boolean(attrs.disabled);
      this.attributes = { ...attrs };
      this.textContent = "";
      this.removed = false;
      this.nativeClickCount = 0;
    }

    getAttribute(name) {
      return Object.prototype.hasOwnProperty.call(this.attributes, name)
        ? String(this.attributes[name])
        : null;
    }

    setAttribute(name, value) {
      this.attributes[name] = String(value);
      if (name === "id") this.id = String(value);
    }

    matches(selector) {
      if (selector.includes("input") && ["INPUT", "TEXTAREA", "SELECT"].includes(this.tagName)) {
        return true;
      }
      if (
        selector.includes("contenteditable") &&
        (this.attributes.contenteditable === "" || this.attributes.contenteditable === "true")
      ) {
        return true;
      }
      if (selector === '[data-testid="lyrics-button"]') {
        return this.attributes["data-testid"] === "lyrics-button";
      }
      return false;
    }

    closest(selector) {
      if (this.matches(selector)) return this;
      return null;
    }

    remove() {
      this.removed = true;
      const idx = headChildren.indexOf(this);
      if (idx >= 0) headChildren.splice(idx, 1);
    }

    click() {
      const ev = dispatchDocumentEvent("click", {
        target: this,
        shiftKey: false,
      });
      if (!ev.defaultPrevented) {
        this.nativeClickCount += 1;
      }
    }
  }

  const micButton = new MockElement("button", {
    "data-testid": "lyrics-button",
  });

  const history = {
    get location() {
      return entries[currentIndex];
    },
    get index() {
      return currentIndex;
    },
    get entries() {
      return entries;
    },
    push(target) {
      const pathname = typeof target === "string" ? target : target.pathname;
      entries.splice(currentIndex + 1);
      entries.push({ pathname, search: "" });
      currentIndex = entries.length - 1;
      if (historyListener) historyListener(this.location);
    },
    goBack() {
      if (currentIndex > 0) {
        currentIndex -= 1;
        if (historyListener) historyListener(this.location);
      }
    },
    listen(fn) {
      historyListener = fn;
      return () => {
        if (historyListener === fn) historyListener = null;
      };
    },
  };

  function dispatchDocumentEvent(type, init = {}) {
    const event = {
      type,
      target: init.target || null,
      key: init.key || "",
      shiftKey: Boolean(init.shiftKey),
      ctrlKey: Boolean(init.ctrlKey),
      altKey: Boolean(init.altKey),
      metaKey: Boolean(init.metaKey),
      repeat: Boolean(init.repeat),
      defaultPrevented: false,
      propagationStopped: false,
      preventDefault() {
        this.defaultPrevented = true;
      },
      stopPropagation() {
        this.propagationStopped = true;
      },
      stopImmediatePropagation() {
        this.propagationStopped = true;
      },
    };

    const set = listeners.document.get(type);
    if (set) {
      for (const fn of [...set]) {
        fn(event);
        if (event.propagationStopped) break;
      }
    }
    return event;
  }

  const document = {
    head: {
      appendChild(el) {
        headChildren.push(el);
        return el;
      },
    },
    getElementById(id) {
      return headChildren.find((el) => el.id === id) || null;
    },
    createElement(tag) {
      return new MockElement(tag);
    },
    querySelector(selector) {
      if (selector === '[data-testid="lyrics-button"]') {
        return micButton;
      }
      return null;
    },
    addEventListener(type, fn) {
      if (!listeners.document.has(type)) listeners.document.set(type, new Set());
      listeners.document.get(type).add(fn);
    },
    removeEventListener(type, fn) {
      listeners.document.get(type)?.delete(fn);
    },
  };

  const windowObj = {
    Spicetify: {
      Platform: {
        History: history,
      },
    },
  };

  const sandbox = {
    window: windowObj,
    document,
    Element: MockElement,
    console,
    setTimeout,
    clearTimeout,
  };
  windowObj.window = windowObj;

  return {
    sandbox,
    window: windowObj,
    document,
    history,
    micButton,
    headChildren,
    listeners,
    MockElement,
    dispatchDocumentEvent,
  };
}

async function bootExtension(env) {
  vm.runInNewContext(EXTENSION_CODE, env.sandbox);
  await new Promise((resolve) => setTimeout(resolve, 20));
  return env.window.__classicCenterLyrics;
}

test("initializes styles and exposes runtime API", async () => {
  const env = createMockEnvironment();
  const api = await bootExtension(env);

  assert.equal(api.initialized, true);
  assert.equal(api.version, "1.0.0");

  const styleEl = env.document.getElementById("classic-center-lyrics-style");
  assert.ok(styleEl, "style tag must be injected");
  assert.match(styleEl.textContent, /\[data-testid="lyrics-npv-section"\]/);
  assert.match(styleEl.textContent, /display:\s*none\s*!important/);
});

test("prevents duplicate initialization when loaded twice", async () => {
  const env = createMockEnvironment();
  await bootExtension(env);

  const clickCountBefore = env.listeners.document.get("click").size;
  const keydownCountBefore = env.listeners.document.get("keydown").size;

  await bootExtension(env);

  assert.equal(env.listeners.document.get("click").size, clickCountBefore);
  assert.equal(env.listeners.document.get("keydown").size, keydownCountBefore);
});

test("clicking mic button toggles centered /lyrics and navigates back", async () => {
  const env = createMockEnvironment("/album/abc");
  await bootExtension(env);

  const firstClick = env.dispatchDocumentEvent("click", { target: env.micButton });
  assert.equal(firstClick.defaultPrevented, true);
  assert.equal(firstClick.propagationStopped, true);
  assert.equal(env.history.location.pathname, "/lyrics");
  assert.equal(env.micButton.nativeClickCount, 0);

  const secondClick = env.dispatchDocumentEvent("click", { target: env.micButton });
  assert.equal(secondClick.defaultPrevented, true);
  assert.equal(env.history.location.pathname, "/album/abc");
});

test("ignores disabled mic button", async () => {
  const env = createMockEnvironment("/album/abc");
  await bootExtension(env);

  env.micButton.disabled = true;
  const ev = env.dispatchDocumentEvent("click", { target: env.micButton });
  assert.equal(ev.defaultPrevented, false);
  assert.equal(env.history.location.pathname, "/album/abc");

  env.micButton.disabled = false;
  env.micButton.setAttribute("aria-disabled", "true");
  const ev2 = env.dispatchDocumentEvent("click", { target: env.micButton });
  assert.equal(ev2.defaultPrevented, false);
  assert.equal(env.history.location.pathname, "/album/abc");
});

test("Shift+Click passes through to Spotify's native handler", async () => {
  const env = createMockEnvironment("/album/abc");
  await bootExtension(env);

  const ev = env.dispatchDocumentEvent("click", {
    target: env.micButton,
    shiftKey: true,
  });

  assert.equal(ev.defaultPrevented, false);
  assert.equal(ev.propagationStopped, false);
  assert.equal(env.history.location.pathname, "/album/abc");
});

test("Shift+End triggers native lyrics once and leaves /lyrics if active", async () => {
  const env = createMockEnvironment("/playlist/xyz");
  await bootExtension(env);

  // Open center /lyrics first
  env.dispatchDocumentEvent("click", { target: env.micButton });
  assert.equal(env.history.location.pathname, "/lyrics");

  // Press Shift+End
  const keyEv = env.dispatchDocumentEvent("keydown", {
    key: "End",
    shiftKey: true,
    target: new env.MockElement("div"),
  });

  assert.equal(keyEv.defaultPrevented, true);
  assert.equal(keyEv.propagationStopped, true);
  assert.equal(env.history.location.pathname, "/playlist/xyz");
  assert.equal(env.micButton.nativeClickCount, 1);

  // Subsequent normal click still intercepts properly
  env.dispatchDocumentEvent("click", { target: env.micButton });
  assert.equal(env.history.location.pathname, "/lyrics");
});

test("Shift+End is ignored inside editable inputs", async () => {
  const env = createMockEnvironment("/search");
  await bootExtension(env);

  for (const tag of ["input", "textarea"]) {
    const inputEl = new env.MockElement(tag);
    const keyEv = env.dispatchDocumentEvent("keydown", {
      key: "End",
      shiftKey: true,
      target: inputEl,
    });
    assert.equal(keyEv.defaultPrevented, false);
    assert.equal(env.micButton.nativeClickCount, 0);
  }

  const editableDiv = new env.MockElement("div", { contenteditable: "true" });
  const keyEvEditable = env.dispatchDocumentEvent("keydown", {
    key: "End",
    shiftKey: true,
    target: editableDiv,
  });
  assert.equal(keyEvEditable.defaultPrevented, false);
  assert.equal(env.micButton.nativeClickCount, 0);
});

test("destroy() removes injected styles and detaches listeners", async () => {
  const env = createMockEnvironment("/home");
  const api = await bootExtension(env);

  api.destroy();

  assert.equal(api.initialized, false);
  assert.equal(env.document.getElementById("classic-center-lyrics-style"), null);
  assert.equal(env.listeners.document.get("click").size, 0);
  assert.equal(env.listeners.document.get("keydown").size, 0);
});
