// THU=1 RIENG=<thu muc> node thu_choi_chung.mjs <xahoi|cay|pho [so] [nguoi] [do]|pk|thegioi [le]|rot|mang|quaylai>: robot choi chung nhu nguoi that (may chu chay kem --runtime.env THU=1).
import { Robot, cho, dat, doi, qt, kq, kiemTrung, VUNG, BANG, DAU, mon } from "./robot.mjs";
const viec = process.argv[2] || "xahoi", TEN = ["Gióng", "Tấm", "Sơn", "Thủy", "Cuội", "Bờm", "Lang", "Mai"];
const bay = async (n, kheo) => { const ds = []; for (let i = 0; i < n; i++) { const r = await new Robot(TEN[i], kheo).vao(); await r.noi(); ds.push(r); } return ds; };
const caDan = async (ds, xong, giay, nhip) => { const h = Date.now() + giay * 1000; while (Date.now() < h && !xong()) { for (const r of ds) nhip ? nhip(r) : r.danh(); await cho(100); } return xong(); };
const DO = { 0: [], 1: ["riu2", "ao2"], 3: ["riu3", "ao3", "da3", "ngoc3n"], 4: ["riu4", "ao4", "ngoc4", "ly4n"], 5: ["riu5", "rong5", "da5", "nhat5", "nguyet5"] };
async function trangBi(r, cap, bac, xu = 0) { const co = DO[bac].filter((i) => BANG.do[i]); await qt({ lam: "ht_thu", ten: r.ten, cap, xu, do: co }); const h = await r.ht(); for (const m of h.kho || []) await r.ht({ lam: "mac", u: m.u }); return r.ht(); }

