// node thu.mjs [dia chi] : thu luat may chu bang nguoi choi gia. Chi chay voi may chu thu, vi co tao tai khoan rac.
import { readFileSync } from "node:fs";
const GOC = process.argv[2] || "http://127.0.0.1:7350", WS = GOC.replace("http", "ws"), KHOA = "guitroi-1";
const RIENG = process.env.RIENG, dau = Date.now().toString(36).slice(-6);
let hong = 0, dem = 0;
const dat = (b, ten) => { dem++; if (!b) hong++; console.log((b ? "DAT  " : "HONG ") + ten); };
const cho = (ms) => new Promise((r) => setTimeout(r, ms));
const b64 = (s) => Buffer.from(s).toString("base64");
async function goi(cach, duong, than, dauDe) {
	const r = await fetch(GOC + duong, { method: cach, headers: { "Content-Type": "application/json", ...dauDe }, body: than === undefined ? undefined : JSON.stringify(than) });
	const t = await r.text();
	let j; try { j = JSON.parse(t); } catch { j = t; }
	return { ma: r.status, j, loi: j?.message || "" };
}
class Nguoi {
	constructor(dn, ten) { this.dn = dn; this.ten = ten; this.tin = []; this.cid = 0; this.doi = {}; }
	async vao(moi = true, mk = "matkhau123") {
		const r = await goi("POST", `/v2/account/authenticate/email?create=${moi}`, { email: this.dn + "@guitroi.invalid", password: mk, vars: moi ? { ten: this.ten } : {} }, { Authorization: "Basic " + b64(KHOA + ":") });
		if (r.ma === 200) { this.tk = r.j.token; this.lai = r.j.refresh_token; this.id = JSON.parse(Buffer.from(this.tk.split(".")[1], "base64")).uid; }
		return r;
	}
	api(c, d, t) { return goi(c, d, t, { Authorization: "Bearer " + this.tk }); }
	rpc(t, d = {}) { return this.api("POST", `/v2/rpc/${t}?unwrap`, d); }
	noi() {
		return new Promise((ok, hu) => {
			this.ws = new WebSocket(`${WS}/ws?lang=en&status=true&format=json&token=${this.tk}`);
			this.ws.onopen = () => ok(this);
			this.ws.onerror = hu;
			this.ws.onclose = () => { this.dong = true; };
			this.ws.onmessage = (e) => { const m = JSON.parse(e.data); if (m.cid && this.doi[m.cid]) { this.doi[m.cid](m); delete this.doi[m.cid]; } else this.tin.push(m); };
		});
	}
	gui(m) { const cid = String(++this.cid); return new Promise((r) => { this.doi[cid] = r; this.ws.send(JSON.stringify({ cid, ...m })); setTimeout(() => r({ het: true }), 3000); }); }
	async vaoPho() { const r = await this.rpc("pho"); const m = await this.gui({ match_join: { match_id: r.j.id } }); this.tran = m.match?.match_id; this.kenh = r.j.kenh; return m; }
	pho(op, d) { this.ws.send(JSON.stringify({ match_data_send: { match_id: this.tran, op_code: String(op), data: b64(JSON.stringify(d)) } })); }
	nghe(op) { return this.tin.filter((m) => m.match_data && Number(m.match_data.op_code) === op).map((m) => JSON.parse(Buffer.from(m.match_data.data, "base64"))); }
}
const luu = (them = {}) => ({ stage: 5, exp: 500, items: { riu1: 1 }, wear: { vu: "riu1", ao: "ao1" }, nv: "lua", cuoi: "trau", ...them });
const ma = () => [...crypto.getRandomValues(new Uint8Array(8))].map((x) => x.toString(16).padStart(2, "0")).join("");

