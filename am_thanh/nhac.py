# Nhac nen tu sang tac, tu tong hop bang numpy (khong lay giai dieu hay mau tieng cua ai).
# Chay: python3 nhac.py [ten bai...]  -> ../game_hd/nhac/<ten>.bin (ben trong la ogg vorbis, can ffmpeg de nen) + nhac.json
# Ngu cung: bac (ho xu xang xe cong), nam, oan, tay nguyen; nhac cu gia lap: tranh, bau, sao truc, nhi, nguyet, t'rung, ken bau, trong, mo, chieng.
# Cach viet giai dieu: "bac:so phach" moi o nhip cach nhau dau |; ' len quang, , xuong quang, - nghi. Duoi vong ve dau bai nen lap khong co moi noi.
import numpy as np, json, os, subprocess, sys, tempfile
R = 32000
rng = np.random.default_rng(11)
TAU = 2 * np.pi
THANG = {"bac": (0, 2, 5, 7, 9), "nam": (0, 3, 5, 7, 10), "oan": (0, 3, 5, 7, 9), "truong": (0, 2, 4, 7, 9), "nguyen": (0, 4, 5, 7, 11), "ma": (0, 3, 5, 6, 10)}
HOP = {"": (0, 4, 7), "m": (0, 3, 7), "s": (0, 5, 7), "2": (0, 2, 7), "5": (0, 7, 12)}
def hz(m): return 440 * 2 ** ((m - 69) / 12)
def T(d): return np.arange(int(R * d), dtype="float32") / R
def loc(x, lo, hi, bac=4):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(X / np.sqrt(1 + (lo / np.maximum(f, 1)) ** bac) / np.sqrt(1 + (f / hi) ** bac), len(x)).astype("float32")
def nz(d): return rng.uniform(-1, 1, int(R * d)).astype("float32")
def cong(f, fm, bien, tat, t):                                # cong hoa am: bien do tung bac, toc do tat tung bac
    ph = TAU * f * np.cumsum(fm) / R; y = np.zeros(len(t), "float32")
    for k, (a, q) in enumerate(zip(bien, tat), 1):
        if a > 1e-4 and k * f < R * .42: y += a * np.sin(k * ph) * (np.exp(-q * t) if q else 1)
    return y
def vao(t, a): return np.minimum(1, t / a)
def ra(x, d, r=.06):                                           # tha tay o giay thu d, tat trong r giay
    t = np.arange(len(x)) / R; return x * np.exp(-np.maximum(0, t - d) / r)
# ---- nhac cu: (cao do midi, do dai giay, luc 0..1, luot tu not truoc) -> mang mono
def tranh(m, d, v, tu=None):
    f = hz(m); L = min(3.2, d + 1.6); t = T(L); K = np.arange(1, 15); sang = .55 + .45 * v
    a = np.abs(np.sin(np.pi * K * .13)) / K ** (1.55 - .35 * sang); q = (1.5 + f / 420) * (1 + .22 * (K - 1))
    rung = 1 + .006 * np.sin(TAU * 5.6 * t) * np.clip((t - .22) * 4, 0, 1) * np.exp(-t) * (d > .45)
    y = cong(f, rung, a, q, t) * vao(t, .0015); c = loc(nz(.02), 1500, 6000) * np.exp(-T(.02) * 300); y[:len(c)] += .25 * v * c
    return ra(y, d + .5, .35) * v * .8
def nguyet(m, d, v, tu=None):                                  # dan nguyet: day to, am tram, tat nhanh
    f = hz(m); t = T(min(1.4, d + .5)); K = np.arange(1, 11); a = np.abs(np.sin(np.pi * K * .22)) / K ** 1.35; q = (4.2 + f / 260) * (1 + .3 * (K - 1))
    y = cong(f, 1 + .004 * np.exp(-t * 30), a, q, t) * vao(t, .001); c = loc(nz(.012), 700, 3500); y[:len(c)] += .35 * v * c * np.linspace(1, 0, len(c)); return ra(y, d + .2, .12) * v
def bau(m, d, v, tu=None):                                     # dan bau: luot dai, rung sau
    f = hz(m); t = T(d + 1.1); K = np.arange(1, 8); a = np.array([1, .42, .22, .12, .07, .04, .02]); q = .55 + .5 * (K - 1)
    lech = (hz(tu) / f if tu is not None and abs(tu - m) < 8 else 2 ** (-1.2 / 12)); fm = 1 + (lech - 1) * np.exp(-t / .055)
    fm = fm * (1 + .014 * np.sin(TAU * 5.1 * t) * np.clip((t - .25) * 2.2, 0, 1))
    return ra(cong(f, fm, a, q, t) * vao(t, .008), d, .3) * v * .75
def sao(m, d, v, tu=None):                                     # sao truc: hoi tho, rung cham, lay not luyen
    f = hz(m); t = T(d + .25); a = np.array([1, .34, .16, .05, .03]); lech = hz(tu) / f if tu is not None and abs(tu - m) < 6 else 2 ** (-.7 / 12)
    fm = (1 + (lech - 1) * np.exp(-t / .03)) * (1 + .007 * np.sin(TAU * 5.0 * t) * np.clip((t - .3) * 2.5, 0, 1)); hoi = 1 + .07 * np.sin(TAU * 5.0 * t + .8) * np.clip((t - .3) * 2, 0, 1)
    y = cong(f, fm, a, np.zeros(5), t) + .1 * loc(nz(d + .25)[:len(t)], f * .9, f * 3.2); phong = vao(t, .045) * (.82 + .18 * np.exp(-t * 5))
    return ra(y * hoi * phong, max(.05, d - .03), .05) * v * .62
def _keo(m, d, v, tu, mu, form, day, vib, sach):               # cac nhac cu keo, thoi co hoa am day
    f = hz(m); t = T(d + .3); K = np.arange(1, 1 + int(min(22, 9000 / f))); a = 1 / K ** mu * sum(g / (1 + ((K * f - c) / w) ** 2) for c, w, g in form)
    a = a / np.sqrt((a ** 2).sum()); lech = hz(tu) / f if tu is not None and abs(tu - m) < 8 else 2 ** (-.8 / 12)
    fm = (1 + (lech - 1) * np.exp(-t / day)) * (1 + vib * np.sin(TAU * 5.7 * t + .5) * np.clip((t - .16) * 3, 0, 1))
    y = cong(f, fm, a, np.zeros(len(K)), t) + sach * loc(nz(d + .3)[:len(t)], 900, 4200); s = vao(t, .07) * (.86 + .14 * np.sin(np.pi * np.clip(t / max(d, .1), 0, 1)))
    return ra(y * s, max(.05, d - .02), .07) * v
