# Шпаргалка по Suno (`v5` / `v6` / `Custom Mode`)

Короткая памятка, чтобы не терять кредиты на глупых ошибках модели.

---

## 1. Настройки, которые решают всё

| Параметр | Для теста хука (20–40s) | Для полного трека (>2:00) | Зачем |
|---|---|---|---|
| **Mode** | `Custom / Advanced` | `Custom / Advanced` | Simple Mode сам переписывает текст и промпт |
| **Model** | `v6` (или `v5`) | `v6` / `v6-wild` | `v6-wild` даёт более живой, менее прилизанный вокал |
| **Variety** | **`Off`** | **`Off`** | Любое другое значение заставляет Suno переписывать твой Style Box |
| **Max Mode** | `Off` | **`On`** | Для треков длиннее 2 минут и при работе с Persona/Voice |
| **Weirdness / Style** | `45 / 70` | `45 / 70` | Баланс между точностью стиля и живостью мелодии |
| **Persona Audio Influence** | — | `0.70–0.85` | Держит голос одного артиста без копирования старого трека 1-в-1 |

---

## 2. Порядок в `Style Box` (до 10–12 дескрипторов)

**Правило №1: Вокал всегда ПЕРВЫМ.**

```text
[Вокал и подача], [жанр], [инструменты], [арка динамики], [тональность и BPM], [пространство/продакшен]
```

**Хорошо:**
> `21-year-old modern male pop vocal, tender crystal-clean delivery rising into raw emotional belt. Acoustic-to-stadium pop ballad, fingerpicked steel-string guitar intro, explosive arena drums and warm bass drop on chorus, D minor, 126 BPM, wide concert reverb.`

**Плохо:**
- Ставить инструменты в начало (`Acoustic guitar, drums...` — вокал теряет приоритет).
- Писать имена реальных артистов (`in the style of...` — Suno блокирует или коверкает).
- Добавлять в молодой поп/R&B слова `baritone`, `blues`, `smoky`, `gravel` — голос резко стареет до 45–50 лет.
- Писать только `high, angelic, falsetto` без опоры — голос становится писклявым.

*Если используешь сохранённую **Suno Persona / Voice** — убери лишние общие слова про пол/возраст из Style Box и оставь динамику, темп и инструменты.*

---

## 3. Синтаксис `Lyrics Box`

1. **Ноль круглых скобок `(...)`!**
   Suno почти всегда пропевает всё, что написано в круглых скобках (включая `(guitar solo)` или `(whisper)`).
2. **Все указания — в квадратных скобках в теге секции (`<= 3` подсказок на тег):**
   - `[Intro - fingerpicked acoustic guitar]`
   - `[Verse 1 - intimate close-mic vocal]`
   - `[Pre-Chorus - tension building, soft drums]`
   - `[Chorus - raw youthful belt, stadium drop]`
   - `[Bridge - stripped piano, aching delivery]`
   - `[Outro - clean acoustic chord]`
3. **Фонетика и распевы:**
   - Омографы пиши так, как они звучат: `live` → `liv` или `laiv`, `read` → `reed` или `red`, `tear` → `teer` или `tair`.
   - Распев открытых гласных задавай дефисами: `so-o-oul`, `staaay`, `me-e-ee`, `ho-o-old`.

---

## 4. `Exclude Styles` (максимум 2–4 сухих тега)

Не пиши длинные предложения в исключения. Только короткие теги:
- Для чистого молодого поп/R&B: `deep old voice, blues soul, operatic, squeaky falsetto`
- Для чистой акустики: `drums, electric guitar, synth, heavy bass`
- Для мрачного электронного вайба: `happy, acoustic guitar, country, brass`
