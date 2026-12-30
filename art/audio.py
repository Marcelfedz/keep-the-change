"""Every sound and the music, synthesised with numpy. python art/audio.py"""
import subprocess, sys, wave
from pathlib import Path
import numpy as np
SR = 44100
OUT = Path(__file__).resolve().parent.parent / "audio"
rng = np.random.default_rng(11)
T = lambda s: np.arange(int(s * SR)) / SR
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
sin = lambda f, t: np.sin(2 * np.pi * f * t)
noise = lambda s: rng.standard_normal(int(s * SR))


def eq(x, lo=0, hi=22000, k=4):
    n = len(x); f = np.fft.rfft(x, n); q = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1)
    return np.fft.irfft(f / (1 + (lo / q) ** k) / (1 + (q / hi) ** k), n)


def sweep(x, f0, f1, width=.6, parts=24, curve=1.0):
    """Noise through a moving band: whooshes."""
    out = np.zeros(len(x)); w = len(x) // parts; win = np.hanning(2 * w)
    for i in range(parts):
        c = f0 * (f1 / f0) ** ((i / parts) ** curve); a = i * w; b = min(len(x), a + 2 * w)
        s = x[a:b] * win[: b - a]; out[a:b] += eq(s, c * (1 - width / 2), c * (1 + width), 3)
    return out


def glide(f0, f1, s, tau):
    t = T(s); f = f1 + (f0 - f1) * np.exp(-t / tau); return np.sin(2 * np.pi * np.cumsum(f) / SR)


def pad(x, s):
    return np.pad(x, (0, max(0, int(s * SR) - len(x))))[: int(s * SR)]


def mixdown(s, *parts):
    out = np.zeros(int(s * SR))
    for off, g, x in parts:
        i = int(off * SR); n = min(len(x), len(out) - i); out[i:i + n] += g * x[:n]
    return out


def room(x, s=.5, wet=.25, dark=5000):
    n = int(s * SR); ir = eq(noise(s), 200, dark) * np.exp(-T(s) * 6 / s); ir /= np.sqrt((ir ** 2).sum())
    L = len(x) + n; y = np.fft.irfft(np.fft.rfft(x, L) * np.fft.rfft(ir, L), L); return np.pad(x, (0, n)) + wet * y


def save(name, x, peak=.85):
    x = np.asarray(x, float); x = x - x.mean(); k = min(len(x), 60); x[-k:] *= np.linspace(1, 0, k); x = np.tanh(x / (np.abs(x).max() or 1) * 1.25) / np.tanh(1.25) * peak
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())


def ring(fs, s, d, amp=None):
    t = T(s); return sum((1 / (i + 1) ** .6) * np.exp(-t * d * (1 + .35 * i)) * sin(f, t + rng.random()) for i, f in enumerate(fs))


def coin(f, s=.32, d=13):
    """A small bright disc: uneven partials and a short tick."""
    t = T(s); return ring([f, f * 1.51, f * 2.13, f * 2.87, f * 3.9], s, d) + .5 * eq(noise(s), 4000, 14000) * np.exp(-t * 160)


def hit(f0, f1, s, tau, click=.3):
    t = T(s); return glide(f0, f1, s, tau) * np.exp(-t * 5 / s) + click * eq(noise(s), 300, 5000) * np.exp(-t * 60)