def nhi(m, d, v, tu=None): return _keo(m, d, v, tu, .75, ((480, 260, 1), (1150, 420, .8), (2500, 700, .3)), .05, .012, .012) * .62
def ken(m, d, v, tu=None): return np.tanh(_keo(m, d, v, tu, .35, ((900, 420, 1), (1900, 700, .8), (3100, 800, .25)), .03, .009, .01) * 1.3) * .5
def giong(m, d, v, tu=None): return _keo(m, d, v, tu, .9, ((620, 160, 1), (1050, 200, .7), (2700, 400, .12)), .09, .01, .02) * .6   # nhu tieng nguoi ngan
def trung(m, d, v, tu=None):                                   # dan t'rung: ong tre
    f = hz(m); t = T(.7); y = sum(a * np.sin(TAU * f * k * t) * np.exp(-q * t) for k, a, q in ((1, 1, 7), (2.02, .22, 13), (3.93, .3, 26), (6.2, .08, 45))); c = loc(nz(.015), 500, 2500); y[:len(c)] += .3 * c * np.linspace(1, 0, len(c)); return y * v * .8
def chuong(m, d, v, tu=None):                                  # chuong nho, khanh da
    f = hz(m); t = T(3.0); return sum(a * np.sin(TAU * f * k * t + k) * np.exp(-q * t) for k, a, q in ((1, 1, 1.5), (2.01, .4, 2.4), (2.76, .3, 3.4), (5.4, .12, 6))) * vao(t, .002) * v * .5
def tram(m, d, v, tu=None):                                    # day tram
    f = hz(m); t = T(d + .35); return ra(np.tanh(cong(f, np.ones(len(t)), (1, .5, .28, .14, .06), (1.1, 1.8, 2.6, 4, 6), t) * 1.2) * vao(t, .006), d, .1) * v * .8
def nen(m, d, v, tu=None):                                     # lop day em o duoi: ba giong lech nhau rat it
    f = hz(m); t = T(d + 1.1); y = sum(cong(f * 2 ** (c / 1200), 1 + .0015 * np.sin(TAU * (.21 + .05 * i) * t + i), (1, .42, .24, .12, .06, .03), np.zeros(6), t + 0) for i, c in enumerate((-6, 0, 7)))
    return y * np.minimum(1, t / .9) ** 1.4 * np.clip((d + 1.05 - t) / 1.0, 0, 1) ** 1.4 * v * .2
CU = {"tranh": tranh, "nguyet": nguyet, "bau": bau, "sao": sao, "nhi": nhi, "ken": ken, "giong": giong, "trung": trung, "chuong": chuong, "tram": tram, "nen": nen}
# ten: (vi tri trai phai -1..1, luong vang)
CHO = {"tranh": (-.35, .3), "nguyet": (.32, .18), "bau": (.05, .42), "sao": (.18, .45), "nhi": (-.12, .4), "ken": (.1, .3), "giong": (0, .75), "trung": (.38, .3), "chuong": (.45, .6), "tram": (0, .06), "nen": (0, .45), "go": (0, .22)}
# ---- bo go
def _cai(d=1.1, f=58, s=1.0): t = T(d); y = np.sin(TAU * f * (t + .055 * (1 - np.exp(-t * 26)))) * np.exp(-3.6 * t) + .45 * np.sin(TAU * f * 1.59 * t) * np.exp(-7 * t) + .2 * np.sin(TAU * f * 2.3 * t) * np.exp(-12 * t); c = loc(nz(.05), 90, 900) * np.exp(-T(.05) * 60); y[:len(c)] += .9 * s * c; return np.tanh(1.5 * y) * .85
def _chieng(f=92, d=4.5): t = T(d); return sum(a * np.sin(TAU * f * k * t + k * 2) * np.exp(-q * t) * (1 - .6 * np.exp(-t * b)) for k, a, q, b in ((1, 1, .8, 40), (1.012, .5, .8, 40), (1.52, .5, 1.1, 14), (2.0, .55, 1.0, 9), (2.71, .35, 1.4, 6), (3.6, .22, 1.9, 5), (4.9, .1, 2.6, 5))) * vao(t, .004) * .5
def _mo(f, d=.16): t = T(d); return (np.sin(TAU * f * t) + .5 * np.sin(TAU * f * 1.51 * t)) * np.exp(-38 * t) * vao(t, .0008) * .7
def _choe(d=.5, q=9): return loc(nz(d), 3800, 9500) * np.exp(-q * T(d)) * .5
GO = {"D": (_cai, 1.0), "d": (lambda: _cai(.7, 78, .8), .75), "t": (lambda: _cai(.4, 150, 1.2), .5), "k": (lambda: loc(nz(.09), 700, 3600) * np.exp(-T(.09) * 55) * 1.5, .5), "m": (lambda: _mo(560), .55), "n": (lambda: _mo(740), .45),
      "c": (_choe, .4), "h": (lambda: loc(nz(.07), 4500, 10000) * np.exp(-T(.07) * 60) * .7, .3), "G": (_chieng, .8), "g": (lambda: _chieng(138, 2.6), .5), "B": (lambda: _cai(1.6, 44, 1.3), 1.25)}
KHO = {}
def not_(cu, m, d, v, tu):
    k = (cu, m, round(d, 3), round(v * 12), tu if cu in ("bau", "sao", "nhi", "ken", "giong") else None)
    if k not in KHO: KHO[k] = CU[cu](m, d, v, tu).astype("float32")
    return KHO[k]
def doc(s, thang, goc, nhip):                                  # chuoi giai dieu -> [(phach, midi, dai)]
    ra_, p = [], 0.0
    for i, o in enumerate(s.split("|")):
        p0 = p
        for w in o.split():
            n, d = (w.split(":") + ["1"])[:2]; d = float(d)
            if n[0] != "-": b = int(n[0]) - 1; ra_.append((p, goc + THANG[thang][b] + 12 * (n.count("'") - n.count(",")), d))
            p += d
        assert abs(p - p0 - nhip) < 1e-6, (s, "o nhip", i + 1, p - p0)
    return ra_
