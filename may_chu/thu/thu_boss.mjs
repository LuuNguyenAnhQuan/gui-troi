// node thu_boss.mjs [so nguoi=1] [phan tram tinh y ne don=80] [bat|may]  (may: co tro thu may vao thay cho du ba): chay ca 30 boss pho ban trong bo nho, khong can Nakama.
// Nguoi may: cap bang cap pho ban + 2, mac do dung tam cap +4; thay vong bao thi cham 0,3 giay moi chay. Dem gio ha, so lan nga, chieu nao da ra.
import { readFileSync } from "node:fs";
import vm from "node:vm";
const NG = Number(process.argv[2] || 1), TINH = Number(process.argv[3] || 80) / 100, md = new URL("../mo_dun/", import.meta.url);
let gio = 0, hong = 0, muc = 0;
const dat = (b, t) => { muc++; if (!b) { hong++; console.log("HONG " + t); } };
const D = class extends Date { static now() { return 1.8e12 + gio * 100; } };
const BAT = process.argv[4] === "bat";      // bat: nga khong mat mang, de gap du 30 boss va du chieu
const kho = {}, tin = [];
const nk = new Proxy({ fileRead: (f) => readFileSync(new URL(f, md), "utf8"), binaryToString: (x) => x.s, localcacheGet: (k, d) => d, storageRead: (ds) => ds.flatMap((d) => kho[d.userId + d.key] ? [{ value: kho[d.userId + d.key], version: "1", key: d.key, userId: d.userId, collection: d.collection }] : []),
	storageWrite: (ds) => ds.map((d) => { kho[d.userId + d.key] = JSON.parse(JSON.stringify(d.value)); return { version: "1" }; }), accountGetId: (u) => ({ user: { userId: u, displayName: u, username: u } }), usersGetId: (us) => us.map((u) => ({ userId: u, displayName: u, username: u })), userGroupsList: () => ({ userGroups: [] }) }, { get: (o, k) => k in o ? o[k] : () => ({}) });