// ---------- tai khoan ----------
const a = new Nguoi("an_" + dau, "Ánh " + dau), b = new Nguoi("binh_" + dau, "Bình" + dau);
dat((await a.vao()).ma === 200 && (await b.vao()).ma === 200, "tao hai tai khoan");
dat((await new Nguoi("khac_" + dau, "anh" + dau).vao()).ma === 409, "ten nhan vat chi khac dau van la trung");
let r = await new Nguoi("Sai Ten", "Tèo").vao(); dat(r.ma === 400 && r.loi.includes("Tên đăng nhập"), "ten dang nhap sai kieu: " + r.loi);
dat((await new Nguoi("tuc_" + dau, "đụ má").vao()).ma !== 200, "ten tuc bi chan");
dat((await new Nguoi("ad_" + dau, "Quản Trị 1").vao()).ma !== 200, "khong gia lam quan tri");
dat((await new Nguoi("bb_" + dau, "[b]x[/b]").vao()).ma !== 200, "ten co ky tu la bi chan");
dat((await a.vao(false, "saimatkhau")).ma === 401, "sai mat khau");
dat((await new Nguoi("chuaco_" + dau, "").vao(false)).ma === 404, "chua co tai khoan ma dang nhap");
dat((await a.vao(false)).ma === 200, "dang nhap lai");
r = await goi("POST", "/v2/account/session/refresh", { token: a.lai }, { Authorization: "Basic " + b64(KHOA + ":") }); dat(r.ma === 200 && r.j.token, "lam moi phien khong can mat khau");
r = await goi("POST", "/v2/account/authenticate/device?create=true", { id: "0123456789abcdef" }, { Authorization: "Basic " + b64(KHOA + ":") }); dat(r.ma !== 200, "cua dang nhap khac da khoa");

// ---------- doi mat khau, xoa tai khoan ----------
{ const c = new Nguoi("doi_" + dau, "Đổi" + dau); await c.vao(); const cu = c.tk, laiCu = c.lai;
	r = await c.rpc("tk", { lam: "doi_mk", mk: "saimatkhau", moi: "matkhaumoi1" }); dat(r.ma === 403, "doi mat khau ma go sai mat khau cu: " + r.loi);
	await cho(1100); r = await c.rpc("tk", { lam: "doi_mk", mk: "matkhau123", moi: "ngan" }); dat(r.ma === 400, "mat khau moi ngan qua: " + r.loi);
	await cho(1100); r = await c.rpc("tk", { lam: "doi_mk", mk: "matkhau123", moi: "matkhaumoi1" }); dat(r.ma === 200, "doi mat khau " + r.loi);
	dat((await c.rpc("nv")).ma === 401, "the phien cu het hieu luc ngay");
	r = await goi("POST", "/v2/account/session/refresh", { token: laiCu }, { Authorization: "Basic " + b64(KHOA + ":") }); dat(r.ma !== 200, "the lam moi cu cung het: " + r.ma);
	dat((await c.vao(false)).ma === 401 && (await c.vao(false, "matkhaumoi1")).ma === 200, "chi vao duoc bang mat khau moi");
	await c.rpc("luu", { ban: "", ma: ma(), luu: luu(), suc: 60 });
	for (let i = 0; i < 5; i++) { await cho(1050); await c.rpc("tk", { lam: "xoa", mk: "saimatkhau" }); }
	await cho(1050); r = await c.rpc("tk", { lam: "xoa", mk: "matkhaumoi1" }); dat(r.ma === 429, "sai 5 lan thi phai cho: " + r.loi);
	const e = new Nguoi("xoa_" + dau, "Xóa" + dau); await e.vao(); await e.rpc("luu", { ban: "", ma: ma(), luu: luu(), suc: 60 });
	r = await e.rpc("tk", { lam: "xoa", mk: "matkhau123" }); dat(r.ma === 200, "xoa tai khoan " + r.loi);
	dat((await e.vao(false)).ma === 404, "xoa roi thi khong con dang nhap duoc"); const id = e.id; r = await a.rpc("xem", { id }); dat(r.ma !== 200 || !r.j.wear, "nguoi khac khong con xem duoc: " + r.ma);
	dat((await e.vao()).ma === 200 && !(await e.rpc("nv")).j.luu, "tao lai dung ten cu duoc, nhan vat trang tinh");
	const t = Date.now(); await e.api("POST", "/v2/session/logout", { token: e.tk, refresh_token: e.lai }); dat((await e.rpc("nv")).ma === 401, "dang xuat thi the phien het hieu luc ngay"); }

