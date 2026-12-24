// THU=1 RIENG=<thu muc> node thu_vd2.mjs [dia chi]: 20 nguoi san mot phut tren may chu thu (Nakama chay kem --runtime.env THU=1).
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
let r;
// ---------- san quai that va suc chua ----------
const DN = 20, dg = []; for (let i = 0; i < DN; i += 5) dg.push(...await Promise.all([0, 1, 2, 3, 4].map(async (j) => { const n = await new N("S" + (i + j) + "x").vao(); await n.noi(); return n; })));
for (const n of dg) { r = await n.vung(0); if (r.ma !== 200) console.log("  ", r.loi); n.byte = 0; const cu = n.ws.onmessage; n.ws.onmessage = (e) => { n.byte += e.data.length; cu(e); }; }
const t0 = Date.now(); let chet = 0; while (Date.now() - t0 < 60000) { for (const n of dg) { if (n.het) { if (!n.dem) { n.dem = 1; chet++; } continue; } const ds = Object.values(n.q); if (!ds.length) continue; const g = ds.reduce((x, y) => Math.hypot(x.x - n.x, x.y - n.y) < Math.hypot(y.x - n.x, y.y - n.y) ? x : y); if (Math.hypot(g.x - n.x, g.y - n.y) > 32) n.buoc(g.x, g.y); else n.op(2, { a: "danh", g: Math.atan2(g.y - n.y, g.x - n.x) }); if (n.minh?.keo) n.minh.keo = null; } await cho(100); }
const kb = Math.max(...dg.map((n) => n.byte)) / 1024 / 60, nhip = dg[0].tin.filter((t) => t[0] === 23).length / 60;
const ha = dg.map((n) => n.tin.filter((t) => t[0] === 24).flatMap((t) => t[1]).filter((e) => e[0] === "c" && e[2] === n.so).length);
dat(ha.reduce((x, y) => x + y) > 20, `20 nguoi san mot phut: ha ${ha.reduce((x, y) => x + y)} quai, cap cao nhat ${Math.max(...dg.map((n) => n.minh?.cap || 1))}, chet ${chet}`);
dat(kb < 40 && nhip > 6, `moi nguoi nhan nhieu nhat ${kb.toFixed(1)} KB/giay, ${nhip.toFixed(1)} nhip/giay`);
console.log(`KET QUA suc chua: ${hong ? "HONG " + hong : "DAT"} (${dem} muc)`); process.exit(hong ? 1 : 0);
