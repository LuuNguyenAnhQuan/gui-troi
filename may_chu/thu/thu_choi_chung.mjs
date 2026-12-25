// THU=1 RIENG=<thu muc> node thu_choi_chung.mjs <xahoi|cay|pho [so] [nguoi] [do]|pk|thegioi [le|to]|rot|mang|quaylai|to|tovang|tim|viec|may>: robot choi chung nhu nguoi that (may chu chay kem --runtime.env THU=1).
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
		const ds = await bay(8, 0.85); for (const r of ds) await trangBi(r, 45, 5); await qt({ lam: "ht_thu", ten: ds[0].ten, xu: 5000 }); let x = await ds[0].rpc("tl", { lam: "tao", ten: "Hội " + DAU }); const g = x.j.tl?.id; dat(g, "lap hoi san boss " + x.loi); if (!["le", "to"].includes(process.argv[3])) for (const r of ds.slice(1)) await r.rpc("tl", { lam: "vao", id: g });
		if (process.argv[3] === "to") for (const k of [0, 4]) for (let i = k + 1; i < k + 4; i++) { await cho(420); await ds[k].rpc("to", { lam: "moi", id: ds[i].id }); await doi(() => ds[i].bao.some((n) => n.code === 120)); const y = await ds[i].rpc("to", { lam: "nhan", id: JSON.parse(ds[i].bao.find((n) => n.code === 120).content).id }); if (i === k + 3) dat(y.j.to?.ds.length === 4, "lap to bon nguoi " + (y.loi || "")); }
		for (const r of ds) dat(await r.vung(6) === "", r.ten + " vao Bat Chu"); await qt({ lam: "gio_thu" });
		dat(await doi(() => ds[0].loi.concat(ds[0].bao.map((n) => n.subject)).some((t) => /Phạm Nhan/.test(t)), 5), "ca may chu duoc bao boss ra"); const B = () => ds.map((r) => Object.values(r.q).find((q) => q.b === 3)).find(Boolean); dat(await doi(B, 4), "thay Pham Nhan"); const m0 = B()?.max, t0 = Date.now(); let gui = null;
		await caDan(ds, () => Date.now() - t0 > 3000 && !B() || ds.every((r) => !r.toi_), 300, (r) => { const q = Object.values(r.q).find((q) => q.b === 3); if (q && Math.hypot(q.x - r.x, q.y - r.y) > 150) { r.vong = r.vong.filter((v) => v.het > Date.now()); return r.toi(q, 60); } r.danh((k) => k.b === 3 || Math.hypot(k.x - r.x, k.y - r.y) < 45); });
		console.log(`   mau ${m0}, ${Math.round((Date.now() - t0) / 1000)} giay, con song ${ds.filter((r) => r.toi_).length}/8`); dat(!B(), "ha duoc Pham Nhan"); await cho(500); console.log("   ", [...new Set(ds.flatMap((r) => r.loi))].join(" / ").slice(0, 400));
		const s = ds.find((r) => r.toi_), o = s && Object.values(s.dat).find((x) => x.gui); if (o) { const k = Date.now(); while (Date.now() - k < 60000 && !(s.minh?.gui)) { s.toi(o, 8); await cho(100); if (!s.dat[o.i]) break; } gui = ds.find((r) => r.minh?.gui); dat(gui, "co nguoi ganh Gui Bau: " + gui?.ten); }
		await Promise.all(ds.map((r) => r.toi_ && r.ve(80))); dat(ds.every((r) => r.het), "ai cung ra duoc"); if (gui) dat(gui.het?.gui > 0 || gui.het?.ly === "chet", "ket cua nguoi ganh gui: " + JSON.stringify(gui.het).slice(0, 200)); await kiemTrung(ds, "boss the gioi");
	},
	async to() {      // to doi: moi, nhan, day, vao cung mot nut, khong danh trung nhau, rot mang, doi chu
		const ds = await bay(6, 0.9), [a, b, c, d, e, f] = ds, T = async (r, lam, id) => { await cho(420); const x = await r.rpc("to", lam ? { lam, id } : {}); return { ...x, to: x.j?.to, loi: x.ma === 200 ? "" : x.loi }; }, moi = (r, ma) => r.bao.filter((n) => n.code === ma).map((n) => JSON.parse(n.content));
		for (const r of ds) await trangBi(r, 45, 4);
		let x = await T(a); dat(x.ma === 200 && x.to === null, "chua co to"); dat((await T(a, "moi", a.id)).loi.includes("tự mời"), "khong tu moi minh"); dat((await T(b, "nhan", a.id)).loi.includes("hết hạn"), "khong co loi moi thi khong vao duoc");
		x = await T(a, "moi", b.id); dat(x.to?.ds.length === 1 && x.to.chu === a.id, "moi nguoi dau thi tu lap to " + x.loi); dat(await doi(() => moi(b, 120)[0]?.ten === a.ten), "b nhan loi moi ngay"); const id = moi(b, 120)[0].id;
		dat((await T(a, "moi", b.id)).loi.includes("chờ trả lời"), "moi don mot nguoi: chan"); dat((await T(c, "nhan", id)).loi.includes("hết hạn"), "nhat duoc ma to cung khong tu vao duoc");
		await T(b, "tu", id); dat(await doi(() => moi(a, 123).length), "tu choi: nguoi moi duoc bao"); dat((await T(b, "nhan", id)).loi.includes("hết hạn"), "tu choi roi thi loi moi het hieu luc");
		for (const r of [c, d, e, f]) await T(a, "moi", r.id); x = await Promise.all([c, d, e, f].map((r) => r.rpc("to", { lam: "nhan", id }))); await cho(300); x = await T(a); dat(x.to.ds.length === 4, `bon nguoi nhan cung mot luc: to dung bon nguoi (${x.to.ds.length})`);
		const trong = new Set(x.to.ds.map((y) => y.id)), ng = [c, d, e, f].filter((r) => trong.has(r.id)), le = [c, d, e, f].find((r) => !trong.has(r.id)); dat(le && (await T(le)).to === null, "nguoi den muon khong ket o giua"); dat((await T(ng[0])).to.ds.length === 4, "ai trong to cung thay du bon nguoi"); dat(x.to.ds.every((y) => y.on && y.cap === 45), "thay cap va dang choi");
		dat((await T(a, "moi", b.id)).loi.includes("đủ"), "to day thi khong moi them"); dat((await T(le, "moi", ng[0].id)).loi.includes("tổ khác"), "nguoi dang o to khac thi khong moi duoc"); dat((await T(ng[0], "duoi", a.id)).loi.includes("tổ trưởng"), "khong phai to truong thi khong duoi duoc");
		// pho ban: mot nguoi lap, ca to vao mot nut
		dat(await a.vung(7) === "", "to truong lap phong " + a.maPhong); for (const r of ng) dat(await doi(() => moi(r, 121)[0]?.v), `${r.ten} duoc bao: ${moi(r, 121)[0]?.ten} vao ${moi(r, 121)[0]?.v}`); x = await T(ng[0]); dat(x.to.vd?.z === 7 && x.to.ds.find((y) => y.id === a.id).o, "bang to ghi dang o " + x.to.ds.find((y) => y.id === a.id)?.o);
		dat(await ng[0].vung(0, "", 1) === "" && ng[0].tran === a.tran, "bam Vao cung: dung phong"); dat(await ng[1].vung(7) === "" && ng[1].tran === a.tran, "bam Lap phong o pho ban do cung ve phong cua to"); dat(await ng[2].vung(7, a.maPhong) === "" && ng[2].tran === a.tran, "go ma van duoc");
		dat(await doi(() => Object.values(a.ng).length === 3 && Object.values(a.ng).every((y) => y.to && y.to === a.toi_.to)), "trong tran biet ai la dong doi"); dat((await T(a, "roi")).loi.includes("về phố"), "dang trong tran khong roi to duoc"); dat((await T(le, "moi", b.id)).to, "nguoi le lap to khac");
		const so = ng[0].so; ng[0].ws.close(); await cho(800); await ng[0].noi(); dat(await ng[0].vung(0, "", 1) === "" && ng[0].so === so, "rot mang: vao lai dung than cu"); dat((await T(ng[0])).to?.ds.length === 4, "rot mang khong mat to");
		await Promise.all([a, ...ng].map((r) => r.ve(40))); dat([a, ...ng].every((r) => r.het?.ly === "ve"), "ca to ve pho");
		// map PK: cung kenh, chem vao nhau khong mat mau; nguoi ngoai thi mat
		await cho(300); dat(await a.vung(5) === "", "to truong vao Nui Lao"); for (const r of ng) await r.vung(5); await le.vung(5); dat(ng.every((r) => r.tran === a.tran), "ca to cung kenh"); const tat = [a, ...ng, le];
		const ra = tat.map((r) => ({ x: r.x, y: r.y })); let trung = 0, ngoai = 0; const p = { x: a.V.dau[0] + 0, y: a.V.dau[1] }; let dich = null; for (let i = 0; i < 64 && !dich; i++) { const q = { x: p.x + Math.cos(i * 0.4) * 125, y: p.y + Math.sin(i * 0.4) * 125 }; if (!a.dac(q.x, q.y) && a.tim(q)) dich = q; }
		for (const r of tat) { const su = r.suKien.bind(r); r.suKien = (e, t) => { if (r === a && e[0] === "d" && e[1] === "p" && e[5] !== undefined) { const kia = e[2]; if (kia === le.so) ngoai++; } su(e, t); }; }
		const mau = () => [a, ...ng].map((r) => r.hp); const t0 = Date.now(); while (Date.now() - t0 < 14000) { for (const r of tat) if (r.toi_) { if (r.toi(dich, 14) && r !== le) { r.op(2, { a: "danh", g: Math.random() * 6.28 }); r.op(2, { a: "chieu", g: 0 }); } } await cho(100); }
		const boi = [a, ...ng].filter((r) => r.het?.ly === "chet" && [a, ...ng].some((y) => y.ten === r.het.boi)); dat(!boi.length, "bon nguoi chem lien tay canh nhau 14 giay: khong ai nga vi dong doi (mau " + mau().join(", ") + ")"); dat(le.het?.ly === "chet" || le.hp < le.toi_?.max, "nguoi ngoai to dung giua thi van dinh don: " + (le.het ? "nga boi " + le.het.boi : le.hp + " mau"));
		await Promise.all(tat.map((r) => r.toi_ && r.ve(60)));
		// doi chu, moi ra, roi, chan
		x = await T(a, "trao", ng[0].id); dat(x.to.chu === ng[0].id, "trao chuc to truong " + x.loi); x = await T(ng[0], "duoi", ng[1].id); dat(x.to.ds.length === 3 && await doi(() => moi(ng[1], 124).length), "moi ra, nguoi do duoc bao"); dat((await T(ng[1])).to === null, "nguoi bi moi ra khong con to");
		x = await T(ng[0], "roi"); dat(x.to === null && (await T(a)).to.ds.length === 2, "to truong roi: to con hai nguoi, co chu moi"); await a.api("POST", "/v2/friend/block?ids=" + b.id); dat((await T(b, "moi", a.id)).loi !== "", "bi chan thi khong moi duoc"); await T(a, "roi"); await T(ng[2], "roi"); dat((await T(ng[2])).to === null, "nguoi cuoi roi thi to tan");
		await kiemTrung(ds, "to doi");
	},
	async tovang() {      // to truong vang qua mot phut: chuc sang nguoi dang choi; to truong quay lai van o trong to
		const [a, b, c] = await bay(3); for (const r of [b, c]) { await cho(420); await a.rpc("to", { lam: "moi", id: r.id }); await doi(() => r.bao.some((n) => n.code === 120)); await r.rpc("to", { lam: "nhan", id: JSON.parse(r.bao.find((n) => n.code === 120).content).id }); }
		a.ws.close(); await cho(1500); let x = (await b.rpc("to")).j.to; dat(x.ds.length === 3 && !x.ds.find((y) => y.id === a.id).on && x.chu === a.id, "to truong vua vang: van giu chuc"); await cho(61000); x = (await b.rpc("to")).j.to; dat(x.chu === b.id && x.ds.length === 3, "vang hon mot phut: chuc sang nguoi dang choi"); await a.noi(); x = (await a.rpc("to")).j.to; dat(x?.ds.length === 3 && x.chu === b.id, "quay lai van o trong to");
	},
	async tim() {      // tim ban danh: du bon di ngay, hai nguoi thi doi 30 giay, den sau vao phong dang do, ca to mot suat, bo cuoc, di truoc
		const ds = await bay(8, 0.9), [a, b, c, d, e, f, g, h] = ds, T = async (r, z, x = {}) => { await cho(420); const y = await r.rpc("tim", { z, ...x }); return y.ma === 200 ? y.j : { loi: y.loi }; };
		const toi = async (r, z, x) => { const h = Date.now() + 45000; while (Date.now() < h) { const y = await T(r, z, x); if (y.ma || y.loi) return y; await cho(1500); } return { loi: "het gio" }; };
		for (const r of ds.slice(0, 7)) await trangBi(r, 24, 4);
		dat((await T(h, 8)).loi?.includes("Cần cấp"), "chua du cap thi khong tim duoc"); dat((await T(a, 0)).loi?.includes("Không có phó bản"), "map thuong khong co hang cho");
		let x = await T(a, 7); dat(x.cho === 1 && !x.ma, "mot minh: vao hang cho"); dat((await a.rpc("tim")).j.dem[7] === 1, "dem dung mot nguoi dang tim"); await T(a, 7, { thoi: 1 }); dat(!(await a.rpc("tim")).j.dem[7], "bo cuoc thi ra khoi hang");
		// bon nguoi bam cung luc
		let t0 = Date.now(), k = await Promise.all([a, b, c, d].map((r) => toi(r, 7))); dat(k.every((y) => y.ma && y.ma === k[0].ma), `bon nguoi: cung mot phong ${k.map((y) => y.ma || y.loi)} sau ${((Date.now() - t0) / 1000).toFixed(1)} giay`);
		const v = await Promise.all([a, b, c, d].map((r, i) => r.vung(7, k[i].ma))); dat(v.every((y) => y === "") && new Set([a, b, c, d].map((r) => r.tran)).size === 1, "ca bon vao duoc phong " + v.filter(Boolean)); dat((await T(a, 7)).loi?.includes("Vùng Dữ rồi"), "dang trong tran thi khong tim duoc");
		x = await T(e, 7); dat(x.cho === 1, "phong da du bon: nguoi thu nam doi luot sau"); await T(e, 7, { thoi: 1 });
		// song song: hai nguoi o pho ban khac, doi 30 giay; nguoi thu ba den sau
		t0 = Date.now(); k = await Promise.all([e, f].map((r) => toi(r, 8))); const gi = (Date.now() - t0) / 1000; dat(k[0].ma && k[0].ma === k[1].ma && gi > 28 && gi < 38, `hai nguoi: doi ${gi.toFixed(0)} giay roi di ${k[0].ma || k[0].loi}`); for (const [r, y] of [[e, k[0]], [f, k[1]]]) await r.vung(8, y.ma);
		x = await T(g, 8); dat(x.ma === k[0].ma, "nguoi den sau vao luon phong dang o chang dau"); dat(await g.vung(8, x.ma) === "" && g.tran === e.tran, "vao kip"); await Promise.all(ds.map((r) => r.toi_ && r.ve(50)));
		// ca to: a, b, c mot to; d le. a bam tim
		await cho(500); for (const r of [b, c]) { await cho(420); await a.rpc("to", { lam: "moi", id: r.id }); await doi(() => r.bao.some((n) => n.code === 120)); await r.rpc("to", { lam: "nhan", id: JSON.parse(r.bao.find((n) => n.code === 120).content).id }); }
		x = await T(a, 9); dat(x.cho === 3 && x.minh === 3, "ca to ba nguoi mot suat"); x = await T(b, 9); dat(x.cho === 3, "dong doi cung bam thi khong dem hai lan (" + x.cho + ")"); x = await T(d, 9); dat(x.ma, "them mot nguoi le la du bon"); k = await T(a, 9); const k2 = await T(b, 9); dat(k.ma === x.ma && k2.ma === x.ma, "ca to nhan cung ma phong");
		dat(await a.vung(9, k.ma) === "" && await d.vung(9, x.ma) === "" && await b.vung(9, k2.ma) === "", "vao phong"); dat(await doi(() => c.bao.some((n) => n.code === 121)), "dong doi khong bam cung duoc goi"); dat(await c.vung(0, "", 1) === "" && c.tran === d.tran, "dong doi bam Vao cung: con du cho");
		// di truoc; qua chang dau thi khong nhan nua
		await trangBi(e, 45, 5); x = await T(e, 7, { di: 1 }); dat(x.ma && await e.vung(7, x.ma) === "", "di truoc mot minh"); await caDan([e], () => e.pb?.chang === 1, 100); dat(e.pb?.chang === 1, "qua chang dau"); await cho(1500); x = await T(f, 7); dat(!x.ma && x.cho === 1, "phong da qua chang dau thi khong day nguoi moi vao");
		f.ws.close(); await cho(9500); dat(!(await g.rpc("tim")).j.dem[7], "tat may giua luc tim: tu ra khoi hang");
		await Promise.all(ds.map((r) => r.toi_ && r.ve(50)));
	},
	async viec() {      // viec trong ngay: gan xong ca ba, hai nguoi di chung pho ban de, roi xem thuong, tong ket, khong tra hai lan
		const [a, b] = await bay(2, 0.95), so = async (r) => (await r.ht()).viec;
		for (const r of [a, b]) await trangBi(r, 45, 5);
		const v0 = await so(a); console.log("   hom nay: " + v0.ds.map((x) => x.t).join(" | ")); dat(v0.ds.length === 3 && v0.ds.every((x) => x.c === 0) && v0.xu > 0, "ba viec, chua lam gi"); dat(JSON.stringify(v0) === JSON.stringify(await so(b)), "hai nguoi cung viec");
		await qt({ lam: "ht_thu", ten: a.ten, viec: v0.ds.map((x) => x.n - 1) }); const h0 = await a.ht();
		dat(await a.vung(7) === "" && await b.vung(7, a.maPhong) === "", "cung vao pho ban"); dat(await caDan([a, b], () => !a.toi_ && !b.toi_, 280), "danh xong"); dat(a.het?.ly === "xong", "pha xong");
		const k = a.het, h1 = await a.ht(), g = (x, i) => x.viec.ds[i], dan = v0.ds[0].t.includes("đầu đàn");
		console.log("   " + JSON.stringify(k)); dat(k.cong?.length === 2 && k.cong.every((x) => x.st > 0 && x.ten) && k.ha > 0 && k.giay > 10 && k.xu > 0, "tong ket du so"); dat(k.xu === h1.xu - h0.xu, `xu trong bang dung bang xu that ${k.xu}`);
		for (const i of dan ? [1, 2] : [0, 1, 2]) dat(g(h1, i).c === g(h1, i).n, "xong: " + g(h1, i).t); dat((await so(b)).ds.slice(1).every((x) => x.c > 0), "nguoi kia cung duoc tinh");
		if (dan) { dat(await a.vung(3) === "", "sang map thuong tim dau dan"); await caDan([a], () => a.nhoLoi.some((t) => t.includes("Đủ cả ba")), 100); await a.ve(50); dat(g(await a.ht(), 0).c === g(h1, 0).n, "xong: " + g(h1, 0).t); }
		dat(a.nhoLoi.filter((t) => t.startsWith("Xong việc")).length === 3, "bao ba lan, moi viec mot lan"); dat(a.nhoLoi.some((t) => t.includes("Đủ cả ba việc")), "du ba viec thi co mon thuong");
		const x1 = (await a.ht()).viec; await a.vung(7); await caDan([a], () => a.pb?.chang >= 1, 60); await a.ve(50); dat(a.nhoLoi.filter((t) => t.startsWith("Xong việc")).length === 3 && JSON.stringify((await a.ht()).viec.ds) === JSON.stringify(x1.ds), "lam nua khong duoc thuong lan hai"); await kiemTrung([a, b], "viec ngay");
	},
	async may() {      // tro thu may: vao thay khi thieu nguoi, nhuong cho nguoi that, vao lai khi nguoi that roi, khong an thuong, khong tinh la dong doi
		const ds = await bay(3, 0.9), [a, b, c] = ds, T = async (r, x = {}) => { await cho(420); return (await r.rpc("tim", { z: 7, ...x })).j; }, may = (r) => Object.values(r.ng).filter((x) => x.id.startsWith("may:"));
		for (const r of ds) await trangBi(r, 20, 3);
		let k; const t0 = Date.now(); while (!(k = await T(a)).ma && Date.now() - t0 < 45000) await cho(1500); const gi = (Date.now() - t0) / 1000; dat(k.ma && gi > 28 && gi < 38, `mot minh: doi ${gi.toFixed(0)} giay roi di ${k.ma}`);
		const v0 = (await a.ht()).viec; dat(await a.vung(7, k.ma) === "" && may(a).length === 0, "vao phong, chua co tro thu ngay"); dat(await doi(() => may(a).length === 2, 14), "hai tro thu vao: " + may(a).map((x) => x.ten)); 
		k = await T(b); dat(k?.ma === a.maPhong && await b.vung(7, k.ma) === "", "nguoi that den sau vao cung phong"); dat(await doi(() => may(a).length === 1 && may(b).length === 1, 5), "mot tro thu nhuong cho");
		k = await T(c); dat(k?.ma === a.maPhong && await c.vung(7, k.ma) === "" && await doi(() => may(a).length === 0, 5), "du ba nguoi that thi het tro thu");
		await b.ve(40); await c.ve(40); dat(b.het?.ly === "ve" && c.het?.ly === "ve", "hai nguoi ve pho"); dat(await doi(() => may(a).length === 2, 15), "tro thu vao lai");
		const p0 = may(a).map((x) => [x.x, x.y]); dat(await caDan([a], () => !a.toi_, 420), "danh xong"); console.log("   " + JSON.stringify(a.het)); dat(a.het?.ly === "xong", "pha xong cung tro thu"); const tk = a.het?.cong || []; dat(tk.filter((x) => x.ten.includes("(máy)") && x.st > 0).length === 2, "tong ket co hai tro thu"); dat(tk.find((x) => x.ten === a.ten)?.st > tk.filter((x) => x.ten.includes("(máy)")).reduce((m, x) => Math.max(m, x.st), 0), "nguoi that gop nhieu nhat");
		const v1 = (await a.ht()).viec; v1.ds.forEach((x, i) => { if (x.t.startsWith("Cùng")) dat(x.c <= 14, `viec di chung khong tinh tro thu: ${v0.ds[i].c} -> ${x.c}`); });
		dat((await a.ht()).kho.length > 0 && p0.length === 2, "do vao kho"); await kiemTrung(ds, "tro thu"); await cho(500);
		await a.vung(7); await cho(11000); dat(may(a).length === 0, "phong tu lap thi khong co tro thu"); await a.ve(40);
	},
};
await VIEC[viec](); console.log(`KET QUA ${viec} ${process.argv.slice(3).join(" ")}: ${kq.hong ? "HONG " + kq.hong : "DAT"} (${kq.dem} muc)`); process.exit(kq.hong ? 1 : 0);