def sfx():
    for i in range(5): save(f"coin{i}", coin(2100 + 260 * i), .55)
    for i in range(4): n = 5; save(f"grab{i}", mixdown(.3, *[(rng.uniform(0, .09), rng.uniform(.3, .8), coin(rng.uniform(1500, 3400), .2, 24)) for _ in range(n)]), .6)
    for i in range(3): save(f"pay{i}", mixdown(.4, (0, .8, hit(190 + 20 * i, 120, .16, .03, .5)), *[(.02 + .03 * k, .5, coin(2400 + 300 * i + 350 * k, .3, 14)) for k in range(3)]), .7)
    for i in range(3): save(f"throw{i}", sweep(noise(.16), 700 + 100 * i, 2600, parts=12) * np.hanning(int(.16 * SR)), .4)
    save("bell", room(ring([2093, 4210, 6350, 8900], 1.5, 3.2) + .25 * eq(noise(1.5), 3000, 12000) * np.exp(-T(1.5) * 90), .5, .15), .6)
    for i in range(3): save(f"bonk{i}", hit(420 + 60 * i, 190, .22, .035, .6) + .5 * hit(900 + 90 * i, 500, .22, .02, 0), .7)
    save("shutter", mixdown(.9, *[(.045 * k, .5 + .03 * k, hit(300 - 9 * k, 150, .1, .02, 1)) for k in range(11)], (.52, 1.6, hit(130, 60, .35, .05, 1))), .8)
    save("buy", mixdown(1, (0, .5, hit(500, 300, .08, .02, .8)), (.07, .8, coin(1568, .5, 7)), (.15, .9, coin(2093, .8, 5)), (.15, .4, coin(2637, .8, 6))), .65)
    save("nope", mixdown(.25, (0, 1, hit(180, 130, .1, .04, .1)), (.11, 1, hit(150, 110, .12, .04, .1))), .5)
    save("step0", eq(hit(150, 80, .1, .02, .6), 60, 1400), .3); save("step1", eq(hit(170, 85, .1, .02, .6), 60, 1600), .3)
    for i in range(3): save(f"crunch{i}", mixdown(.22, *[(rng.uniform(0, .1), rng.uniform(.2, .6), coin(rng.uniform(900, 2400), .14, 34)) for _ in range(7)]), .35)
    # Papers and a slide whistle down into the shell, then a sting.
    fl = sum(np.roll(eq(noise(1.6), 1800, 9000) * np.exp(-((T(1.6) - .1 - .13 * k) / .03) ** 2), 0) for k in range(9)); t = T(1.6)
    sl = np.sin(2 * np.pi * np.cumsum(1500 * np.exp(-t * 1.6) + 40 * np.sin(2 * np.pi * 9 * t)) / SR) * np.clip(t / .03, 0, 1) * np.clip((1.1 - t) / .2, 0, 1)
    save("meltdown", mixdown(2.4, (0, .5, fl), (0, .35, sl), *[(.0 + .09 * k, .6, hit(700 + 180 * k, 400 + 160 * k, .3, .06, .2)) for k in range(4)], *[(1.0 + .06 * k, .5, coin(hz(m), .9, 4)) for k, m in enumerate((84, 88, 91, 96, 100))]), .8)
    # Gerald's voice: short nasal syllables, no words.
    for i in range(8):
        s = .085 + .012 * (i % 3); t = T(s); f = 118 * 2 ** ((i * 5 % 8 - 3) / 14); saw = sum(np.sin(2 * np.pi * f * k * t) / k for k in range(1, 26)); a, b = ((620, 1150), (420, 1900), (520, 950), (360, 2200))[i % 4]
        v = eq(saw, a * .75, a * 1.3, 3) + .6 * eq(saw, b * .85, b * 1.2, 3); save(f"talk{i}", v * np.clip(t / .012, 0, 1) * np.clip((s - t) / .03, 0, 1), .5)


def pluck(m, s=.5, d=7): t = T(s); f = hz(m); return sum(np.sin(2 * np.pi * f * k * t) * np.exp(-t * d * k ** .7) / k ** 1.4 for k in range(1, 7))
def reed(m, s): t = T(s); f = hz(m); v = f * t + .006 * f / 5 * np.sin(2 * np.pi * 5 * t); return sum(np.sin(2 * np.pi * k * v) / k ** 1.1 for k in (1, 3, 5, 7)) * np.clip(t / .02, 0, 1) * np.clip((s - t) / .05, 0, 1)


