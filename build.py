"""Tao bang nhan vat (csv, xlsx, md) va kich ban truyen phu tu 3 file du lieu."""
import csv, collections, openpyxl
from openpyxl.styles import Font, Alignment
ROLE={"P":"Tiên phong","H":"Hộ vệ","S":"Thuật sư","Y":"Y sư","T":"Trợ sư"}
EL={"Kim":"Kim","Moc":"Mộc","Thuy":"Thủy","Hoa":"Hỏa","Tho":"Thổ"}
BASE={"Tiên phong":(100,22,10,12),"Hộ vệ":(140,14,18,8),"Thuật sư":(85,18,10,14),"Y sư":(95,13,12,11),"Trợ sư":(90,15,11,13)}
MAIN="Cóc|Ông Đùng|Thần Trụ Trời|Thần Mưa|Sơn Tinh|Thánh Gióng|Mai An Tiêm|An Dương Vương|Mỵ Châu|Thạch Sanh|Tấm|Tô Thị|Liễu Hạnh|Tô Lịch|Thần Đồng Cổ|Lý Phục Man|Ông Thu Tha|Đăm Săn|Bà Om|Nữ Oa|Khoa Phụ|Tinh Vệ|Cộng Công|Đại Vũ|Mạnh Khương Nữ|Bạch Tố Trinh|Bá Nha|Nhiếp Tiểu Thiến|Vương Sinh|Tây Vương Mẫu|Lã Động Tân".split("|")
def lines(f): return [l.rstrip("\n").split("|") for l in open(f,encoding="utf-8") if l.strip() and not l.startswith("#")]
titles={};R=[]
for l in open("du_lieu.txt",encoding="utf-8"):
    l=l.rstrip("\n")
    if l.startswith("# "): q,titles[q]=l[2:].split("|"); q_=q; continue
    n,s,p,src,r,e,v=l.split("|")
    m,c,t,toc=BASE[ROLE[r]]
    R.append(dict(id=len(R)+1,quyen=q_,nhanvat=n,truyen=s,tomtat=p,nguon=src,vaitro=ROLE[r],he=EL[e],kiem="✔" if v=="1" else "○",mau=m,cong=c,thu=t,toc=toc))
S={x[0]:x[1:] for x in lines("ky_nang.txt")}
assert set(S)=={r["nhanvat"] for r in R}
for r in R: r["kynang"],r["tacdung"],r["thuphuc"],r["cauthoai"]=S[r["nhanvat"]]
P={x[0]:x[1:] for x in lines("truyen_phu.txt")}
names={r["nhanvat"] for r in R}
VK={"QUET":"Quét vòng","DAM":"Đâm thẳng","LUOT":"Lướt xuyên","CHEM":"Đánh liền","VAT":"Túm quật","DO":"Đỡ rồi trả","HUT":"Cuốn kéo","NEM":"Đánh xa","HO":"Che chở"}
V={x[0]:x[1:] for x in lines("vo.txt")}
assert set(V)=={r["nhanvat"] for r in R}, set(V)^{r["nhanvat"] for r in R}
assert all(len(v)==4 and v[2] in VK for v in V.values())
assert len({v[1] for v in V.values()})==len(V)
for r in R:
    a=V[r["nhanvat"]]; r["binhkhi"],r["thevo"],r["kieudon"],r["cachdanh"]=a[0],a[1],VK[a[2]],a[3]
assert len(names)==len(R)>=100
assert set(MAIN)<=names, set(MAIN)-names
assert set(P)==names-set(MAIN), (names-set(MAIN)-set(P), set(P)-(names-set(MAIN)))
assert all(len(v)==6 for v in P.values()), [k for k,v in P.items() if len(v)!=6]
K={"SB":"Săn boss","DS":"Đấu sức","GC":"Giữ chỗ","GV":"Gánh vác","HT":"Hộ tống","NP":"Nhổ phá","DN":"Đuổi né","NT":"Nghe và tìm"}
N={x[0]:x[1:] for x in lines("nhiem_vu.txt")}
assert set(N)==names, set(N)^names
assert all(len(v)==4 and v[0] in K for v in N.values())
with open("danh_sach_nhan_vat.csv","w",newline="",encoding="utf-8-sig") as f:
    w=csv.DictWriter(f,R[0].keys());w.writeheader();w.writerows(R)
