#!/usr/bin/env bash
set -euo pipefail

# Развёртывание агента «Музыкальный продюсер» в рабочей папке.
# Безопасно для повторного запуска: не затирает заполненные файлы артиста.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FORCE=0
if [[ "${1:-}" == "--force" ]]; then
  FORCE=1
fi

echo "=== Настройка агента «Музыкальный продюсер» ==="
echo "Папка: $ROOT_DIR"

# 1. Правила агента для Claude Code / Codex / Gemini CLI / Antigravity
if [[ ! -f "$ROOT_DIR/CLAUDE.md" || "$FORCE" -eq 1 ]]; then
  cp "$ROOT_DIR/AGENT-RULES.md" "$ROOT_DIR/CLAUDE.md"
  echo "[OK] Создан CLAUDE.md из AGENT-RULES.md"
else
  echo "[OK] CLAUDE.md уже существует (пропуск)"
fi

if [[ ! -f "$ROOT_DIR/AGENTS.md" || "$FORCE" -eq 1 ]]; then
  cp "$ROOT_DIR/AGENT-RULES.md" "$ROOT_DIR/AGENTS.md"
  echo "[OK] Создан AGENTS.md из AGENT-RULES.md"
else
  echo "[OK] AGENTS.md уже существует (пропуск)"
fi

# 2. Совместимость скиллов с Claude Code (.claude/skills -> .agents/skills)
mkdir -p "$ROOT_DIR/.claude"
if [[ ! -e "$ROOT_DIR/.claude/skills" ]]; then
  if ln -s ../.agents/skills "$ROOT_DIR/.claude/skills" 2>/dev/null; then
    echo "[OK] Подключена ссылка .claude/skills -> .agents/skills"
  else
    cp -R "$ROOT_DIR/.agents/skills" "$ROOT_DIR/.claude/skills"
    echo "[OK] Скопированы скиллы в .claude/skills"
  fi
else
  echo "[OK] .claude/skills уже на месте"
fi

# 3. Шаблоны паспорта артиста и шорт-листа звучания
mkdir -p "$ROOT_DIR/artist" "$ROOT_DIR/tracks"
if [[ ! -f "$ROOT_DIR/artist/ARTIST_BIBLE.md" ]]; then
  cp "$ROOT_DIR/artist/ARTIST_BIBLE.template.md" "$ROOT_DIR/artist/ARTIST_BIBLE.md"
  echo "[OK] Создан черновик artist/ARTIST_BIBLE.md из шаблона"
else
  echo "[OK] artist/ARTIST_BIBLE.md уже существует (не перезаписываю)"
fi

if [[ ! -f "$ROOT_DIR/artist/SONIC_SHORTLIST.md" ]]; then
  cp "$ROOT_DIR/artist/SONIC_SHORTLIST.template.md" "$ROOT_DIR/artist/SONIC_SHORTLIST.md"
  echo "[OK] Создан черновик artist/SONIC_SHORTLIST.md из шаблона"
else
  echo "[OK] artist/SONIC_SHORTLIST.md уже существует (не перезаписываю)"
fi

# 4. Подсчёт скиллов и проверка утилит
SKILL_COUNT=$(find "$ROOT_DIR/.agents/skills" -maxdepth 2 -name "SKILL.md" | wc -l | tr -d ' ')
echo ""
echo "=== Проверка стека ==="
echo "Скиллы (.agents/skills): $SKILL_COUNT шт."

check_cmd() {
  local cmd="$1"
  local label="$2"
  local hint="$3"
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "[OK] $label: $(command -v "$cmd")"
  else
    echo "[WARN] $label не найден ($hint)"
  fi
}

check_cmd git "Git" "нужен для обновлений из GitHub"
check_cmd python3 "Python 3" "нужен для audio_analyze.py и проверки теории"
check_cmd ffmpeg "FFmpeg" "нужен для мастеринга -14 LUFS и нарезки клипов (brew install ffmpeg)"
check_cmd ffprobe "FFprobe" "ставится вместе с ffmpeg"

if command -v python3 >/dev/null 2>&1; then
  if python3 -c "import librosa, numpy" >/dev/null 2>&1; then
    echo "[OK] Python librosa + numpy: доступны (будет определять BPM и тональность)"
  else
    echo "[INFO] librosa не установлен (необязательно; для BPM/тональности: pip install librosa numpy)"
  fi
fi

echo ""
echo "Готово. Открой эту папку в своей нейронке и скажи: «Начинаем настройку артиста»."
