// THU=1 RIENG=<thu muc> node thu_vd.mjs [dia chi]: thu Vung Du tren may chu thu (Nakama chay kem --runtime.env THU=1).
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

// ---------- mac, dap, ban, luyen ----------
const loai = (cap, o) => Object.keys(V.do).find((k) => V.do[k].cap === cap && V.do[k].o === o);
await qt({ lam: "ht_thu", ten: a.ten, cap: 30, xu: 100000, do: [loai(4, "vu"), loai(4, "ao"), loai(4, "nhan"), loai(4, "nhan"), loai(4, "bua"), ...Array(5).fill(loai(2, "vu"))] });
r = await a.ht(); dat(r.j.cap === 30 && r.j.kho.length === 10, "may chu thu dat san nhan vat");
for (const m of r.j.kho.filter((m) => V.do[m.id].cap === 4)) r = await a.ht({ lam: "mac", u: m.u });
dat(Object.values(r.j.mac).every((m) => m && V.do[m.id].cap === 4) && r.j.kho.length === 7, "mac du nam o, do cu ve kho");
const truoc = r.j.xu; r = await a.ht({ lam: "dap", u: r.j.mac.vu.u }); dat(r.j.mac.vu.d === 1 && r.j.xu < truoc, "dap len +1, tru xu");
const nam = r.j.kho.filter((m) => V.do[m.id].cap === 2).map((m) => m.u);
r = await a.ht({ lam: "luyen", us: [nam[0], nam[0], nam[1], nam[2], nam[3]] }); dat(r.ma !== 200, "luyen khong nhan mon trung");
r = await a.ht({ lam: "luyen", us: nam }); dat(r.ma === 200 && V.do[r.j.kq].cap === 3 && r.j.kho.length === 3, "nam mon cap 2 thanh mot mon cap 3");
const x0 = r.j.xu; r = await a.ht({ lam: "ban", u: r.j.kho[0].u }); dat(r.j.xu > x0 && r.j.kho.length === 2, "ban lay xu");
r = await Promise.all([a.rpc("ht", { lam: "ban", u: r.j.kho[0].u }), a.rpc("ht", { lam: "ban", u: r.j.kho[0].u })]); dat(r.filter((x) => x.ma === 200).length <= 1, "ban hai lan cung luc chi duoc mot");
await cho(200); r = await a.ht(); const vu = r.j.mac.vu.u; r = await a.ht({ lam: "khoa", u: vu }); dat(r.j.khoa === vu, "khe hon mot mon");