const VIEC = {
	async xahoi() {
		const [a, b, c, d] = await bay(4);
		for (const r of [a, b, c, d]) dat(await r.vaoPho() === "", r.ten + " vao pho cho, kenh " + r.kenhPho);
		dat(await doi(() => [a, b, c, d].every((r) => Object.keys(r.pho).length >= 3)), "bon nguoi thay nhau trong pho");
		a.op(1, [1200, 800, 0, 1]); await cho(400); dat(Object.values(b.pho).some((x) => x.id === a.id && x.x > 1100), "thay nhau di lai");
		a.op(5, { cuoi: "rong" }); a.op(3, { t: "ai đi phó bản không?" }); dat(await doi(() => c.cau.some((x) => x.t === "ai đi phó bản không?")), "nghe nhau noi o khu vuc");
		dat(await doi(() => Object.values(d.pho).some((x) => x.id === a.id && x.cuoi === "rong")), "thay nhau cuoi thu");
		// ket ban vong tron
		for (const r of [b, c, d]) { const x = await a.ketBan(r.id); dat(x.ma === 200, `${a.ten} moi ${r.ten} ket ban ${x.loi}`); dat(await doi(() => r.bao.some((n) => n.code === -2 && n.sender_id === a.id)), r.ten + " nhan duoc loi moi ngay"); await r.ketBan(a.id); await cho(1600); }
		dat((await a.ban()).filter((x) => x.tt === 0 && x.on).length === 3, "co ba ban, deu dang choi");
		for (const r of [a, b, c, d]) await r.moKenh("the_gioi", 1);
		dat(await a.noiCau("the_gioi", "tuyển người đi Hang Chằn " + DAU) === "", "noi kenh the gioi"); dat(await doi(() => d.cau.some((x) => x.t?.includes(DAU))), "ca lang nghe thay");
		await a.moKenh(b.id, 2); await a.noiCau(b.id, "đi với tớ nhé"); dat(await doi(() => b.bao.some((n) => n.code === -1)), "nhan rieng: ben kia duoc bao"); await b.moKenh(a.id, 2); await b.noiCau(a.id, "ừ, mã đâu"); dat(await doi(() => a.cau.some((x) => x.t === "ừ, mã đâu")), "nhan rieng hai chieu");
		// the luc
		for (const r of [a, b, c, d]) await trangBi(r, 12, 3, 5000);
		let r = await a.rpc("tl", { lam: "tao", ten: "Lạc " + DAU }); dat(r.ma === 200 && r.j.tl.chu, "lap the luc " + r.loi); const g = r.j.tl.id;
		for (const x of [b, c, d]) { r = await x.rpc("tl", { lam: "vao", id: g }); dat(r.ma === 200 && r.j.tl.id === g, x.ten + " vao the luc " + r.loi); }
		r = await Promise.all([a.rpc("tl"), a.rpc("xh", { bang: "the_luc" })]); dat(r[0].j.tl.ds.length === 4 && r[0].j.tl.ds.every((x) => x.on), "the luc bon nguoi, deu thay dang choi"); dat(r[1].j.toi?.p === 4, "bang the luc ghi du bon nguoi");
		await cho(850); r = await a.rpc("tl", { lam: "trao", id: b.id }); dat(r.ma === 200 && !r.j.tl.chu, "trao chuc"); await cho(850); r = await b.rpc("tl", { lam: "duoi", id: d.id }); dat(r.ma === 200 && r.j.tl.ds.length === 3, "chu moi moi nguoi ra " + r.loi);
		r = await a.rpc("xh", { bang: "luc" }); dat(r.j.toi?.h > 0, "bang luc chien co ten minh, hang " + r.j.toi?.h); { const m = await new Robot("Mới").vao(); await m.ht({ lam: "khoa", u: "dau1" }); const x = (await m.rpc("xh", { bang: "luc" })).j; dat(x.toi?.h > 0, `nguoi moi, ngoai bang ${x.ds.length} nguoi: hang ${x.toi?.h}`); }
		// hai nguoi cung lam mot viec cung luc
		r = await Promise.all([c.rpc("tl", { lam: "roi" }), b.rpc("tl", { lam: "duoi", id: c.id })]); await cho(300); r = await b.rpc("tl"); dat(r.j.tl.ds.length === 2, "vua roi vua bi moi ra cung luc: khong hong");
		// bam dap do hai lan cung luc: chi tru xu mot lan
		const h0 = await d.ht(), u = h0.mac.vu.u; r = await Promise.all([1, 2, 3].map(() => d.rpc("ht", { lam: "dap", u, tay: 0 }))); const h1 = await d.ht(), ok = r.filter((x) => x.ma === 200).length, gia = 30 * BANG.do[h0.mac.vu.id].cap ** 2; dat(h0.xu - h1.xu <= gia * (1 + 2 + 3) && h1.mac.vu.d === ok, `bam dap ba lan mot luc: ${ok} lan duoc, len +${h1.mac.vu.d}, mat ${h0.xu - h1.xu} xu`);
		await c.api("DELETE", "/v2/friend?ids=" + a.id); dat(!(await a.ban()).some((x) => x.id === c.id), "bo ban thi hai ben deu mat");
		for (const x of [a, b, c, d]) x.ws.close();
	},
	async cay() {      // bon nguoi moi tinh cay chung o Dong Han
		const ds = await bay(4), t0 = Date.now(); for (const r of ds) dat(await r.vung(0) === "", r.ten + " vao Dong Han");
		dat(new Set(ds.map((r) => r.tran)).size === 1, "bon ban cung mot kenh");
		await caDan(ds, () => ds.every((r) => !r.toi_), Number(process.argv[3] || 150));
		for (const r of ds) console.log(`   ${r.ten}: cap ${r.minh?.cap} ha ${r.dem.ha} trung don ${r.dem.trung} com ${r.dem.an} tui ${r.minh?.tui.length} xu ${r.minh?.xu}${r.het ? " NGA boi " + r.het.boi : ""} ${(r.byte / 1024 / ((Date.now() - t0) / 1000)).toFixed(1)} KB/s`);
		dat(ds.every((r) => r.dem.ha > 5), "ai cung ha duoc quai"); const truoc = ds.map((r) => [r.minh.tui.length, r.minh.xu]);
		const k = await Promise.all(ds.map((r) => r.toi_ ? r.ve() : r.het)); dat(k.every(Boolean), "ai cung ve duoc cong");
		for (let i = 0; i < 4; i++) { const h = await ds[i].ht(); dat(h.kho.length >= truoc[i][0] && h.xu >= truoc[i][1], `${ds[i].ten}: do va xu vao kho du (${h.kho.length} mon, ${h.xu} xu, cap ${h.cap})`); }
		await kiemTrung(ds, "cay chung");
	},
	async pho() {      // lap phong, moi ban, danh het ba chang
		const so = Number(process.argv[3] || 0), n = Number(process.argv[4] || 3), bac = Number(process.argv[5] ?? 3), kheo = Number(process.argv[6] || 0.85), V = BANG.vung["pho" + so], z = 7 + so, cap = [6, 11, 15, 19, 23, 27, 31, 35, 39, 45][so] + 2, ds = await bay(n, kheo), a = ds[0];
		for (const r of ds) { const h = await trangBi(r, cap, bac); r.luc = h.luc; r.kho0 = h.kho.length; r.xu0 = h.xu; r.exp0 = h.exp; }
		dat(await a.vung(z) === "" && /^[A-Z]{4}$/.test(a.maPhong), `lap phong pho ban ${so}, ma ${a.maPhong}`);
		for (const r of ds.slice(1)) dat(await r.vung(z, a.maPhong.toLowerCase()) === "" && r.tran === a.tran, r.ten + " vao bang ma");
		const t0 = Date.now(), xong = await caDan(ds, () => ds.every((r) => !r.toi_), 960);
		const lich = ds.map((r) => r.lich).sort((x, y) => y.length - x.length)[0]; console.log("   " + lich.map((x) => x.join(" ")).join(" | "));
		for (const r of ds) console.log(`   ${r.ten} luc ${r.luc}: ${r.het?.ly} mang con ${r.minh?.mang} trung ${r.dem.trung} don mat ${r.dem.mat} com ${r.dem.an} thuong ${(r.thuong || []).length} mon${r.het?.boi ? " nga boi " + r.het.boi : ""}`);
		dat(xong, `het tran sau ${Math.round((Date.now() - t0) / 1000)} giay`); dat(ds.some((r) => r.het?.ly === "xong"), "pha xong pho ban");
		for (const r of ds.filter((r) => r.het?.ly === "xong")) { const h = await r.ht(); dat(h.xu > r.xu0 && h.exp > r.exp0 && h.pbk && h.kho.length + h.kho.filter(() => 0).length >= r.kho0 + (r.thuong || []).length, `${r.ten}: thuong vao kho du ${h.kho.length - r.kho0}/${(r.thuong || []).length} mon, +${h.xu - r.xu0} xu, ky luc ${h.pbk}`); dat(!h.trong, r.ten + " khong bi ket trong tran"); }
		await kiemTrung(ds, "pho ban");
	},
	async mang() {      // het ba mang roi go lai ma phong: co bi hoi mang khong
		const X = await new Robot("Yếu").vao(); await X.noi(); await qt({ lam: "ht_thu", ten: X.ten, cap: 6 }); await X.vung(7); const mx = X.maPhong, h = Date.now() + 90000;
		while (X.toi_ && Date.now() < h) { X.vong = []; X.anLuc = Date.now(); X.danh(); await cho(100); } dat(X.het?.ly === "chet", "cap 6 di mot minh, khong ne: het ba mang thi ve " + JSON.stringify(X.het)); const lx = await X.vung(7, mx); dat(lx.includes("hết mạng"), `het mang thi khong vao lai phong do duoc: ${lx || "vao duoc, mang " + (await doi(() => X.minh))?.mang}`);
		dat(await X.vung(7) === "", "lap phong moi thi duoc");
	},
	async quaylai() {      // ban trong phong qua chang thi nguoi het mang vao lai duoc, con dung mot mang
		const X = await new Robot("Yếu").vao(); await X.noi(); await qt({ lam: "ht_thu", ten: X.ten, cap: 6 });
		const Y = await new Robot("Khỏe", 0.95).vao(); await Y.noi(); await trangBi(Y, 40, 5); await Y.vung(7); const my = Y.maPhong; await X.vung(7, my); dat(X.maPhong === my, "hai nguoi cung phong");
		await caDan([X, Y], () => Y.pb?.chang === 1 && X.het, 200, (r) => { if (!r.toi_) return; if (r === X) { X.vong = []; X.anLuc = Date.now(); X.danh(); } else if (X.het || Y.hp < Y.minh?.max * 0.5) Y.danh(); }); dat(X.het?.ly === "chet" && Y.pb?.chang === 1, "X het mang, Y ha boss mot minh"); const l2 = await X.vung(7, my); await doi(() => X.minh, 3); dat(l2 === "" && X.minh?.mang === 1, `X vao lai voi mang ${X.minh?.mang} ${l2}`);
	},
	async rot() {      // rot mang, ma sai, phong day, chu phong bo di, het mang vao lai
		const ds = await bay(6, 0.9), [a, b, c, d, e, f] = ds; for (const r of ds) await trangBi(r, 20, 4);
		dat((await a.vung(7, "ZZZZ")).includes("Không có phòng"), "ma phong sai: bao ro");
		await a.vung(7); const ma = a.maPhong; for (const r of [b, c, d]) dat(await r.vung(7, ma) === "", r.ten + " vao phong"); const l = await e.vung(7, ma); dat(l.includes("đủ người"), "nguoi thu nam: " + l);
		await caDan([a, b, c, d], () => a.boss, 90); dat(a.boss, "gap boss dau"); const max4 = a.boss.max;
		// b rot mang giua tran boss, noi lai
		const so = b.so; b.ws.close(); await cho(1500); dat(a.ng[so], "rot mang: than con dung trong tran"); await b.noi(); dat(await b.vung(7) === "" && b.tran === a.tran && b.so === so, "noi lai: ve dung tran, dung than cu"); dat(b.maPhong === ma, "noi lai van thay ma phong");
		// chu phong rot han
		a.ws.close(); await cho(16500); await caDan([b, c, d], () => !b.ng[a.so], 5); dat(!b.ng[a.so], "chu phong rot han: than bien mat sau 15 giay, ca toi van danh tiep");
		await a.noi(); const mm = b.boss && b.boss.i in b.q ? b.q[b.boss.i] : null; console.log(`   boss mau ${max4} luc bon nguoi, con ba nguoi van ${mm?.max}`);
		dat(await a.vung(7, ma) === "", "chu phong quay lai bang ma");
		// roi giua chung roi vao lai lien tuc de hoi mang
		await caDan([b, c, d], () => false, 1);
		const e1 = await e.vung(8), maE = e.maPhong; dat(e1 === "", "nguoi thu nam lap phong rieng"); await cho(500);
		dat((await f.vung(7, maE)).includes("Không có phòng"), "go dung ma nhung sai pho ban: bao khong co phong");
		await kiemTrung([...ds.filter((r) => !r.toi_)], "rot mang");
	},
	async pk() {
		const ds = await bay(6, 0.7), [a, b, c, d, e, f] = ds; for (const r of ds) { await trangBi(r, 20, 4, 3000); }
		await a.rpc("tl", { lam: "tao", ten: "Hùng " + DAU }); const g = (await a.rpc("tl")).j.tl?.id; await b.rpc("tl", { lam: "vao", id: g });
		for (const r of ds) dat(await r.vung(5) === "", r.ten + " vao Nui Lao"); const tong0 = (await Promise.all(ds.map((r) => r.rpc("ht")))).reduce((s, x) => s + x.j.kho.length + Object.values(x.j.mac).filter(Boolean).length, 0);
		const t0 = Date.now(); await caDan(ds, () => ds.filter((r) => r.toi_).length < 2 || Date.now() - t0 > 110000, 115, (r) => { if (!r.toi_) return; if (r === c && a.toi_ && Object.keys(c.ng).length) { const x = Object.values(c.ng).filter((p) => p.hp > 0 && p.ten !== c.ten && Math.hypot(p.x - 0, p.y) > 0).sort((p, q) => Math.hypot(p.x - c.x, p.y - c.y) - Math.hypot(q.x - c.x, q.y - c.y))[0]; if (x && Math.hypot(x.x - c.x, x.y - c.y) < 160) { if (c.toi(x, 34)) { const g = Math.atan2(x.y - c.y, x.x - c.x); c.op(2, { a: "danh", g }); c.op(2, { a: "chieu", g }); } return; } } r.danh(); });
		for (const r of ds) console.log(`   ${r.ten}: ${r.het ? JSON.stringify(r.het).slice(0, 170) : "con song"} ha ${r.dem.ha} tui ${r.minh?.tui.length}`); console.log("   tin:", [...new Set(ds.flatMap((r) => r.loi))].filter((t) => /Gùi|hang|hạ/.test(t)).slice(0, 8).join(" / "));
		await Promise.all(ds.map((r) => r.toi_ && r.ve(60))); dat(ds.every((r) => r.het), "ai cung ra khoi vung (ve hoac nga)"); await kiemTrung(ds, "PK");
		for (const r of ds) { const h = await r.ht(); dat(!h.trong && h.mac && h.cap >= 1, `${r.ten}: ve pho cap ${h.cap}, ${h.kho.length} mon, vu ${h.mac.vu?.id || "mat"}`); if (!h.mac.vu) dat(await r.vung(0) === "" && r.toi_, r.ten + " mat vu khi van vao lai choi duoc"); }
	},
	async thegioi() {      // ca hoi danh Pham Nhan, tranh Gui Bau
		const ds = await bay(8, 0.85); for (const r of ds) await trangBi(r, 45, 5); await qt({ lam: "ht_thu", ten: ds[0].ten, xu: 5000 }); let x = await ds[0].rpc("tl", { lam: "tao", ten: "Hội " + DAU }); const g = x.j.tl?.id; dat(g, "lap hoi san boss " + x.loi); if (process.argv[3] !== "le") for (const r of ds.slice(1)) await r.rpc("tl", { lam: "vao", id: g });
		for (const r of ds) dat(await r.vung(6) === "", r.ten + " vao Bat Chu"); await qt({ lam: "gio_thu" });
		dat(await doi(() => ds[0].loi.concat(ds[0].bao.map((n) => n.subject)).some((t) => /Phạm Nhan/.test(t)), 5), "ca may chu duoc bao boss ra"); const B = () => ds.map((r) => Object.values(r.q).find((q) => q.b === 3)).find(Boolean); dat(await doi(B, 4), "thay Pham Nhan"); const m0 = B()?.max, t0 = Date.now(); let gui = null;
		await caDan(ds, () => Date.now() - t0 > 3000 && !B() || ds.every((r) => !r.toi_), 300, (r) => { const q = Object.values(r.q).find((q) => q.b === 3); if (q && Math.hypot(q.x - r.x, q.y - r.y) > 150) { r.vong = r.vong.filter((v) => v.het > Date.now()); return r.toi(q, 60); } r.danh((k) => k.b === 3 || Math.hypot(k.x - r.x, k.y - r.y) < 45); });
		console.log(`   mau ${m0}, ${Math.round((Date.now() - t0) / 1000)} giay, con song ${ds.filter((r) => r.toi_).length}/8`); dat(!B(), "ha duoc Pham Nhan"); await cho(500); console.log("   ", [...new Set(ds.flatMap((r) => r.loi))].join(" / ").slice(0, 400));
		const s = ds.find((r) => r.toi_), o = s && Object.values(s.dat).find((x) => x.gui); if (o) { const k = Date.now(); while (Date.now() - k < 60000 && !(s.minh?.gui)) { s.toi(o, 8); await cho(100); if (!s.dat[o.i]) break; } gui = ds.find((r) => r.minh?.gui); dat(gui, "co nguoi ganh Gui Bau: " + gui?.ten); }
		await Promise.all(ds.map((r) => r.toi_ && r.ve(80))); dat(ds.every((r) => r.het), "ai cung ra duoc"); if (gui) dat(gui.het?.gui > 0 || gui.het?.ly === "chet", "ket cua nguoi ganh gui: " + JSON.stringify(gui.het).slice(0, 200)); await kiemTrung(ds, "boss the gioi");
	},
};
await VIEC[viec](); console.log(`KET QUA ${viec} ${process.argv.slice(3).join(" ")}: ${kq.hong ? "HONG " + kq.hong : "DAT"} (${kq.dem} muc)`); process.exit(kq.hong ? 1 : 0);