// ---------- luu nhan vat ----------
r = await a.rpc("nv"); dat(r.j.ten === a.ten && r.j.ban === "" && !r.j.luu, "nhan vat moi tinh");
const m1 = ma(); r = await a.rpc("luu", { ban: "", ma: m1, luu: luu(), suc: 60 }); const ban1 = r.j.ban; dat(r.ma === 200 && ban1, "luu lan dau");
await cho(900); r = await a.rpc("luu", { ban: "", ma: ma(), luu: luu({ exp: 1 }) }); dat(r.ma === 409 && r.loi.includes("LECH_BAN"), "khong de len ban co san: " + r.ma + " " + r.loi);
await cho(900); r = await a.rpc("luu", { ban: ban1, ma: ma(), luu: luu({ exp: 600 }) }); dat(r.ma === 200, "luu tiep dung ban");
await cho(900); r = await a.rpc("luu", { ban: ban1, ma: ma(), luu: luu({ exp: 1 }) }); dat(r.ma === 409, "may cu khong de duoc len ban moi");
r = await a.rpc("nv"); dat(r.j.luu.exp === 600, "doc lai dung ban moi nhat");
{ const m1 = ma(), m2 = ma(); await a.rpc("nv", { giu: m1 }); r = await a.rpc("nv", { giu: m2 }); dat(r.j.giu === m2 && (await a.rpc("nv", { chi_ban: true, giu: m1 })).j.giu === m2, "may vao sau giu nhan vat, may cu hoi lai khong gianh duoc");
  await cho(900); const x = await a.rpc("luu", { ban: r.j.ban, ma: ma(), giu: m1, luu: luu({ exp: 601 }) }); dat(x.ma === 409, "may cu khong ghi duoc nua: " + x.ma); }
r = await a.rpc("luu", { ban: r.j.ban, ma: ma(), luu: luu({ rac: "x".repeat(210000) }) }); dat(r.ma !== 200, "ban luu qua lon bi tu choi");
await cho(900); r = await a.rpc("luu", { ban: "", ma: "x", luu: { stage: "5" } }); dat(r.ma === 400, "ban luu hong bi tu choi");
r = await a.api("PUT", "/v2/storage", { objects: [{ collection: "nv", key: "luu", value: "{}" }] }); dat(r.ma !== 200, "khong ghi thang vao kho duoc");
r = await a.api("PUT", "/v2/account", { display_name: "Admin" }); dat(r.ma !== 200, "khong tu doi ten duoc");
r = await b.rpc("xem", { id: a.id }); dat(r.j.ten === a.ten && r.j.cap > 1 && r.j.wear.vu === "riu1" && !JSON.stringify(r.j).includes(a.dn), "xem the nguoi khac, khong lo ten dang nhap");
r = await goi("POST", "/v2/rpc/nv?unwrap", {}, {}); dat(r.ma === 401, "chua dang nhap thi khong goi duoc");
r = await a.rpc("quan_tri", { lam: "thong_bao", chu: "x" }); dat(r.ma === 403, "nguoi choi khong goi duoc lenh quan tri");

