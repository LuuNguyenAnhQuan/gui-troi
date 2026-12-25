// Robot choi online nhu nguoi: di tim duong, ne vong bao, danh, an com, noi chuyen, ket ban. Dung chung cho thu_choi_chung.mjs.
import { readFileSync } from "node:fs";
export const GOC = process.env.MAY || "http://127.0.0.1:7350", WS = GOC.replace("http", "ws"), DAU = Date.now().toString(36).slice(-5) + Math.random().toString(36).slice(2, 3);
const K = /http_key: "([^"]+)"/.exec(readFileSync(process.env.RIENG + "/may_chu.yml", "utf8"))[1];
export const BANG = JSON.parse(readFileSync(new URL("../mo_dun/vung_du.json", import.meta.url), "utf8"));
export const VUNG = ["dong", "lang", "muong", "vuondao", "trangvuong", "nuilao", "batchu", ...Array.from({ length: 10 }, (_, i) => "pho" + i)];
export const cho = (ms) => new Promise((r) => setTimeout(r, ms));
const b64 = (s) => Buffer.from(s).toString("base64"), xa = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
export const kq = { dem: 0, hong: 0 };
export const dat = (b, t) => { kq.dem++; if (!b) kq.hong++; console.log((b ? "DAT  " : "HONG ") + t); return !!b; };
export async function doi(f, giay = 5) { const h = Date.now() + giay * 1000; while (Date.now() < h) { const x = await f(); if (x) return x; await cho(60); } return false; }
export async function goi(c, d, t, h) { const r = await fetch(GOC + d, { method: c, headers: { "Content-Type": "application/json", ...h }, body: t === undefined ? undefined : JSON.stringify(t) }), j = await r.json().catch(() => ({})); return { ma: r.status, j, loi: j?.message || "" }; }
export const qt = (d) => goi("POST", "/v2/rpc/quan_tri?unwrap&http_key=" + K, d);