def musica():
    """Waiting-room tiptoe: bass, off-beat plucks and a bassoon that takes itself seriously. 16 bars, loops."""
    B = 60 / 112; bars = 16; L = bars * 4 * B; out = np.zeros(int((L + 2) * SR)); add = lambda at, g, x: out.__setitem__(slice(int(at * SR), int(at * SR) + len(x)), out[int(at * SR):int(at * SR) + len(x)] + g * x)
    ch = [(48, 0), (48, 0), (53, 0), (55, 1), (48, 0), (45, 2), (50, 2), (55, 1)] * 2; tri = {0: (12, 16, 19), 1: (12, 16, 22), 2: (12, 15, 19)}
    mel = [[(0, 67, .5), (1, 64, .5), (1.5, 65, .5), (2, 66, .5), (2.5, 67, 1)], [(0, 72, .5), (1, 71, .5), (2, 67, 1)], [(0, 69, .5), (.5, 72, .5), (1.5, 69, .5), (2.5, 65, 1)], [(0, 67, .5), (1, 65, .5), (2, 62, .5), (3, 59, .5)],
           [(0, 60, .5), (.5, 64, .5), (1, 67, 1), (2.5, 72, 1)], [(0, 71, .5), (1, 72, .5), (2, 69, 1.5)], [(0, 66, .5), (1, 69, .5), (1.5, 66, .5), (2, 62, 1)], [(0, 67, 1), (2, 67, .25), (2.5, 67, .25), (3, 55, .5)]]
    for b in range(bars):
        r, q = ch[b]; t0 = b * 4 * B
        for k, n in ((0, 0), (2, 7 if b % 2 else 0)): add(t0 + k * B, .9, pluck(r - 12 + n, .6, 5))
        for k in (1, 3):
            for n in tri[q]: add(t0 + k * B, .22, pluck(r + n, .25, 14))
        for k in range(8): add(t0 + (k + (.16 if k % 2 else 0)) * B / 2, .05 if k % 2 else .025, eq(noise(.05), 6000, 14000) * np.exp(-T(.05) * 90))
        if b % 4 == 3: add(t0 + 3.5 * B, .12, coin(2093, .4, 9))
        if b >= 0:
            for at_, n, d in mel[b % 8]: add(t0 + at_ * B, .17, reed(n - 12, d * B * .85)); (add(t0 + at_ * B, .12, pluck(n + 12, .4, 9)) if b >= 8 else None)
    n = int(L * SR); out[:len(out) - n] += out[n:]; y = room(out[:n], .4, .12)[:n]; y[:200] *= np.linspace(0, 1, 200); y /= np.abs(y).max() / .7; y[-200:] *= np.linspace(1, 0, 200)
    with wave.open(str(OUT / "music.wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-loglevel", "error", "-i", str(OUT / "music.wav"), "-q:a", "5", str(OUT / "music.ogg")], check=True); (OUT / "music.wav").unlink()


def machines():
    """Vacuum, truck, magnet and aliens. Its own seed, so the older sounds stay the same."""
    global rng; rng = np.random.default_rng(23); t = T(.34); env = np.hanning(len(t)) ** .6
    for i in range(2): save(f"suck{i}", (sweep(noise(.34), 500, 1500 + 300 * i, .8, 14) * 2 + .25 * np.sin(2 * np.pi * (210 + 25 * i) * t) + .12 * np.sin(2 * np.pi * (633 + 60 * i) * t)) * env, .4)
    save("blow", sweep(noise(.3), 1900, 500, .9, 12) * np.hanning(int(.3 * SR)) ** .5, .4); t = T(1.7); f = 46 + 26 * np.clip(t / .5, 0, 1) - 14 * np.clip((t - .8) / .9, 0, 1); ph = 2 * np.pi * np.cumsum(f) / SR
    save("engine", eq(sum(np.sin(k * ph + k) / k for k in range(1, 18)) * (1 + .3 * np.sin(ph / 2)), 40, 900) * np.clip(t / .08, 0, 1) * np.clip((1.7 - t) / .5, 0, 1), .55)
    t = T(.22); save("reverse", (np.sin(2 * np.pi * 1180 * t) + .3 * np.sin(2 * np.pi * 2360 * t)) * np.clip(t / .005, 0, 1) * np.clip((.22 - t) / .02, 0, 1), .22)
    t = T(.7); save("horn", eq(sum(np.sign(np.sin(2 * np.pi * h * t)) for h in (311, 392)), 200, 2600) * np.clip(t / .02, 0, 1) * np.clip((.7 - t) / .12, 0, 1), .4)
    for i in range(2): save(f"pour{i}", mixdown(.9, *[(rng.uniform(0, .6), rng.uniform(.2, .7), coin(rng.uniform(1300, 3300), .25, 18)) for _ in range(46)]), .6)
    save("clank", mixdown(.8, (0, 1, hit(120, 60, .4, .05, 1)), (0, .5, ring([340, 517, 811, 1330], .8, 6))), .6); t = T(1.1); save("beam", np.sin(2 * np.pi * np.cumsum(620 + 240 * np.sin(2 * np.pi * 7 * t) + 300 * t) / SR) * np.hanning(len(t)), .3)
    for i in range(2): t = T(.5); g = 330 + 40 * i; save(f"coo{i}", np.sin(2 * np.pi * np.cumsum(g + 60 * np.sin(np.pi * t / .5) + 9 * np.sin(2 * np.pi * 26 * t)) / SR) * (np.exp(-((t - .1) / .05) ** 2) + np.exp(-((t - .3) / .09) ** 2)), .3)
    save("lucky", mixdown(1.6, *[(.055 * k, .5, coin(hz(m), 1.0, 4)) for k, m in enumerate((79, 84, 88, 91, 96, 100, 103, 108))]), .6); save("fanfare", room(mixdown(1.7, *[(a, .3, reed(n, d)) for a, n, d in ((0, 60, .16), (.17, 60, .1), (.3, 60, .1), (.42, 67, .3), (.42, 64, .3), (.75, 65, .14), (.9, 72, .7), (.9, 67, .7), (.9, 64, .7))]), .5, .3), .6)


