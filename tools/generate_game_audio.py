#!/usr/bin/env python3
"""Synthesize seamless ambient/cooking audio for The Lake Cabin.

All material is generated here (no sampled commercial libraries). Original
output is dedicated to the public domain (CC0-equivalent) for this project.
"""
from __future__ import annotations

import os
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
SR = 44100
OUT_LOOPS = ROOT / "audio/ambient/loops"
OUT_SHOTS = ROOT / "audio/ambient/oneshots"
OUT_COOK = ROOT / "audio/sfx/cooking"


def _rng(seed: int) -> np.random.Generator:
    return np.random.default_rng(seed)


def white(n: int, rng: np.random.Generator) -> np.ndarray:
    return rng.standard_normal(n).astype(np.float64)


def brown(n: int, rng: np.random.Generator, leak: float = 0.997) -> np.ndarray:
    w = white(n, rng)
    y = np.zeros(n)
    acc = 0.0
    for i in range(n):
        acc = acc * leak + w[i]
        y[i] = acc
    y /= max(1e-9, np.max(np.abs(y)))
    return y


def pink(n: int, rng: np.random.Generator) -> np.ndarray:
    # Paul Kellet approximation
    b0 = b1 = b2 = b3 = b4 = b5 = b6 = 0.0
    y = np.zeros(n)
    w = white(n, rng)
    for i, wh in enumerate(w):
        b0 = 0.99886 * b0 + wh * 0.0555179
        b1 = 0.99332 * b1 + wh * 0.0750759
        b2 = 0.96900 * b2 + wh * 0.1538520
        b3 = 0.86650 * b3 + wh * 0.3104856
        b4 = 0.55000 * b4 + wh * 0.5329522
        b5 = -0.7616 * b5 - wh * 0.0168980
        y[i] = b0 + b1 + b2 + b3 + b4 + b5 + b6 + wh * 0.5362
        b6 = wh * 0.115926
    y /= max(1e-9, np.max(np.abs(y)))
    return y


def one_pole_lp(x: np.ndarray, cutoff: float, sr: int = SR) -> np.ndarray:
    a = np.exp(-2.0 * np.pi * cutoff / sr)
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        y[i] = acc
    return y


def one_pole_hp(x: np.ndarray, cutoff: float, sr: int = SR) -> np.ndarray:
    return x - one_pole_lp(x, cutoff, sr)


def bandpass(x: np.ndarray, lo: float, hi: float, sr: int = SR) -> np.ndarray:
    return one_pole_lp(one_pole_hp(x, lo, sr), hi, sr)


def env_adsr(n: int, a: float, d: float, s: float, r: float, sr: int = SR) -> np.ndarray:
    na, nd, nr = int(a * sr), int(d * sr), int(r * sr)
    ns = max(0, n - na - nd - nr)
    parts = []
    if na:
        parts.append(np.linspace(0, 1, na, endpoint=False))
    if nd:
        parts.append(np.linspace(1, s, nd, endpoint=False))
    if ns:
        parts.append(np.full(ns, s))
    if nr:
        parts.append(np.linspace(s, 0, nr))
    e = np.concatenate(parts) if parts else np.zeros(n)
    if e.size < n:
        e = np.pad(e, (0, n - e.size))
    return e[:n]


