<div align="center">

# Classic Center Lyrics

[English](./README.md) | **Русский**

Возвращает классический центральный экран `/lyrics` в Spotify по клику на микрофон, сохраняя Canvas и обложку справа.

[![License: MIT](https://img.shields.io/badge/License-MIT-1DB954.svg)](./LICENSE)
[![CI](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml/badge.svg)](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Faboris1/spicetify-classic-center-lyrics?color=1DB954&label=Release)](https://github.com/Faboris1/spicetify-classic-center-lyrics/releases)
[![Spicetify](https://img.shields.io/badge/Spicetify-Extension-1DB954?logo=spotify&logoColor=white)](https://spicetify.app/)
[![Spotify](https://img.shields.io/badge/Spotify-1.3.13%2B-191414?logo=spotify&logoColor=1DB954)](#)

![Classic Center Lyrics](./assets/preview.png)

</div>

---

В актуальных сборках Spotify Desktop (`1.3.13+`) поведение кнопки микрофона и карточки в правой панели зашито напрямую, поэтому старые фиксы через экспериментальный флаг `enableLyricsVariationsInNPV` больше не работают. При этом сам маршрут `/lyrics` в клиенте никуда не делся — расширение перенаправляет клик на `/lyrics`, скрывает `[data-testid="lyrics-npv-section"]` и его скелетон справа, а для вызова стандартного режима Spotify оставляет `Shift + End` (или `Shift + клик`).

## Установка

Нужен обычный десктопный Spotify с [spotify.com](https://www.spotify.com/download/) — версия из Microsoft Store не поддерживается Spicetify.

### Spicetify Marketplace

1. Откройте **Marketplace** в Spotify и перейдите во вкладку **Extensions**.
2. Переключите сортировку со **Stars** на **Newest** или **Last Updated** — по умолчанию Marketplace загружает только первую страницу по звёздам и ищет лишь среди уже загруженных карточек, поэтому новые расширения с малым числом звёзд не видны в поиске сразу.
3. Найдите **Classic Center Lyrics** и нажмите **Install**.

### Windows (PowerShell или `.bat`)

```powershell
iwr -useb https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1 | iex
```

Либо скачайте `Install-Classic-Lyrics.bat` со страницы [Releases](https://github.com/Faboris1/spicetify-classic-center-lyrics/releases) и запустите двойным кликом. Скрипт при необходимости сам поставит Spicetify, скопирует `classicCenterLyrics.js` и выполнит `spicetify apply`.

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.sh | sh
```

<details>
<summary>Ручная установка</summary>

1. Скачайте [`classicCenterLyrics.js`](./classicCenterLyrics.js) (или возьмите из [Releases](https://github.com/Faboris1/spicetify-classic-center-lyrics/releases)).
2. Скопируйте файл в папку `Extensions` (путь подскажет `spicetify path userdata`).
3. Подключите расширение и примените патч:
   ```bash
   spicetify config extensions classicCenterLyrics.js
   spicetify apply
   ```
   Если Spotify недавно обновился, используйте `spicetify backup apply`.

</details>

## Управление

| Действие | Результат |
|---|---|
| **Клик по микрофону** | Открывает / закрывает центральный экран `/lyrics` |
| **`Shift + End`** | Открывает стандартный режим текста Spotify (не срабатывает в полях ввода) |
| **`Shift + клик` по микрофону** | Пропускает клик к стандартному обработчику Spotify |

## После обновления Spotify

При автообновлении Spotify перезаписывает файлы интерфейса, поэтому патч нужно накатить повторно:

```bash
spicetify backup apply
```

В Windows можно также запустить установщик и выбрать `[2] Re-apply after Spotify update`. Если в будущей версии Spotify изменятся селекторы или маршрут, загляните в [docs/UPDATING.md](./docs/UPDATING.md) — все параметры собраны в объекте `CONFIG` в начале [`classicCenterLyrics.js`](./classicCenterLyrics.js).

## Удаление

- **Windows PowerShell:**
  ```powershell
  iwr -useb https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1 -OutFile "$env:TEMP\ccl.ps1"; & "$env:TEMP\ccl.ps1" -Uninstall
  ```
- **macOS / Linux:**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.sh | sh -s -- --uninstall
  ```
- **Вручную:**
  ```bash
  spicetify config extensions classicCenterLyrics.js-
  spicetify apply
  ```

## Лицензия

[MIT](./LICENSE) — Doni Moore ([@Faboris1](https://github.com/Faboris1))
