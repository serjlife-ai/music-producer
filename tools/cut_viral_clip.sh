#!/usr/bin/env bash
set -euo pipefail

# Нарезка 15-25s вирусного хука для Reels / TikTok / Shorts из мастера.
# Использование:
#   bash tools/cut_viral_clip.sh <мастер_файл> <старт_сек> <длина_сек> <выходной_префикс> [--hall]

if [[ $# -lt 4 ]]; then
  echo "Использование: bash tools/cut_viral_clip.sh <файл> <старт_сек> <длина_сек> <префикс> [--hall]" >&2
  exit 1
fi

INPUT="$1"
START="$2"
DURATION="$3"
OUT_PREFIX="$4"
HALL_MODE="${5:-}"

if [[ ! -f "$INPUT" ]]; then
  echo "Файл не найден: $INPUT" >&2
  exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "Не найден ffmpeg." >&2
  exit 1
fi

FADE_OUT_START=$(python3 -c "print(max(0.0, float('$DURATION') - 0.15))")
BASE_FILTER="afade=t=in:st=0:d=0.03,afade=t=out:st=${FADE_OUT_START}:d=0.15"

if [[ "$HALL_MODE" == "--hall" ]]; then
  FILTER="${BASE_FILTER},aecho=0.8:0.88:45|75:0.18|0.12"
else
  FILTER="$BASE_FILTER"
fi

OUT_WAV="${OUT_PREFIX}.wav"
OUT_MP3="${OUT_PREFIX}.mp3"

ffmpeg -y -hide_banner -loglevel error -ss "$START" -t "$DURATION" -i "$INPUT" \
  -af "$FILTER" -ar 44100 -ac 2 -c:a pcm_s16le "$OUT_WAV"

ffmpeg -y -hide_banner -loglevel error -i "$OUT_WAV" \
  -ar 44100 -ac 2 -c:a libmp3lame -b:a 320k "$OUT_MP3"

echo "Клип нарезан (${START}s -> +${DURATION}s):"
echo "  WAV: $OUT_WAV"
echo "  MP3: $OUT_MP3"