const cx = vm.createContext({ Date: D, console, JSON, Math });
vm.runInContext(readFileSync(new URL("index.js", md), "utf8"), cx);
const dp = { matchLabelUpdate() {}, broadcastMessage: (op, d, ai) => tin.push([op, JSON.parse(d), ai]), matchKick: () => { throw Error("bi da ra"); } }, ctx = { matchId: "t" }, log = { error: (...a) => { throw Error(a.join(" ")); }, warn() {}, info() {} };
const bang = JSON.parse(nk.fileRead("vung_du.json")).do, xa = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
const chieu = {}, dong = [];
for (let p = 0; p < 10; p++) {
	const z = 7 + p, V = cx.VD[z], cap = V.cap + 2, bac = cap < 9 ? 2 : cap < 30 ? 3 : 4;
	ctx.matchId = "t" + p;
	const st = cx.vdMo(ctx, log, nk, { z, kenh: 1, ma: "ABCD", may: process.argv[4] === "may" ? 1 : 0 }).state, s = cx.VDG.lay(ctx), ps = [];
	for (let i = 0; i < NG; i++) {
		const u = "u" + p + "_" + i, mac = {};
		for (const [o, k] of [["vu", "vu"], ["ao", "ao"], ["bua", "bua"], ["nhan", "nhan"], ["nhan2", "nhan"]]) { const ds = Object.keys(bang).filter((x) => bang[x].o === k && bang[x].cap === bac); mac[o] = { u: o, id: ds[(p + i) % ds.length], d: 4 }; }
		kho[u + "ht"] = { xu: 0, exp: cx.tongExp(cap) + 1, mac, kho: [], khoa: "", ha: 0, chet: 0, boss: 0, tran: "" };
		ps.push({ userId: u, sessionId: u, username: u });
	}
	for (const x of ps) dat(cx.vdXin(ctx, log, nk, dp, 0, st, x, {}).accept, "vao duoc");
	cx.vdVao(ctx, log, nk, dp, 0, st, ps);
	const W = Math.floor(s.b.w / 8), loang = (c) => { const D = new Map(), h = [[Math.floor(c.x / 8), Math.floor((c.y + 7) / 8)]]; D.set(h[0][1] * W + h[0][0], 0); for (let i = 0; i < h.length; i++) { const [x, y] = h[i], d = D.get(y * W + x); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const k = (y + b) * W + x + a; if (x + a < 0 || x + a >= W || D.has(k) || s.b.dac[y + b]?.[x + a] !== "0") continue; D.set(k, d + 1); h.push([x + a, y + b]); } } return D; }, duong = s.cho.map(loang);
	duong.forEach((D, i) => dat(D.has(Math.floor((s.b.dau[1] + 7) / 8) * W + Math.floor(s.b.dau[0] / 8)), `pho ban ${p + 1}: di bo toi duoc cho boss ${i + 1}`));
	const nguy = [], bot = ps.map(() => ({ nga: 0 }));
	let ve = 0, bd = 0, ten = "", dem = {}, het = null, mau = 0;
	for (let t = 0; t < 9000 && !het; t++) {
		gio++;
		const ms = [], q = Object.values(s.q);
		ps.forEach((x, i) => {
			const a = s.ng[x.userId], b = bot[i];
			if (!a) return;
			let mx = a.x, my = a.y, chay = false;
			const trong = (o) => nguy.some((v) => v.bo !== undefined && !v.bo[i] && s.t >= v.thay && s.t <= v.t && cx.vdTrongVung(v, o));
			if (trong(a)) {      // tim cho an toan gan nhat
				let tot = null, l = 1e9;
				for (let g = 0; g < 16; g++) for (const r of [14, 28, 50, 80, 120, 170]) { const o = { x: a.x + Math.cos(g * .3927) * r, y: a.y + Math.sin(g * .3927) * r }; if (r < l && !cx.vdDac(s, o.x, o.y) && !trong(o)) { l = r; tot = o; } }
				if (tot) { chay = true; const k = Math.min(1, 12 / l); mx = a.x + (tot.x - a.x) * k; my = a.y + (tot.y - a.y) * k; if (l > 40) ms.push([2, x, { a: "ne", g: 0 }]); }
			}
			if (!chay) {
				let m = null, l = 1e9;
				for (const o of q) { const d = xa(o, a) + (o.b ? 40 : 0); if (d < l) { l = d; m = o; } }
				const dich = m || (s.cho[s.pb.chang]), d = xa(dich, a), g = Math.atan2(dich.y - a.y, dich.x - a.x);
				if (m && d < 40 + m.r) { ms.push([2, x, { a: "chieu", g }]); ms.push([2, x, { a: "danh", g }]); }
				else if (d > 60) {      // con xa: di theo duong ngan nhat toi cho boss; vuong goc thi di tiep theo no vai nhip
					if (!(b.lai > gio) || !b.D) { b.D = loang(dich); b.lai = gio + 12; }
					const D = b.D, X = Math.floor(a.x / 8), Y = Math.floor((a.y + 7) / 8); let t = [X, Y], k = D.get(Y * W + X) ?? 1e9;
					for (let n = 0; n < 2; n++) { const [x0, y0] = t; for (const [i, j] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const v = D.get((y0 + j) * W + x0 + i); if (v < k) { k = v; t = [x0 + i, y0 + j]; } } }
					mx = t[0] * 8 + 4; my = t[1] * 8 - 3;
				} else { const k = Math.min(1, 12 / Math.max(1, d)); mx = a.x + (dich.x - a.x) * k; my = a.y + (dich.y - a.y) * k; if (b.cu && xa(b.cu, a) < 2) b.vong = gio + 12; }
				b.cu = { x: a.x, y: a.y };
			}
			if (a.hp < a.cs.max * 0.5) ms.push([2, x, { a: "an" }]);
			ms.push([1, x, [mx, my, 0, 1]]);
		});
		if (BAT) for (const a of Object.values(s.ng)) a.nga = 0;
		tin.length = 0;
		const nga0 = Object.values(s.ng).map((a) => a.nga).join();
		if (!cx.vdNhip(ctx, log, nk, dp, t, st, ms.map(([op, x, d]) => ({ opCode: op, sender: x, data: { s: JSON.stringify(d), byteLength: 9 } })))) break;
		for (const v of s.vg) if (v.hien && !v.bo) { v.bo = ps.map(() => Math.random() > TINH); v.thay = s.t + 3; nguy.push(v); }
		for (const v of s.sa) if (!v.bo) { v.bo = ps.map(() => false); v.kd = "v"; v.thay = s.t + 3; v.t = s.t + 60; nguy.push(v); }
		for (const o of Object.values(s.q)) if (o.bao && o.bao !== o.bao0) { o.bao0 = o.bao; nguy.push({ kd: "v", x: o.x, y: o.y, r: o.r + (o.b ? 46 : 28), t: o.bao, thay: s.t + 2, bo: ps.map(() => Math.random() > TINH) }); }
		for (let i = nguy.length; i--;) if (nguy[i].t < s.t) nguy.splice(i, 1);
		if (Object.values(s.ng).map((a) => a.nga).join() !== nga0) dem.nga = (dem.nga || 0) + 1;
		for (const [op, d] of tin) {
			if (op === 26 && ++ve === NG) het = d;
			if (op === 24) for (const e of d) {
				for (const n of e) dat(n !== null && n === n, "su kien khong co so hong: " + JSON.stringify(e));
				if (e[0] === "q" && e[1].bo && e[1].b === 2 && e[1].i === s.pb.boss) { bd = gio; ten = e[1].bo.ten; dem = { chieu: new Set() }; mau = e[1].max; }
				if (e[0] === "f") { dem.chieu?.add(e[2]); chieu[e[2]] = 1; }
				if (e[0] === "c" && bd && !s.pb.boss) { dong.push([p + 1, ten, V.cap, mau, (gio - bd) / 10, dem.nga || 0, dem.chieu.size]); bd = 0; }
			}
		}
		if (bot.kinh) break;
	}
	if (process.argv[4] === "may") { const tk = Object.values(s.pb.tk), tg = tk.reduce((a, x) => a + x.st, 0); console.log(`   pho ban ${p + 1}: ` + tk.map((x) => `${x.ten} ${Math.round(100 * x.st / tg)}%`).join(", ") + `, tro thu het mang ${s.pb.may.het}, ${Math.round((s.t - s.pb.dau) / 10)}s`); dat(tk.length === Math.max(3, NG), "du ba bong nguoi"); }
	dat(het?.ly === "xong" || !het, `pho ban ${p + 1} ket thuc: ${JSON.stringify(het).slice(0, 80)}`);
	if (het?.ly !== "xong") console.log(`  pho ban ${p + 1}: dung o chang ${s.pb.chang + 1}, ${ten}, sau ${(gio - bd) / 10}s, ly do ${het?.ly}, ${het?.boi || ""}, con ${s.pb.con} quai`);
}
for (const d of dong) console.log(`  pb${d[0]} ${d[1].padEnd(20)} cap ${d[2]} mau ${String(d[3]).padStart(6)} ha trong ${String(d[4]).padStart(5)}s, nga ${d[5]}, ${d[6]} chieu`);
const tatCa = cx.PHO_BAN.flatMap((p) => p.boss.flatMap((b) => b.chieu.map((c) => c[1]))), chua = tatCa.filter((c) => !chieu[c]);
if (BAT) { dat(dong.length === 30, "ha du 30 boss"); dat(dong.every((d) => d[4] > 25 && d[4] < 300), "khong boss nao qua nhanh hay qua lau: " + dong.filter((d) => d[4] <= 25 || d[4] >= 300).map((d) => d[1] + " " + d[4])); dat(chua.length <= 3, "gan het chieu da ra"); }
console.log(`${dong.length}/30 boss bi ha, ${tatCa.length - chua.length}/${tatCa.length} chieu da ra${chua.length ? ", chua thay: " + chua.join(", ") : ""}`);
console.log(`KET QUA boss: ${hong ? "HONG " + hong : "DAT"} (${muc} muc)`);
process.exit(hong ? 1 : 0);
