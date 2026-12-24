// THU=1 RIENG=<thu muc> node thu_tl.mjs [dia chi]: thu the luc va bang xep hang tren may chu thu (Nakama chay kem --runtime.env THU=1).
import { readFileSync } from "node:fs";
const GOC = process.argv[2] || "http://127.0.0.1:7350", WS = GOC.replace("http", "ws"), KHOA = "guitroi-1", dau = Date.now().toString(36).slice(-6);
const K = /http_key: "([^"]+)"/.exec(readFileSync(process.env.RIENG + "/may_chu.yml", "utf8"))[1];
const V = JSON.parse(readFileSync(new URL("../mo_dun/vung_du.json", import.meta.url), "utf8"));
let hong = 0, dem = 0;
const dat = (b, t) => { dem++; if (!b) hong++; console.log((b ? "DAT  " : "HONG ") + t); }, cho = (ms) => new Promise((r) => setTimeout(r, ms)), b64 = (s) => Buffer.from(s).toString("base64");
async function goi(c, d, t, h) { const r = await fetch(GOC + d, { method: c, headers: { "Content-Type": "application/json", ...h }, body: JSON.stringify(t) }), j = await r.json().catch(() => ({})); return { ma: r.status, j, loi: j?.message || "" }; }
const qt = (d) => goi("POST", "/v2/rpc/quan_tri?unwrap&http_key=" + K, d);
class N {
	constructor(t) { this.ten = t + dau; this.dn = t.toLowerCase() + "_" + dau; this.doi = {}; this.cid = 0; this.tin = []; }
	async vao() { const r = await goi("POST", "/v2/account/authenticate/email?create=true", { email: this.dn + "@guitroi.invalid", password: "matkhau123", vars: { ten: this.ten } }, { Authorization: "Basic " + b64(KHOA + ":") }); this.tk = r.j.token; return this; }
	rpc(t, d = {}) { return goi("POST", `/v2/rpc/${t}?unwrap`, d, { Authorization: "Bearer " + this.tk }); }
	async ht(d = {}) { if (d.lam) await cho(130); return this.rpc("ht", d); }
	noi() { return new Promise((ok) => { this.ws = new WebSocket(`${WS}/ws?lang=en&status=true&format=json&token=${this.tk}`); this.ws.onopen = () => ok(this); this.ws.onmessage = (e) => { const m = JSON.parse(e.data); if (m.cid && this.doi[m.cid]) this.doi[m.cid](m); else if (m.match_data) this.nhan(Number(m.match_data.op_code || 0), JSON.parse(Buffer.from(m.match_data.data, "base64"))); }; }); }
	gui(m) { const cid = String(++this.cid); return new Promise((r) => { this.doi[cid] = r; this.ws.send(JSON.stringify({ cid, ...m })); setTimeout(() => r({ het: 1 }), 3000); }); }
	async vung(z) { await cho(750); const r = await this.rpc("vd", { z }); if (r.ma !== 200) return r; this.q = {}; this.het = null; const m = await this.gui({ match_join: { match_id: r.j.id } }); this.tran = m.match?.match_id; for (let i = 0; i < 20 && !this.vaoRoi; i++) await cho(50); return { ma: this.tran ? 200 : 0, m }; }
	nhan(op, d) {
		this.tin.push([op, d]);
		if (op === 20) { this.vaoRoi = d; this.so = d.toi.so; this.x = d.toi.x; this.y = d.toi.y; this.q = {}; d.q.forEach((q) => { this.q[q.i] = q; }); }
		if (op === 23) { d.q.forEach((x) => { const q = this.q[x[0]]; if (q) { [, q.x, q.y, q.hp] = x; } }); d.p.forEach((p) => { if (p[0] === this.so) { this.hp = p[5]; this.tx = p[1]; this.ty = p[2]; } }); }
		if (op === 24) d.forEach((e) => { if (e[0] === "q") this.q[e[1].i] = e[1]; if (e[0] === "c") delete this.q[e[1]]; });
		if (op === 25) { this.minh = d; if (d.keo) [this.x, this.y] = d.keo; }
		if (op === 26) { this.het = d; this.vaoRoi = null; }
	}
	op(o, d) { this.ws.send(JSON.stringify({ match_data_send: { match_id: this.tran, op_code: String(o), data: b64(JSON.stringify(d)) } })); }
	buoc(x, y, d = 11) { const l = Math.hypot(x - this.x, y - this.y); if (l > 1) { const k = Math.min(1, d / l); this.x += (x - this.x) * k; this.y += (y - this.y) * k; } this.op(1, [Math.round(this.x), Math.round(this.y), 0, 1]); return l; }
	async toi(x, y, gan = 6, giay = 25) { const h = Date.now() + giay * 1000; while (Date.now() < h && !this.het) { if (this.buoc(x, y) < gan) return true; await cho(100); } return false; }
}
const [a, b, c] = await Promise.all(["Aha", "Bobo", "Coco"].map((t) => new N(t).vao()));
await Promise.all([a.noi(), b.noi(), c.noi()]);
let r = await a.ht(); dat(r.ma === 200 && r.j.cap === 1 && r.j.mac.vu.id === "riu1" && r.j.xu === 0, "hanh trang moi: " + r.loi);
await a.rpc("nv"); await a.rpc("luu", { ban: "", ma: "0123456789abcdef", luu: { stage: 5, exp: 5e5, items: { riu5: 1 }, wear: { vu: "riu5" }, nv: "lua" }, suc: 999 });
r = await a.ht(); dat(r.j.cap === 1 && r.j.mac.vu.id === "riu1", "ban luu tu sua khong lot vao hanh trang Vung Du");
r = await a.vung(1); dat(r.ma !== 200 && r.loi.includes("cấp 8"), "chua du cap thi khong vao: " + r.loi);
r = await a.ht({ lam: "mac", u: "bia" }); dat(r.ma !== 200, "khong mac duoc mon khong co");