def seamless(x: np.ndarray, fade: float = 0.35, sr: int = SR) -> np.ndarray:
    n = int(fade * sr)
    n = min(n, x.shape[0] // 4)
    if n < 64:
        return x
    t = np.linspace(0, 1, n)
    if x.ndim == 1:
        tail = x[-n:]
        head = x[:n]
        xfade = tail * (1.0 - t) + head * t
        return np.concatenate([xfade, x[n:-n]])
    y = []
    for c in range(x.shape[1]):
        y.append(seamless(x[:, c], fade, sr))
    m = min(len(ch) for ch in y)
    return np.stack([ch[:m] for ch in y], axis=1)


def norm(x: np.ndarray, peak: float = 0.85) -> np.ndarray:
    m = np.max(np.abs(x))
    if m < 1e-9:
        return x
    return x * (peak / m)


def stereo_from_mono(x: np.ndarray, rng: np.random.Generator, width: float = 0.25) -> np.ndarray:
    delay = int(0.012 * SR)
    r = np.roll(x, delay)
    l = x + width * one_pole_hp(r, 400)
    rr = r + width * one_pole_hp(x, 350)
    # tiny decorrelated noise
    nse = white(x.size, rng) * 0.01
    l = l + nse
    rr = rr - np.roll(nse, 17)
    return np.stack([l, rr], axis=1)


def to_f32(x: np.ndarray) -> bytes:
    x = np.clip(x, -1.0, 1.0).astype(np.float32)
    if x.ndim == 1:
        return x.tobytes()
    # interleaved
    return np.ascontiguousarray(x.reshape(-1)).tobytes()


def write_ogg(path: Path, x: np.ndarray, sr: int = SR, q: float = 4.0) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    ch = 1 if x.ndim == 1 else x.shape[1]
    x = norm(x, 0.89)
    cmd = [
        "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
        "-f", "f32le", "-ar", str(sr), "-ac", str(ch),
        "-i", "pipe:0",
        "-c:a", "libvorbis", "-q:a", str(q),
        str(path),
    ]
    subprocess.run(cmd, input=to_f32(x), check=True)


def write_import(path: Path, loop: bool) -> None:
    rel = path.name
    text = (
        "[remap]\n\n"
        'importer="oggvorbisstr"\n'
        'type="AudioStreamOggVorbis"\n'
        f'uid="uid://gen_{path.stem}"\n'
        f'path="res://.godot/imported/{rel}-{path.stem[:8]}.oggvorbisstr"\n\n'
        "[deps]\n\n"
        f'source_file="res://{path.relative_to(ROOT).as_posix()}"\n\n'
        "[params]\n\n"
        f"loop={str(loop).lower()}\n"
        "loop_offset=0\n"
        "bpm=0\n"
        "beat_count=0\n"
        "bar_beats=4\n"
    )
    # Let Godot rewrite import on first load; skip custom uid files to avoid conflicts.
    _ = text
    _ = rel


# --- loops ---

def loop_cabin_tone(rng: np.random.Generator) -> np.ndarray:
    n = int(10.0 * SR)
    x = brown(n, rng, 0.9985) * 0.55 + pink(n, rng) * 0.2
    x = one_pole_lp(x, 180)
    # slow breathing
    t = np.arange(n) / SR
    x *= 0.85 + 0.15 * np.sin(2 * np.pi * 0.07 * t)
    # rare tiny ticks (wood)
    for _ in range(6):
        i = int(rng.uniform(0.4, 9.4) * SR)
        w = int(0.04 * SR)
        click = env_adsr(w, 0.001, 0.01, 0.15, 0.025) * white(w, rng) * 0.08
        click = one_pole_lp(click, 600)
        x[i : i + w] += click[: min(w, n - i)]
    return seamless(x, 0.5)


def loop_stove(rng: np.random.Generator) -> np.ndarray:
    n = int(8.0 * SR)
    hiss = one_pole_hp(pink(n, rng), 800) * 0.25
    rumble = one_pole_lp(brown(n, rng), 250) * 0.45
    x = hiss + rumble
    t = np.arange(n) / SR
    x *= 0.8 + 0.2 * np.sin(2 * np.pi * 0.23 * t + 0.4)
    # pops
    i = 0
    while i < n - 2000:
        i += int(rng.uniform(0.04, 0.22) * SR)
        if i >= n - 800:
            break
        dur = int(rng.uniform(0.012, 0.045) * SR)
        pop = white(dur, rng) * env_adsr(dur, 0.0004, 0.004, 0.1, 0.02)
        pop = bandpass(pop, 400, 4500) * rng.uniform(0.15, 0.55)
        x[i : i + dur] += pop[: min(dur, n - i)]
    return seamless(x, 0.4)


def loop_wind(rng: np.random.Generator, strong: bool) -> np.ndarray:
    n = int(12.0 * SR)
    x = brown(n, rng, 0.996) * (0.7 if strong else 0.45)
    x += pink(n, rng) * (0.35 if strong else 0.2)
    x = bandpass(x, 80 if strong else 120, 1400 if strong else 900)
    t = np.arange(n) / SR
    gust = 0.65 + 0.35 * np.sin(2 * np.pi * (0.05 if strong else 0.035) * t + rng.uniform(0, 3))
    gust *= 0.85 + 0.15 * np.sin(2 * np.pi * 0.11 * t)
    x *= gust
    # whistle
    if strong:
        whistle = np.sin(2 * np.pi * (410 + 30 * np.sin(2 * np.pi * 0.08 * t)) * t)
        x += whistle * 0.03 * gust * one_pole_lp(np.abs(brown(n, rng)), 2.0)
    st = stereo_from_mono(x, rng, 0.45 if strong else 0.3)
    return seamless(st, 0.6)


def loop_lake(rng: np.random.Generator) -> np.ndarray:
    n = int(10.0 * SR)
    x = one_pole_lp(pink(n, rng), 700) * 0.35
    # lap events
    i = 0
    while i < n - 4000:
        i += int(rng.uniform(0.6, 1.8) * SR)
        if i >= n - 3000:
            break
        dur = int(rng.uniform(0.35, 0.9) * SR)
        splash = bandpass(white(dur, rng), 200, 1600) * env_adsr(dur, 0.08, 0.12, 0.4, 0.2)
        x[i : i + dur] += splash[: min(dur, n - i)] * rng.uniform(0.2, 0.5)
    st = stereo_from_mono(x, rng, 0.5)
    return seamless(st, 0.5)


def loop_insects(rng: np.random.Generator) -> np.ndarray:
    n = int(10.0 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    # cricket chorus: several pulse trains
    for k, f0 in enumerate((4800, 5100, 4450, 5600)):
        rate = 18 + k * 3
        pulse = (np.sin(2 * np.pi * rate * t) > 0.65).astype(np.float64)
        chirp = np.sin(2 * np.pi * f0 * t) * pulse
        chirp *= 0.04 + 0.02 * np.sin(2 * np.pi * (0.07 + k * 0.02) * t)
        x += one_pole_hp(chirp, 2500)
    # distant frogs (low)
    frog = np.sin(2 * np.pi * 220 * t) * (np.sin(2 * np.pi * 2.2 * t) > 0.92).astype(np.float64)
    frog *= env_adsr(n, 0.0, 0.0, 1.0, 0.0) * 0.08
    x += one_pole_lp(frog, 600)
    x += pink(n, rng) * 0.03
    st = stereo_from_mono(x, rng, 0.55)
    return seamless(st, 0.5)


def loop_sizzle(rng: np.random.Generator, harsh: bool) -> np.ndarray:
    n = int(6.0 * SR)
    x = one_pole_hp(white(n, rng), 1800 if not harsh else 900) * (0.5 if not harsh else 0.7)
    x += one_pole_hp(pink(n, rng), 600) * (0.2 if not harsh else 0.45)
    if harsh:
        x += one_pole_lp(brown(n, rng), 180) * 0.35
    # droplet ticks
    i = 0
    while i < n - 1000:
        i += int(rng.uniform(0.02, 0.09 if harsh else 0.14) * SR)
        if i >= n - 500:
            break
        dur = int(rng.uniform(0.006, 0.02) * SR)
        tick = one_pole_hp(white(dur, rng), 2500) * env_adsr(dur, 0.0003, 0.002, 0.05, 0.01)
        x[i : i + dur] += tick[: min(dur, n - i)] * rng.uniform(0.2, 0.7)
    return seamless(x, 0.3)


def loop_crackle_pops(rng: np.random.Generator) -> np.ndarray:
    n = int(6.0 * SR)
    x = np.zeros(n) + one_pole_hp(white(n, rng), 4000) * 0.04
    i = 0
    while i < n - 800:
        i += int(rng.uniform(0.08, 0.35) * SR)
        if i >= n - 400:
            break
        dur = int(rng.uniform(0.008, 0.03) * SR)
        pop = bandpass(white(dur, rng), 1000, 8000) * env_adsr(dur, 0.0002, 0.002, 0.05, 0.012)
        x[i : i + dur] += pop[: min(dur, n - i)] * rng.uniform(0.4, 1.0)
    return seamless(x, 0.25)


def loop_smoke_hiss(rng: np.random.Generator) -> np.ndarray:
    n = int(7.0 * SR)
    x = one_pole_hp(pink(n, rng), 2200) * 0.7
    t = np.arange(n) / SR
    x *= 0.75 + 0.25 * np.sin(2 * np.pi * 0.19 * t)
    return seamless(x, 0.4)


def loop_simmer(rng: np.random.Generator, boil: bool) -> np.ndarray:
    n = int(7.0 * SR)
    x = one_pole_lp(pink(n, rng), 500) * (0.2 if not boil else 0.35)
    gap = (0.09, 0.28) if not boil else (0.03, 0.1)
    i = 0
    while i < n - 2000:
        i += int(rng.uniform(*gap) * SR)
        if i >= n - 1500:
            break
        dur = int(rng.uniform(0.03, 0.08 if boil else 0.12) * SR)
        bub = bandpass(white(dur, rng), 200, 1800 if boil else 1200)
        bub *= env_adsr(dur, 0.004, 0.015, 0.25, 0.04)
        # tiny pitch blip
        tt = np.arange(dur) / SR
        f = rng.uniform(180, 420)
        bub += np.sin(2 * np.pi * f * tt) * env_adsr(dur, 0.002, 0.01, 0.1, 0.03) * 0.15
        x[i : i + dur] += bub[: min(dur, n - i)] * rng.uniform(0.35, 0.9)
    return seamless(x, 0.3)


# --- one shots ---

def shot_creak(rng: np.random.Generator, seed_off: int) -> np.ndarray:
    rng = _rng(4000 + seed_off)
    dur = rng.uniform(0.7, 1.6)
    n = int(dur * SR)
    t = np.arange(n) / SR
    f0 = rng.uniform(90, 180)
    f1 = f0 * rng.uniform(0.7, 0.92)
    freq = np.linspace(f0, f1, n)
    tone = np.sin(2 * np.pi * np.cumsum(freq) / SR)
    tone += 0.3 * np.sin(2 * np.pi * np.cumsum(freq * 1.97) / SR)
    noise = bandpass(brown(n, rng), 80, 700)
    x = (tone * 0.35 + noise * 0.65) * env_adsr(n, 0.05, 0.15, 0.5, dur * 0.45)
    return x


def shot_settle(rng: np.random.Generator) -> np.ndarray:
    n = int(0.45 * SR)
    x = one_pole_lp(white(n, rng), 400) * env_adsr(n, 0.002, 0.05, 0.2, 0.25)
    return x * 0.7


def shot_loon(rng: np.random.Generator, variant: int) -> np.ndarray:
    n = int(2.4 * SR)
    t = np.arange(n) / SR
    # two falling notes
    def note(t0, t1, f0, f1, amp):
        y = np.zeros(n)
        m = (t >= t0) & (t < t1)
        tt = t[m] - t0
        dur = t1 - t0
        fr = f0 + (f1 - f0) * (tt / dur)
        phase = np.cumsum(fr) / SR * 2 * np.pi
        env = np.sin(np.pi * np.clip(tt / dur, 0, 1)) ** 1.2
        y[m] = np.sin(phase) * env * amp
        return y

    if variant == 0:
        x = note(0.05, 0.85, 520, 390, 0.5) + note(0.95, 2.1, 470, 310, 0.45)
    else:
        x = note(0.0, 0.55, 600, 480, 0.4) + note(0.7, 1.5, 440, 300, 0.5) + note(1.55, 2.2, 360, 280, 0.25)
    x = one_pole_lp(x, 1800)
    # distance air
    x += one_pole_lp(x, 400) * 0.2
    return x * env_adsr(n, 0.02, 0.05, 1.0, 0.3)


def shot_bird(rng: np.random.Generator, variant: int) -> np.ndarray:
    n = int(0.55 * SR)
    t = np.arange(n) / SR
    f0 = [3400, 2800, 4100][variant % 3]
    hops = 3 + variant
    x = np.zeros(n)
    for h in range(hops):
        t0 = 0.04 + h * 0.09
        m = (t >= t0) & (t < t0 + 0.07)
        tt = t[m] - t0
        fr = f0 * (1.0 + 0.15 * np.sin(2 * np.pi * 18 * tt) + 0.08 * h)
        x[m] += np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.sin(np.pi * tt / 0.07) * 0.35
    x = one_pole_hp(x, 1200)
    return x


def shot_unsettling(rng: np.random.Generator, variant: int) -> np.ndarray:
    n = int(3.2 * SR)
    t = np.arange(n) / SR
    f = 55 + 8 * np.sin(2 * np.pi * 0.35 * t)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR)
    x += 0.4 * np.sin(2 * np.pi * np.cumsum(f * 1.49) / SR)
    x *= env_adsr(n, 0.6, 0.4, 0.7, 1.4)
    metal = one_pole_hp(pink(n, rng), 2000) * env_adsr(n, 0.2, 0.3, 0.3, 1.2) * 0.15
    if variant:
        # distant knock cluster
        for k in range(3):
            i = int((1.2 + k * 0.18) * SR)
            dur = int(0.04 * SR)
            metal[i : i + dur] += one_pole_lp(white(dur, rng), 300) * env_adsr(dur, 0.001, 0.008, 0.1, 0.02) * 0.8
    x = one_pole_lp(x, 400) * 0.7 + metal
    return x * 0.55


def shot_rattle(rng: np.random.Generator, variant: int) -> np.ndarray:
    n = int(0.7 * SR)
    x = np.zeros(n)
    hits = 4 + variant
    for h in range(hits):
        i = int((0.05 + h * rng.uniform(0.07, 0.12)) * SR)
        dur = int(rng.uniform(0.02, 0.05) * SR)
        if i + dur >= n:
            break
        clack = bandpass(white(dur, rng), 400, 3500) * env_adsr(dur, 0.0005, 0.004, 0.08, 0.02)
        x[i : i + dur] += clack * rng.uniform(0.4, 1.0)
    return x


def shot_knob(rng: np.random.Generator) -> np.ndarray:
    n = int(0.09 * SR)
    x = bandpass(white(n, rng), 800, 5000) * env_adsr(n, 0.0003, 0.004, 0.05, 0.03)
    t = np.arange(n) / SR
    x += np.sin(2 * np.pi * 1400 * t) * env_adsr(n, 0.0002, 0.003, 0.0, 0.02) * 0.3
    return x


def shot_whoosh(rng: np.random.Generator) -> np.ndarray:
    n = int(0.55 * SR)
    x = one_pole_hp(pink(n, rng), 400) * env_adsr(n, 0.02, 0.08, 0.4, 0.28)
    x += brown(n, rng) * 0.15 * env_adsr(n, 0.01, 0.1, 0.3, 0.25)
    return x


def shot_egg(rng: np.random.Generator) -> np.ndarray:
    n = int(0.35 * SR)
    x = np.zeros(n)
    # two cracks
    for t0, amp in ((0.0, 1.0), (0.045, 0.7)):
        i = int(t0 * SR)
        dur = int(0.04 * SR)
        x[i : i + dur] += bandpass(white(dur, rng), 1500, 8000) * env_adsr(dur, 0.0002, 0.003, 0.05, 0.02) * amp
    # wet interior
    dur = int(0.18 * SR)
    i = int(0.05 * SR)
    wet = one_pole_lp(white(dur, rng), 900) * env_adsr(dur, 0.005, 0.04, 0.2, 0.1) * 0.5
    x[i : i + dur] += wet[: min(dur, n - i)]
    return x


def shot_bacon(rng: np.random.Generator) -> np.ndarray:
    n = int(0.28 * SR)
    slap = bandpass(white(n, rng), 200, 2500) * env_adsr(n, 0.001, 0.02, 0.15, 0.12)
    slap += one_pole_lp(brown(n, rng), 180) * env_adsr(n, 0.002, 0.03, 0.2, 0.1) * 0.6
    return slap


def shot_plop(rng: np.random.Generator) -> np.ndarray:
    n = int(0.32 * SR)
    t = np.arange(n) / SR
    f = 220 * np.exp(-t * 8)
    drop = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_adsr(n, 0.004, 0.04, 0.2, 0.18)
    spl = bandpass(white(n, rng), 300, 2000) * env_adsr(n, 0.002, 0.03, 0.15, 0.15) * 0.45
    return drop * 0.55 + spl


def shot_plate(rng: np.random.Generator) -> np.ndarray:
    n = int(0.5 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for f, amp, d in ((2100, 0.5, 8.0), (3150, 0.35, 10.0), (4200, 0.2, 12.0), (900, 0.25, 6.0)):
        x += np.sin(2 * np.pi * f * t) * np.exp(-t * d) * amp
    x += bandpass(white(n, rng), 2000, 8000) * env_adsr(n, 0.0003, 0.004, 0.05, 0.05) * 0.25
    return x


def shot_pop(rng: np.random.Generator) -> np.ndarray:
    n = int(0.06 * SR)
    return bandpass(white(n, rng), 1500, 7000) * env_adsr(n, 0.0002, 0.002, 0.05, 0.02)


def main() -> None:
    for d in (OUT_LOOPS, OUT_SHOTS, OUT_COOK):
        d.mkdir(parents=True, exist_ok=True)

    jobs = []

    def add(path: Path, arr: np.ndarray, q: float = 4.0):
        jobs.append((path, arr, q))

    print("synthesizing…")
    add(OUT_LOOPS / "cabin_tone.ogg", loop_cabin_tone(_rng(1)))
    add(OUT_LOOPS / "stove_crackle.ogg", loop_stove(_rng(2)))
    add(OUT_LOOPS / "wind_day.ogg", loop_wind(_rng(3), False), 4.5)
    add(OUT_LOOPS / "wind_night.ogg", loop_wind(_rng(4), True), 4.5)
    add(OUT_LOOPS / "lake_lapping.ogg", loop_lake(_rng(5)), 4.5)
    add(OUT_LOOPS / "night_insects.ogg", loop_insects(_rng(6)), 4.5)
    add(OUT_COOK / "sizzle.ogg", loop_sizzle(_rng(10), False))
    add(OUT_COOK / "sizzle_burn.ogg", loop_sizzle(_rng(11), True))
    add(OUT_COOK / "crackle_pops.ogg", loop_crackle_pops(_rng(12)))
    add(OUT_COOK / "smoke_hiss.ogg", loop_smoke_hiss(_rng(13)))
    add(OUT_COOK / "pot_simmer.ogg", loop_simmer(_rng(14), False))
    add(OUT_COOK / "pot_boil.ogg", loop_simmer(_rng(15), True))

    for i in range(3):
        add(OUT_SHOTS / f"creak_{i+1}.ogg", shot_creak(_rng(20 + i), i))
        add(OUT_SHOTS / f"bird_{i+1}.ogg", shot_bird(_rng(30 + i), i))
    add(OUT_SHOTS / "settle_1.ogg", shot_settle(_rng(25)))
    add(OUT_SHOTS / "loon_1.ogg", shot_loon(_rng(40), 0))
    add(OUT_SHOTS / "loon_2.ogg", shot_loon(_rng(41), 1))
    add(OUT_SHOTS / "unsettling_1.ogg", shot_unsettling(_rng(50), 0))
    add(OUT_SHOTS / "unsettling_2.ogg", shot_unsettling(_rng(51), 1))
    add(OUT_SHOTS / "board_rattle_1.ogg", shot_rattle(_rng(60), 0))
    add(OUT_SHOTS / "board_rattle_2.ogg", shot_rattle(_rng(61), 2))
    add(OUT_COOK / "knob_click.ogg", shot_knob(_rng(70)))
    add(OUT_COOK / "gas_whoosh.ogg", shot_whoosh(_rng(71)))
    add(OUT_COOK / "drop_egg.ogg", shot_egg(_rng(72)))
    add(OUT_COOK / "drop_bacon.ogg", shot_bacon(_rng(73)))
    add(OUT_COOK / "drop_plop.ogg", shot_plop(_rng(74)))
    add(OUT_COOK / "plate_clink.ogg", shot_plate(_rng(75)))
    add(OUT_COOK / "pop_1.ogg", shot_pop(_rng(76)))
    add(OUT_COOK / "pop_2.ogg", shot_pop(_rng(77)))

    for path, arr, q in jobs:
        print("  ", path.relative_to(ROOT))
        write_ogg(path, arr, q=q)

    total = 0
    for p in ROOT.joinpath("audio").rglob("*.ogg"):
        total += p.stat().st_size
    print(f"ogg bytes {total} ({total/1e6:.2f} MB)")


if __name__ == "__main__":
    main()
