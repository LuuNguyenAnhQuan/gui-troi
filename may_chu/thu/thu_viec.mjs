// node thu_viec.mjs: viec trong ngay qua 12 ngay (du moi cap viec), chay trong bo nho, khong can Nakama.
import { readFileSync } from "node:fs";
import vm from "node:vm";
const md = new URL("../mo_dun/", import.meta.url), D = class extends Date { static now() { return D.gio; } }; D.gio = Date.UTC(2026, 11, 25, 16, 59);
const cx = vm.createContext({ Date: D, console, JSON, Math }); vm.runInContext(readFileSync(new URL("index.js", md), "utf8"), cx);
let muc = 0, hong = 0; const dat = (b, t) => { muc++; if (!b) { hong++; console.log("HONG " + t); } };
const bang = JSON.parse(readFileSync(new URL("vung_du.json", md), "utf8")).do, moi = (cap, kho = []) => { const v = { ...cx.htMoi(), exp: cx.tongExp(cap) + 1, kho }; return { so: 1, v, cs: cx.chiSo(bang, v), hp: 50 }; };
const n0 = cx.ngayNay(); D.gio += 120000; dat(cx.ngayNay() === n0 + 1, "sang ngay luc nua dem gio Viet Nam");
const thay = new Set();
for (let n = 0; n < 12; n++, D.gio += 86400000) for (const cap of [1, 20, 45, 60]) {
	const s = { do: bang, ev: [], tiep: 1 }, a = moi(cap), ds = cx.viecXem(a.v).ds; dat(ds.length === 3 && ds.every((x) => x.c === 0), "ngay moi thi dem lai tu 0");
	for (const y of cx.viecCua(cx.ngayNay())) { thay.add(y.k); for (let i = 0; i < y.n + 5; i++) cx.viecCong(s, a, [y.k]); }
	dat(cx.viecXem(a.v).ds.every((x) => x.c === x.n), "xong ca ba"); dat(s.rieng.filter((r) => r[1].startsWith("Xong")).length === 3, "thuong dung ba lan"); dat(a.v.kho.length === 1 && bang[a.v.kho[0].id], "mot mon"); dat(a.v.xu >= 3 * (100 + 12 * cap) && a.v.exp <= cx.tongExp(60), "xu, kinh nghiem trong khuon");
	if (n % 6 === 0) console.log(`   cap ${cap}: ${a.v.xu} xu, len cap ${cx.capTu(a.v.exp)}, mon cap ${bang[a.v.kho[0].id].cap}`);
	D.gio += 86400000; dat(cx.viecXem(a.v).ds.every((x) => x.c === 0), "hom sau lam lai"); D.gio -= 86400000;
}
dat(thay.size === cx.VIEC.flat().length, "12 ngay gap du moi viec: " + [...thay]);
{ const s = { do: bang, ev: [], tiep: 1 }, a = moi(30, Array.from({ length: cx.VD_KHO }, () => ({ u: "x", id: "riu1", d: 0 }))); for (const y of cx.viecCua(cx.ngayNay())) for (let i = 0; i < y.n; i++) cx.viecCong(s, a, [y.k]); dat(a.v.kho.length === cx.VD_KHO && s.rieng.at(-1)[1].includes("kho đầy"), "kho day thi doi ra xu"); }
console.log(`KET QUA viec ngay: ${hong ? "HONG " + hong : "DAT"} (${muc} muc)`); process.exit(hong ? 1 : 0);
