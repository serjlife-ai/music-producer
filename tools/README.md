# Локальные скрипты `tools/`

Эти утилиты запускает либо твой ИИ-агент сам, либо ты из терминала.

1. **Первичная настройка папки и проверка зависимостей:**
   ```bash
   bash tools/setup.sh
   ```
   Копирует `AGENT-RULES.md` в `CLAUDE.md` и `AGENTS.md`, связывает `.claude/skills`, создаёт шаблоны в `artist/` (не затирая уже заполненные файлы) и проверяет наличие `ffmpeg`, `python3`, `git`.

2. **DSP-замер трека (громкость LUFS, динамический диапазон LRA, True Peak, опционально BPM/ключ):**
   ```bash
   python3 tools/audio_analyze.py tracks/my_track/raw.wav
   ```

3. **Стриминговый мастеринг под `-14.0 LUFS` / `-1.0 dBTP` (Spotify / Apple Music / Яндекс Музыка):**
   ```bash
   bash tools/master_lufs.sh tracks/my_track/raw.wav tracks/my_track/master
   ```
   Создаст `tracks/my_track/master.wav` (44.1 kHz, 16-bit) и `tracks/my_track/master.mp3` (320 kbps).

4. **Нарезка 15–25s вирусных клипов под Reels / TikTok:**
   ```bash
   bash tools/cut_viral_clip.sh tracks/my_track/master.wav 48.0 19.0 tracks/my_track/hook_19s
   ```
   Добавь `--hall` пятым аргументом, если нужен лёгкий эффект концертного зала.
