#!/usr/bin/env python3
"""Локальный DSP-анализатор аудио (длительность, громкость LUFS, LRA, True Peak, BPM/ключ)."""

from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path


def run_cmd(cmd: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, capture_output=True, text=True, check=False)


def probe_audio(path: Path) -> dict:
    proc = run_cmd([
        "ffprobe",
        "-v", "error",
        "-show_entries", "format=duration,bit_rate:stream=sample_rate,channels,codec_name",
        "-of", "json",
        str(path),
    ])
    if proc.returncode != 0:
        raise RuntimeError(f"ffprobe error: {proc.stderr.strip()}")
    return json.loads(proc.stdout)


def measure_loudness(path: Path) -> dict | None:
    proc = run_cmd([
        "ffmpeg",
        "-hide_banner",
        "-i", str(path),
        "-af", "loudnorm=I=-14.0:TP=-1.0:LRA=11:print_format=json",
        "-f", "null",
        "-",
    ])
    match = re.search(r"\{\s*\"input_i\"\s*:\s*.*?\}", proc.stderr, re.DOTALL)
    if not match:
        return None
    try:
        return json.loads(match.group(0))
    except json.JSONDecodeError:
        return None


def detect_bpm_and_key(path: Path) -> tuple[float, str] | None:
    try:
        import librosa  # type: ignore
        import numpy as np  # type: ignore
    except ImportError:
        return None

    y, sr = librosa.load(str(path), mono=True, duration=90.0)
    tempo, _ = librosa.beat.beat_track(y=y, sr=sr)
    bpm = float(np.atleast_1d(tempo)[0])

    chroma = librosa.feature.chroma_cqt(y=y, sr=sr)
    chroma_mean = chroma.mean(axis=1)
    notes = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    major_profile = np.array([6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88])
    minor_profile = np.array([6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17])

    best_score = -1e9
    best_key = "Unknown"
    for i, note in enumerate(notes):
        maj = float(np.corrcoef(chroma_mean, np.roll(major_profile, i))[0, 1])
        if maj > best_score:
            best_score = maj
            best_key = f"{note} major"
        min_ = float(np.corrcoef(chroma_mean, np.roll(minor_profile, i))[0, 1])
        if min_ > best_score:
            best_score = min_
            best_key = f"{note} minor"
    return bpm, best_key


def main() -> int:
    if len(sys.argv) < 2:
        print("Использование: python3 tools/audio_analyze.py <путь_к_wav_или_mp3>", file=sys.stderr)
        return 1

    path = Path(sys.argv[1]).expanduser().resolve()
    if not path.is_file():
        print(f"Файл не найден: {path}", file=sys.stderr)
        return 1

    info = probe_audio(path)
    fmt = info.get("format", {})
    streams = [s for s in info.get("streams", []) if s.get("sample_rate")]
    stream = streams[0] if streams else {}

    duration = float(fmt.get("duration", 0) or 0)
    sample_rate = stream.get("sample_rate", "?")
    channels = stream.get("channels", "?")
    codec = stream.get("codec_name", "?")

    print(f"Файл: {path.name}")
    print(f"Длительность: {duration:.2f}s | Формат: {codec}, {sample_rate} Hz, {channels} ch")

    loud = measure_loudness(path)
    if loud:
        print(
            "Громкость: "
            f"Integrated={loud.get('input_i')} LUFS | "
            f"TruePeak={loud.get('input_tp')} dBTP | "
            f"LRA={loud.get('input_lra')} LU"
        )
    else:
        print("Громкость: не удалось замерить (проверьте ffmpeg)")

    tk = detect_bpm_and_key(path)
    if tk:
        bpm, key = tk
        print(f"Оценка темпа и ключа (librosa): ~{bpm:.1f} BPM | {key}")
    else:
        print("Оценка BPM/ключа: пропущено (опционально: pip install librosa numpy)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
