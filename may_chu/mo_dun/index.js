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
	initializer.registerRpc("tk", rpcTk);
	initializer.registerRpc("luu", rpcLuu);
	initializer.registerRpc("pho", rpcPho);
	initializer.registerRpc("xem", rpcXem);
	initializer.registerRpc("bao_xau", rpcBaoXau);
	initializer.registerRpc("quan_tri", rpcQuanTri);
	initializer.registerRpc("ht", rpcHt);
	initializer.registerRpc("vd", rpcVd);
	initializer.registerRpc("tl", rpcTl);
	initializer.registerRpc("to", rpcTo);
	initializer.registerRpc("tim", rpcTim);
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
	// enableRanks mac dinh tat: khong bat thi hang cua chinh minh luon la 0. May da lap bang tu truoc thi sua thang, lan mo sau co hieu luc.
	try { nk.sqlExec("UPDATE leaderboard SET enable_ranks = true WHERE id IN ('luc', 'cap', 'the_luc', 'pho_ban') AND NOT enable_ranks"); } catch (e) { }
	["luc", "cap", "the_luc", "pho_ban"].forEach(function (b) { nk.leaderboardCreate(b, true, "descending", "set", "", {}, true); });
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

// Doi mat khau, xoa tai khoan: nguoi choi tu lam, phai go dung mat khau dang dung. Sai 5 lan thi cho 10 phut.
function rpcTk(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var d = doc(payload), u = ctx.userId, email = nk.accountGetId(u).email, nho = "sai_mk:" + u, sai = nk.localcacheGet(nho, 0);
	if (d.lam !== "doi_mk" && d.lam !== "xoa") loi("Không biết việc này.");
	if (sai >= 5) loi("Sai mật khẩu nhiều lần quá, 10 phút nữa thử lại.", 8);
	gioi(nk, "tk:" + u, 1, "Chậm lại một chút.");
	try { nk.authenticateEmail(email, String(d.mk || ""), "", false); } catch (e) {
		nk.localcachePut(nho, sai + 1, 600);
		loi("Mật khẩu đang dùng không đúng.", 7);
	}
	nk.localcacheDelete(nho);
	if (d.lam === "doi_mk") {
		if (String(d.moi || "").length < 8) loi("Mật khẩu mới ít nhất 8 ký tự.");
		if (d.moi === d.mk) loi("Mật khẩu mới phải khác mật khẩu cũ.");
		nk.linkEmail(u, email, String(d.moi));
		nk.sessionLogout(u);                 // moi may khac phai dang nhap lai
		return "{}";
	}
	if (dangTran(nk, docHt(nk, u).v)) loi("Đang ở Vùng Dữ, về phố rồi hẵng xóa.", 9);
	var g = tlCua(nk, u);
	if (g) tlRoi(nk, g, u);
	VD.forEach(function (V, z) { if (V.loai === "pho") timSua(nk, z, function (v) { timBo(v, u); }); });
	var t = toCua(nk, u);
	if (t) toRoi(nk, t.id, u);
	nk.accountDeleteId(u, false);            // keo theo ban luu, hanh trang, ban be, diem xep hang
	nk.localcacheDelete("ten:" + u);
	return "{}";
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
			if (d.viec) hx.v.viec = { ngay: ngayNay(), d: d.viec };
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
// Dap do: giong lo ren ban offline (kho.gd). Duoi +4 hong khong tut; tu +7 co the tut hai cap va nut; Khac An o +4, +7 thi khong tut duoi moc.
var VD_DAP = [100, 100, 90, 75, 60, 45, 34, 25, 18, 12];
var VD_TAY = [[1, 1], [0.6, 1], [1.4, 1.3]];      // vua, nhe, manh: [nhan ti le, nhan xu]
// Boss ba bac (hoc cach Hero's Land: moi goc mot hang rieng, boss lon theo gio, ruong chia theo cong; them Gui Bau cua minh):
//   b 1 dau dan: map thuong va map farm, ai gop cong cung co phan rieng, khong tranh nhau
//   b 2 chua hang: map boss, moi hang mot con mot tinh; nua do chia theo cong, nua roi xuong dat de tranh, kem mot Gui Bau
//   b 3 boss the gioi: dung gio :00 va :30, bao truoc 5 phut cho ca may chu, chi o kenh 1, hai hinh
// Gui Bau: ai nhat thi ca map thay, chay cham lai; phai ganh ve toi cong moi mo duoc, nga xuong la roi lai.
var VD_BOSS = [0, 75, 150, 0];      // giay tu luc ha toi luc ra lai
var VD_BMAU = [1, 14, 60, 420], VD_BDON = [1, 1.3, 2.1, 2.6], VD_BEXP = [1, 10, 40, 150], VD_BXU = [1, 8, 30, 120];
// PHO:DAU  (cong_cu/gop_vung_du.py ghi tu pho_ban.json, dung sua tay)
var PHO_BAN = [
	{"ten": "Rừng Mất Ngủ", "map": "rung", "cap": 6, "quai": ["khi", "ran"], "boss": [{"ten": "Gấu Mất Ngủ", "hinh": "gau", "to": 2.0, "he": "tho", "tich": "Có người lấy cắp giấc ngủ đông, gấu thức ba mùa liền.", "luat": "giap", "chieu": [["giam", "Giậm Đất", {}], ["quet", "Tát Trái", {}], ["lao", "Húc Mù", {}]], "r": 14}, {"ten": "Cọp Vằn Thứ Mười", "hinh": "cop", "to": 2.0, "he": "kim", "tich": "Cọp có chín vằn. Vằn thứ mười là vết dây trói năm xưa.", "luat": "cuong", "chieu": [["lao", "Vồ", {"n": 2}], ["bien", "Rình Sau Lưng", {}], ["quet", "Vuốt Vằn", {}]], "r": 16}, {"ten": "Ông Ba Mươi", "hinh": "bamuoi", "to": 1.0, "he": "kim", "tich": "Tên kiêng của chúa rừng. Ma trành đi trước dẫn đường cho ông.", "luat": "bay", "phu": "matranh", "chieu": [["goi", "Gọi Ma Trành", {"n": 3}], ["lao", "Chúa Rừng Vồ Mồi", {"n": 3}], ["vong", "Tiếng Gầm Ba Mươi", {}], ["quet", "Cào", {}]], "r": 21}]},
	{"ten": "Làng Đêm Không Trống", "map": "lang", "cap": 11, "quai": ["matroi", "ambinh"], "boss": [{"ten": "Tướng Giặc Ân", "hinh": "linhan", "to": 2.3, "he": "kim", "tich": "Roi sắt gãy rồi, tướng giặc vẫn chưa tin mình đã thua một đứa trẻ.", "luat": "khien", "phu": "linhan", "chieu": [["nem", "Mưa Giáo", {"n": 3}], ["khien", "Dựng Khiên", {}], ["lao", "Thúc Ngựa Sắt", {}]], "r": 13}, {"ten": "Linh Miêu", "hinh": "linhmieu", "to": 1.8, "he": "thuy", "tich": "Mèo đen nhảy qua chín nóc nhà, nóc thứ mười có người chết.", "luat": "ne", "chieu": [["bien", "Nhảy Qua Nóc", {"n": 2}], ["vung", "Bóng Mèo Đen", {"n": 3}], ["quet", "Chín Vuốt", {}]], "r": 18}, {"ten": "Quỷ Nhập Tràng", "hinh": "nhaptrang", "to": 1.0, "he": "tho", "tich": "Mèo đen nhảy qua quan tài thì xác bật dậy, cứ thế nhảy mà đuổi người.", "luat": "songlai", "chieu": [["giam", "Nhảy Hòm", {"n": 3}], ["troi", "Tay Lạnh", {}], ["vung", "Khói Hòm", {"n": 3}], ["goi", "Gọi Linh Miêu", {"n": 2}]], "phu": "linhmieu", "r": 17}]},
	{"ten": "Đầm Kéo Chân", "map": "dam", "cap": 15, "quai": ["tom", "vlac"], "boss": [{"ten": "Thuồng Luồng Mẹ", "hinh": "luong", "to": 2.2, "he": "thuy", "tich": "Đi tìm đàn con lạc, gặp ai cũng tưởng kẻ bắt con mình.", "luat": "bay", "phu": "luong", "chieu": [["hut", "Nước Xoáy", {}], ["goi", "Gọi Con", {"n": 2}], ["nem", "Phun Nước", {"n": 3}]], "r": 18}, {"ten": "Ma Da", "hinh": "mada", "to": 1.0, "he": "thuy", "tich": "Kéo chân kẻ xuống nước để có người thế chỗ mình.", "luat": "hutmau", "chieu": [["troi", "Kéo Chân", {}], ["mua", "Tóc Dưới Nước", {}], ["bien", "Lặn", {}]], "r": 17}, {"ten": "Sấu Năm Chèo", "hinh": "namcheo", "to": 1.0, "he": "moc", "tich": "Con sấu năm chân ở sông Vàm Nao, lưng còn cắm mũi lao.", "luat": "giap", "chieu": [["lao", "Táp", {}], ["xoay", "Quật Năm Chèo", {}], ["vong", "Sóng Đuôi", {}], ["hut", "Xoáy Vàm Nao", {}]], "r": 25}]},
	{"ten": "Thành Ốc Bỏ Hoang", "map": "loa", "cap": 19, "quai": ["chuot", "linhan"], "boss": [{"ten": "Bóng Lý Ông Trọng", "hinh": "ly", "to": 1.4, "bong": true, "he": "kim", "tich": "Pho tượng đồng biết cử động, quên mất ai là giặc.", "luat": "giap", "chieu": [["giam", "Bước Khổng Lồ", {"n": 2}], ["set", "Gươm Đồng", {}], ["no", "Chuông Tư Mã", {}]], "r": 15}, {"ten": "Bóng An Dương Vương", "hinh": "vua", "to": 2.2, "bong": true, "he": "kim", "tich": "Còn đứng trên thành, hỏi mãi: nỏ của ta đâu?", "luat": "cuong", "chieu": [["nem", "Nỏ Liên Châu", {"n": 7}], ["luoi", "Vạn Tiễn", {}], ["bien", "Lui Về Loa Thành", {}]], "r": 13}, {"ten": "Bạch Kê Tinh", "hinh": "ke", "to": 1.0, "he": "hoa", "tich": "Gà trắng nghìn tuổi, đêm nào cũng phá cho thành đổ.", "luat": "hoi", "chieu": [["vong", "Tiếng Gáy Đổ Thành", {}], ["mua", "Lông Trắng", {}], ["lao", "Cựa Sắt", {"n": 2}], ["hoi", "Ấp Trứng Đá", {}]], "r": 19}]},
	{"ten": "Hang Chằn", "map": "hang", "cap": 23, "quai": ["quyhang", "ran"], "boss": [{"ten": "Lý Thông", "hinh": "lythong", "to": 2.2, "he": "moc", "tich": "Miệng gọi em, tay lăn đá lấp cửa hang.", "luat": "ne", "chieu": [["phan", "Đổi Trắng Thay Đen", {"n": 2}], ["mua", "Lăn Đá Lấp Hang", {}], ["troi", "Lời Ngọt", {}]], "r": 13}, {"ten": "Đại Bàng Tinh", "hinh": "dbang", "to": 1.0, "he": "kim", "tich": "Quắp công chúa bay về hang, cánh còn vết tên của Thạch Sanh.", "luat": "bayluon", "chieu": [["lao", "Bổ Nhào", {"n": 3}], ["nem", "Lông Thép", {"n": 5}], ["day", "Vỗ Cánh", {}]], "r": 25}, {"ten": "Chằn Tinh", "hinh": "chan", "to": 1.0, "he": "moc", "tich": "Mỗi năm đòi một mạng người. Năm nay miếu có người gác khác.", "luat": "chia", "chieu": [["quet", "Quật Đuôi", {}], ["vung", "Phun Độc", {"n": 5}], ["bien", "Tàng Hình", {}], ["no", "Biến Hóa", {}]], "r": 20}]},
	{"ten": "Rừng Cồng Câm", "map": "muong", "cap": 27, "quai": ["bongr", "marung"], "boss": [{"ten": "Bóng Đăm Săn", "hinh": "damsan", "to": 2.2, "bong": true, "he": "hoa", "tich": "Vẫn đi bắt Nữ Thần Mặt Trời, đất nhão tới đầu gối vẫn đi.", "luat": "cuong", "chieu": [["xoay", "Múa Khiên", {}], ["lao", "Phi Ngựa", {"n": 2}], ["set", "Lưỡi Đao Tù Trưởng", {}]], "r": 13}, {"ten": "Ông Ba Bị", "hinh": "babi", "to": 1.0, "he": "tho", "tich": "Ba bị, chín quai, mười hai con mắt, hay bắt trẻ con.", "luat": "tui", "phu": "marung", "chieu": [["hut", "Mở Miệng Bị", {}], ["quet", "Vung Bị", {}], ["goi", "Đổ Bị", {"n": 4}], ["mua", "Mười Hai Con Mắt", {}]], "r": 17}, {"ten": "Mộc Tinh", "hinh": "moctinh", "to": 1.0, "he": "moc", "tich": "Cây chiên đàn khô héo thành Xương Cuồng, đòi tế người đêm ba mươi.", "luat": "cam", "phu": "bongr", "chieu": [["set", "Rễ Trồi", {}], ["troi", "Dây Quấn", {}], ["vung", "Lá Độc", {"n": 5}], ["hoi", "Hút Nhựa Đất", {}]], "r": 22}]},
	{"ten": "Núi Lửa Mười Mặt Trời", "map": "congmay", "cap": 31, "quai": ["tphuong", "nang"], "boss": [{"ten": "Quạ Vàng Thứ Mười", "hinh": "mtroi", "to": 2.4, "he": "hoa", "tich": "Chín anh đã rơi. Con út trốn trong mây, giận tới giờ.", "luat": "bayluon", "chieu": [["vung", "Rơi Lửa", {"n": 5}], ["nem", "Tia Nắng", {"n": 7}], ["no", "Mặt Trời Mọc", {}]], "r": 18}, {"ten": "Bóng Hình Thiên", "hinh": "hinhthien", "to": 2.3, "bong": true, "he": "kim", "tich": "Mất đầu, lấy ngực làm mặt, vẫn múa rìu với trời.", "luat": "songlai", "chieu": [["xoay", "Rìu Không Đầu", {}], ["giam", "Khiên Đập Đất", {"n": 2}], ["day", "Hét Bằng Rốn", {}]], "r": 13}, {"ten": "Hạn Thần", "hinh": "han", "to": 1.0, "he": "hoa", "tich": "Đi tới đâu ruộng nứt tới đó. Cóc kiện trời cũng vì nó.", "luat": "nong", "chieu": [["vong", "Đất Nứt", {}], ["vung", "Ruộng Cháy", {"n": 6}], ["luoi", "Gió Lào", {}], ["no", "Ba Năm Không Mưa", {}]], "r": 20}]},
	{"ten": "Biển Không Bờ", "map": "bienbac", "cap": 35, "quai": ["songdu", "haiau"], "boss": [{"ten": "Ngư Tinh", "hinh": "ngutinh", "to": 1.0, "he": "thuy", "tich": "Cá thành tinh, mình dài, nhiều chân như rết, nuốt cả thuyền.", "luat": "chia", "chieu": [["lao", "Lao Thuyền", {"n": 2}], ["hut", "Há Miệng", {}], ["nem", "Phun Xương", {"n": 5}]], "r": 17}, {"ten": "Quỷ Biển Mũi Đỏ", "hinh": "quybien", "to": 1.0, "he": "kim", "tich": "Quỷ phá bến Sầm Sơn, bị thần Độc Cước xẻ mình ra mà chặn.", "luat": "hutmau", "chieu": [["nem", "Đinh Ba", {"n": 3}], ["giam", "Giẫm Bến", {"n": 3}], ["luoi", "Sóng Thần", {}]], "r": 25}, {"ten": "Cộng Công Cuồng", "hinh": "congcong", "to": 1.0, "he": "thuy", "tich": "Húc đổ núi Bất Chu, trời nghiêng về tây bắc.", "luat": "nong", "phu": "songdu", "chieu": [["lao", "Húc Núi", {"n": 3}], ["vong", "Nước Dâng", {}], ["day", "Trời Nghiêng", {}], ["goi", "Sóng Con", {"n": 4}]], "r": 22}]},
	{"ten": "Chùa Người Giấy", "map": "chuadem", "cap": 39, "quai": ["damuc", "hondoi"], "boss": [{"ten": "Họa Bì", "hinh": "hoabi", "to": 2.2, "he": "moc", "tich": "Cởi da ra vẽ lại lông mày, sáng mai lại làm mỹ nhân.", "luat": "doihe", "phu": "tamda", "chieu": [["phan", "Khoác Tấm Da", {"n": 3}], ["bien", "Thay Mặt", {}], ["troi", "Nét Bút", {}]], "r": 13}, {"ten": "Pháp Hải", "hinh": "phaphai", "to": 2.2, "he": "kim", "tich": "Bát vàng úp xuống thì dễ, lật lên thì ông chưa học.", "luat": "khien", "phu": "giatran", "chieu": [["no", "Bát Vàng Úp", {}], ["set", "Thiền Trượng", {}], ["khien", "Kinh Kim Cang", {}], ["vong", "Chuông Kim Sơn", {}]], "r": 13}, {"ten": "Hồ Tinh", "hinh": "hotinh", "to": 1.0, "he": "hoa", "tich": "Cáo chín đuôi, mặc áo người trắng, hát lẫn giữa đám đông.", "luat": "doihe", "chieu": [["phan", "Chín Bóng", {"n": 3}], ["nem", "Chín Đuôi Lửa", {"n": 9}], ["vung", "Hồ Hỏa", {"n": 5}], ["bien", "Lẫn Vào Đám Đông", {}]], "r": 25}]},
	{"ten": "Cổng Trời Nứt", "map": "nuida", "cap": 45, "quai": ["thienbinh", "khilong"], "boss": [{"ten": "Bóng Ngộ Không", "hinh": "ngokhong", "to": 2.2, "bong": true, "he": "kim", "tich": "Năm trăm năm dưới núi, cái bóng ra trước cái thân.", "luat": "ne", "chieu": [["phan", "Nhổ Lông", {"n": 3}], ["giam", "Cân Đẩu Vân", {"n": 3}], ["xoay", "Gậy Như Ý", {}]], "r": 13}, {"ten": "Thiên Lôi", "hinh": "thienloi", "to": 1.0, "he": "kim", "tich": "Có lần trượt mồng tơi nhà Cường Bạo mà rơi cả lưỡi tầm sét.", "luat": "cuong", "chieu": [["mua", "Sét Đánh", {}], ["set", "Lưỡi Tầm Sét", {}], ["luoi", "Trống Trời", {}], ["giam", "Bay Xuống", {"n": 2}]], "r": 25}, {"ten": "Quỷ Chúa", "hinh": "quychua", "to": 1.0, "he": "hoa", "tich": "Quỷ chiếm hết đất, chỉ chừa cho người bóng cái áo trên cây nêu.", "luat": "neu", "phu": "quynho", "chieu": [["no", "Chỉ Còn Bóng Nêu", {}], ["goi", "Quân Quỷ", {"n": 4}], ["luoi", "Đất Của Ta", {}], ["vung", "Lửa Địa Phủ", {"n": 6}]], "r": 25}]}
];
var NGOAI = {"babi": ["tho", [["hut", "Mở Miệng Bị", {}], ["quet", "Vung Bị", {}], ["goi", "Đổ Bị", {"n": 3}]]], "mada": ["thuy", [["troi", "Kéo Chân", {}], ["mua", "Tóc Dưới Nước", {}], ["bien", "Lặn", {}]]], "hotinh": ["hoa", [["nem", "Chín Đuôi Lửa", {"n": 9}], ["vung", "Hồ Hỏa", {"n": 4}], ["lao", "Cáo Vồ", {}]]], "ngutinh": ["thuy", [["lao", "Lao Thuyền", {"n": 2}], ["hut", "Há Miệng", {}], ["nem", "Phun Xương", {"n": 5}]]], "moctinh": ["moc", [["set", "Rễ Trồi", {}], ["troi", "Dây Quấn", {}], ["vung", "Lá Độc", {"n": 5}]]], "quybien": ["kim", [["nem", "Đinh Ba", {"n": 3}], ["giam", "Giẫm Bến", {"n": 3}], ["vong", "Sóng Thần", {}]]], "phamnhan": ["hoa", [["nem", "Kiếm Đen", {"n": 5}], ["bien", "Đầu Rụng", {"n": 2}], ["goi", "Đỉa Phạm Nhan", {"n": 4}], ["vong", "Lời Nguyền", {}], ["mua", "Máu Đỉa", {}]]]};
// PHO:CUOI
PHO_BAN.forEach(function (p, i) { VD.push({ id: "pho" + i, p: i, ten: p.ten, loai: "pho", cap: p.cap, tu: p.cap, pk: false, mat: 0, roi: 0, tui: false, n: 0, rd: 0.05, ti: p.cap < 12 ? [40, 50, 10, 0] : [10, 60, 30, 0], xu: 6 + Math.round(p.cap / 3) }); });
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
	var c = chiSo(vdDo(nk), v), l = lucChien(c), k = v.pbk, dau = l + "/" + v.exp + "/" + k;
	if (nk.localcacheGet("xh:" + uid, "") === dau) return;      // khong doi thi khoi ghi
	var ten = tenCua(nk, uid);
	nk.leaderboardRecordWrite("luc", uid, ten, l, c.cap);
	nk.leaderboardRecordWrite("cap", uid, ten, c.cap, v.exp);
	if (k) nk.leaderboardRecordWrite("pho_ban", uid, ten, k[0], 900 - k[1]);      // sau hon la hon; cung pho ban thi nhanh hon la hon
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
function tlRoi(nk, g, u) {
	var con = tlNguoi(nk, g.id).filter(function (x) { return x.user.userId !== u; });
	if (!con.length) {
		nk.leaderboardRecordDelete("the_luc", g.id);
		nk.groupDelete(g.id);
		return;
	}
	if (g.chu) tlTrao(nk, g.id, con[0].user.userId, con[0].state);      // chu di thi nguoi ke tiep len thay
	nk.groupUserLeave(g.id, u, tenCua(nk, u));
	tlTinh(nk, g);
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
			tlRoi(nk, g, u);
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
// ---------- to doi: toi da 4 nguoi, bang mot phong pho ban ----------
// Luu o kho "to": moi to mot ban cua may chu (khoa = ma to), moi nguoi mot con tro "cua". O trong to = co ten trong ban VA con tro chi dung to do.
// Loi moi chi nho tam hai phut. Dang o Vung Du thi khong vao, khong roi to: khoi co canh dang danh thi doi phe. Bi moi ra giua tran thi het tran moi thoi la ban.
var TO = { nguoi: 4, moi: 120, lai: 12, vang: 600000, chu: 60000 };
function toDoc(nk, id) {
	var x = nk.storageRead([{ collection: "to", key: id, userId: CHUNG }])[0];
	return x ? { id: id, v: JSON.parse(JSON.stringify(x.value)), ban: x.version } : null;
}
function toTro(nk, uids) {      // moi nguoi dang tro vao to nao
	var o = {};
	nk.storageRead(uids.map(function (u) { return { collection: "to", key: "cua", userId: u }; })).forEach(function (x) { o[x.userId] = x.value.id; });
	return o;
}
function toCua(nk, uid) {
	var id = toTro(nk, [uid])[uid], t = id ? toDoc(nk, id) : null;
	return t && t.v.ds.indexOf(uid) >= 0 ? t : null;
}
function toGhi(nk, id, v, ban) { nk.storageWrite([{ collection: "to", key: id, userId: CHUNG, value: v, version: ban, permissionRead: 0, permissionWrite: 0 }]); }
function toSua(nk, id, f) {      // nhieu nguoi sua cung luc: ai cham chan thi doc lai roi lam lai
	for (var i = 0; i < 6; i++) {
		var t = toDoc(nk, id);
		if (!t) return null;
		if (f(t.v) === false) return t;
		try {
			if (t.v.ds.length) toGhi(nk, id, t.v, t.ban); else nk.storageDelete([{ collection: "to", key: id, userId: CHUNG, version: t.ban }]);
			return t;
		} catch (e) { if (i === 5) loi("Tổ đang có thay đổi khác, thử lại nhé.", 10); }
	}
}
function toChi(nk, uid, id) {
	if (id) nk.storageWrite([{ collection: "to", key: "cua", userId: uid, value: { id: id }, permissionRead: 0, permissionWrite: 0 }]);
	else nk.storageDelete([{ collection: "to", key: "cua", userId: uid }]);
}
function toBot(v, uid) {
	v.ds = v.ds.filter(function (x) { return x !== uid; });
	delete v.vang[uid];
	if (v.chu === uid) v.chu = v.ds[0] || "";
}
function toRoi(nk, id, uid) {
	var t = toSua(nk, id, function (v) { toBot(v, uid); });
	if (toTro(nk, [uid])[uid] === id) toChi(nk, uid, "");
	return t;
}
function toBao(nk, ds, ma, d) { ds.forEach(function (u) { try { nk.notificationSend(u, "to", d, ma, null, false); } catch (e) { } }); }      // 120 loi moi  121 dong doi vao vung  122 to thay doi  123 bi tu choi  124 bi moi ra
function toTran(nk, v) {      // cho dong doi vua vao, neu con vao duoc
	var x = v.vd, m = null;
	if (!x) return null;
	try { m = nk.matchGet(x.id); } catch (e) { }
	if (Date.now() - x.gio > 10000 && !v.ds.some(function (u) { return docHt(nk, u).v.tran === x.id; })) return null;      // ca to da ve: khong ru vao phong trong
	return m && m.size < (VD[x.z].loai === "pho" ? PB_NGUOI : VD_NGUOI) ? x : null;
}
function toVao(nk, t, uid, z, id, ma) {      // ghi lai cho minh vua vao, goi ca to
	if (!t || t.v.vd && t.v.vd.id === id || t.v.ds.length < 2) return;
	var x = { z: z, id: id, ma: ma || "", ai: uid, gio: Date.now() };
	try { toSua(nk, t.id, function (v) { v.vd = x; }); } catch (e) { return; }
	toBao(nk, t.v.ds.filter(function (u) { return u !== uid; }), 121, { ten: tenCua(nk, uid), v: VD[z].ten, tu: VD[z].tu, pho: VD[z].loai === "pho" });
}
function toXem(nk, uid) {      // tra ve to cua minh; nhan tien don nguoi vang lau, giao chuc neu to truong vang
	var t = toCua(nk, uid), gio = Date.now();
	if (!t) return null;
	var on = {}, ten = {}, tro = toTro(nk, t.v.ds);
	nk.usersGetId(t.v.ds).forEach(function (u) { on[u.userId || u.id] = !!u.online; ten[u.userId || u.id] = u.displayName || u.username; });
	on[uid] = true;
	var don = function (v) {
		var cu = JSON.stringify(v);
		v.ds.slice().forEach(function (u) {
			if (on[u]) delete v.vang[u]; else if (!v.vang[u]) v.vang[u] = gio;
			if (u in tro ? tro[u] !== t.id || v.vang[u] && gio - v.vang[u] > TO.vang : true) toBot(v, u);
		});
		if (v.vang[v.chu] && gio - v.vang[v.chu] > TO.chu) v.chu = v.ds.filter(function (u) { return on[u]; })[0];
		return JSON.stringify(v) !== cu;
	};
	if (don(JSON.parse(JSON.stringify(t.v)))) t = toSua(nk, t.id, don) || t;
	var x = toTran(nk, t.v);
	return { chu: t.v.chu, vd: x && t.v.ds.indexOf(x.ai) >= 0 ? { z: x.z, ten: VD[x.z].ten, tu: VD[x.z].tu, ai: x.ai, pho: VD[x.z].loai === "pho" } : null, ds: t.v.ds.map(function (u) {
		var h = docHt(nk, u).v, o = "";
		if (h.tran) try { o = VD[JSON.parse(nk.matchGet(h.tran).label).vd].ten; } catch (e) { }
		return { id: u, ten: ten[u] || "?", cap: capTu(h.exp), on: !!on[u], o: o };
	}) };
}
function rpcTo(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var d = doc(payload), u = ctx.userId, id = String(d.id || ""), t, tr = function () { return dangTran(nk, docHt(nk, u).v); };
	if (d.lam) {
		gioi(nk, "to:" + u, 0.4, "Chậm lại một chút.");
		t = toCua(nk, u);
		if (d.lam !== "roi" && !/^[0-9a-f-]{36}$/.test(id)) loi("Không thấy người này.", 5);
	}
	switch (d.lam) {
		case undefined: break;
		case "moi":
			if (id === u) loi("Không tự mời mình được.");
			var k = nk.usersGetId([id])[0];
			if (!k) loi("Không thấy người này.", 5);
			var ten = k.displayName || k.username;
			if (!k.online) loi(ten + " đang vắng mặt.", 9);
			if (t && t.v.ds.indexOf(id) >= 0) loi(ten + " ở trong tổ rồi.");
			if (t && t.v.ds.length >= TO.nguoi) loi("Tổ đủ " + TO.nguoi + " người rồi.", 9);
			if ((nk.friendsList(id, 100, 3, "").friends || []).some(function (f) { return (f.user.userId || f.user.id) === u; })) loi("Không mời được người này.", 7);
			var kia = toCua(nk, id);
			if (kia && kia.v.ds.length > 1) loi(ten + " đang ở tổ khác.", 9);
			if (!t && tr()) loi("Đang ở Vùng Dữ, về phố rồi hẵng lập tổ.", 9);
			gioi(nk, "tolai:" + u + ":" + id, TO.lai, "Vừa mời " + ten + " rồi, chờ trả lời nhé.");
			if (!t) {
				var moi = nk.uuidv4();
				toGhi(nk, moi, { chu: u, ds: [u], vang: {}, vd: null }, "*");
				toChi(nk, u, moi);
				t = { id: moi };
			}
			nk.localcachePut("tomoi:" + t.id + ":" + id, u, TO.moi);
			toBao(nk, [id], 120, { id: t.id, ten: tenCua(nk, u) });
			break;
		case "nhan":
			var ai = nk.localcacheGet("tomoi:" + id + ":" + u, "");
			if (!ai) loi("Lời mời này hết hạn rồi.", 9);
			if (tr()) loi("Đang ở Vùng Dữ, về phố rồi hẵng vào tổ.", 9);
			if (t && t.id === id) break;
			if (t && t.v.ds.length > 1) loi("Đang ở một tổ rồi, rời tổ cũ đã.", 9);
			toChi(nk, u, id);      // con tro truoc, ten trong to sau: nguoi khac mo to dung luc nay khong don nham minh ra
			var day = false, n = toSua(nk, id, function (v) {
				day = v.ds.length >= TO.nguoi;
				if (day || !v.ds.length || v.ds.indexOf(u) >= 0) return false;
				v.ds.push(u);
			});
			if (day || !n || !n.v.ds.length) {
				toChi(nk, u, t ? t.id : "");
				loi(day ? "Tổ đủ người rồi." : "Tổ này tan rồi.", 9);
			}
			if (t) toRoi(nk, t.id, u);
			nk.localcacheDelete("tomoi:" + id + ":" + u);
			toBao(nk, n.v.ds.filter(function (x) { return x !== u; }), 122, { t: tenCua(nk, u) + " vừa vào tổ." });
			break;
		case "tu":
			var m = nk.localcacheGet("tomoi:" + id + ":" + u, "");
			nk.localcacheDelete("tomoi:" + id + ":" + u);
			if (m) toBao(nk, [m], 123, { t: tenCua(nk, u) + " chưa vào tổ được." });
			break;
		case "roi":
			if (!t) break;
			if (tr()) loi("Đang ở Vùng Dữ, về phố rồi hẵng rời tổ.", 9);
			var c = toRoi(nk, t.id, u);
			if (c) toBao(nk, c.v.ds, 122, { t: tenCua(nk, u) + " đã rời tổ." });
			break;
		case "duoi": case "trao":
			if (!t || t.v.chu !== u) loi("Chỉ tổ trưởng làm được việc này.", 7);
			if (id === u || t.v.ds.indexOf(id) < 0) loi("Người này không ở trong tổ.", 5);
			if (d.lam === "duoi") {
				t = toRoi(nk, t.id, id);
				toBao(nk, [id], 124, { t: "Bạn không còn ở trong tổ nữa." });
			} else t = toSua(nk, t.id, function (v) { if (v.ds.indexOf(id) < 0) return false; v.chu = id; });
			if (t) toBao(nk, t.v.ds.filter(function (x) { return x !== u; }), 122, { t: d.lam === "duoi" ? tenCua(nk, id) + " không còn ở trong tổ." : tenCua(nk, id) + " làm tổ trưởng." });
			break;
		default: loi("Không biết việc này.");
	}
	return JSON.stringify({ to: toXem(nk, u), da: TO.nguoi });
}
// ---------- tim ban danh: ghep nguoi la vao pho ban ----------
// Moi pho ban mot hang cho (kho "to", khoa "tim:<z>"). May khach hoi lai vai giay mot lan; im qua TIM.im thi coi nhu bo cuoc.
// Du bon nguoi thi di ngay; qua TIM.doi thi may nguoi cung di, thieu thi tro thu may vao thay (vdMayNhip). Nguoi den sau duoc dua vao phong da ghep neu phong con o chang dau va con cho.
// Ca to di chung mot suat: mot nguoi bam la giu cho cho ca to.
var TIM = { im: 9000, doi: 30000, kq: 30000 };
function timSua(nk, z, f) {
	for (var i = 0; i < 8; i++) {
		var x = nk.storageRead([{ collection: "to", key: "tim:" + z, userId: CHUNG }])[0], v = x ? JSON.parse(JSON.stringify(x.value)) : { ds: [], kq: {}, phong: [] };
		var cu = JSON.stringify(v), ra = f(v);
		if (JSON.stringify(v) === cu) return ra;
		try { toGhi(nk, "tim:" + z, v, x ? x.version : "*"); return ra; } catch (e) { }
	}
	loi("Đông người tìm quá, đợi một nhịp.", 10);
}
function timBo(v, u) {
	v.ds.forEach(function (e) { delete e.us[u]; });
	v.ds = v.ds.filter(function (e) { return Object.keys(e.us).length; });
	delete v.kq[u];
}
function rpcTim(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var d = doc(payload), u = ctx.userId, gio = Date.now(), z = Number(d.z), V = VD[z];
	if (d.z === undefined) {      // moi pho ban dang co may nguoi tim
		var o = {};
		nk.storageRead(VD.map(function (x, i) { return { collection: "to", key: "tim:" + i, userId: CHUNG }; })).forEach(function (x) {
			var n = 0;
			x.value.ds.forEach(function (e) { if (gio - e.hd < TIM.im) n += e.n; });
			if (n) o[x.key.substr(4)] = n;
		});
		return JSON.stringify({ dem: o });
	}
	if (!V || Math.floor(z) !== z || V.loai !== "pho") loi("Không có phó bản này.");
	if (d.thoi) { timSua(nk, z, function (v) { timBo(v, u); }); return "{}"; }
	gioi(nk, "tim:" + u, 0.4, "Chậm lại một chút.");
	var h = docHt(nk, u).v;
	if (dangTran(nk, h)) loi("Đang ở Vùng Dữ rồi.", 9);
	if (capTu(h.exp) < V.tu) loi("Cần cấp " + V.tu + " mới vào được " + V.ten + ".", 9);
	var t = toCua(nk, u), k = t ? t.id : u, n = 1, moi = null;
	if (t) n = nk.usersGetId(t.v.ds).filter(function (x) { var i = x.userId || x.id; return i === u || x.online && !dangTran(nk, docHt(nk, i).v); }).length;
	var lap = function () {      // chi lap mot phong du co phai lam lai vi cham chan
		if (!moi) {
			moi = { ma: "" };
			for (var j = 0; j < 4; j++) moi.ma += "ABCDEFGHKMNPQRSTUVXY".charAt(Math.floor(Math.random() * 20));
			moi.id = nk.matchCreate("vung_du", { z: z, kenh: 1, ma: moi.ma, may: 1 });
			nk.localcachePut("pb:" + z + ":" + moi.ma, moi.id, 1200);
		}
		return { id: moi.id, ma: moi.ma, n: 0, gio: gio };
	};
	return JSON.stringify(timSua(nk, z, function (v) {
		for (var i in v.kq) if (gio - v.kq[i].gio > TIM.kq) delete v.kq[i];
		if (v.kq[u]) { var r = v.kq[u]; delete v.kq[u]; return { ma: r.ma, n: r.n }; }
		v.ds = v.ds.filter(function (e) {
			for (var i in e.us) if (gio - e.us[i] > TIM.im) delete e.us[i];
			return Object.keys(e.us).length;
		});
		v.phong = v.phong.filter(function (p) {
			if (p.n >= PB_NGUOI || gio - p.gio > 600000) return false;
			try { var m = nk.matchGet(p.id); return m && !JSON.parse(m.label).ch && (m.size > 0 || gio - p.gio < 20000); } catch (e) { return false; }
		});
		var e = v.ds.filter(function (x) { return x.k === k; })[0];
		if (!e) {      // vua vao to hay vua roi to thi khoa doi: bo cho cu
			v.ds.forEach(function (x) { delete x.us[u]; });
			v.ds = v.ds.filter(function (x) { return Object.keys(x.us).length; });
			v.ds.push(e = { k: k, us: {}, n: n, gio: gio });
		}
		e.us[u] = e.hd = gio;
		e.n = Math.max(n, Object.keys(e.us).length);
		var ghep = function (p, nhom) {
			nhom.forEach(function (x) { p.n += x.n; });
			nhom.forEach(function (x) { for (var i in x.us) if (i !== u) v.kq[i] = { ma: p.ma, n: p.n, gio: gio }; });
			v.ds = v.ds.filter(function (x) { return nhom.indexOf(x) < 0; });
			return nhom.indexOf(e) >= 0 ? { ma: p.ma, n: p.n } : null;
		};
		for (var j = 0; j < v.phong.length; j++) if (v.phong[j].n + e.n <= PB_NGUOI && !nk.localcacheGet("pbhet:" + v.phong[j].id + ":" + u, 0)) return ghep(v.phong[j], [e]);
		var nhom = [], tong = 0, ds = d.di ? [e].concat(v.ds.filter(function (x) { return x !== e; })) : v.ds;
		ds.forEach(function (x) { if (tong + x.n <= PB_NGUOI) { nhom.push(x); tong += x.n; } });
		if (d.di || tong === PB_NGUOI || gio - nhom[0].gio > TIM.doi) {
			var p = lap(), kq = ghep(p, nhom);
			v.phong.push(p);
			if (kq) return kq;
		}
		var co = 0;
		v.ds.forEach(function (x) { co += x.n; });
		return { cho: co, giay: Math.round((gio - e.gio) / 1000), minh: e.n };
	}));
}
function rpcXh(ctx, logger, nk, payload) {
	canNguoi(ctx);
	var b = String(doc(payload).bang), g = null, chu = ctx.userId;
	if (["luc", "cap", "the_luc", "pho_ban"].indexOf(b) < 0) loi("Không có bảng này.", 5);
	if (b === "the_luc") { g = tlCua(nk, chu); chu = g ? g.id : ""; }
	var r = nk.leaderboardRecordsList(b, chu ? [chu] : [], 50), gon = function (x) { return { h: x.rank, id: x.ownerId, ten: x.username, d: x.score, p: b === "cap" ? 0 : b === "pho_ban" ? 900 - x.subscore : x.subscore }; };
	var m = chu ? (r.ownerRecords || [])[0] : null;
	if (m && !m.rank) {      // lan mo dau sau khi bat enableRanks: tim trong bang
		var o = (r.records || []).filter(function (x) { return x.ownerId === chu; })[0];
		if (o) m = o;
	}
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
		for (var k in bang[m.id].so) if (k in s) s[k] += bang[m.id].so[k] * (1 + 0.04 * (m.n ? Math.floor(m.d / 2) : m.d));
	});
	return { cap: c, max: Math.round(120 + 7 * c + s.mau), don: (12 + 1.1 * c) * (1 + s.cong / 100), giam: Math.min(0.6, s.do / 100), toc: Math.min(1.35, 1 + s.toc / 100), chi: Math.min(0.6, s.chi / 100), hoi: Math.max(0.6, 1 - s.hoi / 100) };
}
// ---------- o pho: xem, mac, ban, dap, luyen, khoa ----------
function giaBan(m, bang) { return [0, 6, 20, 80, 350, 2000][bang[m.id].cap] * (1 + m.d); }
function tiDap(m, tay) { return VD_DAP[m.d] >= 100 ? 100 : Math.min(100, (VD_DAP[m.d] + Math.min(24, 3 * (m.h || 0))) * VD_TAY[tay][0]); }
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
				if (mon.n) loi("Món đang nứt, vá đã.");
				var tay = VD_TAY[Number(d.tay)] ? Number(d.tay) : 0, giu = !!d.giu && mon.d >= 4 && tay === 0 && mon.d > (mon.a || 0), g = Math.round(giaDap(mon, bang) * VD_TAY[tay][1] * (giu ? 3 : 1));
				if (v.xu < g) loi("Cần " + g + " xu.");
				v.xu -= g;
				if (Math.random() * 100 < tiDap(mon, tay)) { mon.d++; mon.h = 0; kq = "len"; }
				else {
					mon.h = (mon.h || 0) + 1;
					kq = "truot";
					if (giu) kq = "giu";
					else if (mon.d >= 4 && tay !== 1) {
						var d0 = mon.d;
						mon.d = Math.max(mon.a || 0, 3, d0 - 1 - (d0 >= 7 && Math.random() < 0.5 ? 1 : 0) - (tay === 2 ? 1 : 0));
						if (mon.d < d0) kq = "tut";
						if (tay === 2 || d0 >= 7 && Math.random() < 0.35) { mon.n = 1; kq = "nut"; }
					}
				}
				break;
			case "khac": case "va":
				var va = d.lam === "va", gk = giaDap(mon, bang) * (va ? 2 : mon.d === 7 ? 12 : 6);
				if (va ? !mon.n : mon.n || mon.d !== 4 && mon.d !== 7 || (mon.a || 0) >= mon.d) loi(va ? "Món này không nứt." : "Chỉ khắc được khi món lành, đúng +4 hoặc +7.");
				if (v.xu < gk) loi("Cần " + gk + " xu.");
				v.xu -= gk;
				if (va) mon.n = 0; else mon.a = mon.d;
				kq = d.lam;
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
	return JSON.stringify({ viec: viecXem(v), kq: kq, xu: v.xu, exp: v.exp, cap: cs.cap, cs: cs, mac: v.mac, kho: v.kho, khoa: v.khoa, luc: lucChien(cs), ha: v.ha, chet: v.chet, boss: v.boss, trong: dangTran(nk, v), pbk: v.pbk || null, pb: v.pb && v.pb.ngay === ngayNay() ? v.pb.da : {},
		vung: VD.map(function (z) { return { id: z.id, ten: z.ten, tu: z.tu, loai: z.loai, pk: z.pk, mat: z.mat, roi: z.roi, tui: z.tui, hang: z.hang || [], map: z.p >= 0 ? PHO_BAN[z.p].map : z.id, boss: z.p >= 0 ? PHO_BAN[z.p].boss.map(function (b) { return [b.ten, LUAT_LOI[b.luat]]; }) : undefined, tg: z.tg ? Math.ceil((VD_GIO - Date.now() % VD_GIO) / 1000) : 0 }; }) });
}
function vdGieo(bang, cap) {
	var ds = Object.keys(bang).filter(function (k) { return bang[k].cap === cap; });
	return ds[Math.floor(Math.random() * ds.length)];
}
// ---------- tim kenh ----------
function rpcVd(ctx, logger, nk, payload) {
	canNguoi(ctx);
	gioi(nk, "vd:" + ctx.userId, 0.7, "Chờ một nhịp.");
	var u = ctx.userId, x = docHt(nk, u), dp = doc(payload);
	if (dangTran(nk, x.v)) return JSON.stringify({ id: x.v.tran });      // vua rot mang: quay lai dung tran cu
	var t = toCua(nk, u), cung = t ? toTran(nk, t.v) : null, z = Number(dp.z);      // cung: cho dong doi dang o, con cho trong
	if (dp.to) {
		if (!t) loi("Chưa ở tổ nào.", 9);
		if (!cung) loi("Chỗ đó đóng hoặc đủ người rồi.", 5);
		z = cung.z;
	}
	var V = VD[z];
	if (!V || Math.floor(z) !== z) loi("Không có vùng này.");
	if (cung && cung.z !== z) cung = null;
	if (capTu(x.v.exp) < V.tu) loi("Cần cấp " + V.tu + " mới vào được " + V.ten + ".", 9);
	if (V.loai === "pho") {
		var ma = String(dp.ma || "").toUpperCase(), idp = "";
		if (dp.to || !ma && cung && !nk.localcacheGet("pbhet:" + cung.id + ":" + u, 0)) ma = cung.ma;      // dong doi da lap phong o day: vao cung, khoi go ma
		if (ma) {
			idp = nk.localcacheGet("pb:" + z + ":" + ma, "");
			if (!idp) loi("Không có phòng " + ma + " ở phó bản này.", 5);
			try { m = nk.matchGet(idp); } catch (e) { m = null; }
			if (!m) loi("Phòng này đóng rồi.", 5);
			if (m.size >= PB_NGUOI) loi("Phòng đủ người rồi.", 8);
			if (nk.localcacheGet("pbhet:" + idp + ":" + ctx.userId, 0)) loi("Bạn hết mạng ở phòng này rồi. Đợi bạn trong phòng qua chặng, hoặc lập phòng mới.", 9);
			toVao(nk, t, u, z, idp, ma);
			return JSON.stringify({ id: idp, ma: ma });
		}
		for (var j = 0; j < 4; j++) ma += "ABCDEFGHKMNPQRSTUVXY".charAt(Math.floor(Math.random() * 20));
		idp = nk.matchCreate("vung_du", { z: z, kenh: 1, ma: ma });
		nk.localcachePut("pb:" + z + ":" + ma, idp, 1200);
		toVao(nk, t, u, z, idp, ma);
		return JSON.stringify({ id: idp, ma: ma });
	}
	if (cung) return JSON.stringify({ id: cung.id });      // vao dung kenh cua dong doi
	for (var k = 1; k <= 100; k++) {
		var kh = "vd:" + z + ":" + k, id = nk.localcacheGet(kh, ""), m = null;
		if (id) try { m = nk.matchGet(id); } catch (e) { m = null; }
		if (!m) {
			id = nk.matchCreate("vung_du", { z: z, kenh: k });
			nk.localcachePut(kh, id, 0);
			toVao(nk, t, u, z, id, "");
			return JSON.stringify({ id: id });
		}
		if (m.size < VD_NGUOI) { toVao(nk, t, u, z, id, ""); return JSON.stringify({ id: id }); }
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
	var s = { z: z, V: V, b: v, quaiB: b.quai, do: b.do, ng: {}, q: {}, dat: {}, tiep: 1, trong: 0, t: 0, ev: [], vg: [], sa: [], tgq: 0, kenh: params.kenh || 1, ma: params.ma || "" };
	vdHang(s);
	if (s.pb && params.may) s.pb.may = { cho: 0, n: -1, het: 0 };
	for (var i = 0; i < V.n; i++) vdQuai(s, 0);
	s.id = ctx.matchId;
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
function vdToi(s) {            // cac o di bo tu cong toi duoc (o 8 diem anh); quai va hang boss chi dat o day
	var W = Math.floor(s.b.w / 8), H = s.b.dac.length, co = {}, hang = [], o = [Math.floor(s.b.dau[0] / 8), Math.floor((s.b.dau[1] + 7) / 8)], i = 0;
	hang.push(o);
	co[o[1] * W + o[0]] = 1;
	while (i < hang.length) {
		o = hang[i++];
		[[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) {
			var x = o[0] + d[0], y = o[1] + d[1], k = y * W + x;
			if (x < 0 || y < 0 || x >= W || y >= H || co[k] || s.b.dac[y].charAt(x) === "1") return;
			co[k] = 1;
			hang.push([x, y]);
		});
	}
	return function (x, y) { return co[Math.floor((y + 7) / 8) * W + Math.floor(x / 8)] === 1; };
}
function vdTrong(s, xa) {      // cho trong, cach cong it nhat xa
	if (!s.toi) s.toi = vdToi(s);
	for (var i = 0; i < 300; i++) {
		var p = { x: 40 + Math.random() * (s.b.w - 80), y: 60 + Math.random() * (s.b.h - 100) };
		if (s.toi(p.x, p.y) && !vdDac(s, p.x + 10, p.y) && !vdDac(s, p.x - 10, p.y) && Math.sqrt(Math.pow(p.x - s.b.dau[0], 2) + Math.pow(p.y - s.b.dau[1], 2)) > xa) return p;
	}
	return { x: s.b.dau[0], y: s.b.dau[1] };
}
function vdQuai(s, bac, k, cho, h, bo) {      // bac 0 quai thuong, 1..3 boss
	k = k || s.b.quai[Math.floor(Math.random() * s.b.quai.length)];
	var f = s.quaiB[k] || { hp: 100, dmg: 13, spd: 60, r: 16 }, c = s.V.cap + (bac ? 3 + bac : Math.floor(Math.random() * 5)), p = cho || vdTrong(s, 190);
	var hp = Math.round((bac > 1 ? 100 : f.hp) * (0.8 + 0.07 * c) * VD_BMAU[bac]), i = s.tiep++;
	s.q[i] = { i: i, k: k, h: h === undefined ? -1 : h, ch: s.t + 50, c: c, x: p.x, y: p.y, nx: p.x, ny: p.y, hp: hp, max: hp, don: (bac > 1 ? 13 : f.dmg) * (0.7 + 0.035 * c) * VD_BDON[bac],
		spd: bac > 1 ? Math.max(48, f.spd) : f.spd, r: f.r * (bac === 1 ? 1.4 : 1), b: bac, th: 0, bao: 0, cd: 0, choang: 0, doi: true, cong: {}, viec: [] };
	if (bac > 1) {
		var g = NGOAI[k];
		bo = bo || { ten: f.ten, he: g[0], chieu: g[1], luat: "" };
		s.q[i].ten = bo.ten; s.q[i].he = bo.he; s.q[i].chieu = bo.chieu; s.q[i].luat = bo.luat; s.q[i].phu = bo.phu || "";
		if (bo.hinh) { s.q[i].r = bo.r; s.q[i].spd = bo.luat === "cam" ? 0 : 62; s.q[i].bo = { ten: bo.ten, h: bo.hinh, to: bo.to, bong: bo.bong ? 1 : 0, he: bo.he, tich: bo.tich }; }
		if (bo.luat === "khien") CHIEU.khien(s, s.q[i]);
	}
	if (bac < 2 || !bo.hinh) s.ev.push(["q", vdTheQ(s.q[i])]);
	return s.q[i];
}
function vdHang(s) {           // chon cho dat hang: cho trong, xa cong va xa nhau nhat
	var V = s.V, n = V.p >= 0 ? 3 : V.hang ? V.hang.length : 2, ds = [], ung = s.b.cho.map(function (p) { return { x: p[0], y: p[1] }; });      // cho thoang do gop_vung_du.py chon san
	for (var j = 0; j < n; j++) {
		var tot = null, xa = -1;
		ung.forEach(function (p) {
			var m = ds.reduce(function (x, o) { return Math.min(x, vdXa(p, o)); }, vdXa(p, { x: s.b.dau[0], y: s.b.dau[1] }));
			if (m > xa) { xa = m; tot = p; }
		});
		ds.push(tot);
	}
	if (V.p >= 0) {      // pho ban: ba cho, gan cong truoc xa cong sau
		s.cho = ds.sort(function (x, y) { return vdXa(x, { x: s.b.dau[0], y: s.b.dau[1] }) - vdXa(y, { x: s.b.dau[0], y: s.b.dau[1] }); });
		s.hang = [];
		s.pb = { chang: 0, con: 0, boss: 0, dau: 0, het: 0, xong: 0, n: 0, cu: {}, tk: {} };      // tk: cong suc tung nguoi de tong ket; cu: mang va com cua nguoi da roi phong, vao lai khong duoc phat moi
		return;
	}
	s.hang = ds.map(function (p, j) { return { x: p.x, y: p.y, b: V.hang ? 2 : 1, k: V.hang ? V.hang[j] : s.b.quai[(j + 1) % s.b.quai.length], ra: (V.hang ? 10 + 15 * j : 15 + 20 * j) * VDN, q: 0 }; });
}
function vdTheH(s) { return s.hang.map(function (h) { return { k: h.k, x: Math.round(h.x), y: Math.round(h.y), con: h.q ? 0 : Math.max(1, Math.ceil((h.ra - s.t) / VDN)) }; }); }
// ---------- bo may chieu boss: dung chung cho chua hang, boss the gioi va 30 boss pho ban ----------
// Moi chieu deu bao truoc (nguoi choi thay hinh do tren dat), het nhip moi trung; ne hoac chay ra la khoi.
// Vung nguy hiem: {kd: v vong | t vach | k quat | o vanh khan | z ca san tru cho an toan, ...}. p: vung chay lai duoi dat.
function vdTrongVung(v, p) {
	var dx = p.x - v.x, dy = p.y - v.y, d = Math.sqrt(dx * dx + dy * dy);
	if (v.kd === "v") return d < v.r;
	if (v.kd === "o") return d > v.r1 && d < v.r;
	if (v.kd === "z") return d < v.r && !v.an.some(function (a) { return vdXa({ x: a[0], y: a[1] }, p) < a[2]; });
	if (v.kd === "t") { var doc_ = dx * Math.cos(v.g) + dy * Math.sin(v.g), ngang = Math.abs(dy * Math.cos(v.g) - dx * Math.sin(v.g)); return doc_ > -6 && doc_ < v.dai && ngang < v.rong; }
	var l = Math.abs(Math.atan2(dy, dx) - v.g) % 6.2832;      // k: quat
	return d < v.r && Math.min(l, 6.2832 - l) < v.nua;
}
function vdBay(s, v, cho, tre, don, q, them) {      // sau `cho` nhip thi hien, them `tre` nhip nua thi trung
	v.bat = s.t + cho; v.t = v.bat + tre; v.tre = tre; v.don = don; v.q = q; v.them = them || null;
	s.vg.push(v);
}
function vdHien(s, v) {
	var R = Math.round, g = Math.round((v.g || 0) * 100) / 100, t = v.tre / VDN;
	v.hien = true;
	s.ev.push(v.kd === "v" ? ["v", R(v.x), R(v.y), R(v.r), t] : v.kd === "o" ? ["o", R(v.x), R(v.y), R(v.r1), R(v.r), t] : v.kd === "t" ? ["t", R(v.x), R(v.y), g, R(v.dai), R(v.rong), t] :
		v.kd === "k" ? ["k", R(v.x), R(v.y), R(v.r), g, v.nua, t] : ["z", R(v.x), R(v.y), R(v.r), v.an.map(function (a) { return [R(a[0]), R(a[1]), R(a[2])]; }), t]);
}
function vdSan(s, x, y, r, giay, don, q) {      // vung chay lai duoi dat: dung trong thi moi nua giay mat mau
	s.sa.push({ x: x, y: y, r: r, het: s.t + giay * VDN, don: don, q: q });
	s.ev.push(["p", Math.round(x), Math.round(y), Math.round(r), giay]);
}
function vdNguoiGan(s, q, xa) {
	var ds = [];
	for (var i in s.ng) if (s.ng[i].hp > 0 && !vdLanh(s, s.ng[i]) && vdXa(q, s.ng[i]) < xa) ds.push(s.ng[i]);
	return ds;
}
function vdDay(s, a, x, y, d) {      // day ra (d > 0) hoac hut vao (d < 0) so voi diem x, y; may khach phai theo
	if (a.ne > s.t) return;
	var g = Math.atan2(a.y - y, a.x - x), l = d < 0 ? Math.min(-d, Math.max(0, vdXa(a, { x: x, y: y }) - 16)) * -1 : d;
	vdDi(s, a, a.x + Math.cos(g) * l, a.y + Math.sin(g) * l);
	a.doi = a.lech = true;
}
function vdGoi(s, q, n, k, xa) {
	var i, co = 0;
	for (i in s.q) if (s.q[i].con === q.i) co++;
	for (var j = 0; j < n && co < 8; j++, co++) {
		var m = vdQuai(s, 0, k || q.phu || s.b.quai[0], { x: q.x + Math.random() * 2 * xa - xa, y: q.y + Math.random() * 2 * xa - xa });
		if (vdDac(s, m.x, m.y)) { m.x = q.x; m.y = q.y; }
		m.nx = m.x; m.ny = m.y; m.hp = m.max = Math.max(8, Math.round(m.hp * 0.45)); m.th = q.th; m.con = q.i;
	}
}
// Moi ham: (s, q, th, n, D) -> so nhip boss ban ra chieu. D: don goc; th: nguoi dang bi nham.
var CHIEU = {
	giam: function (s, q, th, n, D) {      // nhay len roi giam xuong dung cho nguoi dung, n lan
		for (var i = 0; i < (n || 1); i++) q.viec.push([s.t + i * 11, function () {
			var x = s.ng[q.th] || th, o = vdLanh(s, x) ? q : x;
			vdBay(s, { kd: "v", x: o.x, y: o.y, r: 44 }, 0, 10, D * 1.2, q, { nhay: 1 });
		}]);
		return (n || 1) * 11 + 4;
	},
	quet: function (s, q, th, n, D) { vdBay(s, { kd: "k", x: q.x, y: q.y, r: q.r + 62, g: Math.atan2(th.y - q.y, th.x - q.x), nua: 1.15 }, 0, 8, D * 1.2, q); return 12; },
	lao: function (s, q, th, n, D) {       // lao theo vach thang, het vach thi dung o cuoi vach
		for (var i = 0; i < (n || 1); i++) q.viec.push([s.t + i * 12, function () {
			var x = s.ng[q.th] || th, g = Math.atan2(x.y - q.y, x.x - q.x), d = Math.min(230, vdXa(q, x) + 60);
			vdBay(s, { kd: "t", x: q.x, y: q.y, g: g, dai: d, rong: q.r + 6 }, 0, 8, D * 1.3, q, { lao: 1 });
		}]);
		return (n || 1) * 12 + 3;
	},
	bien: function (s, q, th, n, D) {      // bien mat, hien ra sau lung
		for (var i = 0; i < (n || 1); i++) q.viec.push([s.t + i * 14, function () {
			var x = s.ng[q.th] || th, g = Math.random() * 6.283, p = { x: x.x + Math.cos(g) * 34, y: x.y + Math.sin(g) * 34 };
			if (vdLanh(s, x) || vdDac(s, p.x, p.y)) p = { x: q.x, y: q.y };
			s.ev.push(["y", q.i, "bien", 0.7]);
			q.an = s.t + 7;
			vdBay(s, { kd: "v", x: p.x, y: p.y, r: 40 }, 3, 9, D * 1.25, q, { nhay: 1 });
		}]);
		return (n || 1) * 14 + 3;
	},
	vong: function (s, q, th, n, D) {      // song lan ra: ba vanh, chen vao giua hai vanh
		for (var i = 0; i < 3; i++) vdBay(s, { kd: "o", x: q.x, y: q.y, r1: 20 + i * 52, r: 58 + i * 52 }, i * 6, 9, D, q);
		return 24;
	},
	hut: function (s, q, th, n, D) {       // keo ca san vao roi no quanh minh: phai chay nguoc
		for (var i = 0; i < 12; i++) q.viec.push([s.t + i, function () { vdNguoiGan(s, q, 210).forEach(function (a) { vdDay(s, a, q.x, q.y, -6); }); }]);
		s.ev.push(["y", q.i, "hut", 1.3]);
		vdBay(s, { kd: "v", x: q.x, y: q.y, r: q.r + 46 }, 0, 14, D * 1.7, q);
		return 18;
	},
	day: function (s, q, th, n, D) {       // thoi bay ra xa, dau nhe, dang so khi lung la vung chay
		vdBay(s, { kd: "v", x: q.x, y: q.y, r: 130 }, 0, 10, D * 0.7, q, { day: 90 });
		return 14;
	},
	mua: function (s, q, th, n, D) {       // roi dung cho tung nguoi dung, hai dot
		for (var i = 0; i < 2; i++) q.viec.push([s.t + i * 9, function () {
			vdNguoiGan(s, q, 260).forEach(function (a) {
				vdBay(s, { kd: "v", x: a.x, y: a.y, r: 28 }, 0, 9, D, q);
				vdBay(s, { kd: "v", x: a.x + Math.random() * 110 - 55, y: a.y + Math.random() * 110 - 55, r: 28 }, 2, 9, D, q);
			});
		}]);
		return 16;
	},
	nem: function (s, q, th, n, D) {       // xoe quat thanh n vach manh, chen giua hai vach
		var g = Math.atan2(th.y - q.y, th.x - q.x), lech = Math.min(0.34, 5.6 / n);
		for (var i = 0; i < n; i++) vdBay(s, { kd: "t", x: q.x, y: q.y, g: g + (i - (n - 1) / 2) * lech, dai: 220, rong: 9 }, 0, 9, D, q);
		return 13;
	},
	set: function (s, q, th, n, D) {       // ba vach day noi nhau nham vao nguoi
		for (var i = 0; i < 3; i++) q.viec.push([s.t + i * 7, function () {
			var x = s.ng[q.th] || th;
			vdBay(s, { kd: "t", x: q.x, y: q.y, g: Math.atan2(x.y - q.y, x.x - q.x), dai: 200, rong: 17 }, 0, 9, D * 1.1, q);
		}]);
		return 26;
	},
	luoi: function (s, q, th, n, D) {      // luoi vach ngang roi doc, cho trong xen ke
		var x0 = th.x - 160, y0 = th.y - 120;
		for (var i = 0; i < 5; i++) {
			vdBay(s, { kd: "t", x: x0, y: y0 + i * 60, g: 0, dai: 320, rong: 14 }, 0, 12, D, q);
			vdBay(s, { kd: "t", x: x0 + 40 + i * 60, y: y0, g: 1.5708, dai: 240, rong: 14 }, 12, 12, D, q);
		}
		return 26;
	},
	xoay: function (s, q, th, n, D) {      // luoi quay tron mot vong: chay theo chieu quay
		var g = Math.atan2(th.y - q.y, th.x - q.x) + 0.9;
		for (var i = 0; i < 9; i++) [0, 3.1416].forEach(function (nua) { vdBay(s, { kd: "t", x: q.x, y: q.y, g: g + i * 0.36 + nua, dai: 105, rong: 13 }, i * 3, 8, D * 0.9, q); });
		return 34;
	},
	vung: function (s, q, th, n, D) {      // n vung chay lai duoi dat
		for (var i = 0; i < n; i++) {
			var x = i ? q.x + Math.random() * 240 - 120 : th.x, y = i ? q.y + Math.random() * 200 - 100 : th.y;
			vdBay(s, { kd: "v", x: x, y: y, r: 26 }, i, 9, D * 0.7, q, { san: 6 });
		}
		return 14;
	},
	troi: function (s, q, th, n, D) {      // trung thi dung yen giay ruoi, boss quat theo sau
		vdNguoiGan(s, q, 230).slice(0, 2).forEach(function (a) { vdBay(s, { kd: "v", x: a.x, y: a.y, r: 24 }, 0, 8, D * 0.5, q, { troi: 1.5 }); });
		q.viec.push([s.t + 13, function () { var x = s.ng[q.th]; if (x && !vdLanh(s, x)) vdBay(s, { kd: "v", x: x.x, y: x.y, r: 34 }, 0, 11, D * 1.2, q); }]);
		return 20;
	},
	goi: function (s, q, th, n, D) { vdGoi(s, q, n + (q.b === 3 ? 1 : 0), null, 44); return 8; },
	phan: function (s, q, th, n, D) {      // hoa ra n bong giong het, danh bong thi tan ngay; than that doi cho
		vdTanBong(s, q);
		for (var i = 0; i < n; i++) {
			var g = 6.283 * i / n + Math.random(), p = { x: q.x, y: q.y };
			vdDi(s, p, q.x + Math.cos(g) * 60, q.y + Math.sin(g) * 60);
			var m = { i: s.tiep++, k: q.k, bo: q.bo, ten: q.ten, h: -1, c: q.c, x: p.x, y: p.y, nx: p.x, ny: p.y, hp: Math.round(q.max * 0.02) + 1, max: q.max, hienhp: q.hp, don: D * 0.4, spd: q.spd, r: q.r, b: 0, gia: q.i, con: q.i, th: q.th, bao: 0, cd: s.t + 10, choang: 0, doi: true, cong: {}, viec: [] };
			s.q[m.i] = m;
			s.ev.push(["q", vdTheQ(m)]);
		}
		s.ev.push(["y", q.i, "bien", 0.4]);
		g = Math.random() * 6.283;
		vdDi(s, q, q.x + Math.cos(g) * 60, q.y + Math.sin(g) * 60);
		q.doi = true;
		return 10;
	},
	khien: function (s, q, th, n, D) {     // khien: khong pha kip trong 6 giay thi no
		q.khien = Math.round(q.max * 0.05);
		q.khienHet = s.t + 6 * VDN;
		s.ev.push(["y", q.i, "khien", 6]);
		return 5;
	},
	hoi: function (s, q, th, n, D) {       // dung yen hoi mau, danh du 4% mau thi ngat
		q.hoi = s.t + 4 * VDN;
		q.ngat = q.max * 0.04;
		s.ev.push(["y", q.i, "hoi", 4]);
		return 40;
	},
	no: function (s, q, th, n, D) {        // ca san no, chi vai cho an toan
		var an = [], so_ = Math.max(1, q.no3 ? 3 - q.no3 : 3);
		for (var i = 0; i < so_; i++) { var g = 6.283 * (i + Math.random() * 0.6) / so_, p = { x: q.x, y: q.y }; vdDi(s, p, q.x + Math.cos(g) * 95, q.y + Math.sin(g) * 95); an.push([p.x, p.y, 34]); }
		if (q.luat === "neu") q.no3 = Math.min(2, (q.no3 || 0) + 1);      // cho bong neu cu it dan
		vdBay(s, { kd: "z", x: q.x, y: q.y, r: 240, an: an }, 0, 20, D * 2, q);
		return 24;
	}
};
function vdTanBong(s, q) { for (var i in s.q) if (s.q[i].gia === q.i) { delete s.q[i]; s.ev.push(["c", Number(i), 0]); } }
// Net rieng cua tung boss, cong them vao chieu
var LUAT_LOI = { giap: "Giáp dày. Chờ nó ra chiêu xong, lúc hở hãy đánh.", cuong: "Càng mất máu càng hung.", bay: "Có đàn đi cùng thì khó đau. Dọn đàn trước.", khien: "Có khiên. Phá khiên trước khi nó nổ.", ne: "Hay lách đòn. Đánh lúc nó đang ra chiêu.",
	songlai: "Ngã rồi còn dậy một lần.", hutmau: "Đánh trúng ai là hút máu người đó.", hoi: "Không bị đánh thì tự lành.", bayluon: "Bay cao khó trúng. Ra chiêu xong nó đậu xuống.", chia: "Mất máu thì tách bóng.", tui: "Trúng đòn là bị nó lấy mất cơm.",
	cam: "Mọc rễ một chỗ, đứng xa cũng bị vươn tới.", nong: "Đứng sát là bỏng.", doihe: "Lúc sáng đỏ thì đánh vào bị dội lại.", neu: "Chỗ trốn mỗi lần một ít đi." };
function vdLuatNhip(s, q) {    // moi nhip cua boss co luat
	var l = q.luat, ti = q.hp / q.max;
	if (l === "chia" && (q.chia || 0) < (ti < 0.3 ? 2 : ti < 0.6 ? 1 : 0)) { q.chia = (q.chia || 0) + 1; CHIEU.phan(s, q, null, 2, q.don); }
	if (l === "hoi" && s.t % VDN === 0 && s.t - (q.dau || 0) > 25 && q.hp < q.max) { q.hp = Math.min(q.max, q.hp + q.max * 0.01); q.doi = true; }
	if (l === "nong" && s.t % VDN === 0) vdNguoiGan(s, q, q.r + 34).forEach(function (a) { vdTrung(s, a, q.don * 0.18, q, false); });
	if (l === "doihe" && s.t >= (q.dh || 0)) { q.do_ = !q.do_; q.dh = s.t + (q.do_ ? 35 : 80); if (q.do_) s.ev.push(["y", q.i, "doi", 3.5]); }
	if (q.hoi && s.t % 5 === 0) { if (s.t >= q.hoi) q.hoi = 0; else { q.hp = Math.min(q.max, q.hp + q.max * 0.01); q.doi = true; } }
	if (q.khien > 0 && s.t >= q.khienHet) { q.khien = 0; s.ev.push(["y", q.i, "vo", 0]); vdBay(s, { kd: "v", x: q.x, y: q.y, r: 150 }, 0, 9, q.don * 1.6, q); }
}
function vdLuatDon(s, a, q, d) {     // sua sat thuong nguoi choi danh vao boss; 0 = khong an thua
	var l = q.luat, dang = s.t < (q.ban || 0), ho = s.t < (q.ho || 0);
	q.dau = s.t;
	if (q.khien > 0) { q.khien -= d; if (q.khien <= 0) { q.khien = 0; q.ho = s.t + 30; q.choang = s.t + 20; s.ev.push(["y", q.i, "ho", 3]); } return 0; }
	if (q.hoi) { q.ngat -= d; if (q.ngat <= 0) { q.hoi = 0; q.choang = s.t + 15; q.ban = 0; s.ev.push(["y", q.i, "ho", 1.5]); } }
	if (l === "giap" && !ho) d *= 0.6;
	if (l === "bayluon" && !ho) d *= 0.55;
	if (l === "ne" && !dang && !ho && Math.random() < 0.25) { s.ev.push(["y", q.i, "ne", 0]); return 0; }
	if (l === "bay") { var n = 0; for (var i in s.q) if (s.q[i].con === q.i) n++; d *= 1 - Math.min(0.6, n * 0.15); }
	if (l === "doihe" && q.do_) { vdTrung(s, a, d * 0.12, q, false); d *= 0.5; }
	return Math.max(1, Math.round(d * (ho ? 1.25 : 1)));
}
function vdLuatTrung(s, a, q, d) {   // boss vua danh trung nguoi
	if (q.luat === "hutmau") { q.hp = Math.min(q.max, q.hp + q.max * 0.012); q.doi = true; }
	if (q.luat === "tui" && a.com > 0 && Math.random() < 0.5) { a.com--; s.rieng = (s.rieng || []).concat([[a, "Bị móc mất một phần cơm!"]]); }
}
function vdChieu(s, q, th) {
	var ti = q.hp / q.max, gap = ti < 0.5, hung = q.luat === "cuong" ? 0.55 + 0.45 * ti : 1, c;
	do c = q.chieu[Math.floor(Math.random() * q.chieu.length)]; while (q.chieu.length > 1 && c === q.truoc);
	q.truoc = c;
	var bn = CHIEU[c[0]](s, q, th, c[2].n || 0, q.don * (q.dien ? 1.5 : 1));
	s.ev.push(["f", q.i, c[1]]);
	q.ban = s.t + bn;
	q.ho = 0;
	q.ch = q.ban + Math.round((gap ? 17 : 26) * hung);
	q.cho_ho = q.luat === "giap" || q.luat === "bayluon";
}
function vdBossNhip(s, q) {          // tra ve true neu boss dang ban, khong di dau ca
	vdLuatNhip(s, q);
	q.viec = q.viec.filter(function (v) { if (s.t < v[0]) return true; if (q.hp > 0) v[1](); return false; });
	if (q.cho_ho && s.t >= q.ban) { q.cho_ho = false; q.ho = s.t + 22; q.choang = s.t + 12; s.ev.push(["y", q.i, "ho", 2.2]); }
	return s.t < (q.ban || 0);
}
function vdNguyHiem(s) {             // cac vong da bao: toi gio thi trung
	s.vg = s.vg.filter(function (v) {
		if (v.q.hp <= 0 || !s.q[v.q.i]) return false;
		if (!v.hien && s.t >= v.bat) vdHien(s, v);
		if (s.t < v.t) return true;
		var q = v.q, t = v.them || {};
		if (t.nhay) { vdDi(s, q, v.x, v.y); if (vdXa(q, v) > 12 && !vdDac(s, v.x, v.y)) { q.x = v.x; q.y = v.y; } q.doi = true; }
		if (t.lao) { var p = { x: q.x, y: q.y }; vdDi(s, p, v.x + Math.cos(v.g) * v.dai, v.y + Math.sin(v.g) * v.dai); if (!vdLanh(s, p)) { q.x = p.x; q.y = p.y; } q.doi = true; }
		for (var n in s.ng) {
			var a = s.ng[n];
			if (vdLanh(s, a) || a.hp <= 0 || !vdTrongVung(v, a)) continue;
			var h0 = a.hp;
			vdTrung(s, a, v.don, q, false);
			if (a.hp >= h0) continue;
			vdLuatTrung(s, a, q, h0 - a.hp);
			if (t.day) vdDay(s, a, v.x, v.y, t.day);
			if (t.troi) { a.troi = s.t + t.troi * VDN; a.lech = true; s.ev.push(["e", a.so, t.troi]); }
		}
		if (t.san) vdSan(s, v.x, v.y, v.r, t.san, v.don * 0.45, q);
		return false;
	});
	s.sa = s.sa.filter(function (v) {
		if (s.t >= v.het || !s.q[v.q.i]) return false;
		if (s.t % 5 === 0) for (var n in s.ng) if (!vdLanh(s, s.ng[n]) && vdXa(v, s.ng[n]) < v.r) vdTrung(s, s.ng[n], v.don, v.q, false);
		return true;
	});
}
// ---------- pho ban: ba chang, moi chang don quai roi gap boss; khong danh nhau, khong mat do ----------
var PB_MANG = 3, PB_NGUOI = 4, PB_GIAY = 900;
var PB_MAU = [1, 1, 1.55, 2.4, 3.25];      // mau boss theo so nguoi; hai nguoi nhe hon chia deu, vi mot nguoi nga la mat nua suc
function pbQuai(s) {
	var c = s.cho[s.pb.chang];
	s.pb.con = 0;
	for (var i = 0; i < 7; i++) {
		var g = 6.283 * i / 7, p = { x: c.x, y: c.y };
		vdDi(s, p, c.x + Math.cos(g) * 60, c.y + Math.sin(g) * 50);
		vdQuai(s, 0, null, p).pb = 1;
		s.pb.con++;
	}
	pbTin(s);
}
function pbTin(s) { s.ev.push(["r", s.pb.chang, s.pb.con, Math.max(0, Math.ceil((s.pb.het - s.t) / VDN)), s.pb.xong ? 1 : 0]); }
function pbBoss(s) {
	var b = PHO_BAN[s.V.p].boss[s.pb.chang], n = pbMau(s, vdNguoi(s) || 1), c = s.V.cap + 2 + s.pb.chang * 2, o = s.cho[s.pb.chang];
	var q = vdQuai(s, 2, b.hinh, { x: o.x, y: o.y }, -1, b);
	q.c = c;
	q.hp = q.max = Math.round(125 * (12 + 1.6 * c) * [1, 1.25, 1.7][s.pb.chang] * n);
	q.don = (11 + 0.75 * c) * [1, 1.1, 1.25][s.pb.chang];
	s.pb.boss = q.i;
	s.pb.n = n;
	s.pb.dien = s.t + 240 * VDN;
	s.ev.push(["q", vdTheQ(q)]);
	s.nhan = (s.nhan || []).concat([b.ten + ": " + LUAT_LOI[b.luat]]);
}
function pbHa(s, q, a) {          // boss nga: ai co mat cung co ruong rieng; luot dau trong ngay thi ruong day
	var ch = s.pb.chang, c = s.V.cap, bac = c < 12 ? [2, 3] : c < 28 ? [3, 3] : [3, 4], ngay = ngayNay(), n = vdNguoi(s);
	for (var id in s.ng) {
		if (s.ng[id].may) continue;
		var e = s.ng[id], pb = e.v.pb && e.v.pb.ngay === ngay ? e.v.pb : { ngay: ngay, da: {} }, kh = s.V.p + ":" + ch, dau = !pb.da[kh];
		if (!q.cong[id] || q.cong[id] < q.max * 0.1 / n) continue;
		pb.da[kh] = (pb.da[kh] || 0) + 1;
		e.v.pb = pb;
		e.v.boss++;
		viecCong(s, e, (n > 1 ? ["pboss", "cboss"] : ["pboss"]).concat(ch < 2 ? [] : n > 1 ? ["pho", "cpho"] : ["pho"]));
		vdCong(s, e, (8 + 3 * q.c) * 1.6 * (dau ? 14 : 7));
		e.v.xu += Math.round((60 + 9 * q.c) * (dau ? 1 : 0.5));
		var ds = [], u = Math.random();
		if (dau || u < 0.5) ds.push(vdGieo(s.do, ch === 2 && c >= 28 && Math.random() * 100 < (dau ? 5 : 2) + (c - 28) * 0.15 ? 5 : ch === 2 || Math.random() < 0.3 ? bac[1] : bac[0]));
		if (ch === 2 && dau) ds.push(vdGieo(s.do, bac[1]));
		ds.forEach(function (k) { var m = vdMon(s, k); if (e.tui.length < VD_TUI) e.tui.push(m); else vdTha(s, e.x, e.y, m, 0, id); s.ev.push(["m", e.so, k]); });
		if (ch === 2) {
			var giay = Math.round((s.t - s.pb.dau) / VDN), k = e.v.pbk || [0, 0];      // ky luc: pho ban sau nhat, roi toi nhanh nhat
			if (s.V.p + 1 > k[0] || s.V.p + 1 === k[0] && giay < k[1]) e.v.pbk = [s.V.p + 1, giay];
		}
		e.minh = true;
	}
	s.pb.boss = 0;
	for (id in s.ng) { s.ng[id].hp = s.ng[id].cs.max; s.ng[id].com = Math.max(s.ng[id].com, 2); s.ng[id].nga = Math.max(0, s.ng[id].nga - 1); s.ng[id].doi = s.ng[id].minh = true; }      // qua chang: lanh het, them mot mang, co lai hai phan com
	for (id in s.pb.cu) if (!s.ng[id]) { s.pb.cu[id].nga--; s.pb.cu[id].nga = Math.max(0, s.pb.cu[id].nga); s.pb.cu[id].hp = 1e9; (s.moLai = s.moLai || []).push(id); }      // ban trong phong qua chang: nguoi het mang duoc vao lai voi mot mang
	if (ch < 2) { s.pb.chang++; pbQuai(s); s.nhan = (s.nhan || []).concat(["Qua chặng " + (ch + 1) + "! Đi theo mũi tên."]); }
	else { s.pb.xong = s.t + 20 * VDN; pbTin(s); s.nhan = (s.nhan || []).concat(["Phá xong " + s.V.ten + " trong " + Math.round((s.t - s.pb.dau) / VDN) + " giây!"]); }
}
function pbNhip(s) {
	var pb = s.pb;
	if (!pb.dau) { if (!Object.keys(s.ng).length) return; pb.dau = s.t; pb.het = s.t + PB_GIAY * VDN; pbQuai(s); }
	if (pb.xong) return;
	if (!pb.boss && s.t % 5 === 0) {
		var n = 0;
		for (var i in s.q) if (s.q[i].pb) n++;
		if (n !== pb.con) { pb.con = n; pbTin(s); }
		if (n === 0) pbBoss(s);
	}
	var co = vdNguoi(s) && pbMau(s, vdNguoi(s)), qb = s.q[pb.boss];
	if (qb && qb.hp > 0 && co && co !== pb.n) {      // co nguoi vao hay roi giua tran: mau boss theo so nguoi, giu nguyen phan tram
		var f = co / pb.n;
		qb.hp = Math.max(1, Math.round(qb.hp * f)); qb.max = Math.round(qb.max * f);
		for (var z in qb.cong) qb.cong[z] *= f;
		pb.n = co;
		qb.doi = true;
		s.ev.push(["mm", qb.i, qb.max]);
	}
	if (pb.boss && s.q[pb.boss] && !s.q[pb.boss].dien && s.t > pb.dien) { s.q[pb.boss].dien = 1; s.nhan = (s.nhan || []).concat([s.q[pb.boss].ten + " nổi điên! Đòn đau gấp rưỡi."]); }
	if (s.t % 100 === 0) pbTin(s);
}
function vdHaBoss(s, q, a) {
	var V = s.V, phan = [], id, e, i, bac = V.boss || [2, 3];
	for (id in q.cong) if (s.ng[id] && q.cong[id] >= q.max * (q.b === 3 ? 0.02 : 0.05)) phan.push([s.ng[id], q.cong[id] / q.max]);
	phan.forEach(function (x) {       // phan cong: vao thang tui, khong ai cuop duoc luc nhat
		e = x[0];
		e.v.boss++;
		if (q.b === 1) viecCong(s, e, ["dan"]);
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
		s.nhan = (s.nhan || []).concat([a.ten + " hạ được " + s.quaiB[q.k].ten + "! Gùi Báu rơi xuống đất."]);
		if (q.b === 3) s.baoTo = a.ten + " vừa hạ được Phạm Nhan ở Núi Bất Chu!";
	}
	for (i in s.q) if (s.q[i].con === q.i) { delete s.q[i]; s.ev.push(["c", Number(i), 0]); }
	if (q.h >= 0) { s.hang[q.h].q = 0; s.hang[q.h].ra = s.t + VD_BOSS[q.b] * VDN; s.ev.push(["g", vdTheH(s)]); }
	if (q.b === 3) s.tgq = 0;
}
function vdTheQ(q) { return { i: q.i, k: q.k, c: q.c, x: Math.round(q.x), y: Math.round(q.y), hp: q.hienhp || q.hp, max: q.max, b: q.gia ? 2 : q.b, bo: q.bo, he: q.he, h2: q.h2 || 0, kh: q.khien > 0 ? 1 : 0 }; }
function vdThe(a) { return { so: a.so, id: a.id, ten: a.ten, nv: a.nv, cap: a.cs.cap, x: Math.round(a.x), y: Math.round(a.y), h: a.h, di: a.di, hp: Math.ceil(a.hp), max: a.cs.max, chuoi: a.chuoi, gui: a.gui ? 1 : 0, tl: a.tl ? a.tl.ten : "", to: a.to }; }
function vdXin(ctx, logger, nk, dp, tick, st, p, meta) {
	var s = VDG.lay(ctx);
	if (s.ng[p.userId]) return { state: st, accept: true };                // quay lai than con dung trong tran
	if (vdNguoi(s) >= (s.pb ? PB_NGUOI : VD_NGUOI) || s.pb && s.pb.xong) return { state: st, accept: false, rejectMessage: "Kênh đầy." };
	var x = docHt(nk, p.userId);
	if (x.v.tran && x.v.tran !== ctx.matchId && dangTran(nk, x.v)) return { state: st, accept: false, rejectMessage: "Đang ở vùng khác." };
	if (capTu(x.v.exp) < s.V.tu) return { state: st, accept: false, rejectMessage: "Chưa đủ cấp." };
	if (s.pb && s.pb.cu[p.userId] && s.pb.cu[p.userId].nga >= PB_MANG) return { state: st, accept: false, rejectMessage: "Hết mạng." };
	return { state: st, accept: true };
}
// ---------- tro thu may: chi o phong do Tim ban ghep, cho du ba bong nguoi. Nguoi that vao thi nhuong cho, nguoi that roi thi vao thay. ----------
// Tro thu nam trong s.ng nhu nguoi choi (quai duoi theo, trung don, may khach ve nhu dong doi) nhung khong co p, khong ghi kho, khong nhan gi ca.
// Suc co y kem nguoi that: do thap mot bac, don x MAY.don, ne duoc MAY.ne; khong tu khai chien ma chi danh cung nguoi.
var MAY = { du: 3, don: 0.6, ne: 0.7, mau: 0.3, cho: 80, ten: ["Tễu", "Cuội", "Bờm"], nv: ["can", "sen", "lua"] };
function vdNguoi(s) { return Object.keys(s.ng).filter(function (k) { return !s.ng[k].may; }).length; }
function pbMau(s, n) { return PB_MAU[Math.min(PB_NGUOI, n)] + MAY.mau * (Object.keys(s.ng).length - n); }
function vdMayThem(s, dp) {
	var j = 0;
	while (s.ng["may:" + j]) j++;
	var c = s.V.cap + 2, bac = c < 9 ? 1 : c < 30 ? 2 : 3, mac = {}, goc = Math.random() * 6.283, ten = MAY.ten[j % 3] + " (máy)", chu = null;
	VD_O.forEach(function (o) {
		var ds = Object.keys(s.do).filter(function (k) { return s.do[k].o === (o === "nhan2" ? "nhan" : o) && s.do[k].cap === bac; });
		mac[o] = ds.length ? vdMon(s, ds[Math.floor(Math.random() * ds.length)], 2) : null;
	});
	for (var k in s.ng) if (!s.ng[k].may && s.ng[k].hp > 0) chu = s.ng[k];
	var v = htMoi();
	v.exp = tongExp(c) + 1;
	v.mac = mac;
	var a = { may: 1, so: s.tiep++, id: "may:" + j, ten: ten, nv: MAY.nv[j % 3], v: v, tl: null, to: "", cs: chiSo(s.do, v), x: chu.x, y: chu.y, h: 0, di: 0, luc: 0, tui: [], com: 3, cd: {}, ne: 0, ve: 0, danh: 0, chuoi: 0, nga: 0, troi: 0, doi: true, roi: 1e12, luu: 1e12, dau: { xu: 0, exp: 0, t: s.t }, ket: 0, vong: 0 };
	a.cs.don *= MAY.don;
	a.hp = a.cs.max;
	a.tk = s.pb.tk[a.id] = s.pb.tk[a.id] || { ten: ten, st: 0, ha: 0 };
	vdDi(s, a, a.x + Math.cos(goc) * 26, a.y + Math.sin(goc) * 26);
	s.ng[a.id] = a;
	var all = [];
	for (k in s.ng) if (s.ng[k].p) all.push(s.ng[k].p);
	if (all.length) dp.broadcastMessage(21, JSON.stringify(vdThe(a)), all, null, true);
}
function vdMayNhip(s, dp, ra) {
	var m = s.pb.may, n = vdNguoi(s), co = Object.keys(s.ng).filter(function (k) { return s.ng[k].may; });
	if (n !== m.n) { m.n = n; m.cho = s.t + MAY.cho; }      // vua co nguoi vao hay roi: doi mot chut xem con ai toi nua khong
	var can = n ? Math.max(0, MAY.du - n) : 0;
	while (co.length > can) {
		var b = s.ng[co.pop()];
		if (n) s.nhan = (s.nhan || []).concat([b.ten + " nhường chỗ cho người mới."]);
		ra.push(b.so);
		delete s.ng[b.id];
	}
	if (n && !s.pb.xong && s.t >= m.cho && s.t % 10 === 0 && co.length < can - m.het) vdMayThem(s, dp);
	co.forEach(function (k) { if (s.ng[k] && s.ng[k].hp > 0) vdMayNghi(s, s.ng[k]); });
}
function vdMayNguy(s, a, p) {      // cho p co sap trung don khong; moi don chi tung mot lan xem co ne kip khong, thay roi mot nhip moi chay
	var i, v, q, thay = function (o, het) {
		var k = a.id + ":" + het;
		o.mayNe = o.mayNe || {};
		if (o.mayNe[k] === undefined) o.mayNe[k] = Math.random() < MAY.ne ? s.t + 2 + Math.floor(Math.random() * 4) : 1e12;
		return s.t >= o.mayNe[k];
	};
	for (i = 0; i < s.vg.length; i++) { v = s.vg[i]; if (v.hien && thay(v, 0) && vdTrongVung(v, p)) return v.t - s.t; }
	for (i = 0; i < s.sa.length; i++) if (vdXa(s.sa[i], p) < s.sa[i].r + 4) return 9;
	for (i in s.q) { q = s.q[i]; if (q.b && q.bao && thay(q, q.bao) && vdXa(q, p) < q.r + 48) return q.bao - s.t; }
	return -1;
}
function vdMayBuoc(s, a, p, xa) {
	var d = vdXa(a, p), l = Math.min(d, 12.5 * a.cs.toc), gx = (p.x - a.x) / Math.max(1, d), gy = (p.y - a.y) / Math.max(1, d), x = a.x, y = a.y, t;
	if (a.troi > s.t || d < 1) { a.di = 0; return; }
	if (a.vong > s.t) { t = gx; gx = -gy * a.ben + gx * 0.3; gy = t * a.ben + gy * 0.3; }      // vuong goc: di vong ngang mot doan
	vdDi(s, a, a.x + gx * l, a.y + gy * l);
	if (Math.abs(a.x - x) + Math.abs(a.y - y) < 3) { if (++a.ket % 4 === 0) { a.vong = s.t + 7; a.ben = a.ket % 8 ? 1 : -1; } } else if (a.vong <= s.t) a.ket = Math.max(0, a.ket - 1);
	a.h = Math.abs(gx) > Math.abs(gy) ? (gx < 0 ? 3 : 1) : gy < 0 ? 2 : 0;
	a.di = 1;
	a.doi = true;
}
function vdMayNghi(s, a) {
	var chu = null, l = 1e9, i, d, q, dich = null, nguy = vdMayNguy(s, a, a);
	if (a.di) { a.di = 0; a.doi = true; }
	if (nguy >= 0) {      // tim cho an toan gan nhat
		var tot = null;
		for (var r = 16; r <= 150 && !tot; r += r < 60 ? 16 : 30) for (var g = 0; g < 12 && !tot; g++) {
			var o = { x: a.x + Math.cos(g * 0.5236 + a.so) * r, y: a.y + Math.sin(g * 0.5236 + a.so) * r };
			if (!vdDac(s, o.x, o.y) && vdMayNguy(s, a, o) < 0) tot = o;
		}
		if (tot) vdMayBuoc(s, a, tot);
		if (nguy <= 3) vdNgon(s, a, { a: "ne", g: 0 });
		return;
	}
	for (i in s.ng) if (!s.ng[i].may && s.ng[i].hp > 0 && (d = vdXa(a, s.ng[i])) < l) { l = d; chu = s.ng[i]; }
	if (!chu) return;
	if (l > 420 || a.ket > 24 && l > 60) {      // lac hay ket: ve canh nguoi gan nhat
		a.x = chu.x; a.y = chu.y; a.ket = 0; a.doi = true;
		return;
	}
	if (a.hp < a.cs.max * 0.4) vdNgon(s, a, { a: "an" });
	l = 1e9;
	for (i in s.q) {
		q = s.q[i];
		d = vdXa(q, chu);
		if (d > 240 || !q.th && q.hp >= q.max && d > 120) continue;
		d = vdXa(q, a) + (q.b ? 40 : 0);
		if (d < l) { l = d; dich = q; }
	}
	if (dich) {
		d = vdXa(a, dich);
		if (d < 38 + dich.r) {
			var goc = Math.atan2(dich.y - a.y, dich.x - a.x);
			vdNgon(s, a, { a: "chieu", g: goc });
			vdNgon(s, a, { a: "danh", g: goc });
		} else vdMayBuoc(s, a, dich);
	} else if (vdXa(a, chu) > 44) vdMayBuoc(s, a, chu);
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
			a = { so: s.tiep++, id: p.userId, ten: tenCua(nk, p.userId), nv: t ? t.value.nv || "khoi" : "khoi", v: x.v, tl: tlCua(nk, p.userId), to: ((toCua(nk, p.userId) || {}).id || "").substr(0, 8), cs: cs, hp: cs.max, x: s.b.dau[0], y: s.b.dau[1], h: 0, di: 0, luc: 0, tui: [], com: 3, cd: {}, ne: 0, ve: 0, danh: 0, tk: { ten: tenCua(nk, p.userId), st: 0, ha: 0 }, dau: { xu: x.v.xu, exp: x.v.exp, t: s.t }, chuoi: 0, nga: 0, troi: 0, doi: true, minh: true, roi: 0, luu: s.t };
			if (s.pb) a.tk = s.pb.tk[p.userId] = s.pb.tk[p.userId] || a.tk;
			if (s.pb && s.pb.cu[p.userId]) { a.nga = s.pb.cu[p.userId].nga; a.com = s.pb.cu[p.userId].com; a.hp = Math.min(a.hp, Math.max(1, s.pb.cu[p.userId].hp)); }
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
		dp.broadcastMessage(20, JSON.stringify({ toi: vdThe(a), z: s.z, kenh: s.kenh, lanh: VD_LANH, ma: s.ma, pho: s.pb ? { p: s.V.p, chang: s.pb.chang, con: s.pb.con, het: s.pb.dau ? Math.ceil((s.pb.het - s.t) / VDN) : PB_GIAY, cho: s.cho.map(function (c) { return [Math.round(c.x), Math.round(c.y)]; }) } : null, ds: ds, q: qs, dat: dat, hang: vdTheH(s) }), [p], null, true);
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
// ---------- viec trong ngay: ba viec, ca may chu giong nhau de con ru nhau; lam ngay trong tran, xong la nhan, khong phai bam ----------
// Khong co chuoi diem danh, bo ngay nao cung khong mat gi. Dong doi dung gan cung duoc tinh khi mot nguoi ha quai; boss thi phai gop cong.
var VIEC = [
	[{ k: "quai", n: 60, t: "Hạ 60 quái ở Vùng Dữ" }, { k: "dan", n: 3, t: "Hạ 3 con đầu đàn ở map thường" }],
	[{ k: "pboss", n: 3, t: "Hạ 3 boss phó bản" }, { k: "pho", n: 1, t: "Phá trọn một phó bản" }],
	[{ k: "cboss", n: 2, t: "Cùng đồng đội hạ 2 boss phó bản" }, { k: "cquai", n: 40, t: "Cùng đồng đội hạ 40 quái" }, { k: "cpho", n: 1, t: "Cùng đồng đội phá trọn một phó bản" }]
];
function ngayNay() { return Math.floor((Date.now() + 25200000) / 86400000); }      // sang ngay luc nua dem gio Viet Nam
function viecCua(ngay) { return [VIEC[0][ngay % 2], VIEC[1][Math.floor(ngay / 2) % 2], VIEC[2][ngay % 3]]; }
function viecLay(v, ngay) { return v.viec && v.viec.ngay === ngay ? v.viec : { ngay: ngay, d: [0, 0, 0] }; }
function viecThuong(v) { var c = capTu(v.exp); return { xu: 100 + 12 * c, exp: Math.round((tongExp(c + 1) - tongExp(c)) * 0.12) }; }
function viecXem(v) {
	var ngay = ngayNay(), x = viecLay(v, ngay), t = viecThuong(v);
	return { ds: viecCua(ngay).map(function (y, i) { return { t: y.t, c: x.d[i], n: y.n }; }), xu: t.xu, exp: t.exp };
}
function viecCong(s, a, ks) {
	var ngay = ngayNay(), x = viecLay(a.v, ngay), ds = viecCua(ngay);
	ds.forEach(function (y, i) {
		if (ks.indexOf(y.k) < 0 || x.d[i] >= y.n) return;
		x.d[i]++;
		a.v.viec = x;
		if (x.d[i] < y.n) { if (y.n < 10) s.rieng = (s.rieng || []).concat([[a, "Việc hôm nay: " + y.t + " (" + x.d[i] + "/" + y.n + ")", 1]]); return; }
		var t = viecThuong(a.v), c = a.cs.cap, them = "";
		a.v.xu += t.xu;
		vdCong(s, a, t.exp);
		if (ds.every(function (z, j) { return x.d[j] >= z.n; })) {      // du ca ba: mot mon vao thang kho
			var m = vdMon(s, vdGieo(s.do, c < 12 ? 2 : c < 28 || Math.random() > 0.2 ? 3 : 4));
			if (a.v.kho.length < VD_KHO) { a.v.kho.push(m); s.ev.push(["m", a.so, m.id]); them = " Đủ cả ba việc: một món đồ đã vào kho!"; }
			else { a.v.xu += giaBan(m, s.do); them = " Đủ cả ba việc, kho đầy nên món thưởng đổi ra xu."; }
		}
		s.rieng = (s.rieng || []).concat([[a, "Xong việc: " + y.t + ". +" + t.xu + " xu." + them, 1]]);
		a.minh = true;
	});
}
function vdCong(s, a, exp) {
	a.v.exp = Math.min(tongExp(60), a.v.exp + Math.max(0, Math.round(exp)));
	var c = capTu(a.v.exp);
	if (c > a.cs.cap) { var h = a.hp / a.cs.max; a.cs = chiSo(s.do, a.v); a.hp = Math.min(a.cs.max, a.cs.max * h + a.cs.max * 0.3); s.ev.push(["l", a.so, c, a.cs.max]); a.doi = true; }
	a.minh = true;
}
function vdDanhQuai(s, a, q, n) {
	var chi = Math.random() < a.cs.chi, d = Math.max(1, Math.round(n * (0.9 + Math.random() * 0.2) * (chi ? 1.5 : 1)));
	if (q.luat !== undefined) d = vdLuatDon(s, a, q, d);
	if (!d) { q.th = a.id; s.ev.push(["d", "q", q.i, 0, 0, a.so]); return; }
	a.tk.st += Math.min(d, Math.max(0, q.hp));
	q.hp -= d;
	q.th = a.id;
	q.doi = true;
	q.cong[a.id] = (q.cong[a.id] || 0) + d;
	s.ev.push(["d", "q", q.i, d, chi ? 1 : 0, a.so]);
	if (q.hp > 0) return;
	if (q.gia) { delete s.q[q.i]; s.ev.push(["c", q.i, 0]); return; }
	if (q.luat === "songlai" && !q.day) {
		q.day = 1;
		q.hp = Math.round(q.max * 0.35);
		q.choang = q.ch = s.t + 25;
		s.ev.push(["y", q.i, "song", 2.5]);
		return;
	}
	delete s.q[q.i];
	s.ev.push(["c", q.i, a.so]);
	a.tk.ha++;
	if (!q.b && !q.con) {
		var gan = Object.keys(s.ng).map(function (x) { return s.ng[x]; }).filter(function (e) { return !e.may && (e === a || e.hp > 0 && (s.pb || a.to && a.to === e.to) && vdXa(e, q) < 400); });
		gan.forEach(function (e) { viecCong(s, e, gan.length > 1 ? ["quai", "cquai"] : ["quai"]); });
	}
	for (var id in q.cong) {   // chia kinh nghiem theo cong danh
		var e = s.ng[id];
		if (!e || e.may) continue;
		var l = e.cs.cap - q.c, he = l > 5 ? Math.max(0.1, 1 - 0.15 * (l - 5)) : 1;
		vdCong(s, e, (8 + 3 * q.c) * 1.6 * VD_BEXP[q.b] * he * (s.pb ? 0.7 : Math.min(1, q.cong[id] / q.max)));
	}
	vdTha(s, q.x, q.y, null, Math.round(s.V.xu * (0.6 + Math.random() * 0.8) * VD_BXU[q.b]), s.V.pk || a.may ? "" : a.id);
	if (s.pb && q.b) {
		for (var y in s.q) if (s.q[y].con === q.i) { delete s.q[y]; s.ev.push(["c", Number(y), 0]); }
		pbHa(s, q, a);
	} else if (q.b) {
		vdHaBoss(s, q, a);
	} else if (Math.random() < s.V.rd) {
		var r = Math.random() * 100, c = 0;
		while (c < 3 && r >= s.V.ti[c]) { r -= s.V.ti[c]; c++; }
		vdTha(s, q.x, q.y, vdMon(s, vdGieo(s.do, c + 1)), 0, s.V.pk || a.may ? "" : a.id);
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
	if (a.hp <= 0) { a.giet = laNguoi ? ai.id : ""; a.boi = laNguoi ? ai.ten : ai.ten || (s.quaiB[ai.k] || {}).ten || "?"; }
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
		if (x === a || x.hp <= 0 || vdLanh(s, x) || !trung(x, 8) || a.tl && x.tl && a.tl.id === x.tl.id || a.to && a.to === x.to) continue;      // cung the luc, cung to thi khong danh trung nhau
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
	if (a.may) { if (a.hp <= 0) s.pb.may.het++; ra.push(a.so); delete s.ng[a.id]; return; }      // tro thu het mang thi thoi han
	var con = kq.ly === "chet" ? kq.giu : a.tui, thua = 0;
	if (a.gui && a.ve) { con = con.concat(a.gui); kq.gui = a.gui.length; a.gui = null; }
	if (a.gui) { vdTha(s, a.x, a.y, null, 0, "", a.gui); a.gui = null; }      // rot mang luc dang ganh: gui o lai
	con.forEach(function (m) { if (a.v.kho.length < VD_KHO) a.v.kho.push(m); else { thua++; a.v.xu += giaBan(m, s.do); } });
	a.v.tran = "";
	kq.xu = a.v.xu - a.dau.xu;
	kq.exp = Math.max(0, a.v.exp - a.dau.exp);
	kq.giay = Math.round((s.t - a.dau.t) / VDN);
	kq.ha = a.tk.ha;
	kq.viec = viecXem(a.v).ds;
	if (s.pb) kq.cong = Object.keys(s.pb.tk).map(function (i) { return s.pb.tk[i]; }).filter(function (x) { return x.st > 0; });
	vdLuuNguoi(nk, a, so_);
	delete kq.giu;
	kq.duoc = kq.ly === "chet" ? [] : con.map(function (m) { return { id: m.id, d: m.d }; });
	kq.thua = thua;
	if (a.p) { dp.broadcastMessage(26, JSON.stringify(kq), [a.p], null, true); }
	if (s.pb && !s.pb.xong) {
		s.pb.cu[a.id] = { nga: a.nga, com: a.com, hp: a.hp > 0 ? a.hp : a.cs.max };
		if (a.nga >= PB_MANG) nk.localcachePut("pbhet:" + s.id + ":" + a.id, 1, 1200);
	}
	ra.push(a.so);
	delete s.ng[a.id];
}
// Mot loi giua nhip ma de lot ra ngoai thi Nakama dong ca tran, nguoi choi dung hinh va mat tui. Nen: ghi loi, bo nhip do, choi tiep; hong lien 20 nhip thi dua moi nguoi ve pho.
function vdNhip(ctx, logger, nk, dp, tick, st, ms) {
	try {
		var r = vdNhip2(ctx, logger, nk, dp, tick, st, ms), s0 = VDG.lay(ctx);
		if (s0) s0.hong = 0;
		return r;
	} catch (e) {
		var s = VDG.lay(ctx);
		if (!s) return null;
		s.hong = (s.hong || 0) + 1;
		if (s.hong === 1) logger.error("vung du %s: nhip %d hong: %s", s.V.id, s.t, String(e.stack || e).substr(0, 400));
		s.ev = [];
		s.nhan = s.rieng = null;
		if (s.hong < 20) return { state: st };
		for (var i in s.ng) try { vdKet(s, s.ng[i], nk, dp, [], { ly: "ve", c0: s.ng[i].cs.cap, c1: s.ng[i].cs.cap }, logger); } catch (e2) { }
		VDG.bo(ctx);
		return null;
	}
}
function vdNhip2(ctx, logger, nk, dp, tick, st, ms) {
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
				if (a.troi > s.t) { x = a.x; y = a.y; }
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
		if (q.chieu && vdBossNhip(s, q)) continue;
		if (q.choang > s.t) continue;
		var th = q.th ? s.ng[q.th] : null;
		if (th && (th.hp <= 0 || vdLanh(s, th) || Math.sqrt(Math.pow(q.x - q.nx, 2) + Math.pow(q.y - q.ny, 2)) > (s.pb ? 420 : q.b ? 330 : 280))) { q.th = 0; th = null; }
		if (!th && s.t % 5 === q.i % 5) for (var k in s.ng) if (s.ng[k].hp > 0 && !vdLanh(s, s.ng[k]) && vdXa(q, s.ng[k]) < (s.pb && q.b ? 260 : q.b ? 190 : 110)) { q.th = k; th = s.ng[k]; }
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
		if (!th && q.hp < q.max && s.t % 10 === 0) { q.hp = Math.min(q.max, q.hp + q.max * (s.pb && q.b ? 0.004 : 0.06)); q.doi = true; }
		if (!toi) continue;
		var xa2 = vdXa(q, toi);
		if (th && q.chieu && s.t >= q.ch) { vdChieu(s, q, th); continue; }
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
	vdNguyHiem(s);
	if (s.pb && s.pb.may) vdMayNhip(s, dp, ra);
	if (s.pb) pbNhip(s);
	if (s.pb && s.pb.chang && !s.pb.nhan) {      // qua chang dau: thoi nhan nguoi tim ban vao giua chung
		s.pb.nhan = 1;
		dp.matchLabelUpdate(JSON.stringify({ vd: s.z, kenh: s.kenh, ch: 1 }));
	}
	(s.moLai || []).forEach(function (id) { nk.localcacheDelete("pbhet:" + s.id + ":" + id); });
	s.moLai = null;
	// nguoi
	for (i in s.ng) {
		a = s.ng[i];
		if (a.hp <= 0 && s.pb && ++a.nga < PB_MANG) {      // pho ban: nga thi dung day o cong, het mang moi phai ve
			a.hp = a.cs.max;
			a.x = s.b.dau[0];
			a.y = s.b.dau[1];
			a.doi = a.minh = a.lech = true;
			a.troi = 0;
			s.rieng = (s.rieng || []).concat([[a, "Ngã rồi! Còn " + (PB_MANG - a.nga) + " mạng."]]);
		}
		if (a.hp <= 0) { vdKet(s, a, nk, dp, ra, vdChet(s, a), logger); continue; }
		if (s.pb && s.pb.dau && (s.pb.xong ? s.t >= s.pb.xong : s.t >= s.pb.het)) { vdKet(s, a, nk, dp, ra, { ly: s.pb.xong ? "xong" : "het_gio", c0: a.cs.cap, c1: a.cs.cap }, logger); continue; }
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
		(s.rieng || []).forEach(function (r) { if (r[0].p && s.ng[r[0].id]) dp.broadcastMessage(27, JSON.stringify(r[2] ? { t: r[1], to: 1 } : { t: r[1] }), [r[0].p], null, true); });
		for (i in s.ng) {
			a = s.ng[i];
			if (a.p && (a.minh || a.lech)) {
				var c = a.cs.cap;
				dp.broadcastMessage(25, JSON.stringify({ hp: Math.ceil(a.hp), max: a.cs.max, cap: c, exp: a.v.exp - tongExp(c), can: tongExp(c + 1) - tongExp(c), xu: a.v.xu, tui: a.tui, com: a.com, mang: s.pb ? PB_MANG - a.nga : 0, ve: a.ve ? (a.ve - s.t) / VDN : 0, toc: a.cs.toc * (a.gui ? 0.8 : 1), gui: a.gui ? 1 : 0, keo: a.lech ? [Math.round(a.x), Math.round(a.y)] : null }), [a.p], null, true);
				a.minh = a.lech = false;
			}
		}
	}
	s.ev = [];
	s.nhan = s.rieng = null;
	s.trong = vdNguoi(s) || s.tgq ? 0 : s.trong + 1;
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
