# Tao toan bo am thanh cua game bang toan (khong lay mau cua ai). Chay: python3 am.py  -> ../game_hd/am/am.bin + am.json
import numpy as np, json, os
R = 22050
rng = np.random.default_rng(8)
def T(d): return np.arange(int(R * d)) / R
def sw(d, a, b, kind="sin", p=1.0, vib=0, vr=6):            # quet tan so a -> b
    t = T(d); k = (t / d) ** p; f = a * (b / a) ** k * (1 + vib * np.sin(2 * np.pi * vr * t)); ph = 2 * np.pi * np.cumsum(f) / R
    return {"sin": np.sin(ph), "saw": 2 * ((ph / 2 / np.pi) % 1) - 1, "sq": np.sign(np.sin(ph)), "tri": 2 / np.pi * np.arcsin(np.sin(ph))}[kind]
def nz(d): return rng.uniform(-1, 1, int(R * d))
def bp(x, lo, hi):                                           # loc dai tan, mep mem
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(X / np.sqrt(1 + (lo / np.maximum(f, 1)) ** 6) / np.sqrt(1 + (f / hi) ** 6), len(x))
def env(x, a=0.005, p=2.0, s=0.0):                           # len nhanh, tat dan
    n = len(x); t = np.arange(n) / R; d = n / R
    return x * np.minimum(1, t / a) * np.clip((1 - np.maximum(0, t - s) / max(d - s, 1e-6)), 0, 1) ** p
def hump(x, c=0.5):                                          # phong len roi xep xuong
    k = np.linspace(0, 1, len(x)); return x * np.where(k < c, k / c, (1 - k) / (1 - c)) ** 1.4
def mix(*xs):                                                # (am, tre, to)
    n = max(int(R * o) + len(x) for x, o, g in xs); y = np.zeros(n)
    for x, o, g in xs: i = int(R * o); y[i:i + len(x)] += x * g
    return y
def dist(x, k): return np.tanh(x * k) / np.tanh(k)
def vang(x, d=0.5, g=0.3):                                   # vang doi
    ir = nz(d) * np.exp(-6 * T(d) / d); ir[0] = 0; n = len(x) + len(ir); N = 1 << (n - 1).bit_length()
    w = np.fft.irfft(np.fft.rfft(x, N) * np.fft.rfft(bp(ir, 200, 5000), N), N)[:n]; y = np.zeros(n); y[:len(x)] = x
    return y + w / (np.abs(w).max() + 1e-9) * np.abs(x).max() * g
def bell(f, d, parts=((1, 1, 1), (2.0, .6, .8), (2.74, .5, .6), (3.76, .35, .45), (5.4, .25, .3))):
    t = T(d); return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-5 * t / d / q) for m, a, q in parts)
def day(f, d, damp=0.996):                                   # gay day (Karplus-Strong)
    n = int(R / f); buf = rng.uniform(-1, 1, n); out = np.zeros(int(R * d))
    for i in range(0, len(out), n):
        m = min(n, len(out) - i); out[i:i + m] = buf[:m]; buf = damp * 0.5 * (buf + np.roll(buf, 1))
    return out
def boom(d=0.6, f=70): return env(sw(d, f * 2.2, f * 0.6, p=0.4), 0.002, 2.4)
def clang(f, d): return bell(f, d, ((1, 1, .8), (1.51, .8, .6), (2.33, .7, .5), (3.17, .5, .35), (4.61, .4, .2)))
def sao(notes, d=0.16, g=0.1, k="tri"): return mix(*[(env(sw(d * 2, f, f, k), 0.01, 2), i * g, 1) for i, f in enumerate(notes)])
def gam(d, f, thô=30, k=3.0, form=(300, 900)):               # tieng gam: rang cua + rung tho + loc theo co hong
    t = T(d); x = sw(d, f * 1.25, f * 0.8, "saw", vib=0.05, vr=7) * (0.6 + 0.4 * np.sin(2 * np.pi * thô * t + 2 * np.sin(9 * t))) + 0.45 * nz(d)
    return hump(dist(bp(x, form[0] * 0.4, form[1] * 2) * 2 + bp(x, *form) * 2, k), 0.25)
