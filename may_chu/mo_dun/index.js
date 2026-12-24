// Luat cua may chu Gui Troi (Nakama doc file nay). May nguoi choi chi XIN, o day moi CHO.
// Buoc 1: tai khoan, luu nhan vat, pho chung, tro chuyen, ket ban, thong bao.
// Luu y: Nakama tim ten ham ngay trong InitModule, nen moi ham dang ky phai co ten va nam ngoai cung.

var BAN_LUAT = 1;
var TOI_DA_LUU = 200 * 1024;      // mot nhan vat day du chung 10-20 KB
var KENH_NGUOI = 30;              // moi kenh pho toi da chung nay nguoi
var NHIP = 6;                     // pho phat vi tri may lan moi giay
var TOC_MAX = 330;                // diem moi giay; nhanh nhat trong game (rong + tu chay) chung 250
var PHO = { w: 2200, h: 1440 };
var CHAT = { tg: 8, khac: 1.2, dai: 120 };      // giay cho giua hai cau; do dai mot cau
var NV = ["khoi", "can", "vinh", "bach", "rang", "lua", "thao", "thuc", "sen", "yen"];
var THU = ["", "trau", "ga", "voi", "ngua", "ho", "rua", "sat", "lan", "phuong", "rong"];
var THAN_THOAI = {
	"riu5": "Búa Khai Thiên",
	"kiem5": "Gươm Thần Kim Quy",
	"no5": "Nỏ Thần Cổ Loa",
	"giao5": "Giáo Chống Trời",
	"rong5": "Áo Vảy Rồng Lạc Việt",
	"auco5": "Áo Lông Tiên Âu Cơ",
	"da5": "Đá Vá Trời Nguyên Khối",
	"trong5": "Trống Đồng Ngọc Lũ",
	"nhat5": "Nhẫn Nhật",
	"nguyet5": "Nhẫn Nguyệt"
};
var TUC = ["địt", "đụ", "đụ má", "đéo", "lồn", "cặc", "buồi", "đĩ", "đm", "đmm", "đcm", "dcm", "đkm", "vcl", "vkl", "vlon", "clgt", "fuck", "địt mẹ", "djt", "loz", "cak", "óc chó"];
var CHUNG = "00000000-0000-0000-0000-000000000000";

function loi(chu, ma) {
	throw { message: chu, code: ma || 3 };
}

function InitModule(ctx, logger, nk, initializer) {
	initializer.registerRpc("nv", rpcNv);
	initializer.registerRpc("luu", rpcLuu);
	initializer.registerRpc("pho", rpcPho);
	initializer.registerRpc("xem", rpcXem);
	initializer.registerRpc("bao_xau", rpcBaoXau);
	initializer.registerRpc("quan_tri", rpcQuanTri);
	initializer.registerRpc("ht", rpcHt);
	initializer.registerRpc("vd", rpcVd);
	initializer.registerRpc("tl", rpcTl);
	initializer.registerRpc("xh", rpcXh);
	taoBang(nk);
	initializer.registerMatch("vung_du", {
		matchInit: vdMo, matchJoinAttempt: vdXin, matchJoin: vdVao, matchLeave: vdRa,
		matchLoop: vdNhip, matchTerminate: vdDong, matchSignal: vdTin
	});
	initializer.registerMatch("pho", {
		matchInit: phoMo, matchJoinAttempt: phoXin, matchJoin: phoVao, matchLeave: phoRa,
		matchLoop: phoNhip, matchTerminate: phoDong, matchSignal: phoTin
	});
	initializer.registerBeforeAuthenticateEmail(truocVao);
	initializer.registerAfterAuthenticateEmail(sauVao);
	initializer.registerBeforeAddFriends(truocKetBan);
	initializer.registerRtBefore("ChannelJoin", truocVaoKenh);
	initializer.registerRtBefore("ChannelMessageSend", truocNoi);
	// nhung cua chua dung toi thi khoa lai het
	initializer.registerRtBefore("ChannelMessageUpdate", khoaRt);
	initializer.registerRtBefore("ChannelMessageRemove", khoaRt);
	initializer.registerRtBefore("MatchCreate", khoaRt);
	initializer.registerRtBefore("MatchmakerAdd", khoaRt);
	initializer.registerRtBefore("PartyCreate", khoaRt);
	initializer.registerRtBefore("PartyJoin", khoaRt);
	initializer.registerRtBefore("StatusUpdate", khoaRt);
	initializer.registerBeforeAuthenticateApple(khoa);
	initializer.registerBeforeAuthenticateCustom(khoa);
	initializer.registerBeforeAuthenticateDevice(khoa);
	initializer.registerBeforeAuthenticateFacebook(khoa);
	initializer.registerBeforeAuthenticateFacebookInstantGame(khoa);
	initializer.registerBeforeAuthenticateGameCenter(khoa);
	initializer.registerBeforeAuthenticateGoogle(khoa);
	initializer.registerBeforeAuthenticateSteam(khoa);
	initializer.registerBeforeLinkApple(khoa);
	initializer.registerBeforeLinkCustom(khoa);
	initializer.registerBeforeLinkDevice(khoa);
	initializer.registerBeforeLinkEmail(khoa);
	initializer.registerBeforeLinkFacebook(khoa);
	initializer.registerBeforeLinkFacebookInstantGame(khoa);
	initializer.registerBeforeLinkGameCenter(khoa);
	initializer.registerBeforeLinkGoogle(khoa);
	initializer.registerBeforeLinkSteam(khoa);
	initializer.registerBeforeUnlinkEmail(khoa);
	initializer.registerBeforeUpdateAccount(khoa);
	initializer.registerBeforeDeleteAccount(khoa);
	initializer.registerBeforeImportFacebookFriends(khoa);
	initializer.registerBeforeImportSteamFriends(khoa);
	initializer.registerBeforeListFriendsOfFriends(khoa);
	initializer.registerBeforeCreateGroup(khoa);
	initializer.registerBeforeUpdateGroup(khoa);
	initializer.registerBeforeDeleteGroup(khoa);
	initializer.registerBeforeJoinGroup(khoa);
	initializer.registerBeforeLeaveGroup(khoa);
	initializer.registerBeforeAddGroupUsers(khoa);
	initializer.registerBeforeBanGroupUsers(khoa);
	initializer.registerBeforeKickGroupUsers(khoa);
	initializer.registerBeforePromoteGroupUsers(khoa);
	initializer.registerBeforeDemoteGroupUsers(khoa);
	initializer.registerBeforeListGroups(khoa);
	initializer.registerBeforeWriteLeaderboardRecord(khoa);
	initializer.registerBeforeDeleteLeaderboardRecord(khoa);
	initializer.registerBeforeWriteTournamentRecord(khoa);
	initializer.registerBeforeJoinTournament(khoa);
	initializer.registerBeforeListMatches(khoa);
	initializer.registerBeforeReadStorageObjects(khoa);
	initializer.registerBeforeListStorageObjects(khoa);
	initializer.registerBeforeWriteStorageObjects(khoa);
	initializer.registerBeforeDeleteStorageObjects(khoa);
	initializer.registerBeforeEvent(khoa);
	logger.info("Gui Troi: luat ban %d da nap", BAN_LUAT);
}

function taoBang(nk) {      // bang xep hang: chi may chu ghi duoc
	nk.leaderboardCreate("luc", true, "descending", "set");
	nk.leaderboardCreate("cap", true, "descending", "set");
	nk.leaderboardCreate("the_luc", true, "descending", "set");
}
function khoa(ctx, logger, nk, data) {
	loi("Cửa này chưa mở.", 7);
}
function khoaRt(ctx, logger, nk, env) {
	loi("Cửa này chưa mở.", 7);
}

// ---------- chu ----------
var KHONG_DAU = [["aàáảãạăằắẳẵặâầấẩẫậ", "a"], ["eèéẻẽẹêềếểễệ", "e"], ["iìíỉĩị", "i"], ["oòóỏõọôồốổỗộơờớởỡợ", "o"], ["uùúủũụưừứửữự", "u"], ["yỳýỷỹỵ", "y"], ["đ", "d"]];
function boDau(s) {
	var m = {};
	KHONG_DAU.forEach(function (x) { for (var i = 0; i < x[0].length; i++) m[x[0].charAt(i)] = x[1]; });
	return s.split("").map(function (c) { return m[c] || c; }).join("");
}
function gop(s) {      // ten de so trung: bo dau, bo cach, chu thuong
	return boDau(s.toLowerCase()).replace(/[^a-z0-9]/g, "");
}
var CHU_VIET = "a-zA-Z0-9àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ";
function coTuc(s) {
	var x = " " + s.toLowerCase().replace(new RegExp("[^" + CHU_VIET + "]+", "g"), " ") + " ";
	return TUC.some(function (t) { return x.indexOf(" " + t + " ") >= 0; });
}
function loc(s) {      // cau noi: bo ky tu la, che loi tuc va duong dan
	s = String(s).replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u2028-\u202e\u2060-\u2069\ufeff]/g, " ").replace(/\s+/g, " ").trim();
	if (s.length > CHAT.dai) s = s.substr(0, CHAT.dai);
	s = s.replace(/(https?:\/\/|www\.)\S+|\S+\.(com|net|vn|org|info|xyz|top|gg|me|io|club|shop)(\/\S*)?(?=\s|$)/gi, "***");
	TUC.slice().sort(function (a, b) { return b.length - a.length; }).forEach(function (t) {
		s = s.replace(new RegExp("(^|[^" + CHU_VIET + "])" + t.replace(/ /g, "\\s+") + "(?=$|[^" + CHU_VIET + "])", "gi"), "$1***");
	});
	return s;
}
function doc(payload) {
	var d;
	try { d = JSON.parse(payload || "{}"); } catch (e) { loi("Gói tin hỏng."); }
	if (d === null || typeof d !== "object" || Array.isArray(d)) loi("Gói tin hỏng.");
	return d;
}
function canNguoi(ctx) {
	if (!ctx.userId) loi("Phải đăng nhập.", 16);
}
function gioi(nk, khoaNho, giay, chu) {      // it nhat bay nhieu giay moi duoc mot lan
	var gio = Date.now(), cu = nk.localcacheGet(khoaNho, 0);
	if (gio - cu < giay * 1000) loi(chu, 8);
	nk.localcachePut(khoaNho, gio, Math.ceil(giay) + 1);
}

