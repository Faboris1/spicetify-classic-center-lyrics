<div align="center">

# Classic Center Lyrics

[English](./README.md) | **Русский**

Возвращает **классический центральный экран `/lyrics`** в десктопном Spotify, убирает дублирующее превью текста из правой панели (сохраняя **Canvas и обложку трека**) и оставляет быстрый вызов нового стандартного режима по `Shift + End`.

[![License: MIT](https://img.shields.io/badge/License-MIT-1DB954.svg)](./LICENSE)
[![CI](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml/badge.svg)](https://github.com/Faboris1/spicetify-classic-center-lyrics/actions/workflows/ci.yml)
[![Spicetify](https://img.shields.io/badge/Spicetify-Extension-1DB954?logo=spotify&logoColor=white)](https://spicetify.app/)
[![Проверено на Spotify](https://img.shields.io/badge/Spotify-1.3.13%2B-191414?logo=spotify&logoColor=1DB954)](#)

![Classic Center Lyrics Preview](./assets/preview.png)

</div>

---

## Зачем это нужно

В последних обновлениях Spotify убрал классическую страницу текста по центру: кнопка микрофона стала открывать либо полноэкранный режим, либо правую панель — из-за чего нельзя одновременно смотреть **Canvas / обложку** справа и читать текст посередине.

> **Почему старые фиксы перестали работать:** Утилиты, меняющие скрытый A/B-флаг `enableLyricsVariationsInNPV` на `"CONTROL"`, больше не срабатывают на актуальных версиях Spotify (`1.3.13+`), так как новый UI правой панели и кнопки зашит в код напрямую.
>
> **Как работает Classic Center Lyrics:** Внутри клиента Spotify всё ещё жив нативный центральный маршрут `/lyrics`. Наше лёгкое расширение для Spicetify перенаправляет клик по микрофону на `/lyrics`, начисто скрывает дублирующую карточку превью текста справа (`[data-testid="lyrics-npv-section"]`) без пустых отступов и оставляет `Shift + End` для вызова нового режима Spotify.

---

## Возможности

- **Классический экран `/lyrics` по центру** по обычному клику на иконку микрофона (повторный клик возвращает назад).
- **Никакого двойного текста:** скрывает карточку превью и её скелетон загрузки из правой панели *Now Playing*.
- **Canvas и обложка справа остаются видимыми**, пока вы читаете текст посередине.
- **Стандартный режим Spotify по `Shift + End`** (или `Shift + клик` по микрофону).
- **Без сторонних серверов и тяжеловесных тем:** использует родной рендерер Spotify, нативные цвета от обложки, автоскролл и перемотку по клику на строку.
- **Легко обновлять:** все маршруты, селекторы и клавиши вынесены в один объект `CONFIG` в начале [`classicCenterLyrics.js`](./classicCenterLyrics.js).

---

## Установка

> **Требование:** Обычный десктопный Spotify с [spotify.com](https://www.spotify.com/download/) (версия из Microsoft Store не поддерживается Spicetify).

### Способ 1: Spicetify Marketplace (в 1 клик внутри Spotify)

1. Откройте **Marketplace** в Spotify (через [Spicetify](https://spicetify.app/)).
2. Найдите **Classic Center Lyrics** во вкладке **Extensions**.
3. Нажмите **Install**.

### Способ 2: Windows (двойной клик или 1 строка в PowerShell)

**Одна команда в PowerShell** (при необходимости сама установит Spicetify, скачает расширение и пропатчит Spotify):

```powershell
iwr -useb https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1 | iex
```

Либо скачайте [`Install-Classic-Lyrics.bat`](./Install-Classic-Lyrics.bat) и запустите **двойным кликом**.

### Способ 3: macOS / Linux (1 строка в терминале)

```bash
curl -fsSL https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.sh | sh
```

<details>
<summary>Ручная установка (любая ОС)</summary>

1. Скачайте [`classicCenterLyrics.js`](./classicCenterLyrics.js).
2. Положите файл в папку `Extensions` вашего Spicetify (путь подскажет команда `spicetify path userdata`).
3. Подключите и примените:
   ```bash
   spicetify config extensions classicCenterLyrics.js
   spicetify apply
   ```
   *(Если Spotify недавно обновился, используйте `spicetify backup apply`.)*

</details>

---

## Управление

| Действие | Результат |
|---|---|
| **Клик по микрофону** | Открывает / закрывает родной центральный экран `/lyrics` |
| **`Shift + End`** | Открывает стандартный (новый) вариант текста Spotify *(не мешает при вводе текста в поиске)* |
| **`Shift + клик` по микрофону** | То же самое — пропускает клик к стандартному обработчику Spotify |

---

## После обновления Spotify

Когда Spotify обновится до новой версии, достаточно заново применить патч одной командой:

```bash
spicetify backup apply
```

*(В Windows также можно запустить установщик и выбрать пункт **`[2] Re-apply after Spotify update`**.)*

Если в будущем Spotify изменит внутренние селекторы, подробная инструкция по обновлению `CONFIG` есть в [`docs/UPDATING.md`](./docs/UPDATING.md).

---

## Удаление в 1 клик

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

---

## Автор и лицензия

Создано **Doni Moore** ([@Faboris1](https://github.com/Faboris1)).  
Распространяется под лицензией [MIT](./LICENSE).
