#!/usr/bin/env bash
set -euo pipefail

# Двухпроходный стриминговый мастеринг под -14.0 LUFS / -1.0 dBTP (Spotify / Apple Music).
# Использование: bash tools/master_lufs.sh <входной_файл> [выходной_префикс]

if [[ $# -lt 1 ]]; then
  echo "Использование: bash tools/master_lufs.sh <входной_файл> [выходной_префикс]" >&2
  exit 1
fi

INPUT="$1"
if [[ ! -f "$INPUT" ]]; then
  echo "Файл не найден: $INPUT" >&2
  exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "Не найден ffmpeg. Установите: brew install ffmpeg (macOS) или apt install ffmpeg (Linux)" >&2
  exit 1
fi

STEM="${INPUT%.*}"
OUT_PREFIX="${2:-${STEM}_master}"
OUT_WAV="${OUT_PREFIX}.wav"
OUT_MP3="${OUT_PREFIX}.mp3"

echo "Проход 1/2: замер громкости $INPUT ..."
STATS_JSON=$(
  ffmpeg -hide_banner -i "$INPUT" \
    -af "loudnorm=I=-14.0:TP=-1.0:LRA=11:print_format=json" \
    -f null - 2>&1 | python3 -c '
import sys, re, json
text = sys.stdin.read()
m = re.search(r"\{\s*\"input_i\"\s*:\s*.*?\}", text, re.DOTALL)
if not m:
    sys.exit(1)
print(m.group(0))
'
)

read -r MEAS_I MEAS_TP MEAS_LRA MEAS_THRESH OFFSET < <(
  python3 -c '
import sys, json
d = json.loads(sys.argv[1])
print(d["input_i"], d["input_tp"], d["input_lra"], d["input_thresh"], d["target_offset"])
' "$STATS_JSON"
)

echo "Измерено: I=${MEAS_I} LUFS, TP=${MEAS_TP} dBTP, LRA=${MEAS_LRA} LU"
echo "Проход 2/2: рендер WAV (44.1kHz/16-bit) и MP3 (320 kbps) ..."

FILTER="loudnorm=I=-14.0:TP=-1.0:LRA=11:measured_I=${MEAS_I}:measured_TP=${MEAS_TP}:measured_LRA=${MEAS_LRA}:measured_thresh=${MEAS_THRESH}:offset=${OFFSET}:linear=true:print_format=summary"

ffmpeg -y -hide_banner -loglevel error -i "$INPUT" \
  -af "$FILTER" -ar 44100 -ac 2 -c:a pcm_s16le "$OUT_WAV"

ffmpeg -y -hide_banner -loglevel error -i "$OUT_WAV" \
  -ar 44100 -ac 2 -c:a libmp3lame -b:a 320k "$OUT_MP3"

echo "Готово:"
echo "  WAV: $OUT_WAV"
echo "  MP3: $OUT_MP3"