N = lambda i: 220 * 2 ** (i / 12)                            # ngu cung: 0 3 5 7 10 12 15 17
S = {}
# ---- co ban
S["vung"] = env(hump(bp(nz(.12), 700, 3800), .35), .004, 1)
S["trung"] = mix((env(bp(nz(.09), 300, 3000), .001, 3), 0, .7), (boom(.12, 95), 0, .8))
S["dau"] = mix((env(dist(sw(.2, 240, 90, "saw"), 2), .002, 2), 0, .4), (boom(.22, 60), 0, .8), (env(bp(nz(.1), 200, 1800), .001, 3), 0, .5))
S["ne"] = env(hump(bp(nz(.18), 1200, 6500), .3), .01, 1)
S["goi"] = sao([N(12), N(17), N(19)], .14, .06)
S["tan"] = mix((env(sw(.28, 520, 130), .003, 2), 0, .5), (env(bp(nz(.3), 1500, 7000), .002, 3), .02, .4))
S["no"] = mix((boom(.5, 55), 0, 1), (env(bp(nz(.45), 80, 1200), .001, 3), 0, .7))
S["nhat"] = sao([N(24), N(31)], .08, .05, "sin")
S["ruong"] = mix((env(bp(nz(.2), 150, 900), .02, 2), 0, .6), (vang(sao([N(12), N(15), N(19), N(24)], .16, .08), .5, .4), .12, .8))
S["quy"] = vang(sao([N(12), N(19), N(24), N(27), N(31)], .2, .07, "sin"), .8, .6)
S["xong"] = vang(mix((day(N(12), .5), 0, 1), (day(N(17), .5), .1, 1), (day(N(24), .8), .2, 1)), .5, .3)
S["ketban"] = vang(sao([N(7), N(12), N(15), N(19), N(24)], .2, .09), .6, .4)
S["bimat"] = vang(mix((bell(880, 1.0), 0, .6), (bell(1318, .9), .18, .5), (bell(1174, 1.0), .36, .5)), .8, .5)
S["thang"] = mix((day(N(12), .4), 0, .8), (day(N(19), .5), .08, .8), (boom(.2, 90), 0, .4))
S["nga"] = vang(mix((env(sw(.9, 330, 110, "tri", vib=.02), .01, 1.4), 0, .7), (boom(.6, 50), 0, .8)), .6, .3)
S["ke"] = vang(mix((day(N(5), .6), 0, .7), (day(N(12), .6), .12, .6)), .5, .4)
S["lien"] = env(sw(.09, 900, 1500, "tri"), .003, 2)
S["tu"] = sao([N(19), N(24)], .1, .06)
# ---- chieu theo mon: 0 1 2 la chieu U I L, 3 la tuyet chieu
def lua(d): return env(dist(bp(nz(d), 120, 1500) * (1 + .6 * bp(nz(d), 5, 40) * 6), 2), .02, 1.6)
def go(f): return mix((env(sw(.1, f * 1.4, f, "tri"), .001, 3), 0, 1), (env(bp(nz(.05), 900, 4500), .001, 3), 0, .5))
def nuoc(d, a=300, b=1400): return hump(bp(nz(d), a, b), .4) + .35 * hump(sw(d, a, b * .8, "sin", vib=.25, vr=17), .5)
def ga(d, g=1.0): t = T(d); return hump(dist(bp(sw(d, 620 * g, 980 * g, "saw", vib=.05, vr=24), 500, 3200), 2), .55)
S["k_hoa0"] = mix((lua(.3), 0, .7), (go(420), .03, .6), (go(520), .13, .7))
S["k_hoa1"] = mix((hump(bp(nz(.32), 500, 5000), .3), 0, .8), (lua(.3), .05, .6))
S["k_hoa2"] = mix(*[(env(hump(bp(nz(.14), 120, 900), .3), .01, 1), i * .09, 1.3) for i in range(3)], (lua(.4), 0, .6), (boom(.3, 70), .2, .6))
S["k_hoa3"] = vang(mix((ga(.42), 0, .55), (lua(1.0), .15, .9), *[(go(380 + 50 * i), .2 + .1 * i, .7) for i in range(6)], (boom(.7, 55), .75, 1)), .6, .3)
S["k_moc0"] = mix(*[(mix((env(hump(bp(nz(.09), 1200, 6000), .3), .004, 1), 0, .7), (go(560 + 60 * i), .05, .8)), i * .11, 1) for i in range(3)])
S["k_moc1"] = mix((hump(bp(nz(.42), 350, 3000), .5), 0, 1.1), (go(300), .24, .9), (boom(.25, 80), .24, .6))
S["k_moc2"] = mix((go(700), 0, .8), (go(350), .06, .9), (env(sw(.3, 180, 420, "tri"), .02, 2), .05, .4))
S["k_moc3"] = vang(mix(*[(mix((hump(bp(nz(.26), 300, 3500), .5), 0, 1), (go(260 + 70 * i), .15, 1), (boom(.2, 85), .15, .7)), i * .17, 1) for i in range(4)]), .5, .25)
S["k_thuy0"] = nuoc(.32, 500, 2600)
S["k_thuy1"] = mix((nuoc(.6, 220, 1300), 0, 1), (hump(sw(.6, 260, 620, vib=.2, vr=9), .6), 0, .4))
S["k_thuy2"] = mix((env(sw(.35, 900, 280), .004, 2), 0, .6), (nuoc(.4, 400, 2200), 0, .9), (boom(.25, 75), .1, .6))
S["k_thuy3"] = vang(mix(*[(mix((nuoc(.75, 110, 1100), 0, 1.3), (boom(.5, 48), .2, .8)), i * .26, 1) for i in range(3)]), .8, .35)
S["k_tho0"] = mix((hump(bp(nz(.18), 200, 1400), .5), 0, .6), (boom(.45, 58), .14, 1.2), (env(bp(nz(.25), 100, 900), .001, 3), .14, .8))
S["k_tho1"] = mix((hump(bp(nz(.16), 500, 2800), .5), 0, .8), (boom(.3, 72), .1, 1), (go(240), .1, .6))
S["k_tho2"] = vang(mix((env(sw(.7, 110, 165, "tri", vib=.02), .06, 1.2), 0, .8), (sao([N(0), N(7), N(12)], .22, .12, "sin"), .06, .5)), .6, .4)
S["k_tho3"] = vang(mix((hump(bp(nz(.3), 200, 1500), .7), 0, .7), (boom(1.1, 42), .26, 1.6), (env(dist(bp(nz(.9), 50, 700), 3), .001, 2.4), .26, .9), *[(env(bp(nz(.08), 300, 2200), .001, 3), .45 + .11 * i, .5) for i in range(5)]), .7, .3)
S["k_kim0"] = mix((hump(bp(nz(.24), 1500, 8000), .4), 0, .8), (clang(1250, .5), .08, .35))
S["k_kim1"] = mix((hump(bp(nz(.3), 900, 6000), .3), 0, .9), (clang(980, .45), .12, .4), (boom(.2, 80), .12, .5))
S["k_kim2"] = mix((clang(620, .8), 0, .55), (boom(.3, 70), 0, .6))
S["k_kim3"] = vang(mix(*[(mix((hump(bp(nz(.24), 1200, 8000), .4), 0, .8), (clang([740, 880, 660, 1100][i], .9), .1, .5)), i * .17, 1) for i in range(4)], (gam(.6, 95), .3, .35)), .9, .4)
# ---- vu khi Quy va Than, phep rieng cua do
def set_(d=1.0): return mix((env(dist(nz(.12), 3), .001, 2), 0, 1), (env(dist(bp(nz(d), 40, 900), 4) * (1 + .5 * np.sin(2 * np.pi * 11 * T(d))), .002, 2), .04, 1), (env(sw(.18, 4200, 240, "saw"), .001, 2), 0, .35))
S["v_riu3"] = mix((S["vung"], 0, .8), (bell(420, .5), .04, .3))
S["v_gay3"] = mix((env(hump(bp(nz(.13), 1500, 7000), .3), .003, 1), 0, 1), (go(480), .06, .4))
S["v_dao3"] = mix((S["vung"], 0, .7), (clang(1650, .4), .03, .25))
S["v_riu4"] = mix((S["vung"], 0, .8), (env(bp(nz(.22), 2500, 9000) * np.sign(np.sin(2 * np.pi * 58 * T(.22))), .002, 1.6), .02, .6), (bell(330, .5), .04, .3))
S["v_gay4"] = mix((hump(bp(nz(.18), 900, 6500), .35), 0, .9), (day(N(19), .4), .05, .4), (go(620), .07, .4))
S["v_dao4"] = vang(mix((hump(bp(nz(.16), 2200, 9000), .3), 0, .7), (clang(2100, .6), .03, .25), (sw(.35, 1400, 900) * np.exp(-9 * T(.35)), .04, .2)), .5, .4)
# vu khi moi: moi mon mot tieng
def bat_(f, d=.3): return mix((day(f, d, .985), 0, 1), (env(hump(bp(nz(.12), 1800, 8000), .3), .003, 1), .03, .6))      # day cung bat ra
def quat_(d, a, b): return hump(bp(nz(d), a, b), .45) * (1 + .35 * np.sin(2 * np.pi * 19 * T(d)))                       # gio quat phan phat
def vut(d, a, b): return env(hump(bp(nz(d), a, b), .3), .003, 1)
S["v_no3"] = mix((go(300), 0, .8), (bat_(196, .22), .02, .8))
S["v_kiem3"] = mix((vut(.15, 1300, 6500), 0, .9), (go(760), .05, .3), (bell(1180, .4), .05, .2))
S["v_giao3"] = mix((vut(.11, 1800, 8000), 0, 1), (clang(1240, .35), .06, .28))
S["v_chuy3"] = mix((vut(.24, 180, 1500), 0, 1), (boom(.28, 72), .12, 1), (clang(430, .3), .12, .25))
S["v_quat3"] = mix((quat_(.24, 500, 3600), 0, 1), (go(880), 0, .25))
S["v_cung3"] = bat_(262, .3)
S["v_dao3s"] = mix((vut(.09, 1600, 7500), 0, .8), (clang(1850, .25), .02, .2), (vut(.09, 2000, 8500), .1, .8), (clang(2200, .25), .12, .2))
S["v_lieu3"] = mix((hump(bp(nz(.24), 1000, 6000), .6), 0, .9), (hump(sw(.24, 700, 1500), .7), 0, .15), (clang(1500, .3), .14, .2))
S["v_no4"] = mix(*[(mix((go(340 + 30 * i), 0, .7), (bat_(220 + 30 * i, .18), .01, .7)), .055 * i, 1 - .15 * i) for i in range(4)])
S["v_kiem4"] = vang(mix((vut(.17, 2000, 9000), 0, .7), (clang(1760, .7), .03, .25), (nuoc(.3, 600, 2600), .04, .35)), .5, .35)
S["v_chuy4"] = mix((vut(.24, 150, 1300), 0, 1), (clang(294, .6), .11, .5), (boom(.35, 58), .11, 1.1), (lua(.25), .12, .4))
S["v_dao4s"] = mix((vut(.1, 1500, 7000), 0, .7), (lua(.22), .02, .5), (vut(.1, 1900, 8000), .11, .7), (clang(1980, .35), .12, .2))
S["v_giao4"] = mix((vut(.13, 1500, 7500), 0, .8), (nuoc(.32, 450, 2400), .03, .7), (clang(1100, .35), .06, .2))
S["v_gay4n"] = mix((quat_(.26, 700, 5200), 0, .9), (clang(660, .45), .1, .3), (env(sw(.2, 320, 760, "tri"), .01, 2), .02, .25))
S["v_quat4"] = vang(mix((quat_(.42, 260, 2800), 0, 1.1), (sw(.4, 420, 260) * np.exp(-7 * T(.4)), .02, .15)), .4, .25)
S["v_cung4"] = vang(mix((bat_(330, .4), 0, 1), (lua(.3), .05, .45), (env(sw(.3, 1500, 500), .003, 2), .04, .2)), .4, .25)
S["v_riu5"] = vang(mix((vut(.24, 250, 3500), 0, .8), (boom(.5, 44), .1, 1.2), (set_(.35), .1, .4), (bell(262, .6), .1, .3)), .6, .3)
S["v_kiem5"] = vang(mix((vut(.18, 2200, 9500), 0, .7), (clang(1320, .9), .03, .3), (sao([N(19), N(26)], .16, .06, "sin"), .05, .3)), .7, .45)
S["v_no5"] = vang(mix(*[(bat_(196 * 1.12 ** i, .2), .035 * i, 1 - .1 * i) for i in range(6)], (go(240), 0, .8)), .6, .3)
S["v_giao5"] = vang(mix((vut(.16, 900, 6500), 0, .8), (boom(.5, 50), .07, 1.1), (bell(392, .7), .07, .3)), .6, .35)
S["p_set"] = vang(set_(), .9, .4)
S["p_tre"] = mix((hump(bp(nz(.36), 300, 4500), .45), 0, 1.1), *[(go(500 + 110 * i), .1 + .05 * i, .5) for i in range(4)], (day(N(12), .5), .12, .5))
S["p_guom"] = vang(mix((hump(bp(nz(.2), 2500, 10000), .25), 0, .9), (clang(1480, 1.0), .05, .5), (boom(.3, 65), .05, .7), (nuoc(.4, 700, 2800), .1, .4)), .7, .4)
S["p_gai"] = mix((clang(520, .6), 0, .6), (boom(.35, 62), 0, .9))
S["p_song"] = vang(mix((ga(.35, 1.5), 0, .25), (sao([N(12), N(19), N(24), N(31)], .3, .12, "sin"), .15, .8)), 1.0, .6)
S["p_vuot"] = mix((gam(.5, 150, 38, 3, (400, 1400)), 0, .6), *[(env(hump(bp(nz(.1), 1800, 8000), .3), .002, 1), .12 + .06 * i, .9) for i in range(3)])
S["p_bua"] = vang(sao([N(24), N(27), N(31)], .14, .05, "sin"), .6, .5)
S["p_ao"] = mix((bell(300, .4), 0, .4), (boom(.2, 85), 0, .7))
# ---- goi ban, theo he
S["g_Kim"] = vang(mix((clang(880, .8), 0, .5), (sao([N(12), N(19)], .15, .08), 0, .6)), .6, .4)
S["g_Mộc"] = vang(mix((day(N(7), .5), 0, .8), (day(N(12), .5), .07, .8), (day(N(19), .7), .14, .8)), .5, .3)
S["g_Thủy"] = vang(mix((nuoc(.5, 400, 2000), 0, .8), (sao([N(12), N(15), N(22)], .2, .09, "sin"), .05, .5)), .7, .4)
S["g_Hỏa"] = vang(mix((lua(.6), 0, .9), (sao([N(12), N(17), N(24)], .16, .07), .05, .5)), .5, .3)
S["g_Thổ"] = vang(mix((boom(.5, 60), 0, 1.1), (boom(.4, 80), .16, .9), (sao([N(5), N(12)], .2, .1), .1, .5)), .5, .3)
# ---- boss: b_X luc ra san / noi gian, d_X luc lay da ra don
def ga_gay(d, g=1.0):                                          # ga gay: o o o oooo
    f = np.interp(np.linspace(0, 1, int(R * d)), [0, .1, .13, .25, .28, .45, .5, .8, 1], [520, 700, 600, 860, 640, 1150, 1180, 900, 520]) * g
    am = np.interp(np.linspace(0, 1, int(R * d)), [0, .03, .1, .13, .16, .25, .28, .31, .8, 1], [0, 1, .9, .1, 1, .9, .1, 1, .8, 0])
    x = 2 * ((np.cumsum(f * (1 + .012 * np.sin(2 * np.pi * 31 * T(d))[:len(f)])) / R) % 1) - 1
    return dist(bp(x + .15 * nz(d)[:len(f)], 500, 3600), 2.5) * am