wb=openpyxl.Workbook();ws=wb.active;ws.title="Nhân vật"
ws.append(["STT","Quyển","Nhân vật","Câu chuyện","Tóm tắt","Nguồn","Vai trò","Hệ","Kiểm","Máu","Công","Thủ","Tốc","Kỹ năng","Tác dụng","Cách thu phục","Câu thoại","Binh khí","Thế võ","Kiểu đòn","Cách ra đòn","Kiểu nhiệm vụ","Nhiệm vụ","Đối thủ","Mẹo thắng"])
for r in R: ws.append(list(r.values())+[K[N[r["nhanvat"]][0]]]+N[r["nhanvat"]][1:])
for i,w_ in enumerate([5,7,20,28,55,24,11,6,6,6,6,6,6,20,32,40,38,18,24,12,40,14,40,30,45],1): ws.column_dimensions[openpyxl.utils.get_column_letter(i)].width=w_
for c in ws[1]: c.font=Font(bold=True)
for row in ws.iter_rows(min_row=2):
    for c in row: c.alignment=Alignment(wrap_text=True,vertical="top")
ws.freeze_panes="D2";ws.auto_filter.ref=ws.dimensions;wb.save("Tram_Truyen_nhan_vat.xlsx")
def cap(s): return s[:1].upper()+s[1:]
out=["# Danh sách nhân vật, câu chuyện, kỹ năng","","✔ = có thấy truyện hoặc tên trong kết quả tìm kiếm (chưa đọc nguyên văn). ○ = theo kiến thức nền, **phải đối chiếu** trước khi viết kịch bản chính thức. Kỹ năng, cách thu phục, câu thoại đều là sáng tác.",""]
side=["# Truyện phụ: lời thoại và nút thắt","",f"{len(P)} nhân vật không xuất hiện trong kịch bản chương. Mỗi cảnh gồm bối cảnh, thoại mở, lựa chọn đúng (truyện đến hồi kết, thu phục) và lựa chọn sai (được thử lại). Đây là sáng tác dựa trên truyện gốc.",""]
for q,t in titles.items():
    out+=[f"## {q}. {t}",""]; side+=[f"## {q}. {t}",""]
    for r in (x for x in R if x["quyen"]==q):
        out+=[f"### {r['id']}. {r['nhanvat']} {r['kiem']}",f"**Truyện:** {r['truyen']}. {r['tomtat']}. *Nguồn: {r['nguon']}.*  ",f"**{r['vaitro']}, hệ {r['he']}.** Kỹ năng *{r['kynang']}*: {r['tacdung']}.  ",f"**Võ:** {r['binhkhi']}, thế *{r['thevo']}*: {r['cachdanh']}.  ",f"**Thu phục:** {r['thuphuc']}. “{r['cauthoai']}”",""]
        if r["nhanvat"] in P:
            bc,a,k,b,ok,no=P[r["nhanvat"]]
            ok1,ok2=ok.split(" → ");no1,no2=no.split(" → ")
            side+=[f"### {r['id']}. {r['nhanvat']}: {r['truyen']}",f"*{bc}.*  ",f"**{r['nhanvat'].upper()}:** {a}  ",f"**KHÔI:** {k}  ",f"**{r['nhanvat'].upper()}:** {b}  ",f"▶ **{ok1}.** {cap(ok2)}.  " if not ok2.endswith(".") else f"▶ **{ok1}.** {cap(ok2)}  ",f"▷ {no1}: {no2.rstrip('.')}.",""]
open("02_nhan_vat.md","w",encoding="utf-8").write("\n".join(out))
open("kich_ban/02_truyen_phu.md","w",encoding="utf-8").write("\n".join(side))
print(len(R),"nhan vat;",len(MAIN),"duong chinh;",len(P),"truyen phu; kiem",sum(r["kiem"]=="✔" for r in R))
print(collections.Counter(r["vaitro"] for r in R))