// ---------- tro chuyen ----------
await a.noi(); await b.noi();
const ka = (await a.gui({ channel_join: { target: "the_gioi", type: 1, persistence: true } })).channel, kb = (await b.gui({ channel_join: { target: "the_gioi", type: 1, persistence: false } })).channel;
dat(ka?.id && ka.id === kb?.id, "vao kenh the gioi");
dat((await a.gui({ channel_join: { target: "phong_kin", type: 1 } })).error, "khong tu mo kenh la");
const noi = (n, k, t) => n.gui({ channel_message_send: { channel_id: k, content: JSON.stringify({ t, n: "Admin" }) } });
r = await noi(a, ka.id, "Chào cả nhà [b]đụ má[/b], vào http://lua.dao/x nhé"); await cho(200);
let c = b.tin.filter((m) => m.channel_message).map((m) => JSON.parse(m.channel_message.content))[0]; dat(c && c.n === a.ten && !c.t.includes("đụ") && !c.t.includes("http"), "loc tuc, loc duong dan, ten that: " + JSON.stringify(c));
r = await noi(a, ka.id, "câu nữa"); dat(r.error?.message.includes("giây"), "kenh the gioi co gio cho: " + r.error?.message);
dat((await noi(b, kb.id, "Lớn lên, cặp đôi, buổi sáng, độc lập")).channel_message_ack, "chu lanh van noi duoc"); await cho(200);
c = a.tin.filter((m) => m.channel_message).map((m) => JSON.parse(m.channel_message.content)).pop(); dat(c?.t === "Lớn lên, cặp đôi, buổi sáng, độc lập", "chu lanh khong bi che: " + c?.t);
r = await a.api("GET", `/v2/channel/${ka.id}?limit=20&forward=false`); dat(r.j.messages.length >= 2, "doc lai cau cu");

// ---------- ban be ----------
r = await a.api("POST", "/v2/friend?usernames=" + encodeURIComponent(b.ten)); dat(r.ma === 200, "moi ket ban theo ten co dau"); await cho(200);
dat(b.tin.some((m) => m.notifications?.notifications.some((n) => n.code === -2)), "ben kia nhan loi moi");
r = await b.api("POST", "/v2/friend?ids=" + a.id); r = await b.api("GET", "/v2/friend?limit=100"); dat(r.j.friends?.[0]?.user.display_name === a.ten && !r.j.friends[0].state && r.j.friends[0].user.online, "nhan loi: thanh ban, thay dang online");
const dm = (await a.gui({ channel_join: { target: b.id, type: 2, persistence: true } })).channel; await b.gui({ channel_join: { target: a.id, type: 2, persistence: true } });
await cho(1300); dat((await noi(a, dm.id, "nhắn riêng nè")).channel_message_ack, "nhan rieng");
await cho(1600); r = await b.api("POST", "/v2/friend/block?ids=" + a.id); dat(r.ma === 200, "chan nguoi");
dat((await a.gui({ channel_join: { target: b.id, type: 2 } })).error, "bi chan thi khong mo lai duoc nhan rieng");
dat((await b.rpc("bao_xau", { id: a.id, vi: "tuc", cau: "..." })).ma === 200 && (await b.rpc("bao_xau", { id: a.id })).ma === 429, "bao xau, khong bao don dap");

// ---------- pho ----------
await a.vaoPho(); await b.vaoPho(); await cho(400);
dat(a.tran && a.tran === b.tran, "hai nguoi vao cung kenh pho");
dat(b.nghe(10)[0].ds.some((x) => x.ten === a.ten && x.nv === "lua" && x.cuoi === "trau") && a.nghe(11).some((x) => x.ten === b.ten), "thay nhau khi vao");
a.pho(1, [1000, 1000, 0, 1]); await cho(300); a.pho(1, [1020, 1000, 1, 1]); await cho(300); a.pho(1, [2190, 20, 1, 1]); await cho(400);
const vt = b.nghe(13).flat().filter((x) => x[0] === a.nghe(10)[0].toi); dat(vt.some((x) => x[1] === 1020) && vt.at(-1)[1] < 1300, "thay di lai; nhay xa vo ly bi giu lai: " + JSON.stringify(vt.at(-1)));
a.pho(3, { t: "ê có ai không" }); await cho(400); dat(b.nghe(14).some((x) => x.t === "ê có ai không" && x.n === a.ten), "noi o khu vuc");
a.pho(1, "rac"); a.pho(1, [null, "x", {}, []]); a.pho(9, {}); a.ws.send(JSON.stringify({ match_data_send: { match_id: a.tran, op_code: "1", data: b64("{{{") } })); await cho(400); b.pho(1, [900, 900, 2, 0]); await cho(400);
dat(a.nghe(13).flat().some((x) => x[1] === 900), "goi tin rac khong lam sap pho");
dat((await a.gui({ match_create: {} })).error, "khong tu mo tran");