// ---------- tai khoan ----------
// Ten dang nhap giu kin (chi la phan dau cua email gia); nguoi khac chi thay ten nhan vat.
function truocVao(ctx, logger, nk, data) {
	var a = data.account || {}, m = /^([a-z0-9_]{4,20})@guitroi\.invalid$/.exec(String(a.email || ""));
	if (!m) loi("Tên đăng nhập gồm 4 đến 20 chữ thường không dấu, số hoặc gạch dưới.");
	if (String(a.password || "").length < 8) loi("Mật khẩu ít nhất 8 ký tự.");
	if (data.create === false) {
		data.username = "";
		return data;
	}
	data.create = true;
	var ten = String((a.vars || {}).ten || "").replace(/\s+/g, " ").trim();
	if (!new RegExp("^[" + CHU_VIET + " ]{2,14}$").test(ten) || gop(ten).length < 2) loi("Tên nhân vật dài 2 đến 14 chữ, chỉ gồm chữ và số.");
	if (coTuc(ten)) loi("Tên nhân vật này không dùng được.");
	if (/^(admin|quantri|banquantri|gm|hethong|maychu|guitroi)/.test(gop(ten))) loi("Tên này dành cho người quản trị.");
	data.username = gop(ten);
	return data;
}
function sauVao(ctx, logger, nk, data, req) {
	if (data.created) {
		var u = ctx.userId || nk.usersGetUsername([req.username])[0].userId;
		nk.accountUpdateId(u, null, String(req.account.vars.ten).replace(/\s+/g, " ").trim(), null, null, null, null, null);
	}
}
function tenCua(nk, uid) {
	var t = nk.localcacheGet("ten:" + uid, "");
	if (!t) {
		var u = nk.usersGetId([uid])[0];
		t = u ? (u.displayName || u.username) : "?";
		nk.localcachePut("ten:" + uid, t, 600);
	}
	return t;
}

