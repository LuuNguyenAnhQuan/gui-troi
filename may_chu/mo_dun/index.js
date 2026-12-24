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
	if (/^(admin|quantri|gm|hethong|maychu|guitroi)/.test(gop(ten))) loi("Tên này dành cho người quản trị.");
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
	if (cu && exp - t.exp > 3000 + 9000 * phut) t.nghi = (t.nghi || 0) + 1;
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
	if (moi.length && cap >= 20) bao(nk, tenCua(nk, ctx.userId) + " vừa có món Thần Thoại " + THAN_THOAI[moi[0]] + "!", "do");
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
			return JSON.stringify((nk.storageList(CHUNG, "bao_xau", 100).objects || []).map(function (o) { return o.value; }));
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
