#!/usr/bin/env python3
"""Sons da Mansao do Susto e da nevasca, feitos so com contas: audio/susto_{grito,trovao,porta,vento,portal,chuvisco}.wav"""
import math, os, random, struct, wave
R = 22050
AQUI = os.path.dirname(os.path.abspath(__file__))
random.seed(13)
def grava(nome, x, pico=0.95):
    m = max(abs(v) for v in x) or 1
    with wave.open(f"{AQUI}/../audio/susto_{nome}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes(b"".join(struct.pack("<h", int(v / m * pico * 32000)) for v in x))
    print(nome, round(len(x) / R, 2), "s")
def grito(d=1.15):
    out, fases, y = [], [0.0] * 6, 0.0
    for i in range(int(d * R)):
        t = i / R; v = 0.0
        for k, f in enumerate((311, 330, 467, 495, 740, 787)):   # notas que brigam entre si
            fases[k] += f * (1 + 0.5 * math.exp(-t * 9)) * (1 + 0.03 * math.sin(t * 53 + k)) / R
            v += 2 * (fases[k] % 1) - 1
        y += 0.5 * (random.uniform(-1, 1) - y)
        grave = math.sin(2 * math.pi * 55 * t) * math.exp(-t * 5) * 5
        v = math.tanh((v * 0.35 + y * 1.6 * math.exp(-t * 3) + grave) * 1.3)
        out.append(v * min(1, i / 40) * min(1, (d - t) / 0.35))
    return out
def trovao(d=2.2):
    out, a, b = [], 0.0, 0.0
    for i in range(int(d * R)):
        t = i / R; n = random.uniform(-1, 1)
        a += 0.35 * (n - a); b += 0.025 * (n - b)
        out.append(a * math.exp(-t * 14) + b * 6 * math.exp(-t * 1.7) * (0.7 + 0.3 * math.sin(t * 17)) * min(1, (d - t) * 4))
    return out
def porta(d=1.3):
    out, f = [], 0.0
    for i in range(int(d * R)):
        t = i / R
        f += (62 + 40 * math.sin(t * 3.1) + 16 * math.sin(t * 11)) / R
        p = f % 1
        v = math.exp(-p * 9) * math.sin(p * 40) + 0.5 * math.exp(-p * 5) * math.sin(p * 71)
        out.append(v * math.sin(math.pi * t / d) ** 0.6)
    return out
def vento(d=4.5):
    out, a, b = [], 0.0, 0.0
    for i in range(int(d * R)):
        t = i / R; f = 480 + 260 * math.sin(t * 1.9) + 90 * math.sin(t * 5.3); k = 2 * math.sin(math.pi * f / R)
        a += k * (random.uniform(-1, 1) - b - 0.12 * a); b += k * a   # filtro que assobia
        out.append(b * math.sin(math.pi * t / d))
    return out
def portal(d=1.6):
    out, f = [], 0.0
    for i in range(int(d * R)):
        t = i / R; f += (180 + 700 * (t / d) ** 2 + 60 * math.sin(t * 38)) / R   # redemoinho que sobe
        out.append((math.sin(2 * math.pi * f) + 0.5 * math.sin(4.02 * math.pi * f)) * math.sin(math.pi * t / d) ** 0.7)
    return out
def chuvisco(d=2.2):
    out, a, f = [], 0.0, 0.0
    for i in range(int(d * R)):
        t = i / R; a += 0.4 * (random.uniform(-1, 1) - a); f += (74 + 14 * math.sin(t * 9)) / R
        v = a * (0.6 + 0.4 * math.sin(t * 60)) + math.tanh(3 * math.sin(2 * math.pi * f)) * 0.6   # tv sem sinal e ronco
        out.append(v * math.sin(math.pi * t / d) ** 0.6)
    return out
grava("vento", vento(), 0.5); grava("grito", grito()); grava("trovao", trovao(), 0.8); grava("porta", porta(), 0.6)
grava("portal", portal(), 0.6); grava("chuvisco", chuvisco(), 0.5)