// ---------- nhan vat ----------
function docKho(nk, uid, khoaDoc) {
	var x = nk.storageRead([{ collection: "nv", key: khoaDoc, userId: uid }]);
	return x.length ? x[0] : null;
}
function capTu(exp) {      // giong cap.gd: can(c) = lam tron((8 + 3c) * (6 + 0,55c))
	var c = 1, t = 0;
	while (c < 60) {
		t += Math.floor((8 + 3 * c) * (6 + 0.55 * c) + 0.5);
		if (exp < t) break;
		c++;
	}
	return c;
}
function rpcNv(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var d = doc(payload), l = docKho(nk, ctx.userId, "luu"), t = docKho(nk, ctx.userId, "the");
	var ra = { ten: tenCua(nk, ctx.userId), id: ctx.userId, luat: BAN_LUAT, ban: l ? l.version : "", ma: l ? l.value.ma : "", loi_chao: loiChao(nk) };
	if (ctx.env && ctx.env.THU === "1") ra.thu = true;      // may chu thu: cho tao nhan vat manh san
	// `giu`: may nao dang giu nhan vat. Vao game thi gianh lay; may cu hoi lai (chi_ban) thay khong con la minh thi lui ra.
	if (!d.chi_ban && /^[0-9a-f]{16}$/.test(String(d.giu)))
		nk.storageWrite([{ collection: "nv", key: "giu", userId: ctx.userId, value: { may: d.giu }, permissionRead: 0, permissionWrite: 0 }]);
	var g = docKho(nk, ctx.userId, "giu");
	ra.giu = g ? g.value.may : "";
	if (l && !d.chi_ban) ra.luu = l.value.luu;
	return JSON.stringify(ra);
}
function so(x, a, b) {
	x = Number(x);
	return isFinite(x) ? Math.min(b, Math.max(a, x)) : a;
}
function maDo(x) {
	return typeof x === "string" && /^[a-z0-9_.:#-]{0,24}$/i.test(x) ? x : "";
}
function rpcLuu(ctx, logger, nk, payload) {
	canNguoi(ctx);
	if (payload.length > TOI_DA_LUU) loi("Bản lưu quá lớn.");
	gioi(nk, "luu:" + ctx.userId, 0.8, "Lưu dồn dập quá, chờ một nhịp.");
	var d = doc(payload), s = d.luu;
	if (!s || typeof s !== "object" || typeof s.stage !== "number" || typeof s.items !== "object" || typeof s.wear !== "object" || !/^[0-9a-f]{16}$/.test(String(d.ma))) loi("Bản lưu hỏng.");
	var g = docKho(nk, ctx.userId, "giu");
	if (g && d.giu && d.giu !== g.value.may) loi("LECH_BAN", 10);      // may khac da vao: may nay khong duoc ghi nua
	var gio = Date.now(), cu = docKho(nk, ctx.userId, "the"), t = cu ? cu.value : { lap: gio, luc: gio, exp: 0, khoe: [], nghi: 0 };
	var exp = Math.floor(so(s.exp, 0, 1e9)), cap = capTu(exp);
	// Tran con danh tren may nguoi choi nen may chu khong biet chac; len cap nhanh vo ly thi chi danh dau de nguoi quan tri xem.
	var phut = (gio - t.luc) / 60000;
	var thu = ctx.env && ctx.env.THU === "1";
	if (!thu && exp - t.exp > 3000 + 9000 * phut) {
		t.nghi = (t.nghi || 0) + 1;
		logger.warn("nghi gian lan: %s len %d kinh nghiem trong %s phut", ctx.userId, exp - t.exp, phut.toFixed(1));
	}
	t.exp = exp;
	t.luc = gio;
	t.cap = cap;
	t.suc = Math.floor(so(d.suc, 0, 2000));
	t.nv = NV.indexOf(s.nv) >= 0 ? s.nv : "khoi";
	t.cuoi = THU.indexOf(s.cuoi) >= 0 ? s.cuoi : "";
	t.stage = Math.floor(so(s.stage, 0, 200));
	t.wear = {};
	["vu", "ao", "bua", "nhan", "nhan2"].forEach(function (o) { t.wear[o] = maDo(s.wear[o]); });
	var moi = [];
	Object.keys(THAN_THOAI).forEach(function (id) {
		if (t.khoe.indexOf(id) < 0 && Object.keys(s.items).some(function (k) { return k.split(/[^a-z0-9]/)[0] === id && s.items[k] > 0; })) {
			t.khoe.push(id);
			moi.push(id);
		}
	});
	var ban;
	try {
		ban = nk.storageWrite([
			{ collection: "nv", key: "luu", userId: ctx.userId, value: { ma: d.ma, luu: s }, version: d.ban || "*", permissionRead: 0, permissionWrite: 0 }])[0].version;
	} catch (e) {
		loi("LECH_BAN", 10);
	}
	nk.storageWrite([{ collection: "nv", key: "the", userId: ctx.userId, value: t, permissionRead: 0, permissionWrite: 0 }]);
	if (moi.length && cap >= 20 && !t.nghi) bao(nk, tenCua(nk, ctx.userId) + " vừa có món Thần Thoại " + THAN_THOAI[moi[0]] + "!", "do");
	return JSON.stringify({ ban: ban });
}
function rpcXem(ctx, logger, nk, payload) {      // the nhan vat, ai cung xem duoc
	canNguoi(ctx);
	var id = String(doc(payload).id || "");
	if (!/^[0-9a-f-]{36}$/.test(id)) loi("Không thấy người này.", 5);
	var u = nk.usersGetId([id])[0];
	if (!u) loi("Không thấy người này.", 5);
	var x = docKho(nk, id, "the"), t = x ? x.value : {};
	return JSON.stringify({ id: id, ten: u.displayName || u.username, online: !!u.online, cap: t.cap || 1, suc: t.suc || 0, nv: t.nv || "khoi", cuoi: t.cuoi || "", wear: t.wear || {}, stage: t.stage || 0 });
}

// ---------- ban be, tro chuyen ----------
function truocKetBan(ctx, logger, nk, data) {
	gioi(nk, "ban:" + ctx.userId, 1.5, "Từ từ thôi, mời từng người một.");
	if ((data.ids || []).length + (data.usernames || []).length !== 1) loi("Mỗi lần mời một người.");
	if (data.usernames && data.usernames.length) {
		data.usernames = [gop(String(data.usernames[0]))];
		if (!data.usernames[0]) loi("Không thấy người này.", 5);
	}
	return data;
}
function truocVaoKenh(ctx, logger, nk, env) {
	var j = env.channelJoin, loai = Number(j.type);
	if (loai === 1) {
		if (j.target !== "the_gioi") loi("Không có kênh này.", 5);
	} else if (loai !== 2) loi("Kênh này chưa mở.", 7);
	else {      // moi lan mo kenh rieng la nguoi kia nhan mot thong bao: chan mo don dap
		var kr = "rieng:" + ctx.userId, n = nk.localcacheGet(kr, 0);
		if (n >= 20) loi("Mở nhiều cuộc nhắn riêng quá, chờ vài phút.", 8);
		nk.localcachePut(kr, n + 1, 300);
	}
	j.persistence = true;
	j.hidden = true;
	env.channelJoin = j;
	return env;
}
function camNoi(nk, uid) {      // dang bi cam noi toi luc nao
	var t = nk.localcacheGet("mom:" + uid, -1);
	if (t < 0) {
		var x = nk.storageRead([{ collection: "phat", key: "mom", userId: uid }]);
		t = x.length ? x[0].value.toi : 0;
		nk.localcachePut("mom:" + uid, t, 60);
	}
	return t;
}
function duyet(nk, uid, kenh, chu) {      // tra ve cau da loc, hoac bao loi
	var toi = camNoi(nk, uid), gio = Date.now();
	if (toi > gio) loi("Đang bị cấm nói thêm " + Math.ceil((toi - gio) / 60000) + " phút.", 7);
	var t = loc(chu);
	if (!t) loi("Chưa viết gì.");
	gioi(nk, "noi:" + kenh + ":" + uid, kenh === "tg" ? CHAT.tg : CHAT.khac, kenh === "tg" ? "Kênh thế giới: mỗi " + CHAT.tg + " giây một câu." : "Nói chậm lại một chút.");
	var cu = nk.localcacheGet("cau:" + uid, "");
	if (cu === kenh + t && t.length > 3) loi("Vừa nói câu này rồi.", 8);
	nk.localcachePut("cau:" + uid, kenh + t, 20);
	return t;
}
function truocNoi(ctx, logger, nk, env) {
	var m = env.channelMessageSend, d, tg = String(m.channelId).charAt(0) === "2";
	try { d = JSON.parse(m.content); } catch (e) { loi("Gói tin hỏng."); }
	m.content = JSON.stringify({ t: duyet(nk, ctx.userId, tg ? "tg" : "rieng", (d || {}).t || ""), n: tenCua(nk, ctx.userId) });
	return env;
}
function rpcBaoXau(ctx, logger, nk, payload) {
	canNguoi(ctx);
	gioi(nk, "xau:" + ctx.userId, 20, "Vừa báo xong, chờ một chút rồi báo tiếp.");
	var d = doc(payload), id = String(d.id || "");
	if (!/^[0-9a-f-]{36}$/.test(id) || id === ctx.userId || !nk.usersGetId([id]).length) loi("Không thấy người này.", 5);
	var vi = ["tuc", "lua", "gianlan", "khac"].indexOf(d.vi) >= 0 ? d.vi : "khac";
	nk.storageWrite([{ collection: "bao_xau", key: Date.now() + "_" + ctx.userId.substr(0, 8), userId: CHUNG, permissionRead: 0, permissionWrite: 0,
		value: { bi: id, ten_bi: tenCua(nk, id), boi: ctx.userId, ten_boi: tenCua(nk, ctx.userId), vi: vi, cau: String(d.cau || "").substr(0, 200), luc: Date.now() } }]);
	return "{}";
}

// ---------- thong bao ----------
function bao(nk, chu, loai) {
	nk.notificationSendAll(chu, { t: chu, loai: loai }, 101, false);
}
function loiChao(nk) {
	var x = nk.storageRead([{ collection: "may_chu", key: "loi_chao", userId: CHUNG }]);
	return x.length ? x[0].value.t : "";
}
// chi goi duoc bang khoa quan tri (khong phai nguoi choi): xem quan_tri.sh
function rpcQuanTri(ctx, logger, nk, payload) {
	if (ctx.userId) loi("Không có quyền.", 7);
	var d = doc(payload), u = null;
	if (d.ten) {
		u = nk.usersGetUsername([gop(String(d.ten))])[0];
		if (!u) loi("Không có nhân vật tên " + d.ten, 5);
	}
	switch (d.lam) {
		case "thong_bao":
			if (!d.chu) loi("Thiếu lời.");
			bao(nk, String(d.chu).substr(0, 200), "chu");
			return "{}";
		case "loi_chao":
			nk.storageWrite([{ collection: "may_chu", key: "loi_chao", userId: CHUNG, value: { t: String(d.chu || "").substr(0, 200) }, permissionRead: 0, permissionWrite: 0 }]);
			return "{}";
		case "cam_noi":
			if (!u) loi("Thiếu tên.");
			var toi = Date.now() + so(d.phut, 0, 525600) * 60000;
			nk.storageWrite([{ collection: "phat", key: "mom", userId: u.userId, value: { toi: toi }, permissionRead: 0, permissionWrite: 0 }]);
			nk.localcachePut("mom:" + u.userId, toi, 60);
			return JSON.stringify({ ten: u.displayName, phut: d.phut || 0 });
		case "khoa": case "mo_khoa":
			if (!u) loi("Thiếu tên.");
			if (d.lam === "khoa") {
				nk.usersBanId([u.userId]);
				nk.sessionLogout(u.userId);
			} else nk.usersUnbanId([u.userId]);
			return JSON.stringify({ ten: u.displayName, lam: d.lam });
		case "bao_xau":
			var ds = [], tro = "";      // doc het moi trang, moi nhat len dau
			do {
				var tr = nk.storageList(CHUNG, "bao_xau", 100, tro);
				(tr.objects || []).forEach(function (o) { ds.push(o.value); });
				tro = tr.cursor || "";
			} while (tro && ds.length < 5000);
			ds.sort(function (a, b) { return b.luc - a.luc; });
			return JSON.stringify(ds.slice(0, 500));
		case "gio_thu":      // chi may chu thu: goi boss the gioi ngay
			if (!(ctx.env && ctx.env.THU === "1")) loi("Chỉ máy chủ thử mới có việc này.", 7);
			nk.localcachePut("tgthu", 1, 60);
			return "{}";
		case "ht_thu":      // chi may chu thu: dat san cap, xu, do de thu Vung Du
			if (!(ctx.env && ctx.env.THU === "1")) loi("Chỉ máy chủ thử mới có việc này.", 7);
			if (!u) loi("Thiếu tên.");
			var hx = docHt(nk, u.userId);
			if (d.cap) hx.v.exp = tongExp(d.cap);
			if (d.xu) hx.v.xu = d.xu;
			(d.do || []).forEach(function (id) { hx.v.kho.push(vdMon(null, id)); });
			ghiHt(nk, u.userId, hx.v, hx.ban);
			return "{}";
		case "tinh_hinh":
			return JSON.stringify({ pho: nk.matchList(50, true, null, 0, KENH_NGUOI, "").map(function (m) { return { kenh: JSON.parse(m.label).kenh, nguoi: m.size }; }) });
	}
	loi("Không biết việc " + d.lam);
}

// ---------- pho chung ----------
// May khach gui: 1 [x, y, huong, di]   5 {cuoi}   3 {t}
// May chu gui:   10 {toi, ds}  11 {nguoi vao}  12 [so nguoi ra]  13 [[so, x, y, huong, di], ...]  14 {so, id, n, t}  15 {so, cuoi}  16 loi cho rieng mot nguoi
function rpcPho(ctx, logger, nk, payload) {
	canNguoi(ctx);
	gioi(nk, "pho:" + ctx.userId, 0.7, "Chờ một nhịp.");
	// matchList cham mot nhip (kenh vua mo chua hien ra), nen nho ma tung kenh rieng va hoi thang tung kenh
	for (var k = 1; k <= 200; k++) {
		var id = nk.localcacheGet("kenh:" + k, ""), m = null;
		if (id) try { m = nk.matchGet(id); } catch (e) { m = null; }
		if (!m) {
			id = nk.matchCreate("pho", { kenh: k });
			var kia = nk.localcacheGet("kenh:" + k, ""), mk = null;      // hai nguoi cung mo mot luc: theo nguoi mo truoc
			if (kia) try { mk = nk.matchGet(kia); } catch (e) { mk = null; }
			if (mk) id = kia; else nk.localcachePut("kenh:" + k, id, 0);
			return JSON.stringify({ id: id, kenh: k });
		}
		if (m.size < KENH_NGUOI) return JSON.stringify({ id: id, kenh: k });
	}
	loi("Phố đông quá, lát nữa ghé lại.", 8);
}
function phoMo(ctx, logger, nk, params) {
	return { state: { ng: {}, tiep: 1, trong: 0, kenh: params.kenh || 1 }, tickRate: NHIP, label: JSON.stringify({ kenh: params.kenh || 1 }) };
}
function phoXin(ctx, logger, nk, dp, tick, state, presence, meta) {
	return { state: state, accept: Object.keys(state.ng).length < KENH_NGUOI, rejectMessage: "Kênh đầy." };
}
function phoThe(a) {
	return { so: a.so, id: a.id, ten: a.ten, cap: a.cap, nv: a.nv, cuoi: a.cuoi, x: a.x, y: a.y, h: a.h, di: a.di };
}
function phoVao(ctx, logger, nk, dp, tick, state, presences) {
	presences.forEach(function (p) {
		var x = docKho(nk, p.userId, "the"), t = x ? x.value : {};
		var a = { so: state.tiep++, p: p, id: p.userId, ten: tenCua(nk, p.userId), cap: t.cap || 1, nv: t.nv || "khoi", cuoi: t.cuoi || "", x: PHO.w / 2, y: PHO.h / 2, h: 0, di: 0, luc: 0, doi: false };
		state.ng[p.sessionId] = a;
		var ds = [], khac = [];
		for (var k in state.ng) if (k !== p.sessionId) {
			ds.push(phoThe(state.ng[k]));
			khac.push(state.ng[k].p);
		}
		dp.broadcastMessage(10, JSON.stringify({ toi: a.so, kenh: state.kenh, ds: ds }), [p], null, true);
		if (khac.length) dp.broadcastMessage(11, JSON.stringify(phoThe(a)), khac, null, true);
	});
	return { state: state };
}
function phoRa(ctx, logger, nk, dp, tick, state, presences) {
	var ra = [];
	presences.forEach(function (p) {
		if (state.ng[p.sessionId]) {
			ra.push(state.ng[p.sessionId].so);
			delete state.ng[p.sessionId];
		}
	});
	if (ra.length) dp.broadcastMessage(12, JSON.stringify(ra), null, null, true);
	return { state: state };
}
function phoNhip(ctx, logger, nk, dp, tick, state, messages) {
	if (tick % NHIP === 0) vdGioBao(nk, Date.now());
	var gio = Date.now(), con = false;
	messages.forEach(function (m) {
		var a = state.ng[m.sender.sessionId], d;
		if (!a || !m.data || m.data.byteLength > 1200) return;
		try { d = JSON.parse(nk.binaryToString(m.data)); } catch (e) { return; }
		if (m.opCode === 1 && Array.isArray(d)) {
			var x = so(d[0], 0, PHO.w), y = so(d[1], 0, PHO.h);
			if (a.luc > 0) {      // chay nhanh hon suc nguoi thi chi cho di toi muc cho phep
				var xa = Math.sqrt((x - a.x) * (x - a.x) + (y - a.y) * (y - a.y)), duoc = TOC_MAX * Math.min(2, (gio - a.luc) / 1000) + 24;
				if (xa > duoc) {
					x = a.x + (x - a.x) * duoc / xa;
					y = a.y + (y - a.y) * duoc / xa;
				}
			}
			x = Math.round(x);
			y = Math.round(y);
			var h = Math.floor(so(d[2], 0, 3)), di = d[3] ? 1 : 0;
			if (x !== a.x || y !== a.y || h !== a.h || di !== a.di) a.doi = true;      // dung yen thi moi giay van nhac, nhung khong phat lai cho ca pho
			a.x = x;
			a.y = y;
			a.h = h;
			a.di = di;
			a.luc = gio;
		} else if (m.opCode === 3 && d) {
			try {
				var t = duyet(nk, a.id, "khu", d.t || "");
				dp.broadcastMessage(14, JSON.stringify({ so: a.so, id: a.id, n: a.ten, t: t }), null, null, true);
			} catch (e) {
				dp.broadcastMessage(16, JSON.stringify({ t: e.message || String(e) }), [a.p], null, true);
			}
		} else if (m.opCode === 5 && d && THU.indexOf(d.cuoi) >= 0 && d.cuoi !== a.cuoi) {
			a.cuoi = d.cuoi;
			dp.broadcastMessage(15, JSON.stringify({ so: a.so, cuoi: a.cuoi }), null, null, true);
		}
	});
	var ds = [];
	for (var k in state.ng) {
		var b = state.ng[k];
		con = true;
		if (b.doi) {
			ds.push([b.so, b.x, b.y, b.h, b.di]);
			b.doi = false;
		}
	}
	if (ds.length) dp.broadcastMessage(13, JSON.stringify(ds), null, null, false);
	state.trong = con ? 0 : state.trong + 1;
	return state.trong > NHIP * 300 ? null : { state: state };      // vang nam phut thi dong kenh
}
function phoDong(ctx, logger, nk, dp, tick, state, giay) {
	return { state: state };
}
function phoTin(ctx, logger, nk, dp, tick, state, data) {
	return { state: state, data: "" };
}

// ================= VUNG DU: tranh doat nhieu nguoi, moi thu do may chu tinh =================
// Map thuong: khong ai danh duoc ai, chet khong mat gi. Danh nhau (pk) CHI o map farm dac biet va map boss.
// Hoc tu Hero's Land: cho du thi do ngon, chet thi mat cap va roi do; ra duoc cong thi do moi thanh cua minh.
// Khac: khong ban suc manh; nguoi non duoc che cho; moi nguoi giu chac duoc mot mon (khe hon).
// Hanh trang online ("ht") tach khoi ban luu cot truyen, may nguoi choi khong ghi vao duoc.
// cap: cap quai; tu: cap duoc vao; mat: phan cap mat khi chet; roi: so mon dang mac bi roi; tui: roi ca tui nhat duoc;
// n: so quai; rd: ti le quai roi do; ti: % do cap 1..4; boss: cap do boss roi; tt: % boss roi Than Thoai
var VD = [
	{ id: "dong", ten: "Đồng Hạn", loai: "thuong", cap: 1, tu: 1, pk: false, mat: 0, roi: 0, tui: false, n: 26, rd: 0.12, ti: [75, 24, 1, 0], xu: 4 },
	{ id: "lang", ten: "Làng Gióng", loai: "thuong", cap: 9, tu: 8, pk: false, mat: 0, roi: 0, tui: false, n: 26, rd: 0.12, ti: [50, 43, 7, 0], xu: 8 },
	{ id: "muong", ten: "Bản Mường", loai: "thuong", cap: 18, tu: 16, pk: false, mat: 0, roi: 0, tui: false, n: 26, rd: 0.12, ti: [30, 52, 17, 1], xu: 12 },
	{ id: "vuondao", ten: "Vườn Đào", loai: "thuong", cap: 30, tu: 26, pk: false, mat: 0, roi: 0, tui: false, n: 26, rd: 0.12, ti: [15, 50, 32, 3], xu: 17 },
	{ id: "trangvuong", ten: "Trang Họ Vương", loai: "farm", cap: 17, tu: 12, pk: true, mat: 0.1, roi: 1, tui: true, n: 36, rd: 0.24, ti: [15, 47, 33, 5], xu: 22 },
	{ id: "nuilao", ten: "Núi Lao", loai: "boss", cap: 16, tu: 14, pk: true, mat: 0.15, roi: 1, tui: true, n: 18, rd: 0.12, ti: [25, 50, 23, 2], hang: ["mada", "babi", "hotinh"], boss: [3, 4], tt: 2, xu: 14 },
	{ id: "batchu", ten: "Núi Bất Chu", loai: "boss", cap: 32, tu: 26, pk: true, mat: 0.25, roi: 2, tui: true, n: 18, rd: 0.14, ti: [10, 40, 42, 8], hang: ["ngutinh", "moctinh", "quybien"], tg: "phamnhan", boss: [4, 4], tt: 8, xu: 24 }
];
var VDN = 10;                  // nhip moi giay
var VD_NGUOI = 20;             // moi kenh
var VD_TUI = 16;               // tui mang theo
var VD_KHO = 80;               // kho o pho
var VD_LANH = 96;              // vong yen quanh cong
var VD_O = ["vu", "ao", "bua", "nhan", "nhan2"];
var VD_DAP = [100, 100, 100, 90, 75, 60, 45, 35, 25, 18];
// Boss ba bac (hoc cach Hero's Land: moi goc mot hang rieng, boss lon theo gio, ruong chia theo cong; them Gui Bau cua minh):
//   b 1 dau dan: map thuong va map farm, ai gop cong cung co phan rieng, khong tranh nhau
//   b 2 chua hang: map boss, moi hang mot con mot tinh; nua do chia theo cong, nua roi xuong dat de tranh, kem mot Gui Bau
//   b 3 boss the gioi: dung gio :00 va :30, bao truoc 5 phut cho ca may chu, chi o kenh 1, hai hinh
// Gui Bau: ai nhat thi ca map thay, chay cham lai; phai ganh ve toi cong moi mo duoc, nga xuong la roi lai.
var VD_BOSS = [0, 75, 150, 0];      // giay tu luc ha toi luc ra lai
var VD_BMAU = [1, 14, 60, 420], VD_BDON = [1, 1.3, 2.1, 2.6], VD_BEXP = [1, 10, 40, 150], VD_BXU = [1, 8, 30, 120];
var VD_CHIEU = { mada: ["mua"], babi: ["goi"], hotinh: ["lao"], ngutinh: ["lao", "mua"], moctinh: ["mua", "goi"], quybien: ["lao", "goi"], phamnhan: ["lao", "mua", "goi"] };
var VD_GIO = 1800000;               // boss the gioi: nua tieng mot lan
function vdGioBao(nk, gio) {        // goi moi giay tu bat ky tran nao dang chay; ca may chu chi bao mot lan
	var k = Math.floor(gio / VD_GIO) + 1, con = k * VD_GIO - gio;
	if (con < 300000 && con > 240000 && !nk.localcacheGet("tgbao:" + k, 0)) {
		nk.localcachePut("tgbao:" + k, 1, 3600);
		bao(nk, "Năm phút nữa Phạm Nhan hiện ra ở Núi Bất Chu, kênh 1!", "do");
	}
}

function tongExp(c) {
	var t = 0;
	for (var i = 1; i < c; i++) t += Math.floor((8 + 3 * i) * (6 + 0.55 * i) + 0.5);
	return t;
}
function vdBang(nk) { return JSON.parse(nk.fileRead("vung_du.json")); }
function vdMon(state, id, d) { return { u: Math.random().toString(36).substr(2, 9), id: id, d: d || 0 }; }
function htMoi() { return { xu: 0, exp: 0, mac: { vu: { u: "dau1", id: "riu1", d: 0 }, ao: { u: "dau2", id: "ao1", d: 0 }, bua: null, nhan: null, nhan2: null }, kho: [], khoa: "", ha: 0, chet: 0, boss: 0, tran: "" }; }
function docHt(nk, uid) {
	var x = docKho(nk, uid, "ht");
	return x ? { v: JSON.parse(JSON.stringify(x.value)), ban: x.version } : { v: htMoi(), ban: "*" };
}
function ghiHt(nk, uid, v, ban) {
	var moi = nk.storageWrite([{ collection: "nv", key: "ht", userId: uid, value: v, version: ban || "", permissionRead: 0, permissionWrite: 0 }])[0].version;
	xepHang(nk, uid, v);
	return moi;
}
// ---------- bang xep hang: luc chien, cap do, the luc; lay tu hanh trang may chu giu ----------
function lucChien(c) { return Math.round(10 * Math.sqrt(c.don * (1 + c.chi * 0.5) * (1 + (1 - c.hoi) * 0.3) * c.max / (1 - c.giam))); }
function xepHang(nk, uid, v) {
	var c = chiSo(vdDo(nk), v), l = lucChien(c), dau = l + "/" + v.exp;
	if (nk.localcacheGet("xh:" + uid, "") === dau) return;      // khong doi thi khoi ghi
	var ten = tenCua(nk, uid);
	nk.leaderboardRecordWrite("luc", uid, ten, l, c.cap);
	nk.leaderboardRecordWrite("cap", uid, ten, c.cap, v.exp);
	nk.localcachePut("xh:" + uid, dau, 3600);
	var g = tlCua(nk, uid);
	if (g) tlTinh(nk, g);
}
var vdDo = (function () { var x = null; return function (nk) { return x || (x = vdBang(nk).do); }; })();
// ---------- the luc: toi da 30 nguoi ----------
var TL = { nguoi: 30, cap: 10, xu: 2000 };
function tlCua(nk, uid) {
	var ds = (nk.userGroupsList(uid, 5, null, "").userGroups || []).filter(function (x) { return x.state <= 2; });
	return ds.length ? { id: ds[0].group.id, ten: ds[0].group.name, chu: ds[0].state === 0, bac: ds[0].state } : null;
}
function tlNguoi(nk, id) { return (nk.groupUsersList(id, 100, null, "").groupUsers || []).filter(function (x) { return x.state <= 2; }); }
function tlTinh(nk, g) {       // diem the luc = tong luc chien cua moi nguoi
	var ids = tlNguoi(nk, g.id).map(function (x) { return x.user.userId; }), t = 0;
	if (ids.length) (nk.leaderboardRecordsList("luc", ids, 1).ownerRecords || []).forEach(function (r) { t += r.score; });
	nk.leaderboardRecordWrite("the_luc", g.id, g.ten, t, ids.length);
	return t;
}
function rpcTl(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var d = doc(payload), u = ctx.userId, g = tlCua(nk, u);
	if (d.lam) {
		gioi(nk, "tl:" + u, 0.8, "Chậm lại một chút.");
		if (dangTran(nk, docHt(nk, u).v)) loi("Đang ở Vùng Dữ, về phố rồi hẵng đổi thế lực.", 9);
	}
	switch (d.lam) {
		case undefined: break;
		case "tao":
			if (g) loi("Đang ở trong một thế lực rồi.");
			var ten = String(d.ten || "").replace(/\s+/g, " ").trim(), x = docHt(nk, u);
			if (!new RegExp("^[" + CHU_VIET + " ]{2,16}$").test(ten) || gop(ten).length < 2) loi("Tên thế lực dài 2 đến 16 chữ, chỉ gồm chữ và số.");
			if (coTuc(ten) || /^(admin|quantri|banquantri|gm|hethong|maychu|guitroi)/.test(gop(ten))) loi("Tên này không dùng được.");
			if (capTu(x.v.exp) < TL.cap) loi("Cần cấp " + TL.cap + " mới lập được thế lực.", 9);
			if (x.v.xu < TL.xu) loi("Cần " + TL.xu + " xu để lập thế lực.", 9);
			x.v.xu -= TL.xu;
			var ban;
			try { ban = ghiHt(nk, u, x.v, x.ban); } catch (e) { loi("Vừa có thay đổi khác, thử lại nhé.", 10); }
			try { nk.groupCreate(u, ten, u, "vi", "", "", true, {}, TL.nguoi); } catch (e) {
				x.v.xu += TL.xu;       // ten trung: tra lai xu
				ghiHt(nk, u, x.v, ban);
				loi("Tên thế lực này đã có, chọn tên khác nhé.", 6);
			}
			tlTinh(nk, tlCua(nk, u));
			break;
		case "vao":
			if (g) loi("Đang ở trong một thế lực rồi.");
			if (!/^[0-9a-f-]{36}$/.test(String(d.id))) loi("Không thấy thế lực này.", 5);
			var gs = nk.groupsGetId([d.id]);
			if (!gs.length) loi("Không thấy thế lực này.", 5);
			if (gs[0].edgeCount >= TL.nguoi) loi("Thế lực này đủ người rồi.", 9);
			try { nk.groupUserJoin(d.id, u, tenCua(nk, u)); } catch (e) { loi("Không vào được thế lực này.", 9); }
			g = tlCua(nk, u);
			if (g) tlTinh(nk, g);
			break;
		case "roi":
			if (!g) loi("Chưa ở thế lực nào.");
			var con = tlNguoi(nk, g.id).filter(function (x) { return x.user.userId !== u; });
			if (!con.length) {
				nk.leaderboardRecordDelete("the_luc", g.id);
				nk.groupDelete(g.id);
				break;
			}
			if (g.chu) tlTrao(nk, g.id, con[0].user.userId, con[0].state);      // chu di thi nguoi ke tiep len thay
			nk.groupUserLeave(g.id, u, tenCua(nk, u));
			tlTinh(nk, g);
			break;
		case "duoi": case "trao":
			if (!g || !g.chu) loi("Chỉ chủ thế lực làm được việc này.", 7);
			var ai = tlNguoi(nk, g.id).filter(function (x) { return x.user.userId === d.id && x.user.userId !== u; })[0];
			if (!ai) loi("Người này không ở trong thế lực.", 5);
			if (d.lam === "duoi") {
				nk.groupUsersKick(g.id, [d.id]);
				tlTinh(nk, g);
			} else {
				tlTrao(nk, g.id, d.id, ai.state);
				nk.groupUsersDemote(g.id, [u]);
				nk.groupUsersDemote(g.id, [u]);
			}
			break;
		default: loi("Không biết việc này.");
	}
	g = tlCua(nk, u);
	var ra = { toi: u, cap: TL.cap, xu: TL.xu, da: TL.nguoi, tl: null };
	if (g) {
		var ng = tlNguoi(nk, g.id), diem = {};
		(nk.leaderboardRecordsList("luc", ng.map(function (x) { return x.user.userId; }), 1).ownerRecords || []).forEach(function (r) { diem[r.ownerId] = [r.score, r.subscore]; });
		ra.tl = { id: g.id, ten: g.ten, chu: g.chu, ds: ng.map(function (x) {
			var s = diem[x.user.userId] || [0, 1];
			return { id: x.user.userId, ten: x.user.displayName || x.user.username, chu: x.state === 0, luc: s[0], cap: s[1], on: !!x.user.online };
		}).sort(function (a, b) { return b.luc - a.luc; }) };
	}
	return JSON.stringify(ra);
}
function tlTrao(nk, id, ai, bac) {
	for (; bac > 0; bac--) nk.groupUsersPromote(id, [ai]);
}
function rpcXh(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var b = String(doc(payload).bang), g = null, chu = ctx.userId;
	if (["luc", "cap", "the_luc"].indexOf(b) < 0) loi("Không có bảng này.", 5);
	if (b === "the_luc") { g = tlCua(nk, chu); chu = g ? g.id : ""; }
	var r = nk.leaderboardRecordsList(b, chu ? [chu] : [], 50), gon = function (x) { return { h: x.rank, id: x.ownerId, ten: x.username, d: x.score, p: b === "cap" ? 0 : x.subscore }; };
	var m = chu ? (r.ownerRecords || [])[0] : null;
	return JSON.stringify({ ds: (r.records || []).map(gon), toi: m ? gon(m) : null });
}
function dangTran(nk, v) {     // con trong tran thi khong duoc dong vao hanh trang tu ben ngoai
	if (!v.tran) return false;
	try { return !!nk.matchGet(v.tran); } catch (e) { return false; }
}
function chiSo(bang, v) {      // chi so danh nhau tu cap va do dang mac
	var c = capTu(v.exp), s = { cong: 0, mau: 0, do: 0, toc: 0, chi: 5, hoi: 0, khi: 0 };
	VD_O.forEach(function (o) {
		var m = v.mac[o];
		if (!m || !bang[m.id]) return;
		for (var k in bang[m.id].so) if (k in s) s[k] += bang[m.id].so[k] * (1 + 0.04 * m.d);
	});
	return { cap: c, max: Math.round(120 + 7 * c + s.mau), don: (12 + 1.1 * c) * (1 + s.cong / 100), giam: Math.min(0.6, s.do / 100), toc: Math.min(1.35, 1 + s.toc / 100), chi: Math.min(0.6, s.chi / 100), hoi: Math.max(0.6, 1 - s.hoi / 100) };
}
// ---------- o pho: xem, mac, ban, dap, luyen, khoa ----------
function giaBan(m, bang) { return [0, 6, 20, 80, 350, 2000][bang[m.id].cap] * (1 + m.d); }
function giaDap(m, bang) { return 30 * bang[m.id].cap * bang[m.id].cap * (m.d + 1); }
function rpcHt(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var d = doc(payload), x = docHt(nk, ctx.userId), v = x.v, bang = vdBang(nk).do, kq = "";
	if (d.lam) {
		gioi(nk, "ht:" + ctx.userId, 0.12, "Chậm lại một chút.");
		if (dangTran(nk, v)) loi("Đang ở Vùng Dữ, về phố rồi hẵng sửa đồ.", 9);
		v.tran = "";
		var i = v.kho.map(function (m) { return m.u; }).indexOf(String(d.u)), m = i >= 0 ? v.kho[i] : null, o = "";
		VD_O.forEach(function (k) { if (v.mac[k] && v.mac[k].u === String(d.u)) o = k; });
		var mon = m || (o ? v.mac[o] : null);
		if (d.lam !== "luyen" && !mon) loi("Không thấy món này.", 5);
		switch (d.lam) {
			case "mac":
				if (!m) loi("Món này đang mặc rồi.");
				var cho = bang[m.id].o;
				if (cho === "nhan" && v.mac.nhan && !v.mac.nhan2) cho = "nhan2";
				v.kho.splice(i, 1);
				if (v.mac[cho]) v.kho.push(v.mac[cho]);
				v.mac[cho] = m;
				break;
			case "thao":
				if (!o) loi("Món này không mặc trên người.");
				if (v.kho.length >= VD_KHO) loi("Kho đầy rồi.");
				v.kho.push(v.mac[o]);
				v.mac[o] = null;
				break;
			case "ban":
				if (!m) loi("Tháo ra rồi hẵng bán.");
				v.kho.splice(i, 1);
				v.xu += giaBan(m, bang);
				if (v.khoa === m.u) v.khoa = "";
				break;
			case "khoa":
				v.khoa = v.khoa === mon.u ? "" : mon.u;
				break;
			case "dap":
				if (mon.d >= 10) loi("Đã tới +10.");
				var g = giaDap(mon, bang);
				if (v.xu < g) loi("Cần " + g + " xu.");
				v.xu -= g;
				if (Math.random() * 100 < VD_DAP[mon.d]) { mon.d++; kq = "len"; }
				else { if (mon.d >= 5) mon.d--; kq = "hut"; }
				break;
			case "luyen":      // nam mon cung cap thanh mot mon cap tren
				var us = Array.isArray(d.us) ? d.us.map(String) : [], lay = v.kho.filter(function (y) { return us.indexOf(y.u) >= 0; });
				if (lay.length !== 5 || lay.some(function (y) { return bang[y.id].cap !== bang[lay[0].id].cap || y.u === v.khoa; })) loi("Chọn năm món cùng cấp trong kho.");
				var c = bang[lay[0].id].cap;
				if (c >= 4) loi("Đồ Thần không luyện lên được nữa.");
				v.kho = v.kho.filter(function (y) { return us.indexOf(y.u) < 0; });
				kq = vdGieo(bang, c + 1);
				v.kho.push(vdMon(null, kq));
				break;
			default: loi("Không biết việc này.");
		}
		try { ghiHt(nk, ctx.userId, v, x.ban); } catch (e) { loi("Vừa có thay đổi khác, thử lại nhé.", 10); }
	}
	var cs = chiSo(bang, v);
	return JSON.stringify({ kq: kq, xu: v.xu, exp: v.exp, cap: cs.cap, cs: cs, mac: v.mac, kho: v.kho, khoa: v.khoa, luc: lucChien(cs), ha: v.ha, chet: v.chet, boss: v.boss, trong: dangTran(nk, v),
		vung: VD.map(function (z) { return { id: z.id, ten: z.ten, tu: z.tu, loai: z.loai, pk: z.pk, mat: z.mat, roi: z.roi, tui: z.tui, hang: z.hang || [], tg: z.tg ? Math.ceil((VD_GIO - Date.now() % VD_GIO) / 1000) : 0 }; }) });
}
function vdGieo(bang, cap) {
	var ds = Object.keys(bang).filter(function (k) { return bang[k].cap === cap; });
	return ds[Math.floor(Math.random() * ds.length)];
}
// ---------- tim kenh ----------
function rpcVd(ctx, logger, nk, payload) {
	canNguoi(ctx);
	gioi(nk, "vd:" + ctx.userId, 0.7, "Chờ một nhịp.");
	var z = Number(doc(payload).z), V = VD[z];
	if (!V || Math.floor(z) !== z) loi("Không có vùng này.");
	var x = docHt(nk, ctx.userId);
	if (dangTran(nk, x.v)) return JSON.stringify({ id: x.v.tran });      // vua rot mang: quay lai dung tran cu
	if (capTu(x.v.exp) < V.tu) loi("Cần cấp " + V.tu + " mới vào được " + V.ten + ".", 9);
	for (var k = 1; k <= 100; k++) {
		var kh = "vd:" + z + ":" + k, id = nk.localcacheGet(kh, ""), m = null;
		if (id) try { m = nk.matchGet(id); } catch (e) { m = null; }
		if (!m) {
			id = nk.matchCreate("vung_du", { z: z, kenh: k });
			nk.localcachePut(kh, id, 0);
			return JSON.stringify({ id: id });
		}
		if (m.size < VD_NGUOI) return JSON.stringify({ id: id });
	}
	loi("Vùng này đông quá, lát nữa quay lại.", 8);
}
// ---------- tran ----------
// Khach gui: 1 [x,y,huong,di]  2 {a: danh|chieu|ne|an, g: goc}  7 {} xin ve (dung yen trong vong yen 3 giay)
// May chu gui: 20 vao  21 nguoi moi  22 [so ra]  23 {p,q} vi tri  24 [su kien]  25 minh  26 ket thuc  27 {t} loi nhan
// Nakama xuat `state` ra kieu cua Go sau moi nhip (mang bi chep, them vao la mat). Moi tran co may JS rieng, nen tran tu giu trang thai o day.
var VDG = (function () {
	var o = {};
	return { lay: function (c) { return o[c.matchId]; }, dat: function (c, s) { o[c.matchId] = s; }, bo: function (c) { delete o[c.matchId]; } };
})();
function vdMo(ctx, logger, nk, params) {
	var b = vdBang(nk), z = Number(params.z) || 0, V = VD[z], v = b.vung[V.id];
	var s = { z: z, V: V, b: v, quaiB: b.quai, do: b.do, ng: {}, q: {}, dat: {}, tiep: 1, trong: 0, t: 0, ev: [], vg: [], tgq: 0, kenh: params.kenh || 1 };
	for (var i = 0; i < V.n; i++) vdQuai(s, 0);
	vdHang(s);
	VDG.dat(ctx, s);
	return { state: { z: z }, tickRate: VDN, label: JSON.stringify({ vd: z, kenh: params.kenh || 1 }) };
}
function vdDac(s, x, y) {      // giong main.gd:blocked
	var g = s.b.dac, r = g[Math.floor((y + 7) / 8)];
	return !r || x < 0 || y < 0 || x >= s.b.w || r.charAt(Math.floor(x / 8)) === "1";
}
function vdXa(a, b) { return Math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)); }
function vdLanh(s, a) { var dx = a.x - s.b.dau[0], dy = a.y - s.b.dau[1]; return dx * dx + dy * dy < VD_LANH * VD_LANH; }
function vdDi(s, a, x, y) {    // di tung doan ngan, vuong tuong thi truot
	var dx = x - a.x, dy = y - a.y, n = Math.max(1, Math.ceil(Math.sqrt(dx * dx + dy * dy) / 6)), di = false;
	for (var i = 0; i < n; i++) {
		if (!vdDac(s, a.x + dx / n, a.y + dy / n)) { a.x += dx / n; a.y += dy / n; di = true; }
		else if (!vdDac(s, a.x + dx / n, a.y)) { a.x += dx / n; di = Math.abs(dx) > 0.1; }
		else if (!vdDac(s, a.x, a.y + dy / n)) { a.y += dy / n; di = Math.abs(dy) > 0.1; }
		else break;
	}
	return di;
}
function vdTrong(s, xa) {      // cho trong, cach cong it nhat xa
	for (var i = 0; i < 300; i++) {
		var p = { x: 40 + Math.random() * (s.b.w - 80), y: 60 + Math.random() * (s.b.h - 100) };
		if (!vdDac(s, p.x, p.y) && !vdDac(s, p.x + 10, p.y) && !vdDac(s, p.x - 10, p.y) && Math.sqrt(Math.pow(p.x - s.b.dau[0], 2) + Math.pow(p.y - s.b.dau[1], 2)) > xa) return p;
	}
	return { x: s.b.dau[0], y: s.b.dau[1] };
}
function vdQuai(s, bac, k, cho, h) {      // bac 0 quai thuong, 1..3 boss
	k = k || s.b.quai[Math.floor(Math.random() * s.b.quai.length)];
	var f = s.quaiB[k], c = s.V.cap + (bac ? 3 + bac : Math.floor(Math.random() * 5)), p = cho || vdTrong(s, 190);
	var hp = Math.round((bac > 1 ? 100 : f.hp) * (0.8 + 0.07 * c) * VD_BMAU[bac]), i = s.tiep++;
	s.q[i] = { i: i, k: k, h: h === undefined ? -1 : h, ch: s.t + 50, c: c, x: p.x, y: p.y, nx: p.x, ny: p.y, hp: hp, max: hp, don: (bac > 1 ? 13 : f.dmg) * (0.7 + 0.035 * c) * VD_BDON[bac],
		spd: bac > 1 ? Math.max(48, f.spd) : f.spd, r: f.r * (bac === 1 ? 1.4 : 1), b: bac, th: 0, bao: 0, cd: 0, choang: 0, doi: true, cong: {} };
	s.ev.push(["q", vdTheQ(s.q[i])]);
	return s.q[i];
}
function vdHang(s) {           // chon cho dat hang: cho trong, xa cong va xa nhau nhat
	var V = s.V, n = V.hang ? V.hang.length : 2, ds = [], ung = [], i;
	for (i = 0; i < 60; i++) ung.push(vdTrong(s, 230));
	for (var j = 0; j < n; j++) {
		var tot = null, xa = -1;
		ung.forEach(function (p) {
			var m = ds.reduce(function (x, o) { return Math.min(x, vdXa(p, o)); }, vdXa(p, { x: s.b.dau[0], y: s.b.dau[1] }));
			if (m > xa) { xa = m; tot = p; }
		});
		ds.push(tot);
	}
	s.hang = ds.map(function (p, j) { return { x: p.x, y: p.y, b: V.hang ? 2 : 1, k: V.hang ? V.hang[j] : s.b.quai[(j + 1) % s.b.quai.length], ra: (V.hang ? 10 + 15 * j : 15 + 20 * j) * VDN, q: 0 }; });
}
function vdTheH(s) { return s.hang.map(function (h) { return { k: h.k, x: Math.round(h.x), y: Math.round(h.y), con: h.q ? 0 : Math.max(1, Math.ceil((h.ra - s.t) / VDN)) }; }); }
function vdVung(s, x, y, r, tre, don, q) {      // vong bao truoc: het tre moi trung, ne hoac chay ra la khoi
	s.vg.push({ x: x, y: y, r: r, t: s.t + tre, don: don, q: q });
	s.ev.push(["v", Math.round(x), Math.round(y), Math.round(r), tre / VDN]);
}
function vdChieu(s, q, th) {   // chieu rieng cua boss, dan theo mau con lai
	var ds = VD_CHIEU[q.k0 || q.k] || ["lao"], c = ds[Math.floor(Math.random() * ds.length)], gap = q.hp < q.max * 0.5, i;
	q.ch = s.t + (gap ? 45 : 65);
	if (c === "goi") {
		if (Object.keys(s.q).length > s.V.n + 14) c = "mua";
		else {
			for (i = 0; i < (q.b === 3 ? 5 : 3); i++) { var m = vdQuai(s, 0, null, { x: q.x + Math.random() * 60 - 30, y: q.y + Math.random() * 60 - 30 }); m.th = q.th; m.con = q.i; }
			return;
		}
	}
	if (c === "lao") {
		q.lao = { x: th.x, y: th.y, t: s.t + 9 };
		vdVung(s, th.x, th.y, 46, 9, q.don * 1.3, q);
		q.choang = s.t + 9;
	} else if (c === "mua") {
		for (i in s.ng) if (vdXa(q, s.ng[i]) < 260 && !vdLanh(s, s.ng[i])) {
			vdVung(s, s.ng[i].x, s.ng[i].y, 30, 10, q.don, q);
			if (gap) vdVung(s, s.ng[i].x + Math.random() * 90 - 45, s.ng[i].y + Math.random() * 90 - 45, 30, 13, q.don, q);
		}
	}
}
function vdHaBoss(s, q, a) {
	var V = s.V, phan = [], id, e, i, bac = V.boss || [2, 3];
	for (id in q.cong) if (s.ng[id] && q.cong[id] >= q.max * (q.b === 3 ? 0.02 : 0.05)) phan.push([s.ng[id], q.cong[id] / q.max]);
	phan.forEach(function (x) {       // phan cong: vao thang tui, khong ai cuop duoc luc nhat
		e = x[0];
		e.v.boss++;
		var m = null;
		if (q.b === 1) { if (Math.random() < 0.3 + x[1] * 0.4) m = vdMon(s, vdGieo(s.do, Math.random() < 0.15 ? bac[1] - (V.pk ? 0 : V.cap < 9 ? 1 : 0) : V.cap < 9 ? 1 : 2)); }
		else if (Math.random() < 0.35 + x[1]) m = vdMon(s, vdGieo(s.do, q.b === 3 || Math.random() < 0.3 ? bac[1] : bac[0]));
		if (m) { if (e.tui.length < VD_TUI) { e.tui.push(m); s.ev.push(["m", e.so, m.id]); } else vdTha(s, e.x, e.y, m, 0, e.id); }
		e.minh = true;
	});
	if (q.b >= 2) {
		for (i = 0; i < q.b; i++) vdTha(s, q.x, q.y, vdMon(s, vdGieo(s.do, bac[i % 2])));
		var g = [];
		for (i = 0; i < q.b; i++) g.push(vdMon(s, vdGieo(s.do, Math.random() * 100 < V.tt * (q.b === 3 ? 4 : 1) ? 5 : bac[1])));
		vdTha(s, q.x, q.y, null, 0, "", g);
		s.nhan = (s.nhan || []).concat([a.ten + " hạ được " + s.quaiB[q.k0 || q.k].ten + "! Gùi Báu rơi xuống đất."]);
		if (q.b === 3) s.baoTo = a.ten + " vừa hạ được Phạm Nhan ở Núi Bất Chu!";
	}
	for (i in s.q) if (s.q[i].con === q.i) { delete s.q[i]; s.ev.push(["c", Number(i), 0]); }
	if (q.h >= 0) { s.hang[q.h].q = 0; s.hang[q.h].ra = s.t + VD_BOSS[q.b] * VDN; s.ev.push(["g", vdTheH(s)]); }
	if (q.b === 3) s.tgq = 0;
}
function vdTheQ(q) { return { i: q.i, k: q.k, c: q.c, x: Math.round(q.x), y: Math.round(q.y), hp: q.hp, max: q.max, b: q.b }; }
function vdThe(a) { return { so: a.so, id: a.id, ten: a.ten, nv: a.nv, cap: a.cs.cap, x: Math.round(a.x), y: Math.round(a.y), h: a.h, di: a.di, hp: Math.ceil(a.hp), max: a.cs.max, chuoi: a.chuoi, gui: a.gui ? 1 : 0, tl: a.tl ? a.tl.ten : "" }; }
function vdXin(ctx, logger, nk, dp, tick, st, p, meta) {
	var s = VDG.lay(ctx);
	if (s.ng[p.userId]) return { state: st, accept: true };                // quay lai than con dung trong tran
	if (Object.keys(s.ng).length >= VD_NGUOI) return { state: st, accept: false, rejectMessage: "Kênh đầy." };
	var x = docHt(nk, p.userId);
	if (x.v.tran && x.v.tran !== ctx.matchId && dangTran(nk, x.v)) return { state: st, accept: false, rejectMessage: "Đang ở vùng khác." };
	if (capTu(x.v.exp) < s.V.tu) return { state: st, accept: false, rejectMessage: "Chưa đủ cấp." };
	return { state: st, accept: true };
}
function vdVao(ctx, logger, nk, dp, tick, st, ps) {
	var s = VDG.lay(ctx);
	ps.forEach(function (p) {
		var a = s.ng[p.userId], moi = !a;
		if (moi) {
			var x = docHt(nk, p.userId), t = docKho(nk, p.userId, "the");
			x.v.tran = ctx.matchId;
			if (!x.v.mac.vu) x.v.mac.vu = vdMon(s, "riu1");
			var cs = chiSo(s.do, x.v), goc = Math.random() * 6.283;
			a = { so: s.tiep++, id: p.userId, ten: tenCua(nk, p.userId), nv: t ? t.value.nv || "khoi" : "khoi", v: x.v, tl: tlCua(nk, p.userId), cs: cs, hp: cs.max, x: s.b.dau[0], y: s.b.dau[1], h: 0, di: 0, luc: 0, tui: [], com: 3, cd: {}, ne: 0, ve: 0, danh: 0, chuoi: 0, doi: true, minh: true, roi: 0, luu: s.t };
			vdDi(s, a, a.x + Math.cos(goc) * 24, a.y + Math.sin(goc) * 24);
			try { a.ban = ghiHt(nk, p.userId, x.v, x.ban); } catch (e) { dp.matchKick([p]); return; }
			s.ng[p.userId] = a;
		}
		a.p = p;
		a.roi = 0;
		a.luc = 0;
		a.minh = true;
		var ds = [], khac = [], qs = [], dat = [];
		for (var k in s.ng) if (k !== p.userId) { ds.push(vdThe(s.ng[k])); if (s.ng[k].p) khac.push(s.ng[k].p); }
		for (var i in s.q) qs.push(vdTheQ(s.q[i]));
		for (var j in s.dat) dat.push(vdTheD(s.dat[j]));
		dp.broadcastMessage(20, JSON.stringify({ toi: vdThe(a), z: s.z, kenh: s.kenh, lanh: VD_LANH, ds: ds, q: qs, dat: dat, hang: vdTheH(s) }), [p], null, true);
		if (moi && khac.length) dp.broadcastMessage(21, JSON.stringify(vdThe(a)), khac, null, true);
	});
	return { state: st };
}
function vdRa(ctx, logger, nk, dp, tick, st, ps) {
	var s = VDG.lay(ctx);      // rot mang thi than con dung lai 15 giay: khong tron tran bang cach tat may
	ps.forEach(function (p) {
		var a = s.ng[p.userId];
		if (a && a.p && a.p.sessionId === p.sessionId) { a.p = null; a.di = 0; a.roi = s.t + 15 * VDN; }
	});
	return { state: st };
}
function vdTheD(d) { return { i: d.i, x: Math.round(d.x), y: Math.round(d.y), id: d.m ? d.m.id : "", d: d.m ? d.m.d : 0, xu: d.xu || 0, gui: d.gui ? 1 : 0 }; }
function vdTha(s, x, y, m, xu, cua, gui) {      // cua: 15 giay dau chi nguoi do nhat duoc (nguoi ha quai o map thuong)
	var p = { x: x, y: y }, g = Math.random() * 6.283, i = s.tiep++;
	vdDi(s, p, x + Math.cos(g) * 22, y + Math.sin(g) * 22);
	s.dat[i] = { i: i, x: p.x, y: p.y, m: m, xu: xu || 0, het: s.t + 120 * VDN, tu: s.t + 5, gui: gui || null, cua: cua || "", mo: s.t + 15 * VDN };
	s.ev.push(["b", vdTheD(s.dat[i])]);
}
function vdCong(s, a, exp) {
	a.v.exp = Math.min(tongExp(60), a.v.exp + Math.max(0, Math.round(exp)));
	var c = capTu(a.v.exp);
	if (c > a.cs.cap) { var h = a.hp / a.cs.max; a.cs = chiSo(s.do, a.v); a.hp = Math.min(a.cs.max, a.cs.max * h + a.cs.max * 0.3); s.ev.push(["l", a.so, c, a.cs.max]); a.doi = true; }
	a.minh = true;
}
function vdDanhQuai(s, a, q, n) {
	var chi = Math.random() < a.cs.chi, d = Math.max(1, Math.round(n * (0.9 + Math.random() * 0.2) * (chi ? 1.5 : 1)));
	q.hp -= d;
	q.th = a.id;
	q.doi = true;
	q.cong[a.id] = (q.cong[a.id] || 0) + d;
	s.ev.push(["d", "q", q.i, d, chi ? 1 : 0, a.so]);
	if (q.hp > 0) return;
	delete s.q[q.i];
	s.ev.push(["c", q.i, a.so]);
	for (var id in q.cong) {   // chia kinh nghiem theo cong danh
		var e = s.ng[id];
		if (!e) continue;
		var l = e.cs.cap - q.c, he = l > 5 ? Math.max(0.1, 1 - 0.15 * (l - 5)) : 1;
		vdCong(s, e, (8 + 3 * q.c) * 1.6 * VD_BEXP[q.b] * he * Math.min(1, q.cong[id] / q.max));
	}
	vdTha(s, q.x, q.y, null, Math.round(s.V.xu * (0.6 + Math.random() * 0.8) * VD_BXU[q.b]), s.V.pk ? "" : a.id);
	if (q.b) {
		vdHaBoss(s, q, a);
	} else if (Math.random() < s.V.rd) {
		var r = Math.random() * 100, c = 0;
		while (c < 3 && r >= s.V.ti[c]) { r -= s.V.ti[c]; c++; }
		vdTha(s, q.x, q.y, vdMon(s, vdGieo(s.do, c + 1)), 0, s.V.pk ? "" : a.id);
	}
}
function vdTrung(s, a, n, ai, laNguoi) {      // nguoi choi trung don; ai = ke danh
	if (a.ne > s.t || a.hp <= 0) return;
	var d = Math.max(1, Math.round(n * (0.9 + Math.random() * 0.2) * (1 - a.cs.giam)));
	a.hp -= d;
	a.ve = 0;
	a.danh = s.t;
	a.doi = a.minh = true;
	s.ev.push(["d", "p", a.so, d, 0, laNguoi ? ai.so : -1]);
	if (a.hp <= 0) { a.giet = laNguoi ? ai.id : ""; a.boi = laNguoi ? ai.ten : (s.quaiB[ai.k] || {}).ten || "?"; }
}
function vdNgon(s, a, op) {    // nguoi choi ra don
	var g = Number(op.g), t = s.t;
	if (!isFinite(g)) g = 0;
	if (op.a === "ne") {
		if ((a.cd.ne || 0) > t) return;
		a.cd.ne = t + 1.3 * VDN;
		a.ne = t + 4;
		s.ev.push(["n", a.so]);
		return;
	}
	if (op.a === "an") {
		if (a.com < 1 || (a.cd.an || 0) > t || a.hp >= a.cs.max) return;
		a.com--;
		a.cd.an = t + 8 * VDN;
		a.hp = Math.min(a.cs.max, a.hp + a.cs.max * 0.35);
		a.doi = a.minh = true;
		s.ev.push(["h", a.so]);
		return;
	}
	var ch = op.a === "chieu", k = ch ? "chieu" : "danh";
	if (op.a !== "danh" && !ch || (a.cd[k] || 0) > t) return;
	a.cd[k] = t + (ch ? 6 * a.cs.hoi : 0.4) * VDN;
	a.ve = 0;
	s.ev.push(["a", a.so, Math.round(g * 100) / 100, ch ? 1 : 0]);
	var tam = ch ? 84 : 46, n = a.cs.don * (ch ? 2.2 : 1), i, x, trung = function (o, r) {
		var d = vdXa(a, o);
		if (d > tam + r) return false;
		if (ch || d < 14) return true;
		var l = Math.abs(Math.atan2(o.y - a.y, o.x - a.x) - g) % 6.2832;
		return Math.min(l, 6.2832 - l) < 1.05;
	};
	for (i in s.q) if (trung(s.q[i], s.q[i].r)) { x = s.q[i]; x.choang = t + (x.b ? 0 : (ch ? 6 : 2)); vdDanhQuai(s, a, x, n); }
	if (!s.V.pk || vdLanh(s, a)) return;       // map thuong khong ai danh duoc ai; dung trong vong yen thi khong danh nguoi duoc
	for (i in s.ng) {
		x = s.ng[i];
		if (x === a || x.hp <= 0 || vdLanh(s, x) || !trung(x, 8) || a.tl && x.tl && a.tl.id === x.tl.id) continue;      // cung the luc thi khong danh trung nhau
		a.danh = t;
		vdTrung(s, x, n * 0.55, a, true);      // nguoi danh nguoi nhe tay hon: kip chay, kip do
	}
}
// Chet: vung cang du mat cang nhieu. Mon da khe hon khong bao gio roi. Nguoi kem ke giet qua 10 cap chi mat mot nua cap phat.
function vdChet(s, a) {
	var V = s.V, ke = a.giet ? s.ng[a.giet] : null, c0 = a.cs.cap, nhe = ke && ke.cs.cap - c0 > 10, mat = [], v = a.v;
	if (V.tui) a.tui.forEach(function (m) { mat.push(m); });
	var rest = V.tui ? [] : a.tui, co = VD_O.filter(function (o) { return v.mac[o] && v.mac[o].u !== v.khoa && s.do[v.mac[o].id].cap > 1; });
	for (var i = 0; i < V.roi - (nhe ? 1 : 0) && co.length; i++) {
		var o = co.splice(Math.floor(Math.random() * co.length), 1)[0];
		mat.push(v.mac[o]);
		v.mac[o] = null;
	}
	mat.forEach(function (m) { vdTha(s, a.x, a.y, m); });
	if (a.gui) { vdTha(s, a.x, a.y, null, 0, "", a.gui); s.ev.push(["u", a.so, 0]); a.gui = null; }
	var c1 = Math.max(1, Math.floor(c0 * (1 - V.mat * (nhe ? 0.5 : 1))));
	if (c1 < c0) v.exp = tongExp(c1);
	v.chet++;
	if (ke) {
		ke.v.ha++;
		ke.chuoi++;
		var l = ke.cs.cap - c0;
		if (l <= 10) {                         // bat nat nguoi non thi khong duoc gi
			vdCong(s, ke, (8 + 3 * c0) * 12);
			ke.v.xu += 20 * c0 + 60 * a.chuoi;  // tien treo thuong theo chuoi cua ke vua nga
		}
		ke.doi = ke.minh = true;
		if (ke.chuoi === 3 || ke.chuoi % 5 === 0) s.nhan = (s.nhan || []).concat([ke.ten + " đã hạ " + ke.chuoi + " người liền! Ai hạ được có thưởng."]);
	}
	return { ly: "chet", boi: a.boi || "?", mat: mat.map(function (m) { return { id: m.id, d: m.d }; }), c0: c0, c1: c1, giu: rest };
}
function vdLuuNguoi(nk, a, them) {
	try { a.ban = ghiHt(nk, a.id, a.v, a.ban); return true; } catch (e) { them.error("vung du: khong ghi duoc hanh trang %s: %s", a.id, String(e.message || e)); return false; }
}
function vdKet(s, a, nk, dp, ra, kq, so_) {
	var con = kq.ly === "chet" ? kq.giu : a.tui, thua = 0;
	if (a.gui && a.ve) { con = con.concat(a.gui); kq.gui = a.gui.length; a.gui = null; }
	if (a.gui) { vdTha(s, a.x, a.y, null, 0, "", a.gui); a.gui = null; }      // rot mang luc dang ganh: gui o lai
	con.forEach(function (m) { if (a.v.kho.length < VD_KHO) a.v.kho.push(m); else { thua++; a.v.xu += giaBan(m, s.do); } });
	a.v.tran = "";
	vdLuuNguoi(nk, a, so_);
	delete kq.giu;
	kq.duoc = kq.ly === "chet" ? [] : con.map(function (m) { return { id: m.id, d: m.d }; });
	kq.thua = thua;
	if (a.p) { dp.broadcastMessage(26, JSON.stringify(kq), [a.p], null, true); }
	ra.push(a.so);
	delete s.ng[a.id];
}
function vdNhip(ctx, logger, nk, dp, tick, st, ms) {
	var s = VDG.lay(ctx);
	var gio = Date.now(), i, a, q, ra = [];
	if (s.t % VDN === 0) vdGioBao(nk, gio);
	s.t++;
	ms.forEach(function (m) {
		var a = s.ng[m.sender.userId], d;
		if (!a || !a.p || a.hp <= 0 || !m.data || m.data.byteLength > 300) return;
		try { d = JSON.parse(nk.binaryToString(m.data)); } catch (e) { return; }
		if (!d) return;
		if (m.opCode === 1 && Array.isArray(d)) {
			var x = so(d[0], 0, s.b.w), y = so(d[1], 0, s.b.h);
			if (a.luc > 0) {
				var xa = Math.sqrt((x - a.x) * (x - a.x) + (y - a.y) * (y - a.y)), duoc = 130 * a.cs.toc * (a.gui ? 0.8 : 1) * (a.ne > s.t - 3 ? 2.6 : 1) * Math.min(0.6, (gio - a.luc) / 1000) + 10;
				if (xa > duoc) { x = a.x + (x - a.x) * duoc / xa; y = a.y + (y - a.y) * duoc / xa; }
				var ox = a.x, oy = a.y;
				vdDi(s, a, x, y);
				if (Math.abs(a.x - Number(d[0])) + Math.abs(a.y - Number(d[1])) > 40) a.lech = true;      // may khach di lac: keo ve
				if (Math.abs(a.x - ox) + Math.abs(a.y - oy) > 0.5) { a.doi = true; if (a.ve) { a.ve = 0; a.minh = true; } }
			}
			a.luc = gio;
			var h = Math.floor(so(d[2], 0, 3)), di = d[3] ? 1 : 0;
			if (h !== a.h || di !== a.di) a.doi = true;
			a.h = h;
			a.di = di;
		} else if (m.opCode === 2) vdNgon(s, a, d);
		else if (m.opCode === 7) {
			if (!vdLanh(s, a)) s.rieng = (s.rieng || []).concat([[a, "Về vòng sáng quanh cổng mới ra được."]]);
			else if (s.t - a.danh < 5 * VDN) s.rieng = (s.rieng || []).concat([[a, "Vừa đánh nhau xong, đợi năm giây."]]);
			else if (!a.ve) { a.ve = s.t + 3 * VDN; a.minh = true; }
		}
	});
	// quai
	for (i in s.q) {
		q = s.q[i];
		if (q.choang > s.t) continue;
		var th = q.th ? s.ng[q.th] : null;
		if (th && (th.hp <= 0 || vdLanh(s, th) || Math.sqrt(Math.pow(q.x - q.nx, 2) + Math.pow(q.y - q.ny, 2)) > (q.b ? 330 : 280))) { q.th = 0; th = null; }
		if (!th && s.t % 5 === q.i % 5) for (var k in s.ng) if (s.ng[k].hp > 0 && !vdLanh(s, s.ng[k]) && vdXa(q, s.ng[k]) < (q.b ? 190 : 110)) { q.th = k; th = s.ng[k]; }
		if (q.lao && s.t >= q.lao.t) { vdDi(s, q, q.lao.x, q.lao.y); q.lao = null; q.doi = true; }
		if (q.b === 3 && !q.k0 && q.hp < q.max * 0.5) {      // hinh hai: nhanh hon, don dan hon
			q.k0 = q.k;
			q.spd *= 1.35;
			q.h2 = 1;
			s.ev.push(["i", q.i]);
			s.nhan = (s.nhan || []).concat(["Phạm Nhan đứt đầu lại mọc đầu! Cẩn thận!"]);
		}
		if (q.bao) {           // dang giu don: het nhip thi giang xuong, ne kip la khong dau
			if (s.t >= q.bao) {
				q.bao = 0;
				q.cd = s.t + 12;
				for (var n in s.ng) if (!vdLanh(s, s.ng[n]) && vdXa(q, s.ng[n]) < q.r + (q.b ? 44 : 26)) vdTrung(s, s.ng[n], q.don, q, false);
			}
			continue;
		}
		var toi = th || (Math.abs(q.x - q.nx) + Math.abs(q.y - q.ny) > 30 ? { x: q.nx, y: q.ny } : null);
		if (!th && q.hp < q.max && s.t % 10 === 0) { q.hp = Math.min(q.max, q.hp + q.max * 0.06); q.doi = true; }
		if (!toi) continue;
		var xa2 = vdXa(q, toi);
		if (th && q.b && s.t >= q.ch) { vdChieu(s, q, th); continue; }
		if (th && xa2 < q.r + (q.b ? 34 : 18)) {
			if (s.t >= q.cd) { q.bao = s.t + (q.b ? 8 : 5); s.ev.push(["w", q.i, Math.round(q.r + (q.b ? 44 : 26)), q.b ? 0.8 : 0.5]); }
			continue;
		}
		var b = q.spd / VDN / Math.max(1, xa2), cu = { x: q.x, y: q.y }, gx = (toi.x - q.x) * b, gy = (toi.y - q.y) * b;
		if (!vdDi(s, q, q.x + gx, q.y + gy)) vdDi(s, q, q.x - gy * (q.i % 2 ? 1 : -1), q.y + gx * (q.i % 2 ? 1 : -1));
		if (vdLanh(s, q)) { q.x = cu.x; q.y = cu.y; q.th = 0; }
		q.doi = true;
	}
	var soQ = Object.keys(s.q).filter(function (x) { return !s.q[x].b && !s.q[x].con; }).length;
	if (soQ < s.V.n && s.t % 12 === 0) vdQuai(s, 0);
	s.hang.forEach(function (h, j) {
		if (h.q || s.t < h.ra) return;
		h.q = vdQuai(s, h.b, h.k, { x: h.x, y: h.y }, j).i;
		s.ev.push(["g", vdTheH(s)]);
		if (h.b === 2) s.nhan = (s.nhan || []).concat([s.quaiB[h.k].ten + " đã về hang!"]);
	});
	if (s.V.tg && s.kenh === 1 && s.t % VDN === 5) {
		var sl = Math.floor(gio / VD_GIO), qua = gio - sl * VD_GIO;
		var thu = nk.localcacheGet("tgthu", 0);
		if (!s.tgq && (thu || qua < 600000 && !nk.localcacheGet("tgra:" + sl, 0))) {
			nk.localcacheDelete("tgthu");
			nk.localcachePut("tgra:" + sl, 1, 3600);
			s.tgq = vdQuai(s, 3, s.V.tg, vdTrong(s, 260)).i;
			s.tgh = gio + 900000;
			bao(nk, "Phạm Nhan đã hiện ra ở Núi Bất Chu, kênh 1!", "do");
		} else if (s.tgq && gio > s.tgh) {
			delete s.q[s.tgq];
			s.ev.push(["c", s.tgq, 0]);
			s.tgq = 0;
			s.nhan = (s.nhan || []).concat(["Phạm Nhan lặn mất. Nửa tiếng sau lại ra."]);
		}
	}
	if (s.baoTo) { bao(nk, s.baoTo, "do"); s.baoTo = ""; }
	// vong bao truoc cua boss
	s.vg = s.vg.filter(function (v) {
		if (s.t < v.t) return true;
		for (var n in s.ng) if (!vdLanh(s, s.ng[n]) && vdXa(v, s.ng[n]) < v.r) vdTrung(s, s.ng[n], v.don, v.q, false);
		return false;
	});
	// nguoi
	for (i in s.ng) {
		a = s.ng[i];
		if (a.hp <= 0) { vdKet(s, a, nk, dp, ra, vdChet(s, a), logger); continue; }
		if (vdLanh(s, a) && a.hp < a.cs.max && s.t % 10 === 0) { a.hp = Math.min(a.cs.max, a.hp + a.cs.max * 0.08); a.doi = a.minh = true; }
		if (a.ve && s.t >= a.ve || !a.p && s.t >= a.roi) { vdKet(s, a, nk, dp, ra, { ly: "ve", c0: a.cs.cap, c1: a.cs.cap }, logger); continue; }
		if (a.p) for (var j in s.dat) {
			var d = s.dat[j];
			if (s.t < d.tu || vdXa(a, d) > 18 || d.cua && d.cua !== a.id && s.t < d.mo) continue;
			if (d.m && a.tui.length >= VD_TUI) { if (!(a.day > s.t)) { a.day = s.t + 40; s.rieng = (s.rieng || []).concat([[a, "Túi đầy rồi, về phố cất đồ đã."]]); } continue; }
			if (d.gui) {
				if (a.gui) continue;
				a.gui = d.gui;
				s.ev.push(["u", a.so, 1]);
				s.nhan = (s.nhan || []).concat([a.ten + " đang gánh Gùi Báu về cổng!"]);
			} else if (d.m) a.tui.push(d.m); else a.v.xu += d.xu;
			a.minh = true;
			delete s.dat[j];
			s.ev.push(["x", d.i, a.so]);
		}
		if (s.t - a.luu > 30 * VDN) { a.luu = s.t; vdLuuNguoi(nk, a, logger); }
	}
	for (i in s.dat) if (s.t >= s.dat[i].het) { s.ev.push(["x", s.dat[i].i, 0]); delete s.dat[i]; }
	// phat tin
	var all = [], P = [], Q = [];
	for (i in s.ng) {
		a = s.ng[i];
		if (a.p) all.push(a.p);
		if (a.doi) { P.push([a.so, Math.round(a.x), Math.round(a.y), a.h, a.di, Math.ceil(a.hp), a.cs.max, a.chuoi]); a.doi = false; }
	}
	for (i in s.q) if (s.q[i].doi) { q = s.q[i]; Q.push([q.i, Math.round(q.x), Math.round(q.y), Math.max(0, Math.ceil(q.hp))]); q.doi = false; }
	if (all.length) {
		if (ra.length) dp.broadcastMessage(22, JSON.stringify(ra), all, null, true);
		if (s.ev.length) dp.broadcastMessage(24, JSON.stringify(s.ev), all, null, true);
		if (P.length || Q.length) dp.broadcastMessage(23, JSON.stringify({ p: P, q: Q }), all, null, false);
		(s.nhan || []).forEach(function (t) { dp.broadcastMessage(27, JSON.stringify({ t: t, to: 1 }), all, null, true); });
		(s.rieng || []).forEach(function (r) { if (r[0].p && s.ng[r[0].id]) dp.broadcastMessage(27, JSON.stringify({ t: r[1] }), [r[0].p], null, true); });
		for (i in s.ng) {
			a = s.ng[i];
			if (a.p && (a.minh || a.lech)) {
				var c = a.cs.cap;
				dp.broadcastMessage(25, JSON.stringify({ hp: Math.ceil(a.hp), max: a.cs.max, cap: c, exp: a.v.exp - tongExp(c), can: tongExp(c + 1) - tongExp(c), xu: a.v.xu, tui: a.tui, com: a.com, ve: a.ve ? (a.ve - s.t) / VDN : 0, toc: a.cs.toc * (a.gui ? 0.8 : 1), gui: a.gui ? 1 : 0, keo: a.lech ? [Math.round(a.x), Math.round(a.y)] : null }), [a.p], null, true);
				a.minh = a.lech = false;
			}
		}
	}
	s.ev = [];
	s.nhan = s.rieng = null;
	s.trong = Object.keys(s.ng).length || s.tgq ? 0 : s.trong + 1;
	if (s.trong > VDN * 60) { VDG.bo(ctx); return null; }
	return { state: st };
}
function vdDong(ctx, logger, nk, dp, tick, st, giay) {
	var s = VDG.lay(ctx);      // may chu tat: ai cung duoc mang do ve
	for (var i in s.ng) vdKet(s, s.ng[i], nk, dp, [], { ly: "ve", c0: s.ng[i].cs.cap, c1: s.ng[i].cs.cap }, logger);
	return { state: st };
}
function vdTin(ctx, logger, nk, dp, tick, s, data) {
	return { state: s, data: "" };
}