// ---------- danh nhau ----------
await qt({ lam: "ht_thu", ten: b.ten, cap: 30, do: ["ao", "bua", "nhan", "nhan", "vu"].map((o) => loai(3, o)) });
r = await b.ht(); for (const m of r.j.kho) r = await b.ht({ lam: "mac", u: m.u });
dat((await a.vung(6)).ma === 200 && (await b.vung(6)).ma === 200 && a.tran === b.tran, "hai nguoi cung kenh Bat Chu");
dat(b.vaoRoi.ds.some((x) => x.ten === a.ten) && b.vaoRoi.q.length >= 17, "thay nguoi va quai");
r = await a.ht({ lam: "ban", u: vu }); dat(r.ma !== 200 && r.loi.includes("Vùng Dữ"), "trong tran khong sua duoc hanh trang");
const D = V.vung.batchu.dau;
const bHp = b.minh?.hp ?? b.vaoRoi.toi.hp; for (let i = 0; i < 6; i++) { a.op(2, { a: "danh", g: Math.atan2(b.y - a.y, b.x - a.x) }); a.buoc(b.x, b.y); await cho(420); }
dat((b.hp ?? bHp) >= bHp, "trong vong yen khong ai danh duoc ai");
const nx = a.x; a.op(1, [a.x + 700, a.y, 1, 1]); await cho(400); dat(Math.abs((a.tx ?? nx) - nx) < 150, "nhay xa bi giu lai"); await cho(200);
// tim duong ra ngoai vong yen: loang tren luoi, tranh vat can
function duong(v, tu, den) {
	const W = v.dac[0].length, H = v.dac.length, tr = (x, y) => x > 0 && y > 0 && x < W - 1 && y < H - 1 && v.dac[y][x] !== "1", o = (p) => [Math.floor(p[0] / 8), Math.floor((p[1] + 7) / 8)], [sx, sy] = o(tu), [ex, ey] = o(den);
	const q = [[sx, sy]], cu = { [sx + sy * W]: null }; for (let i = 0; i < q.length; i++) { const [x, y] = q[i]; if (x === ex && y === ey) { const d = []; let p = [x, y]; while (p) { d.push([p[0] * 8 + 4, p[1] * 8 - 3]); p = cu[p[0] + p[1] * W]; } return d.reverse(); } for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const k = x + dx + (y + dy) * W; if (tr(x + dx, y + dy) && !(k in cu)) { cu[k] = [x, y]; q.push([x + dx, y + dy]); } } } return [];
}
const di = async (n, z, den) => { const v = V.vung[z]; for (const p of duong(v, [n.x, n.y], den).filter((_, i) => i % 3 === 2)) if (!await n.toi(p[0], p[1], 14, 5)) break; };
let ra = null; for (let g = 0; g < 6.28 && !ra; g += 0.3) { const p = [D[0] + Math.cos(g) * 135, D[1] + Math.sin(g) * 135], d = duong(V.vung.batchu, D, p); if (d.length && d.length < 45 && p[0] > 30 && p[1] > 30 && p[0] < V.vung.batchu.w - 30 && p[1] < V.vung.batchu.h - 30) ra = p; }
await Promise.all([di(a, "batchu", ra), di(b, "batchu", ra)]);
const macB = (await b.ht()).j; for (let i = 0; i < 120 && !b.het && !a.het; i++) { b.buoc(ra[0], ra[1]); a.buoc(b.tx ?? b.x, b.ty ?? b.y); a.op(2, { a: i % 14 ? "danh" : "chieu", g: Math.atan2((b.ty ?? b.y) - a.y, (b.tx ?? b.x) - a.x) }); if (a.minh?.hp < a.minh?.max * 0.5) a.op(2, { a: "an" }); await cho(200); }
dat(b.het?.ly === "chet", "ngoai vong yen thi danh chet duoc: " + JSON.stringify(b.het));
r = await b.ht(); const con = Object.values(r.j.mac).filter(Boolean).length;
dat(b.het && r.j.cap === b.het.c1 && r.j.cap < macB.cap && con === 3 && r.j.chet === 1 && !r.j.trong, `chet o Bat Chu: cap ${macB.cap} con ${r.j.cap}, con ${con}/5 mon tren nguoi`);
const conDo = b.het?.mat.length || 0;
for (let i = 0; i < 25; i++) { a.buoc(ra[0] + Math.cos(i) * 26, ra[1] + Math.sin(i) * 26); await cho(200); }
dat(a.het || a.minh.tui.length >= Math.min(1, conDo), `ke thang nhat duoc do roi: ${a.minh?.tui.length}/${conDo}`);
// ---------- ve mang theo do ----------
a.op(7, {}); await cho(300); dat(!a.het, "ngoai vong yen khong ve duoc");
const tui = a.minh.tui.length; await di(a, "batchu", D); await cho(5200); for (let i = 0; i < 3; i++) a.op(1, [Math.round(a.x), Math.round(a.y), 0, 0]); a.op(7, {}); await cho(3700);
r = await a.ht(); dat(a.het?.ly === "ve" && a.het.duoc.length >= tui && !r.j.trong && r.j.khoa === vu && r.j.ha === 1, "ve toi pho, do moi nhat vao kho: " + JSON.stringify(a.het));

// ---------- map thuong: khong ai danh duoc ai ----------
await b.vung(0); await c.vung(0); await cho(300); const DH = V.vung.dong.dau; let rd = null; for (let g = 0; g < 6.28 && !rd; g += 0.3) { const p = [DH[0] + Math.cos(g) * 120, DH[1] + Math.sin(g) * 120]; if (p[0] > 30 && duong(V.vung.dong, DH, p).length) rd = p; }
await Promise.all([di(b, "dong", rd), di(c, "dong", rd)]); c.tin = [];
for (let i = 0; i < 15; i++) { b.buoc(rd[0], rd[1]); c.buoc(rd[0], rd[1]); b.op(2, { a: i % 7 ? "danh" : "chieu", g: Math.atan2(c.y - b.y, c.x - b.x) }); await cho(420); }
dat(!c.tin.some((t) => t[0] === 24 && t[1].some((e) => e[0] === "d" && e[1] === "p" && e[5] === b.so)), "map thuong: chem sat nhau ma khong ai mat mau vi ai");
c.gui({ match_leave: { match_id: c.tran } }); await cho(15800); c.vaoRoi = null;

// ---------- rot mang khong thoat duoc ----------
await c.vung(0); await cho(400); c.ws.close(); await cho(600); r = await c.ht(); dat(r.j.trong === true, "tat may giua tran: than con dung lai");
await c.noi(); r = await c.vung(0); dat(r.ma === 200 && c.vaoRoi, "vao lai dung tran cu");
c.op(2, "rac"); c.op(1, [null]); c.op(2, { a: "danh", g: "x" }); c.op(99, {}); await cho(500); dat(!c.het && c.ws.readyState === 1, "goi tin rac khong lam sap tran");
c.ws.close(); await cho(16500); r = await c.ht(); dat(r.j.trong === false, "vang qua 15 giay thi tu ve");

console.log(`KET QUA Vung Du: ${hong ? "HONG " + hong : "DAT"} (${dem} muc)`); process.exit(hong ? 1 : 0);