// ---------- hai may cung mot nhan vat ----------
const a2 = new Nguoi(a.dn, a.ten); await a2.vao(false); await a2.noi(); await cho(600); dat(a.dong, "vao o may khac thi may cu bi ngat");
dat(b.nghe(12).length > 0, "nguoi kia thay a roi pho");

// ---------- quan tri ----------
if (RIENG) {
	const K = /http_key: "([^"]+)"/.exec(readFileSync(RIENG + "/may_chu.yml", "utf8"))[1], qt = (d) => goi("POST", "/v2/rpc/quan_tri?unwrap&http_key=" + K, d);
	await qt({ lam: "thong_bao", chu: "Tối nay bảo trì" }); await cho(200); dat(b.tin.some((m) => m.notifications?.notifications.some((n) => n.code === 101 && n.subject === "Tối nay bảo trì")), "thong bao toi moi nguoi");
	await a2.rpc("nv"); const bx = (await a2.rpc("nv")).j.ban; await cho(900); await a2.rpc("luu", { ban: bx, ma: ma(), luu: luu({ exp: 90000, items: { "riu5.hoa.kim": 1 } }) }); await cho(300);
	const bao5 = b.tin.some((m) => m.notifications?.notifications.some((n) => n.subject.includes("Búa Khai Thiên")));
	dat(bao5 === (process.env.THU === "1"), "do Than Thoai kem cap nhay vot: chi may chu thu moi bao tin");
	await qt({ lam: "cam_noi", ten: b.ten, phut: 5 }); r = await noi(b, kb.id, "alo"); dat(r.error?.message.includes("cấm nói"), "cam noi: " + r.error?.message);
	r = await qt({ lam: "bao_xau" }); dat(r.j.some((x) => x.bi === a.id), "doc bao xau");
	await qt({ lam: "khoa", ten: b.ten }); dat((await b.vao(false)).ma === 403, "khoa tai khoan"); r = await b.rpc("nv"); dat(r.ma !== 200, "phien cu cua nguoi bi khoa cung het: " + r.ma);
	await qt({ lam: "mo_khoa", ten: b.ten });
}

// ---------- dong nguoi ----------
const N = Number(process.env.DONG || 45), dong = [];
for (let i = 0; i < N; i += 9) await Promise.all(Array.from({ length: Math.min(9, N - i) }, async (_, j) => { const n = new Nguoi(`d${i + j}_${dau}`, `D${i + j}x${dau}`); await n.vao(); await n.noi(); dong.push(n); }));
for (const n of dong) await n.vaoPho();
const kenh = {}; dong.forEach((n) => { kenh[n.kenh] = (kenh[n.kenh] || 0) + 1; }); dat(dong.every((n) => n.tran) && Object.values(kenh).every((x) => x <= 30) && Object.keys(kenh).length >= 2, `${N} nguoi tu chia kenh: ` + JSON.stringify(kenh));
dong.forEach((n) => { n.byte = 0; n.goi = 0; n.tre = []; const cu = n.ws.onmessage; n.ws.onmessage = (e) => { n.byte += e.data.length; n.goi++; cu(e); }; });
const t0 = Date.now(); let nhip = 0;
while (Date.now() - t0 < 10000) { nhip++; dong.forEach((n, i) => n.pho(1, [Math.round(600 + 8 * i + (nhip * 14) % 900), 700 + 5 * i, 1, 1])); await cho(166); }
const max = Math.max(...dong.map((n) => n.byte)) / 10240, kc = dong.map((n) => n.nghe(13).length / 10);
dat(max < 40 && Math.min(...kc) > 4.5, `moi nguoi nhan nhieu nhat ${max.toFixed(1)} KB moi giay, it nhat ${Math.min(...kc).toFixed(1)} nhip moi giay`);
dong.forEach((n) => n.ws.close()); a2.ws.close();
console.log(`KET QUA may chu: ${hong ? "HONG " + hong : "DAT"} (${dem} muc)`);
process.exit(hong ? 1 : 0);