export class Robot {
	constructor(t, kheo = 0.85) { this.ten = t + DAU; this.dn = "r_" + t.toLowerCase().normalize("NFD").replace(/[^a-z]/g, "") + "_" + DAU; this.kheo = kheo; this.doi = {}; this.cid = 0; this.cau = []; this.bao = []; this.kenh = {}; this.lich = []; this.byte = 0; this.dem = { ha: 0, trung: 0, mat: 0, an: 0 }; this.xoa(); }
	xoa() { this.q = {}; this.ng = {}; this.dat = {}; this.vong = []; this.loi = []; this.boss = null; this.pb = null; this.toi_ = null; this.minh = null; this.hp = 0; this.het = null; this.pho = {}; }
	async vao() { const r = await goi("POST", "/v2/account/authenticate/email?create=true", { email: this.dn + "@guitroi.invalid", password: "matkhau123", vars: { ten: this.ten } }, { Authorization: "Basic " + b64("guitroi-1:") }); if (r.ma !== 200) throw new Error("vao: " + r.loi); this.tk = r.j.token; this.id = JSON.parse(Buffer.from(this.tk.split(".")[1], "base64url")).uid; return this; }
	api(c, d, t) { return goi(c, d, t, { Authorization: "Bearer " + this.tk }); }
	rpc(t, d = {}) { return this.api("POST", `/v2/rpc/${t}?unwrap`, d); }
	async ht(d = {}) { if (d.lam) await cho(150); const r = await this.rpc("ht", d); return r.ma === 200 ? r.j : { loi: r.loi, ma: r.ma }; }
	noi() { return new Promise((ok, hong) => { const ws = this.ws = new WebSocket(`${WS}/ws?lang=en&status=true&format=json&token=${this.tk}`); ws.onopen = () => ok(this); ws.onerror = () => hong(new Error("ws")); ws.onmessage = (e) => { this.byte += e.data.length; if (this.ws === ws) this.nhan(JSON.parse(e.data)); }; }); }
	gui(m) { const cid = String(++this.cid); return new Promise((r) => { this.doi[cid] = r; this.ws.send(JSON.stringify({ cid, ...m })); setTimeout(() => r({ error: { message: "het gio" } }), 4000); }); }
	op(o, d) { if (this.tran && this.ws.readyState === 1) this.ws.send(JSON.stringify({ match_data_send: { match_id: this.tran, op_code: String(o), data: b64(JSON.stringify(d)) } })); }
	nhan(m) {
		if (m.cid && this.doi[m.cid]) { this.doi[m.cid](m); delete this.doi[m.cid]; }
		else if (m.match_data) this.tin(Number(m.match_data.op_code || 0), JSON.parse(Buffer.from(m.match_data.data, "base64")));
		else if (m.channel_message) { const c = JSON.parse(m.channel_message.content); this.cau.push({ kenh: m.channel_message.channel_id, tu: m.channel_message.sender_id, ...c }); }
		else if (m.notifications) this.bao.push(...m.notifications.notifications);
	}
	// ---- xa hoi ----
	async moKenh(ten, loai) { const r = await this.gui({ channel_join: { target: ten, type: loai, persistence: true } }); if (r.channel) this.kenh[ten] = r.channel.id; return r; }
	async noiCau(ten, t) { const r = await this.gui({ channel_message_send: { channel_id: this.kenh[ten], content: JSON.stringify({ t }) } }); return r.error ? r.error.message : ""; }
	async ban() { return ((await this.api("GET", "/v2/friend?limit=100")).j.friends || []).map((f) => ({ id: f.user.id, ten: f.user.display_name, tt: f.state || 0, on: !!f.user.online })); }
	ketBan(id) { return this.api("POST", "/v2/friend?ids=" + id); }
	// ---- pho cho ----
	async vaoPho() { await cho(720); const r = await this.rpc("pho"); if (r.ma !== 200) return r.loi; const m = await this.gui({ match_join: { match_id: r.j.id } }); this.tran = m.match?.match_id; this.kenhPho = r.j.kenh; return this.tran ? "" : JSON.stringify(m); }
	async roi() { if (this.tran) await this.gui({ match_leave: { match_id: this.tran } }); this.tran = ""; }
	// ---- vung du ----
	async vung(z, ma = "", to) {
		await this.roi(); await cho(760);
		const r = await this.rpc("vd", { z, ma, to }); if (r.ma !== 200) return r.loi;
		this.xoa(); this.z = z; const m = await this.gui({ match_join: { match_id: r.j.id } });
		if (!m.match) return "khong vao duoc: " + JSON.stringify(m.error); this.tran = m.match.match_id;
		return await doi(() => this.toi_, 4) ? "" : "khong nhan duoc tin vao";
	}
	tin(op, d) {
		const t = Date.now();
		if (op === 10) { this.so = d.toi; d.ds.forEach((a) => { this.pho[a.so] = a; }); }
		if (op === 11) this.pho[d.so] = d; if (op === 12) d.forEach((s) => delete this.pho[s]);
		if (op === 13) d.forEach((a) => { if (this.pho[a[0]]) [, this.pho[a[0]].x, this.pho[a[0]].y] = a; }); if (op === 14) this.cau.push({ kenh: "khu", tu: d.id, t: d.t, n: d.n }); if (op === 15 && this.pho[d.so]) this.pho[d.so].cuoi = d.cuoi;
		if (op === 20) { this.z = d.z; this.V = BANG.vung[VUNG[d.z]]; this.toi_ = d.toi; this.so = d.toi.so; this.x = d.toi.x; this.y = d.toi.y; this.hp = d.toi.hp; this.maPhong = d.ma; this.pb = d.pho; this.q = {}; this.ng = {}; this.dat = {}; d.q.forEach((q) => { this.q[q.i] = q; if (q.bo) this.boss = q; }); d.ds.forEach((a) => { this.ng[a.so] = a; }); d.dat.forEach((a) => { this.dat[a.i] = a; }); this.hang = d.hang; }
		if (op === 21) this.ng[d.so] = d; if (op === 22) d.forEach((s) => delete this.ng[s]);
		if (op === 23) { d.q.forEach((x) => { const q = this.q[x[0]]; if (q) [, q.x, q.y, q.hp] = x; }); d.p.forEach((p) => { if (p[0] === this.so) { this.hp = p[5]; this.px = p[1]; this.py = p[2]; } else if (this.ng[p[0]]) { const a = this.ng[p[0]]; [, a.x, a.y] = p; a.hp = p[5]; } }); }
		if (op === 24) d.forEach((e) => this.suKien(e, t));
		if (op === 25) { this.minh = d; this.hp = d.hp; if (d.keo) { [this.x, this.y] = d.keo; this.duong = null; } }
		if (op === 26) { if (this.tran) this.ws.send(JSON.stringify({ match_leave: { match_id: this.tran } })); this.het = d; this.toi_ = null; this.tran = ""; }
		if (op === 27) { this.loi.push(d.t); (this.nhoLoi ||= []).push(d.t); }      // loi: tran nay; nhoLoi: tu dau
	}
	suKien(e, t) {
		const k = e[0], V = (o, tre) => this.vong.push({ k, toi: t + tre * 1000, het: t + tre * 1000 + 120, ne: Math.random() < this.kheo, ...o });
		if (k === "q") { this.q[e[1].i] = e[1]; if (e[1].bo) { this.boss = e[1]; this.lich.push(["boss", e[1].bo.ten, e[1].max]); } }
		else if (k === "c") { if (this.boss?.i === e[1]) { this.lich.push(["ha", this.boss.bo?.ten]); this.boss = null; } if (e[2] === this.so) this.dem.ha++; delete this.q[e[1]]; }
		else if (k === "mm" && this.q[e[1]]) this.q[e[1]].max = e[2];
		else if (k === "v") V({ x: e[1], y: e[2], r: e[3] }, e[4]); else if (k === "o") V({ x: e[1], y: e[2], r1: e[3], r: e[4] }, e[5]);
		else if (k === "t") V({ x: e[1], y: e[2], g: e[3], dai: e[4], rong: e[5] }, e[6]); else if (k === "k") V({ x: e[1], y: e[2], r: e[3], g: e[4], nua: e[5] }, e[6]);
		else if (k === "z") V({ x: e[1], y: e[2], r: e[3], an: e[4] }, e[5]); else if (k === "p") this.vong.push({ k: "v", san: 1, x: e[1], y: e[2], r: e[3], toi: t, het: t + e[4] * 1000, ne: true });
		else if (k === "w") { const q = this.q[e[1]]; if (q && q.b) V({ k: "v", x: q.x, y: q.y, r: e[2] }, e[3]); }
		else if (k === "r") { if (!this.pb) this.pb = {}; this.pb.chang = e[1]; this.pb.con = e[2]; this.pb.xong = e[4]; }
		else if (k === "b") this.dat[e[1].i] = e[1]; else if (k === "x") delete this.dat[e[1]];
		else if (k === "d" && e[1] === "p" && e[2] === this.so) { this.dem.trung++; this.dem.mat += e[3]; }
		else if (k === "m" && e[1] === this.so) (this.thuong ||= []).push(e[2]);
	}
	dac(x, y) { const r = this.V.dac[Math.floor((y + 7) / 8)]; return !r || x < 0 || y < 0 || x >= this.V.w || r[Math.floor(x / 8)] === "1"; }
	trong(v, p, le = 7) {
		const dx = p.x - v.x, dy = p.y - v.y, d = Math.hypot(dx, dy);
		if (v.k === "v") return d < v.r + le; if (v.k === "o") return d > v.r1 - le && d < v.r + le;
		if (v.k === "z") return d < v.r + le && !v.an.some((a) => Math.hypot(p.x - a[0], p.y - a[1]) < a[2] - le);
		if (v.k === "t") { const c = Math.cos(v.g), s = Math.sin(v.g), l = dx * c + dy * s; return l > -6 - le && l < v.dai + le && Math.abs(dy * c - dx * s) < v.rong + le; }
		const l = Math.abs(Math.atan2(dy, dx) - v.g) % 6.2832; return d < v.r + le && Math.min(l, 6.2832 - l) < v.nua + 0.15;
	}
	tim(dich) {      // tim duong tren luoi 8 diem, theo be rong
		const W = Math.floor(this.V.w / 8), H = this.V.dac.length, o = (x, y) => Math.min(H - 1, Math.max(0, Math.floor((y + 7) / 8))) * W + Math.min(W - 1, Math.max(0, Math.floor(x / 8))), a = o(this.x, this.y), b = o(dich.x, dich.y), tu = new Int32Array(W * H).fill(-1), h = [b]; tu[b] = b;
		for (let i = 0; i < h.length && tu[a] < 0; i++) { const c = h[i], x = c % W, y = (c - x) / W; for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, 1], [1, -1], [-1, -1]]) { const X = x + dx, Y = y + dy, k = Y * W + X; if (X < 0 || Y < 0 || X >= W || Y >= H || tu[k] >= 0 || this.V.dac[Y][X] === "1" || dx && dy && (this.V.dac[y][X] === "1" || this.V.dac[Y][x] === "1")) continue; tu[k] = c; h.push(k); } }
		if (tu[a] < 0) return null; const d = []; for (let c = a; c !== b && d.length < 900;) { c = tu[c]; d.push([(c % W) * 8 + 4, Math.floor(c / W) * 8 - 3]); } return d;
	}
	buoc(gx, gy, l = 12) { const n = Math.hypot(gx, gy) || 1, toc = l * (this.minh?.toc || 1), x = this.x + gx / n * toc, y = this.y + gy / n * toc; if (!this.dac(x, y)) { this.x = x; this.y = y; } else if (!this.dac(x, this.y)) this.x = x; else if (!this.dac(this.x, y)) this.y = y; this.op(1, [Math.round(this.x), Math.round(this.y), 0, 1]); }
	toi(p, gan = 6) {      // mot buoc toi p; true neu da toi
		if (xa(this, p) <= gan) return true;
		if (!this.duong || !this.duong.length || xa(this.duong.dich, p) > 24 || this.duong.nhip++ > 25) { this.duong = this.tim(p) || [[p.x, p.y]]; this.duong.dich = { x: p.x, y: p.y }; this.duong.nhip = 0; }
		while (this.duong.length && Math.hypot(this.duong[0][0] - this.x, this.duong[0][1] - this.y) < 9) this.duong.shift();
		const n = this.duong[0] || [p.x, p.y]; this.buoc(n[0] - this.x, n[1] - this.y, Math.min(12, Math.hypot(n[0] - this.x, n[1] - this.y) + 1)); return false;
	}
	danh(loc) {      // mot nhip danh nhau; loc: ham chon quai
		if (!this.toi_ || this.hp <= 0) return;
		const t = Date.now(); this.vong = this.vong.filter((v) => v.het > t);
		if (this.minh && this.hp < this.minh.max * 0.5 && this.minh.com > 0 && t - (this.anLuc || 0) > 8100) { this.anLuc = t; this.dem.an++; this.op(2, { a: "an" }); }
		const nguy = this.vong.filter((v) => v.ne && this.trong(v, this));
		if (nguy.length) {      // thu 16 huong, chon cho gan nhat het nguy
			let tot = null; for (let i = 0; i < 16 && true; i++) for (const l of [14, 28, 44, 64, 90]) { const p = { x: this.x + Math.cos(i * 0.3927) * l, y: this.y + Math.sin(i * 0.3927) * l }; if (this.dac(p.x, p.y) || this.vong.some((v) => v.ne && this.trong(v, p))) continue; if (!tot || l < tot.l) tot = { l, gx: p.x - this.x, gy: p.y - this.y }; break; }
			if (tot) this.buoc(tot.gx, tot.gy); if (Math.min(...nguy.map((v) => v.toi)) - t < 220) this.op(2, { a: "ne" }); return;
		}
		let ds = Object.values(this.q); if (loc) ds = ds.filter(loc);
		if (!ds.length) { if (this.pb?.cho) this.toi({ x: this.pb.cho[Math.min(2, this.pb.chang)][0], y: this.pb.cho[Math.min(2, this.pb.chang)][1] }, 50); return; }
		const g = ds.reduce((a, b) => xa(a, this) - (a.b === 1 || a.bo ? 0 : 60) < xa(b, this) - (b.b === 1 || b.bo ? 0 : 60) ? a : b), d = xa(g, this);
		if (d > 40) this.toi(g, 40); else { const goc = Math.atan2(g.y - this.y, g.x - this.x); this.op(2, { a: "danh", g: goc }); this.op(2, { a: "chieu", g: goc }); }
	}
	async ve(giay = 90) {      // nhat do gan do roi ve cong
		const h = Date.now() + giay * 1000, c = { x: this.V.dau[0], y: this.V.dau[1] }; let xin = 0;
		while (Date.now() < h && this.toi_) { if (this.toi(c, 30)) { if (Date.now() - xin > 1500 && !(this.minh?.ve > 0)) { xin = Date.now(); this.op(7, {}); } } await cho(100); }
		return this.het;
	}
}
export async function mon(r) { const h = await r.ht(); return h.loi ? [] : [...h.kho, ...Object.values(h.mac).filter(Boolean)]; }
export async function kiemTrung(ds, ten) { const co = {}; let tr = 0; for (const r of ds) for (const m of await mon(r)) { if (m.u.startsWith("dau")) continue; if (co[m.u]) tr++; co[m.u] = r.ten; } return dat(tr === 0, `${ten}: khong co mon nao bi nhan doi (${Object.keys(co).length} mon)`); }