class Bai:
    def __init__(s, ten, bpm, goc, thang, o, nhip=4):
        s.ten, s.b, s.goc, s.thang, s.nhip = ten, 60 / bpm, goc, thang, nhip; s.N = int(R * o * nhip * s.b); s.o = o
        s.kho = np.zeros((2, s.N), "float32"); s.uot = np.zeros((2, s.N), "float32"); s.r = np.random.default_rng(len(ten) * 97 + bpm); s.dung = 0
    def dat(s, x, luc, ten, to=1.0, lech=0.0):                 # vong ve dau khi qua cuoi bai
        p, w = CHO[ten]; p = np.clip(p + lech, -.9, .9); g = (np.cos((p + 1) * np.pi / 4) * 1.3, np.sin((p + 1) * np.pi / 4) * 1.3); i = int(luc * R) % s.N; x = x * to
        while len(x):
            n = min(len(x), s.N - i)
            for c in (0, 1): s.kho[c, i:i + n] += x[:n] * g[c]; s.uot[c, i:i + n] += x[:n] * g[c] * w
            x = x[n:]; i = 0
    def hat(s, o, cu, giai, to=1.0, cao=0, luyen=.25, lech=0.0):   # giai dieu; luyen: ty le not hoa my
        tu = None; dem = s.N / R / s.nhip / s.b
        for p, m, d in doc(giai, s.thang, s.goc + cao, s.nhip):
            t = (o * s.nhip + p) * s.b + s.r.uniform(-.008, .012); dai = d * s.b; v = (.86 if p % s.nhip == 0 else .74 if p % 1 == 0 else .64) + s.r.uniform(-.05, .05)
            if cu in ("tranh", "nguyet") and d >= 2:           # not dai cua dan gay: ve day dan nho lai
                n = int(d * 4); [s.dat(not_(cu, m, .25 * s.b, v * (1 - .5 * i / n), None), t + i * .25 * s.b, cu, to, lech) for i in range(n)]
            else:
                if s.r.random() < luyen and d >= 1:            # not luyen: cham bac tren ngay truoc
                    k = min((x for x in (s.goc + cao + THANG[s.thang][j] + 12 * u for j in range(5) for u in (-1, 0, 1, 2)) if x > m)); s.dat(not_(cu, k, .07, v * .55, None), t - .075, cu, to, lech)
                s.dat(not_(cu, m, dai * (.97 if cu != "sao" else .93), v, tu), t, cu, to, lech)
            tu = m
    def hop(s, h):
        k = 0
        while k < len(h) and (h[k].isdigit()): k += 1
        g = int(h[:k]); return g if g < 7 else g - 12, HOP[h[k:]]
    def dem(s, o, hops, nen=.0, rai=None, tram=None, cu="tranh", to=.5, cao=0, lech=0.0, nenc=0):   # hoa am, rai day, day tram
        for i, h in enumerate(hops.split()):
            g, q = s.hop(h); t0 = (o + i) * s.nhip * s.b; bar = s.nhip * s.b
            if nen: [s.dat(not_("nen", s.goc + nenc + g + x + (12 if x == q[1] and g < 0 else 0), bar, .8, None), t0, "nen", nen, l) for x, l in zip((q[0], q[1], q[2], q[0] + 12), (-.5, .45, -.15, .2))]
            if rai:
                A = [g + x + 12 * u for u in range(3) for x in q]; b = bar / len(rai)
                for j, c in enumerate(rai):
                    if c != ".": s.dat(not_(cu, s.goc + cao + A[int(c)], b * 1.6, (.8 if j % (len(rai) // 2) == 0 else .58) + s.r.uniform(-.05, .05), None), t0 + j * b + s.r.uniform(0, .01), cu, to, lech)
            if tram:
                b = bar / len(tram)
                for j, c in enumerate(tram):
                    if c != ".": s.dat(not_("tram", 36 + (s.goc + g + (7 if c == "5" else 12 if c == "8" else 0) - 36) % 24 % (19 if c != "8" else 24), b * (1.8 if ".." in tram[j + 1:j + 3] else .95), .8, None), t0 + j * b, "tram", .62)
    def go(s, o, n, mau, to=1.0):                              # mau: chuoi cac o, lap cho du n o
        M = mau.split("|")
        for i in range(n):
            P = [x.strip() for x in M[i % len(M)].split("+")]
            for P_ in P:
                b = s.nhip * s.b / len(P_)
                for j, c in enumerate(P_):
                    if c in GO:
                        k = ("go", c, s.r.integers(3))
                        if k not in KHO: KHO[k] = GO[c][0]().astype("float32")
                        s.dat(KHO[k], (o + i) * s.nhip * s.b + j * b + s.r.uniform(0, .006), "go", GO[c][1] * to * (1 if j % 4 == 0 else .72) * s.r.uniform(.9, 1.05), {"m": .4, "n": .5, "h": -.4, "c": .3, "k": -.25, "t": -.2, "g": .35}.get(c, 0))
    def vuot(s, o, phach, len_=True, n=12, to=.4, cao=0):       # tieng "a" cua dan tranh: luot ca hang day
        D = [s.goc + cao + THANG[s.thang][i % 5] + 12 * (i // 5) for i in range(n)]; D = D if len_ else D[::-1]
        for i, m in enumerate(D): s.dat(not_("tranh", m, .3, .35 + .4 * i / n, None), (o * s.nhip + phach) * s.b + i * .042, "tranh", to, i / n * .5)
    def xong(s, vang=2.0, am=.34):
        L = int(R * vang); f = np.fft.rfftfreq(s.N, 1 / R); y = np.zeros((2, s.N), "float32")
        for c in (0, 1):
            ir = nz(vang) * np.exp(-6.2 * np.arange(L) / L); ir[:int(.018 * R)] = 0; ir = loc(ir, 260, 4200); ir /= np.sqrt((ir ** 2).sum()); h = np.zeros(s.N, "float32"); h[:min(L, s.N)] = ir[:s.N]
            y[c] = s.kho[c] + am * np.fft.irfft(np.fft.rfft(s.uot[c]) * np.fft.rfft(h), s.N) * 2.2
            X = np.fft.rfft(y[c]); y[c] = np.fft.irfft(X / np.sqrt(1 + (32 / np.maximum(f, 1)) ** 4) / np.sqrt(1 + (f / 10500) ** 4) * (1 - .4 / (1 + (f / 110) ** 4)) * (1 + 1.5 * f ** 2 / (f ** 2 + 2600 ** 2)), s.N)      # cat rung duoi 32 Hz, bot tram (loa dien thoai nho), sang hon chut
        y /= np.sqrt((y ** 2).mean()) * 7; return np.tanh(y * 1.1) / 1.1
# ================= cac bai =================
def dau():                                                      # man dau: "Gui troi" - trang trong roi mo ra
    s = Bai("dau", 78, 62, "nam", 24); H1, H2 = "0m 3 5m 0m 0m 3 10s 0m", "3 5m 10s 7m 0m 5m 10s 7s"
    A = "1:1.5 2:.5 3:1 4:1 | 5:1.5 4:.5 3:2 | 4:1 5:.5 1':.5 5:1 4:1 | 3:3 -:1 | 1:1.5 2:.5 3:1 4:1 | 5:1 1':1 2':1.5 1':.5 | 5:1 4:.5 3:.5 2:1 5,:1 | 1:3 -:1"
    B = "1':1.5 5:.5 1':1 2':1 | 3':2 2':1 1':1 | 2':1.5 1':.5 5:1 4:1 | 5:3 -:1 | 4:1 5:1 1':1 2':1 | 4':1.5 3':.5 2':1 1':1 | 5:1 1':.5 5:.5 4:1 3:1 | 4:3 -:1"
    s.dem(0, "0m 10s 5m 7s", nen=.55, rai="02345432", cu="tranh", to=.42); s.go(0, 4, "G.......|........|D.......|D...D.dd"); s.vuot(3, 2.6); s.hat(0, "sao", "-:4 | -:2 4:1 5:1 | 1':3 5:1 | 4:4", .5, 12)
    s.dem(4, H1, nen=.6, rai="02435342", tram="1.....5.", to=.36); s.hat(4, "bau", A, 1.0); s.go(4, 8, "G...m...|D...m.m.|....m...|D..dm.m.", .7)
    s.dem(12, H2, nen=.8, rai="0234543202345432", tram="1..11.5.", to=.3); s.hat(12, "nhi", B, .72); s.hat(12, "sao", B, .5, 12); s.go(12, 8, "D..dD.d.+c.......|D..dD.dd|D..dD.d.|D.ddD.dddd.dDdDd", .85); s.vuot(12, 0); s.vuot(16, 0)
    s.dem(20, "0m 3 10s 0m", nen=.6, rai="02435342", tram="1.....5.", to=.38); s.hat(20, "bau", "1:1.5 2:.5 3:1 4:1 | 5:1.5 4:.5 3:1 2:1 | 3:1 2:.5 1:.5 5,:1 2:1 | 1:4", .95); s.go(20, 4, "G...m...|D...m.m.|D...m...|G.......", .7)
    return s.xong(2.4, .4)
def lang():                                                     # lang que: sao dieu, mo tre, tranh rai
    s = Bai("lang", 98, 60, "bac", 28); H1, H2 = "5 0 5 5 2m 0s 7s 5", "2m 5 0 2m 7s 5 0 5"
    A = "3:.5 4:.5 5:1 4:.5 3:.5 2:1 | 1:.5 2:.5 3:1 2:2 | 3:.5 4:.5 5:1 1':.5 5:.5 4:1 | 3:.5 4:.5 2:1 3:2 | 5:.5 1':.5 5:1 4:.5 5:.5 3:1 | 2:.5 3:.5 4:1 3:.5 2:.5 1:1 | 2:.5 1:.5 2:1 3:.5 4:.5 5:1 | 4:.5 3:.5 2:.5 4:.5 3:2"
    B = "1':1.5 5:.5 4:1 5:1 | 3:3 2:1 | 1':1 2':.5 1':.5 5:1 4:1 | 5:3 -:1 | 4:1 5:.5 4:.5 3:1 2:1 | 1:1 2:1 3:2 | 4:.5 5:.5 4:.5 3:.5 2:1 4:1 | 3:3 -:1"
    s.dem(0, "5 0 2m 7s", nen=.3, rai="0243.342", tram="1...5...", to=.45); s.go(0, 4, "m..m..m.|m..m.nm.", .7); s.vuot(3, 3)
    s.dem(4, H1, nen=.35, rai="0.24.342", tram="1...5.1.", to=.4); s.hat(4, "sao", A, .72, 12, .35); s.go(4, 8, "d..m..m.+..h...h.|d..md.mn+..h...h.", .75)
    s.dem(12, H2, nen=.5, rai="02435342", tram="1.....5.", to=.36); s.hat(12, "bau", B, .9); s.hat(12, "sao", "-:4 | -:2 5:.5 1':.5 5:1 | -:4 | -:1 5:.5 1':.5 2':1 1':1 | -:4 | -:2 3':.5 2':.5 1':1 | -:4 | -:1 3':.5 2':.5 1':1 5:1", .4, 12, .1); s.go(12, 8, "d...m...|....m.n.", .6)
    s.dem(20, H1, nen=.4, rai="0.24.342", tram="1.5.1.5.", cu="nguyet", to=.34); s.hat(20, "tranh", A, 1.0, 12, .2); s.hat(20, "nhi", "5:4 | 4:3 -:1 | 5:4 | 3:3 -:1 | 1':4 | 5:2 4:2 | 4:2 5:2 | 3:3 -:1", .3); s.go(20, 8, "d..md.m.+h.h.h.h.|d..md.mn+h.h.h.hh", .75)
    return s.xong(1.6, .3)
def rung():                                                     # rung nui: thang Tay Nguyen, dan t'rung, chieng ba
    s = Bai("rung", 88, 57, "nguyen", 24); H1, H2 = "0 0 5 0 0 4m 5 0", "0 4m 5 0 0 7 5 0"
    A = "4:1.5 5:.5 4:1 3:1 | 2:3 -:1 | 1:.5 2:.5 3:1 4:1 2:1 | 1:3 -:1 | 4:1.5 5:.5 1':1 5:1 | 4:2 3:1 2:1 | 3:.5 4:.5 3:.5 2:.5 1:1 5,:1 | 1:3 -:1"
    B = "1':2 5:1 4:1 | 5:2 4:2 | 3:1 4:1 5:1 4:1 | 2:4 | 1':1.5 2':.5 1':1 5:1 | 4:3 3:1 | 2:1 3:1 4:.5 3:.5 2:1 | 1:4"; C = "g..g..g.+D.......|g..g.gg.+D...d..."
    s.dem(0, "0 0 5 0", nen=.4, rai="0.23.4.3", cu="trung", to=.6, cao=12); s.go(0, 4, C, .6)
    s.dem(4, H1, nen=.45, rai="0.23.423", tram="1.....1.", cu="trung", to=.5, cao=12); s.hat(4, "sao", A, .75, 12, .3); s.go(4, 8, C, .6)
    s.dem(12, H2, nen=.6, rai="0243024302430243", tram="1..1..5.", cu="trung", to=.36, cao=12); s.hat(12, "giong", B, .6, 0, .1); s.hat(12, "tranh", B, .45, 12, .2); s.go(12, 8, C + "|g..g..g.+D..d..d.|g.gg.gg.+D...d.dd", .7)
    s.dem(20, "0 5 0 0", nen=.4, rai="0.23.4.3", tram="1.......", cu="trung", to=.55, cao=12); s.hat(20, "sao", "4:1.5 5:.5 4:1 3:1 | 3:1 2:1 1:2 | 2:.5 3:.5 2:1 1:1 5,:1 | 1:3 -:1", .65, 12); s.go(20, 4, C, .55)
    return s.xong(2.2, .4)
def bien():                                                     # song nuoc: song tranh len xuong, bau ho khoan
    s = Bai("bien", 68, 62, "truong", 20); song = "0234567654320234"; H1, H2 = "0 7s 9m 7s 5 9m 7s 0", "9m 5 9m 5 7s 9m 2m 0"
    A = "3:1 5:2 4:1 | 3:1 2:.5 1:.5 2:2 | 3:1 5:1.5 1':.5 5:1 | 4:3 -:1 | 1':1.5 5:.5 4:1 3:1 | 2:1 3:1 5:2 | 4:1 3:.5 2:.5 1:1 5,:1 | 1:3 -:1"
    B = "5:1 1':2 2':1 | 1':1.5 5:.5 4:2 | 5:1 1':1 3':1.5 2':.5 | 1':3 -:1 | 2':1.5 1':.5 5:1 4:1 | 3:2 5:2 | 4:.5 5:.5 4:.5 3:.5 2:1 3:1 | 1:4"
    s.dem(0, "0 9m 5 7", nen=.5, rai=song, to=.4, tram="1......."); s.go(0, 4, "....h...h.......", .5)
    s.dem(4, H1, nen=.55, rai=song, tram="1...5...", to=.33); s.hat(4, "bau", A, 1.0, 0, .3); s.go(4, 8, "D.......+..h...h.|....m...+..h...h.", .5)
    s.dem(12, H2, nen=.7, rai=song, tram="1..1..5.", to=.3); s.hat(12, "sao", B, .65, 12, .3); s.hat(12, "nhi", "3:4 | 1:2 4:2 | 5:4 | 4:4 | 4:4 | 5:4 | 2:4 | 3:4", .3); s.go(12, 8, "D..d..d.+h.h.h.h.|D..d.m.m+h.h.h.h.", .5)
    return s.xong(2.4, .42)
def den():                                                      # den mieu: oan, chuong, mo tung, hoi tho dai
    s = Bai("den", 60, 57, "oan", 18); H1, H2 = "0m 0m 5 7s 0m 5 10s 0m", "5 0m 5 7s 0m 5 7s 0m"
    A = "1:2 4:2 | 3:1.5 2:.5 1:2 | 3:1 4:1 5:1.5 4:.5 | 4:4 | 1':2 5:1 4:1 | 3:1 5:1 4:2 | 3:1 2:1 1:1 5,:1 | 1:4"; B = "4:2 5:1 1':1 | 2':3 1':1 | 5:1.5 4:.5 3:2 | 4:3 -:1 | 1':1 2':.5 1':.5 5:1 4:1 | 3:1.5 4:.5 2:2 | 1:1 2:1 3:1 5,:1 | 1:4"
    s.dem(0, "0m 5", nen=.7); s.go(0, 2, "G...m...m...m...", .8); s.hat(0, "chuong", "1':2 4:2 | 3:2 5:2", .5, 12, 0)
    s.dem(2, H1, nen=.75, rai="0...2...4...3...", tram="1.......", to=.4, cao=12); s.hat(2, "bau", A, 1.05, 0, .35); s.go(2, 8, "G...m...|....m...", .6)
    s.dem(10, H2, nen=.85, rai="0.2.4.3.5.4.3.2.", tram="1.....5.", to=.33); s.hat(10, "sao", B, .62, 12, .35); s.hat(10, "giong", "3:4 | 1:4 | 3:4 | 1:4 | 1:4 | 3:4 | 4:4 | 1:4", .4, 0, 0); s.go(10, 8, "G...m...|....m...|D...m...|....m.m.", .6); s.hat(10, "chuong", "5:4 | -:4 | 3':4 | -:4 | 1':4 | -:4 | 4:4 | 1':4", .28, 12, 0)
    return s.xong(3.2, .5)
def troi():                                                     # coi troi: chuong khanh, sao doi, day sang
    s = Bai("troi", 90, 60, "truong", 24); H1, H2 = "9m 5 0 2m 5 7s 7s 0", "0 7s 5 0 7s 9m 7s 0"
    A = "5:1 1':1 3':1.5 2':.5 | 1':2 5:2 | 3:1 5:1 1':1 2':1 | 5:3 -:1 | 5:1 1':1 4':1.5 3':.5 | 2':2 1':1 5:1 | 4:1 5:1 2':1 1':1 | 1':3 -:1"
    B = "3':2 2':1 1':1 | 2':1.5 3':.5 5:2 | 1':2 5:1 4:1 | 3:3 -:1 | 4:1 5:1 1':1 2':1 | 3':1.5 4':.5 3':1 2':1 | 1':1 2':1 5:1 4:1 | 1':4"
    s.dem(0, "5 7s 9m 7s", nen=.7, rai="0246543202465432", to=.36, cao=12); s.go(0, 4, "G.......|........", .5); s.vuot(0, 0, n=14, cao=12); s.vuot(2, 0, n=14, cao=12)
    s.dem(4, H1, nen=.75, rai="0246543202465432", tram="1...5...", to=.28, cao=12); s.hat(4, "sao", A, .66, 12, .3); s.hat(4, "chuong", "5:4 | 1':4 | 5:4 | 5:4 | 1':4 | 2':4 | 2':4 | 1':4", .3, 12, 0); s.go(4, 8, "D.......+..h...h.|..h...h.", .5)
    s.dem(12, H2, nen=.9, rai="0246543202465432", tram="1..1..5.", to=.28, cao=12); s.hat(12, "nhi", B, .55); s.hat(12, "sao", B, .42, 12); s.hat(12, "giong", "3:4 | 4:4 | 5:4 | 3:4 | 4:4 | 5:4 | 4:4 | 3:4", .4); s.go(12, 8, "D..d..d.+c.......|D..d.dd.", .6); s.vuot(12, 0, n=14, cao=12); s.vuot(16, 0, n=14, cao=12)
    s.dem(20, "9m 5 7s 0", nen=.75, rai="0246543202465432", tram="1.......", to=.3, cao=12); s.hat(20, "sao", "5:1 1':1 3':1.5 2':.5 | 1':1 2':1 5:2 | 4:1 5:1 2':1 5:1 | 1':4", .6, 12); s.go(20, 4, "D.......|..h...h.", .5)
    return s.xong(2.8, .45)
def bac():                                                      # phuong Bac tru tinh: nhi ke, tranh dem, sao dap
    s = Bai("bac", 70, 57, "nam", 20); H1, H2 = "0m 0m 5m 3 8 3 10s 0m", "5m 3 8 5m 0m 8 10s 0m"
    A = "4:1 5:1 1':1.5 2':.5 | 1':1 5:1 4:2 | 3:1 4:1 5:1 3:1 | 2:3 -:1 | 4:1 5:1 1':1 3':1 | 2':1.5 1':.5 5:2 | 4:1 3:.5 2:.5 3:1 5,:1 | 1:3 -:1"
    B = "3':1.5 2':.5 1':1 2':1 | 5:3 4:1 | 5:1 1':1 2':1 4':1 | 3':3 -:1 | 4':1 3':.5 2':.5 1':1 5:1 | 4:2 5:1 1':1 | 3:1 4:.5 3:.5 2:1 5,:1 | 1:4"
    s.dem(0, "0m 8 5m 7m", nen=.5, rai="0.2.4.5.4.3.2.3.", to=.5, cao=12); s.hat(0, "sao", "-:4 | -:4 | 1':1.5 5:.5 4:2 | 5:3 -:1", .45, 12)
    s.dem(4, H1, nen=.6, rai="0.243.420.243.42", tram="1.....5.", to=.38, cao=12); s.hat(4, "nhi", A, .85, 0, .3); s.go(4, 8, "........|D.....m.", .45)
    s.dem(12, H2, nen=.75, rai="0243542302435423", tram="1..1..5.", to=.3, cao=12); s.hat(12, "sao", B, .6, 12, .3); s.hat(12, "nhi", "1:4 | 2:4 | 1:4 | 3:4 | 4:4 | 1':2 5:2 | 4:4 | 1:4", .42); s.go(12, 8, "D...h.h.|d...h.hm", .5); s.vuot(12, 0, to=.3); s.vuot(18, 2, False, to=.25)
    return s.xong(2.6, .42)
def ma():                                                       # dem ma quai: day rung, bau vong, mo le loi
    s = Bai("ma", 62, 57, "ma", 18); H1, H2 = "0m 8 5m 0m 10s 8 5m 0m", "0m 8 5m 8 0m 5m 10s 0m"
    A = "1:1 -:1 4:1.5 3:.5 | 2:3 -:1 | 1:1 2:1 3:.5 4:.5 3:1 | 1:3 -:1 | 5:2 4:1 3:1 | 4:3 -:1 | 3:1 2:1 1:1 5,:1 | 1:4"; B = "1':3 2':1 | 1':1 5:1 4:2 | 3:2 4:1 5:1 | 4:4 | -:1 1':1 5:1 4:1 | 3:3 2:1 | 1:1 3:1 2:1 5,:1 | 1:4"
    s.dem(0, "0m 0m", nen=.7, nenc=-12); s.go(0, 2, "G.......m.......|......m.....n...", .7); s.hat(0, "giong", "1:4 | 4:3 3:1", .5)
    s.dem(2, H1, nen=.75, rai="0...4.......3...", tram="1.......", to=.45, cao=12, nenc=-12); s.hat(2, "bau", A, 1.0, 0, .3); s.go(2, 8, "D.D.....|......m.|D.D.....|...n..m.", .55)
    s.dem(10, H2, nen=.85, rai="0.4.3...5.4.....", tram="1.......", cu="chuong", to=.35, cao=12, nenc=-12); s.hat(10, "giong", B, .62, 0, .15); s.hat(10, "nhi", "1:4 | -:4 | 3:4 | 4:3 -:1 | 1':4 | -:4 | 5:2 4:2 | 1:4", .3, 12, 0); s.go(10, 8, "D.D.....+G.......|......m.|D.D.....|..n...m.", .55); s.vuot(13, 2, False, 10, .22)
    return s.xong(3.4, .55)
def tran():                                                     # tran thuong: nguyet chay, trong nhip, nhi dan
    s = Bai("tran", 134, 57, "nam", 32); H1, H2 = "0m 3 8 7m 0m 5m 10s 0m", "5m 0m 3 0m 5m 3 10s 7m"; R1 = "0020300200203040"
    A = "1:1 1:.5 2:.5 3:1 4:1 | 5:1.5 4:.5 3:2 | 4:1 4:.5 5:.5 1':1 5:1 | 4:3 -:1 | 1':1 5:.5 1':.5 2':1 1':1 | 5:1 4:1 3:2 | 2:.5 3:.5 4:.5 3:.5 2:1 5,:1 | 1:3 -:1"
    B = "3':1 2':.5 1':.5 2':1 5:1 | 1':2 4:2 | 5:.5 1':.5 5:.5 4:.5 3:1 5:1 | 4:3 -:1 | 3':1 4':.5 3':.5 2':1 1':1 | 2':1 1':.5 5:.5 1':2 | 4:.5 5:.5 1':1 5:.5 4:.5 3:1 | 4:4"
    G = "D..dk.d.D.d.k.d.+h.h.h.h.h.h.h.h.|D..dk.d.D.ddk.dd+h.h.h.h.h.h.h.h."; T_ = "1.1.1.5.1.1.5.1."
    s.dem(0, "0m 0m 10s 7m", nen=.35, rai=R1, tram=T_, cu="nguyet", to=.5); s.go(0, 4, "D...d...D...d...|D...d...D.d.d.d.|D..dk.d.D..dk.d.|D.ddkdddDdDdDdDd", .8); s.vuot(3, 3)
    s.dem(4, H1, nen=.45, rai=R1, tram=T_, cu="nguyet", to=.4); s.hat(4, "nhi", A, .85, 12, .3); s.go(4, 8, G, .78); s.go(4, 1, "c...............", .8)
    s.dem(12, H2, nen=.55, rai="0243024302430243", tram=T_, cu="nguyet", to=.34); s.hat(12, "sao", B, .7, 12, .35); s.hat(12, "tranh", B, .4, 0, 0); s.go(12, 8, G, .78); s.go(12, 1, "c...............", .8)
    s.dem(20, H1, nen=.55, rai=R1, tram=T_, cu="nguyet", to=.38); s.hat(20, "nhi", A, .7, 12, .3); s.hat(20, "sao", A, .5, 24, .2); s.go(20, 8, G, .82); s.go(20, 1, "c...............", .8)
    s.dem(28, "8 10s 5m 7m", nen=.5, rai="0202020203030303", tram="1.11.11.1.11.11.", cu="nguyet", to=.42); s.hat(28, "tranh", "1':.5 5:.5 4:.5 5:.5 1':1 2':1 | 2':.5 1':.5 5:.5 1':.5 5:1 4:1 | 3:.5 4:.5 5:.5 4:.5 3:1 5:1 | 4:4", .6, 12, 0); s.go(28, 4, "D.dDd.dDd.dDd.d.|D.dDd.dDd.dDd.dd|D.dDd.dDd.dDd.d.|DdkdDdkdDdDdDDDD", .8)
    return s.xong(1.3, .24)
def boss():                                                     # tran boss: ken bau, trong tran, quang nua cung de doa
    s = Bai("boss", 148, 50, "nam", 36); H1, H2 = "0m 0m 8 10s 0m 5m 1 0m", "8 0m 3 7m 5m 8 10s 7"; R1 = "0003000300040003"
    A = "1:1.5 1:.5 2:1 1:1 | 4:2 3:1 2:1 | 1:1.5 1:.5 3:1 4:1 | 5:3 -:1 | 1':1.5 5:.5 4:1 5:1 | 3:2 2:1 3:1 | 4:.5 3:.5 2:.5 1:.5 2:1 5,:1 | 1:3 -:1"
    B = "4:.5 5:.5 1':1 5:.5 4:.5 5:1 | 4:3 -:1 | 5:.5 1':.5 2':1 1':.5 5:.5 1':1 | 5:3 -:1 | 1':.5 2':.5 3':1 2':.5 1':.5 2':1 | 4':2 3':1 2':1 | 1':1 5:1 4:1 5:1 | 4:4"
    G = "B..dD.d.B.d.D.dd+k...k...k...k...|B.ddD.d.B.d.D.d.+k...k...k.k.k..."; T_ = "1.1.1.1.1.1.5.1."
    s.dem(0, "0m 0m 1 0m", nen=.7, tram=T_, rai=R1, cu="nguyet", to=.42, cao=12, nenc=0); s.go(0, 4, "B.......B......+G...............|B.....d.B.....dd|B...d...B.d.d.d.|BdddDdddBdddDDDD", .85); s.hat(0, "giong", "1:4 | 1:4 | 2:4 | 1:4", .5, 12)
    s.dem(4, H1, nen=.75, rai=R1, tram=T_, cu="nguyet", to=.36, cao=12); s.hat(4, "ken", A, .6, 12, .25); s.hat(4, "nhi", A, .55, 12, 0); s.go(4, 8, G, .82); s.go(4, 1, "c...............", .9)
    s.dem(12, H2, nen=.85, rai="0230023002300230", tram=T_, cu="nguyet", to=.34, cao=12); s.hat(12, "nhi", B, .75, 12, .2); s.hat(12, "sao", B, .5, 24, .2); s.go(12, 8, G, .82); s.go(12, 1, "c...............", .9)
    s.dem(20, "0m 1 0m 1", nen=.8, rai="0...0...0.0.0...", tram="1...1...1.1.1...", cu="nguyet", to=.4, cao=12); s.hat(20, "giong", "1:2 4:2 | 2:4 | 1:2 5:2 | 4:4", .7, 12); s.go(20, 4, "B...B...B.B.B...|B...B...BdBdBddd|B...B...B.B.B...|BdddBdddBdBdDDDD+G...............", .9)
    s.dem(24, H1, nen=.85, rai=R1, tram=T_, cu="nguyet", to=.36, cao=12); s.hat(24, "ken", A, .6, 12, .25); s.hat(24, "sao", A, .42, 24, 0); s.hat(24, "giong", "1:4 | 4:4 | 1:4 | 5:4 | 4:4 | 3:4 | 2:4 | 1:4", .5, 12); s.go(24, 8, G, .86); s.go(24, 1, "c...............", .9)
    s.dem(32, "8 10s 5m 7", nen=.8, rai="0202020203030303", tram="1.11.11.1.11.11.", cu="nguyet", to=.4, cao=12); s.hat(32, "nhi", "1':1 5:.5 4:.5 5:1 1':1 | 2':1 1':.5 5:.5 1':2 | 3':1 2':1 1':1 5:1 | 4:4", .7, 12); s.go(32, 4, "B.dDd.dDB.dDd.d.|B.dDd.dDB.dDd.dd|B.dDd.dDB.dDd.d.|BdddDdddBdBdDDDD", .85)
    return s.xong(1.6, .28)
def san():                                                      # boss vung san: hanh khuc cham ma nang, cong chieng, hop ca
    s = Bai("san", 116, 52, "oan", 30); H1, H2 = "0m 0m 5 0m 0m 5 8 0m", "0m 5 0m 3 5 5 10s 7"
    A = "1:2 2:1 3:1 | 4:3 3:1 | 2:1 3:1 5:1.5 4:.5 | 4:4 | 1':2 5:1 4:1 | 5:1.5 4:.5 3:2 | 2:1 1:1 3:1 2:1 | 1:4"; B = "4:1 5:.5 4:.5 1':2 | 2':1.5 1':.5 5:2 | 4:1 5:.5 1':.5 2':1 3':1 | 2':4 | 3':1.5 2':.5 1':1 2':1 | 5:2 1':2 | 4:1 3:1 2:1 3:1 | 4:4"
    G = "B.....dDB..dD.dd+g..g..g.g..g..g.|B.....dDB.ddDdDd+g..g..g.g..g..g."; T_ = "1..1..1.1..1..5."; R1 = "0204030402040304"
    s.dem(0, "0m 0m", nen=.7, tram="1.......1......."); s.go(0, 2, "B.......B.......+G...............|B...B...B.B.BdDD", .9); s.hat(0, "giong", "1:2 4:2 | 3:4", .6, 12)
    s.dem(2, H1, nen=.85, rai=R1, tram=T_, cu="nguyet", to=.32, cao=12); s.hat(2, "ken", A, .6, 12, .2); s.hat(2, "giong", A, .5, 12, 0); s.go(2, 8, G, .85); s.go(2, 1, "c...............+G...............", .8)
    s.dem(10, H2, nen=.95, rai="0243542302435423", tram=T_, cu="tranh", to=.36, cao=12); s.hat(10, "nhi", B, .7, 12, .25); s.hat(10, "ken", B, .3, 12, 0); s.go(10, 8, G, .85); s.go(10, 1, "c...............", .8); s.vuot(10, 0); s.vuot(14, 0)
    s.dem(18, "0m 1 0m 10s", nen=.85, tram="1.......1.1.1...", rai="0.......3.......", to=.4, cao=12); s.hat(18, "sao", "4:2 5:1 1':1 | 2':3 1':1 | 4:1 5:1 1':1 5:1 | 4:4", .6, 24); s.go(18, 4, "B...B...B...B...+g.......g.......|B...B...B.B.B.B.|B...B...B...B...+g.......g.......|BdBdBdBdBdBdDDDD", .85)
    s.dem(22, H1, nen=.95, rai=R1, tram=T_, cu="nguyet", to=.32, cao=12); s.hat(22, "ken", A, .58, 12, .2); s.hat(22, "nhi", A, .5, 24, 0); s.hat(22, "giong", "4:4 | 1':4 | 5:4 | 4:4 | 4:4 | 5:4 | 1':4 | 4:4", .45, 12, 0); s.go(22, 8, G, .88); s.go(22, 1, "c...............+G...............", .8)
    return s.xong(2.2, .34)
BAI = {"dau": (dau, -18), "lang": (lang, -19), "rung": (rung, -19), "bien": (bien, -19), "den": (den, -19.5), "troi": (troi, -19), "bac": (bac, -19), "ma": (ma, -20), "tran": (tran, -17.5), "boss": (boss, -16.5), "san": (san, -16.5)}
here = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(here, "../game_hd/nhac")
def do_to(p):                                                   # do to theo EBU R128 (LUFS) bang ffmpeg
    e = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", p, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr.split("Summary:")[1]
    return float(e.split("I:")[1].split("LUFS")[0]), float(e.split("Peak:")[1].split("dBFS")[0])
def ghi(p, y, r=R):
    import wave
    w = wave.open(p, "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(r); w.writeframes((np.clip(y.T, -1, 1) * 32700).astype("<i2").tobytes()); w.close()
def doc_ogg(p):
    b = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-f", "s16le", "-ac", "2", "-"], capture_output=True).stdout; return np.frombuffer(b, "<i2").reshape(-1, 2).T / 32768
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); mp = os.path.join(OUT, "nhac.json"); muc = json.load(open(mp)) if os.path.exists(mp) else {}
    for n in sys.argv[1:] or BAI:
        f, dich = BAI[n]; y = f(); KHO.clear()
        with tempfile.TemporaryDirectory() as d:
            w = d + "/a.wav"; g = 1.0
            for _ in range(3):
                z = np.tanh(y * g / .82) * .82; ghi(w, z); L, P = do_to(w); g *= 10 ** ((dich - L) / 20)
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w, "-c:a", "libvorbis", "-q:a", "1.6", "-map_metadata", "-1", "-f", "ogg", f"{OUT}/{n}.bin"], check=True)
        o = doc_ogg(f"{OUT}/{n}.bin"); noi = np.abs(o[:, 0] - o[:, -1]).max(); buoc = np.percentile(np.abs(np.diff(o)).max(0), 99.9)
        F = np.abs(np.fft.rfft(o.mean(0))) ** 2; fr = np.fft.rfftfreq(o.shape[1], 1 / R); tp = lambda a, b: 100 * F[(fr >= a) & (fr < b)].sum() / F.sum()
        kb = os.path.getsize(f"{OUT}/{n}.bin") // 1024; muc[n] = {"dai": round(o.shape[1] / R, 3)}
        print(f"{n:5s} {o.shape[1]/R:5.1f}s {kb:4d}KB LUFS {L:5.1f} dinh {np.abs(o).max():.2f} be {int((np.abs(o)>.985).sum())} noi {noi:.3f}/buoc {buoc:.3f} lech mau {o.shape[1]-y.shape[1]}  <150Hz {tp(20,150):.0f}% 150-600 {tp(150,600):.0f}% 600-2500 {tp(600,2500):.0f}% 2.5-6k {tp(2500,6000):.1f}% >6k {tp(6000,16000):.1f}%", flush=True)
    json.dump(muc, open(mp, "w"))