cnt=collections.Counter(K[v[0]] for v in N.values())
D={"Săn boss":"dọn đường, tới sào huyệt, hạ boss có mẹo riêng","Đấu sức":"đấu tay đôi với chính người ấy; hết máu là chịu, không ai chết","Giữ chỗ":"bảo vệ một vật qua vài đợt quái","Gánh vác":"mang đồ từ A đến B; đang mang thì chậm, không chém được, trúng đòn là đổ","Hộ tống":"đi cùng người hoặc vật tới nơi","Nhổ phá":"phá hoặc bật các điểm đúng thứ tự khi bị quấy","Đuổi né":"chạy, không cần đánh; đường đổi liên tục","Nghe và tìm":"ít hoặc không đánh, dựa vào quan sát và lời thoại"}
o=["# Boss và nhiệm vụ thu phục","","Mỗi người trong 119 nhân vật có một nhiệm vụ riêng, lấy từ chính truyện của họ. Nhiệm vụ, mẹo và boss là sáng tác dựa trên truyện gốc.","","## Các bước thu phục","1. **Gặp:** người ấy đang kẹt trong truyện của mình.","2. **Nói chuyện:** chọn câu hiểu đúng lòng họ (thoại ở phần truyện phụ và kịch bản chương).","3. **Nhiệm vụ:** một trong tám kiểu dưới đây.","4. **Hồi kết:** nghe nốt câu chuyện, người ấy vào gùi. Chưa đủ ba bạn thì đi theo, đủ rồi thì vào danh sách gọi giúp đỡ.","","Chọn sai hoặc thua thì làm lại ngay, không mất gì. Không ai bị lỡ vĩnh viễn.","","## Tám kiểu nhiệm vụ","Làm tám kiểu một lần rồi thay hình, quái và mẹo, nên không phải lập trình 119 lần. Bản thử đã có Săn boss, Đấu sức, Giữ chỗ và Gánh vác.","","| Kiểu | Cách chơi | Số người |","|---|---|---|"]
o+=[f"| {k} | {d} | {cnt[k]} |" for k,d in D.items()]
o+=["","Người được thờ phụng (Bà Chúa Xứ, Thiên Y A Na, Liễu Hạnh, Man Nương, Ma Tổ, Âu Cơ…) thì **không đánh nhau với họ**, chỉ giúp việc hoặc lắng nghe.","",open("boss.md",encoding="utf-8").read()]
o+=["## Nhiệm vụ của 119 nhân vật",""]
for q,t in titles.items():
    o+=[f"### {q}. {t}","","| # | Nhân vật | Kiểu | Nhiệm vụ | Đối thủ | Mẹo thắng |","|---|---|---|---|---|---|"]
    for r in (x for x in R if x["quyen"]==q):
        a=N[r["nhanvat"]];o.append(f"| {r['id']} | **{r['nhanvat']}** | {K[a[0]]} | {a[1]} | {a[2].replace('BOSS','**Boss**')} | {a[3]} |")
    o.append("")
open("11_boss_va_nhiem_vu.md","w",encoding="utf-8").write("\n".join(o))
print(cnt)

# ---------- file 12: vo ----------
vc=collections.Counter(V[n][2] for n in V)
VD={"QUET":"trúng mọi quái quanh mình","DAM":"một đường thẳng, tầm xa","LUOT":"chạy xuyên qua, đổi chỗ","CHEM":"nhiều nhát vào một con","VAT":"bốc quái ném vào quái khác","DO":"đứng thế, bị đánh thì trả","HUT":"kéo quái chụm lại hoặc giữ chân","NEM":"ném, bắn","HO":"hồi máu hoặc đỡ hộ, gần như không gây đau"}
o=[open("vo_mo_dau.md",encoding="utf-8").read(),"## 5. Thế võ của 119 nhân vật","","Ai cũng có **hai thứ**: *kỹ năng* lấy từ truyện (dùng khi được gọi giúp) và *thế võ* (tự ra ở đòn thứ tư khi đi theo). Thế võ gom vào chín kiểu đòn, lập trình chín kiểu rồi thay hình và số.","","| Kiểu đòn | Tác dụng | Số người |","|---|---|---|"]
o+=[f"| {VK[k]} | {VD[k]} | {vc[k]} |" for k in VK]
o+=["","Người được thờ phụng (Âu Cơ, Bà Chúa Xứ, Thiên Y A Na, Liễu Hạnh, Man Nương, Ma Tổ, Tây Vương Mẫu) chỉ có thế che chở, không có thế đánh. Người đến từ truyện Trung Hoa giữ binh khí của họ, còn thế võ là học trên đường đi cùng Khôi.",""]
for q,t in titles.items():
    o+=[f"### {q}. {t}","","| # | Nhân vật | Hệ | Binh khí | Thế võ | Kiểu | Cách ra đòn |","|---|---|---|---|---|---|---|"]
    o+=[f"| {r['id']} | **{r['nhanvat']}** | {r['he']} | {r['binhkhi']} | *{r['thevo']}* | {r['kieudon']} | {r['cachdanh']} |" for r in R if r["quyen"]==q]+[""]
open("12_vo_thuat.md","w",encoding="utf-8").write("\n".join(o))
print(vc)