def ran(d): t = T(d); return hump(bp(nz(d), 3000, 9500) * (.55 + .45 * np.sin(2 * np.pi * (14 + 8 * t) * t)), .3)
def rit(d, a, b): return hump(dist(bp(sw(d, a, b, "saw", vib=.03, vr=33) + .3 * nz(d), 900, 6000), 2.5), .2)
def trong(f, d=.6): return mix((boom(d, f), 0, 1.2), (env(bp(nz(.06), 200, 1500), .001, 3), 0, .5))
def ken_ket(d, f): t = T(d); return hump(dist(bp(sw(d, f, f * 1.7, "saw", vib=.18, vr=5) * (np.sin(2 * np.pi * (22 + 12 * np.sin(4 * t)) * t) > 0), 150, 2200), 2), .5)
def chuong(f, d): return bell(f, d, ((.5, .8, 1), (1, 1, .9), (1.19, .5, .7), (1.5, .4, .6), (2, .6, .5), (2.52, .3, .4), (3.0, .2, .3))) * (1 + .15 * np.sin(2 * np.pi * 3.1 * T(d)))
def cuoi(d, f, n): return mix(*[(hump(bp(sw(d, f * (1.1 - .05 * i), f * (.85 - .05 * i), "tri", vib=.03) + .25 * nz(d), 400, 4200), .3), i * d * 1.15, 1 - .1 * i) for i in range(n)])
def nhi(d, f0, f1): return hump(bp(dist(sw(d, f0, f1, "saw", vib=.022, vr=5.5), 1.2), 350, 2800), .35)   # dan nhi
S["b_han"] = vang(mix((lua(1.5), 0, 1), (gam(1.3, 72, 26, 4, (180, 700)), .1, 1), (boom(.8, 45), .1, .8)), .8, .3)
S["d_han"] = mix((hump(lua(.5), .6), 0, .9), (gam(.4, 95, 30), 0, .5))
S["b_ke"] = vang(mix((ga_gay(1.5), 0, .9), (boom(.5, 60), 0, .5)), 1.0, .45)
S["d_ke"] = mix((ga(.22, .8), 0, .6), (ga(.2, 1.05), .2, .7))
S["b_chan"] = vang(mix((ran(1.4), 0, .8), (gam(1.2, 58, 22, 4, (150, 600)), .15, 1)), .8, .35)
S["d_chan"] = mix((ran(.5), 0, .8), (gam(.4, 80, 28), .08, .4))
S["b_dbang"] = vang(mix((rit(.8, 2600, 1500), 0, .8), (rit(.7, 2400, 1300), .55, .6), *[(hump(bp(nz(.22), 80, 700), .4), .1 + .28 * i, 1.4) for i in range(4)]), 1.0, .4)
S["d_dbang"] = mix((rit(.35, 2500, 1700), 0, .7), (hump(bp(nz(.3), 100, 800), .5), .05, 1.0))
S["b_cocyem"] = vang(mix(*[(trong(62), i * .24, 1) for i in range(4)], (ken_ket(1.0, 90), .1, .4), (hump(sw(1.3, 146, 139, "tri", vib=.02), .5), 0, .5)), .9, .4)
S["d_cocyem"] = trong(75, .4)
S["b_chudong"] = vang(mix((ken_ket(1.4, 60), 0, .9), (boom(1.0, 40), .3, 1), (bell(190, 1.4), .3, .4), (hump(bp(nz(1.2), 1500, 6000), .5), .1, .3)), .8, .3)
S["d_chudong"] = mix((ken_ket(.45, 95), 0, .8), (boom(.3, 60), .25, .6))
S["b_congcong"] = vang(mix((gam(1.3, 64, 20, 4, (160, 650)), 0, 1), (nuoc(1.5, 90, 900), .1, 1), (boom(.9, 38), .35, 1), (env(bp(nz(.8), 60, 600), .01, 2), .35, .7)), .8, .3)
S["d_congcong"] = mix((gam(.45, 88, 24, 4, (200, 800)), 0, .8), (nuoc(.45, 150, 1100), 0, .6))
S["b_loiphong"] = vang(mix((chuong(98, 2.2), 0, 1), (chuong(98, 1.8), .8, .7), (env(bp(nz(.9), 60, 500), .1, 1.5), 0, .5)), 1.0, .4)
S["d_loiphong"] = chuong(156, .7)
S["b_hoabi"] = vang(mix((nhi(.7, 440, 660), 0, .5), (nhi(.8, 660, 415), .6, .5), (cuoi(.17, 760, 6), .35, .7), (boom(.7, 42), 0, .5)), 1.2, .6)
S["d_hoabi"] = vang(mix((cuoi(.1, 860, 3), 0, .7), (ran(.35), 0, .35)), .5, .4)
S["b_laodo"] = vang(mix((cuoi(.24, 175, 5), .1, .9), (trong(58), 0, .8), (hump(bp(nz(1.3), 900, 4200), .5), .2, .45), (boom(.9, 40), .5, .7)), 1.3, .55)   # tieng cuoi va tieng lat trang giay
S["d_laodo"] = vang(mix((hump(bp(nz(.3), 1200, 6000), .3), 0, .9), (cuoi(.12, 190, 2), .06, .5)), .5, .35)
S["b_quy"] = vang(mix((chuong(130, 1.6), 0, .9), (boom(1.0, 40), 0, .9), (sao([N(12), N(7), N(3), N(0)], .3, .16), .1, .4)), 1.0, .4)
S["b_xong"] = vang(mix(*[(hump(sw(1.7, N(i), N(i), "tri", vib=.006), .4), .05 * k, .4) for k, i in enumerate((0, 7, 12, 16, 19))], (sao([N(24), N(28), N(31), N(36)], .3, .16, "sin"), .5, .5)), 1.2, .5)
# ---- do roi ra dat: 1 thuong, 2 tot, 3 quy, 4 than; nhat da, nhat vat lieu
S["roi1"] = mix((go(300), 0, 1), (go(420), .07, .4))
S["roi2"] = vang(mix((go(330), 0, .7), (sao([N(19), N(24)], .1, .06, "sin"), .02, .7)), .3, .25)
S["roi3"] = vang(mix((boom(.3, 80), 0, .7), (bell(523, 1.0), .02, .6), (sao([N(12), N(19), N(24), N(31)], .2, .06, "sin"), .06, .7)), .8, .45)
S["roi4"] = vang(mix((boom(.7, 48), 0, 1), (chuong(262, 1.8), .02, .8), (sao([N(12), N(17), N(19), N(24), N(29), N(36)], .3, .085), .12, .7), (hump(bp(nz(1.0), 4000, 10000), .3), .1, .18)), 1.2, .5)
S["nhat_da"] = vang(mix((bell(1568, .4), 0, .7), (bell(2093, .5), .06, .6)), .3, .25)
S["nhat_vl"] = mix((env(sw(.07, 420, 760, "sin"), .003, 2), 0, .8), (env(sw(.08, 620, 1050, "sin"), .003, 2), .05, .6))
# ---- 12 boss vung san: b_ luc ra mat, d_ luc lay da
def san_(n, b, d): S["b_" + n] = vang(b, .9, .38); S["d_" + n] = d
san_("babi", mix((cuoi(.2, 190, 5), 0, .9), (gam(.9, 70, 18), .2, .6), (boom(.6, 55), 0, .7)), mix((cuoi(.12, 210, 2), 0, .8), (go(150), .05, .5)))
san_("bamuoi", mix((gam(1.5, 84, 28, 5, (240, 1100)), 0, 1.2), (env(bp(nz(1.0), 200, 2200), .05, 1.6), .1, .4), (boom(.7, 48), .1, .7)), gam(.45, 118, 34, 4, (300, 1200)))
san_("mada", mix((nuoc(1.4, 180, 900), 0, .9), (nhi(1.1, 392, 330), .2, .55), (hump(sw(1.2, 233, 220, "tri", vib=.03), .5), .1, .4)), mix((nuoc(.4, 250, 1300), 0, .9), (nhi(.3, 440, 350), 0, .3)))
san_("namcheo", mix((gam(1.1, 52, 14, 6, (120, 480)), 0, 1.1), *[(go(110), .5 + .11 * i, .8) for i in range(5)], (nuoc(.9, 90, 700), .5, .6)), mix((go(130), 0, 1), (go(100), .1, 1), (gam(.3, 70, 18), 0, .5)))
san_("hotinh", mix((rit(.4, 900, 1500), 0, .5), (cuoi(.1, 900, 7), .3, .6), (lua(1.2), .1, .7), (nhi(.8, 587, 784), .5, .4)), mix((rit(.22, 1000, 1700), 0, .6), (lua(.35), .05, .7)))
san_("moctinh", mix((ken_ket(1.5, 48), 0, 1), (gam(1.2, 44, 12, 5, (90, 380)), .2, 1), (hump(bp(nz(1.3), 1800, 7000), .5), .1, .35), (boom(.9, 38), .4, .8)), mix((ken_ket(.45, 70), 0, .9), (hump(bp(nz(.4), 1800, 7000), .5), 0, .3)))
san_("ngutinh", mix((nuoc(1.5, 70, 700), 0, 1), (hump(sw(1.4, 90, 240, "tri", vib=.05, vr=4), .5), .1, .9), (gam(1.0, 60, 20), .4, .7), (boom(.9, 36), .4, .9)), mix((hump(sw(.45, 140, 300, "tri", vib=.05), .5), 0, .8), (nuoc(.4, 120, 1000), 0, .6)))
san_("quybien", mix((gam(1.1, 96, 26, 4, (260, 900)), 0, 1), (clang(392, 1.0), .5, .5), (nuoc(1.2, 100, 1100), .2, .7), (cuoi(.16, 150, 4), .6, .6)), mix((clang(523, .4), 0, .5), (gam(.35, 120, 30), 0, .7)))
san_("nhaptrang", mix((rit(.35, 700, 980), 0, .35), (trong(58, .7), .4, 1.2), (ken_ket(1.0, 110), .45, .5), (gam(.9, 62, 16, 5, (140, 460)), .7, .8)), mix((trong(66, .35), 0, 1), (rit(.18, 800, 600), .05, .25)))
san_("phamnhan", mix((chuong(147, 1.6), 0, .8), (cuoi(.15, 330, 6), .3, .8), (lua(.8), .6, .5)), mix((bell(880, .5), 0, .4), (cuoi(.1, 360, 2), 0, .6), (ran(.25), .05, .3)))
san_("thienloi", mix((set_(1.2), 0, 1.1), *[(trong(54 + 4 * i, .6), .5 + .22 * i, 1) for i in range(4)], (boom(1.1, 34), .1, 1)), mix((trong(70, .4), 0, 1), (env(sw(.18, 3800, 400, "saw"), .001, 2), .04, .3)))
san_("quychua", mix((gam(1.5, 48, 16, 6, (110, 560)), 0, 1.2), (gam(1.3, 73, 22, 5, (200, 900)), .08, .7), (lua(1.4), .2, .7), (chuong(73, 1.8), .1, .7), (boom(1.1, 32), .1, 1)), mix((gam(.5, 66, 20, 5, (150, 700)), 0, 1), (lua(.4), .05, .5)))
# ---- 13 boss pho ban chua co tieng san (17 con kia dung lai tieng cung tich, xem pho_ban.gd AM)
san_("pb0_0", mix((gam(1.3, 58, 15, 5, (150, 700)), 0, 1.2), (boom(.6, 52), .25, .8)), mix((gam(.4, 74, 18, 4, (180, 800)), 0, 1), (boom(.3, 60), .1, .7)))
san_("pb0_1", mix((gam(.6, 105, 30, 5, (280, 1200)), 0, .9), (gam(.9, 92, 34, 5, (260, 1200)), .45, 1.1)), gam(.35, 140, 38, 4, (350, 1500)))
san_("pb1_0", mix((env(sw(.9, 147, 220, "saw", vib=.01), .05, 1), 0, .4), *[(trong(62, .5), .2 * i, 1) for i in range(5)], (clang(523, .7), .9, .5)), mix((clang(660, .4), 0, .5), (trong(74, .3), 0, .8)))
san_("pb1_1", mix((nhi(.7, 520, 880), 0, .7), (nhi(.6, 780, 420), .55, .7), (ran(.4), .9, .5)), mix((nhi(.25, 620, 980), 0, .6), (vut(.14, 1800, 8000), .08, .7)))
san_("pb2_0", mix((nuoc(1.4, 90, 800), 0, 1), (hump(sw(1.3, 110, 70, "saw", vib=.04, vr=5), .4), .1, .35), (gam(.9, 66, 17), .3, .8)), mix((nuoc(.4, 160, 1200), 0, 1), (gam(.3, 90, 24), .05, .6)))
san_("pb3_0", mix((chuong(110, 1.6), 0, 1), (ken_ket(.8, 70), .2, .5), (boom(.8, 42), .1, .9)), mix((clang(294, .5), 0, .7), (boom(.35, 56), 0, 1)))
san_("pb3_1", mix(*[(bat_(180 + 20 * i, .25), .07 * i, .7) for i in range(8)], (chuong(131, 1.4), .5, .7)), mix(*[(bat_(210 + 30 * i, .16), .05 * i, .9) for i in range(4)]))
san_("pb4_0", mix((cuoi(.16, 260, 5), 0, .9), (boom(.7, 46), .5, .8), (env(bp(nz(.7), 80, 700), .05, 1.6), .5, .7)), mix((cuoi(.1, 280, 2), 0, .7), (go(180), .1, .7)))
san_("pb5_0", mix(*[(chuong([147, 196, 175, 220][i % 4], .8), .2 * i, .7) for i in range(6)], (trong(60, .6), 0, 1), (trong(60, .6), .6, 1)), mix((chuong(220, .4), 0, .6), (vut(.18, 600, 5000), 0, .9)))
san_("pb6_0", mix((rit(.5, 1100, 700), 0, .8), (rit(.45, 1000, 620), .4, .7), (lua(1.0), .1, .9)), mix((rit(.22, 1200, 800), 0, .6), (lua(.3), .02, .8)))
san_("pb6_1", mix((gam(1.2, 78, 21, 6, (90, 420)), 0, 1.2), (clang(262, .8), .5, .6), (boom(.7, 44), .5, .9)), mix((vut(.22, 160, 1600), 0, .9), (clang(330, .4), .08, .5), (boom(.3, 58), .08, .8)))
san_("pb8_1", mix((chuong(165, 1.6), 0, 1), (chuong(165, 1.2), .6, .7), *[(go(620), .12 * i, .5) for i in range(8)]), mix((bell(330, .5), 0, .8), (go(600), 0, .7)))
san_("pb9_0", mix((ga(.2, 1.4), 0, .6), (ga(.18, 1.7), .18, .6), (ga(.25, 1.3), .36, .7), (clang(784, 1.0), .5, .6), (vut(.3, 900, 7000), .5, .8)), mix((ga(.12, 1.6), 0, .6), (vut(.16, 1200, 7500), .04, .9), (clang(988, .3), .1, .4)))
# ---- xuat
TO = {"b_": .92, "k_": .66, "p_": .72, "v_": .42, "d_": .72, "g_": .62}
RIENG = {"roi1": .3, "roi2": .4, "roi3": .6, "roi4": .8, "nhat_da": .3, "nhat_vl": .24, "vung": .3, "trung": .5, "dau": .62, "ne": .26, "goi": .42, "tan": .36, "no": .6, "nhat": .3, "lien": .22, "tu": .4, "thang": .5, "ke": .5}
data = b""; muc = {}
for n, x in S.items():
    x = np.nan_to_num(x - x.mean()); m = np.abs(x).max(); x = x / m
    v = np.where(np.abs(x) > .004)[0]; x = x[:v[-1] + 1]                         # cat duoi im
    k = min(len(x), 120); x[-k:] *= np.linspace(1, 0, k)
    to = RIENG.get(n, TO.get(n[:2], .6)); b = (x * to * 32000).astype("<i2").tobytes()
    muc[n] = [len(data), len(b)]; data += b
here = os.path.dirname(os.path.abspath(__file__)); out = os.path.join(here, "../game_hd/am")
open(out + "/am.bin", "wb").write(data); json.dump(muc, open(out + "/am.json", "w"), ensure_ascii=False)
print(len(S), "tieng,", len(data) // 1024, "KB,", round(sum(v[1] for v in muc.values()) / 2 / R, 1), "giay")
if __name__ == "__main__":
    for n in S:
        x = np.frombuffer(data[muc[n][0]:sum(muc[n])], "<i2") / 32768; f = np.abs(np.fft.rfft(x)); fr = np.fft.rfftfreq(len(x), 1 / R)
        print(f"{n:11s} {len(x)/R:4.2f}s dinh {np.abs(x).max():.2f} rms {np.sqrt((x**2).mean()):.3f} trong tam {int((f*fr).sum()/f.sum())}Hz")