def events():
    """A wall coming down, a fitting, a full load and overtime. Its own seed too."""
    global rng; rng = np.random.default_rng(41)
    save("crash", room(mixdown(2.6, (0, 1.5, hit(95, 34, .8, .12, 1.6)), (.02, 1.1, eq(noise(1.6), 60, 2600) * np.exp(-T(1.6) * 3.2)), *[(.05 + rng.uniform(0, 1.0) ** 1.4, rng.uniform(.15, .6), hit(rng.uniform(140, 420), rng.uniform(70, 160), .12, .02, 1.2)) for _ in range(44)], *[(rng.uniform(.3, 1.6), .16, coin(rng.uniform(1700, 3600), .3, 12)) for _ in range(9)]), .5, .22), .95)
    save("fit", mixdown(.8, *[(.055 * k, .6, hit(900, 500, .05, .008, 1.0)) for k in range(6)], (.38, 1, hit(260, 120, .25, .04, .8)), (.38, .4, ring([880, 1370, 2210], .4, 9))), .6)
    save("full", mixdown(.9, (0, .7, coin(hz(84), .7, 6)), (.07, .8, coin(hz(91), .8, 5)), (0, .5, hit(220, 110, .14, .03, .5))), .5)
    # A factory whistle with opinions, then a run up the scale.
    t = T(1.0); w = (np.sign(np.sin(2 * np.pi * 740 * t)) + np.sign(np.sin(2 * np.pi * 932 * t)) + 1.2 * noise(1.0)) * np.clip(t / .05, 0, 1) * np.clip((1.0 - t) / .25, 0, 1) * (1 + .25 * np.sin(2 * np.pi * 11 * t))
    save("overtime", room(mixdown(2.0, (0, .3, eq(w, 500, 4200)), *[(.55 + .07 * k, .4, pluck(m, .5, 5)) for k, m in enumerate((72, 76, 79, 84, 88, 91, 96))], (1.05, .5, coin(hz(96), .9, 4))), .4, .2), .7)
    for i in range(4): save(f"clink{i}", mixdown(.2, (0, .8, coin((1650, 1980, 2350, 2790)[i], .18, 22)), (.004, .35, hit(330 + 40 * i, 210, .06, .01, .4))), .4)


if __name__ == "__main__" and "machines" in sys.argv: machines()
elif __name__ == "__main__" and "events" in sys.argv: events()
elif __name__ == "__main__": sfx(); musica(); machines(); events(); print("[audio]", len(list(OUT.glob("*.wav"))), "sounds,", sum(f.stat().st_size for f in OUT.iterdir()) // 1024, "KB")