const du = async (n, cap, dd = []) => { await qt({ lam: "ht_thu", ten: n.ten, cap, xu: 5000, do: dd }); const r = await n.ht(); return r.j; };
const tl = async (n, d = {}) => { if (d.lam) await cho(850); return n.rpc("tl", d); }, T = "Hội " + dau;
r = await tl(a, { lam: "tao", ten: T }); dat(r.ma !== 200 && r.loi.includes("cấp 10"), "chua du cap thi khong lap duoc: " + r.loi);
await du(a, 30, ["riu4", "ao4"]); await du(b, 20); await du(c, 12);
r = await a.ht(); for (const m of r.j.kho) r = await a.ht({ lam: "mac", u: m.u }); const lucA = r.j.luc;
r = await a.rpc("xh", { bang: "luc" }); dat(r.j.toi.d === lucA && r.j.ds.every((x, i, t) => !i || t[i - 1].d >= x.d), "bang luc chien dung so, dung thu tu: " + lucA);
r = await a.rpc("xh", { bang: "cap" }); dat(r.j.toi.d === 30 && r.j.toi.ten === a.ten, "bang cap do"); dat((await a.rpc("xh", { bang: "nv" })).ma !== 200, "bang la bi tu choi");
r = await tl(a, { lam: "tao", ten: "đụ má" }); dat(r.ma !== 200, "ten the luc tuc bi chan");
r = await tl(a, { lam: "tao", ten: T }); dat(r.ma === 200 && r.j.tl.chu && (await a.ht()).j.xu === 3000, "lap the luc, tru 2000 xu " + r.loi); const G = r.j.tl?.id;
r = await tl(b, { lam: "tao", ten: T }); dat(r.ma !== 200 && (await b.ht()).j.xu === 5000, "ten trung thi khong mat xu: " + r.loi);
r = await tl(a, { lam: "tao", ten: T + "2" }); dat(r.ma !== 200, "moi nguoi mot the luc");
r = await tl(b, { lam: "vao", id: G }); dat(r.ma === 200 && r.j.tl.ds.length === 2 && !r.j.tl.chu, "vao the luc " + r.loi); await tl(c, { lam: "vao", id: G });
const l3 = (await Promise.all([a, b, c].map((n) => n.ht()))).reduce((s, x) => s + x.j.luc, 0); r = await b.rpc("xh", { bang: "the_luc" }); dat(r.j.toi.d === l3 && r.j.toi.p === 3, "bang the luc = tong luc chien ba nguoi: " + l3);
r = await tl(b, { lam: "duoi", id: (await tl(a)).j.toi }); dat(r.ma !== 200, "khong phai chu thi khong duoi duoc ai");
const idC = (await tl(c)).j.toi, idB = (await tl(b)).j.toi; r = await tl(a, { lam: "duoi", id: idC }); dat(r.ma === 200 && r.j.tl.ds.length === 2 && !(await tl(c)).j.tl, "chu moi nguoi ra");
r = await tl(a, { lam: "trao", id: idB }); dat(r.ma === 200 && !r.j.tl.chu && (await tl(b)).j.tl.chu, "trao chuc chu"); r = await tl(b, { lam: "roi" }); dat(r.ma === 200 && !r.j.tl && (await tl(a)).j.tl.chu, "chu roi thi nguoi con lai len thay");
await tl(b, { lam: "vao", id: G });
// tim duong ra ngoai vong yen: loang tren luoi, tranh vat can
function duong(v, tu, den) {
	const W = v.dac[0].length, H = v.dac.length, tr = (x, y) => x > 0 && y > 0 && x < W - 1 && y < H - 1 && v.dac[y][x] !== "1", o = (p) => [Math.floor(p[0] / 8), Math.floor((p[1] + 7) / 8)], [sx, sy] = o(tu), [ex, ey] = o(den);
	const q = [[sx, sy]], cu = { [sx + sy * W]: null }; for (let i = 0; i < q.length; i++) { const [x, y] = q[i]; if (x === ex && y === ey) { const d = []; let p = [x, y]; while (p) { d.push([p[0] * 8 + 4, p[1] * 8 - 3]); p = cu[p[0] + p[1] * W]; } return d.reverse(); } for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const k = x + dx + (y + dy) * W; if (tr(x + dx, y + dy) && !(k in cu)) { cu[k] = [x, y]; q.push([x + dx, y + dy]); } } } return [];
}
const di = async (n, z, den) => { const v = V.vung[z]; for (const p of duong(v, [n.x, n.y], den).filter((_, i) => i % 3 === 2)) if (!await n.toi(p[0], p[1], 14, 5)) break; };
await a.vung(4); await b.vung(4); await c.vung(4); await cho(300); const D = V.vung.trangvuong.dau; let ra = null; for (let g = 0; g < 6.28 && !ra; g += 0.3) { const p = [D[0] + Math.cos(g) * 125, D[1] + Math.sin(g) * 125]; const d = p[0] > 30 ? duong(V.vung.trangvuong, D, p) : []; if (d.length && d.length < 45) ra = p; }
dat(b.vaoRoi.ds.some((x) => x.tl === T), "thay ten the luc tren dau"); r = await tl(a, { lam: "roi" }); dat(r.ma !== 200, "dang o vung thi khong doi the luc");
await Promise.all([a, b, c].map((n) => di(n, "trangvuong", ra))); a.tin = [];
for (let i = 0; i < 9; i++) { [a, b, c].forEach((n) => n.buoc(ra[0], ra[1])); a.op(2, { a: "chieu", g: 0 }); a.op(2, { a: "danh", g: Math.atan2(c.y - a.y, c.x - a.x) }); await cho(420); }
const tr = (n) => a.tin.some((t) => t[0] === 24 && t[1].some((e) => e[0] === "d" && e[1] === "p" && e[2] === n.so && e[5] === a.so)); dat(tr(c) && !tr(b), `map PK: danh trung nguoi ngoai (${tr(c)}), khong trung nguoi nha (${tr(b)})`);
// chu the luc tu xoa tai khoan: the luc con nguyen, nguoi con lai len lam chu
r = await a.rpc("tk", { lam: "xoa", mk: "matkhau123" }); dat(r.ma === 400 || r.ma === 409, "dang o vung thi chua cho xoa: " + r.ma + " " + r.loi);
a.ws.close(); await cho(17000); r = await a.rpc("tk", { lam: "xoa", mk: "matkhau123" }); dat(r.ma === 200, "roi vung roi thi xoa duoc " + r.loi);
r = await tl(b); dat(r.j.tl && r.j.tl.ds.length === 1 && r.j.tl.chu, "chu xoa tai khoan thi nguoi con lai len lam chu");
console.log(`KET QUA the luc: ${hong ? "HONG " + hong : "DAT"} (${dem} muc)`); process.exit(hong ? 1 : 0);
