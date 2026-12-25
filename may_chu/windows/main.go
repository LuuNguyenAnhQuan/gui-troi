// THU_ONLINE.exe: bam dup la mo may chu nho ngay tren may nay roi mo hai cua so game.
// Moi thu nam trong thu muc may_chu canh ben; khong cai gi vao Windows. Dong: go "tat" hoac dong cua so.
package main

import (
	"bufio"
	"bytes"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/exec"
	"os/signal"
	"path/filepath"
	"strconv"
	"strings"
	"syscall"
	"time"
)

const congKho = "5499"

var goc, may, dl string // thu muc chua file nay; may_chu; may_chu/du_lieu

type rieng struct{ Kho, Http string }

var r rieng

func khoa(n int) string {
	b := make([]byte, n)
	if _, e := rand.Read(b); e != nil {
		panic(e)
	}
	return hex.EncodeToString(b)
}

func dung(s string, e error) {
	fmt.Println("\nKhông mở được: " + s)
	if e != nil {
		fmt.Println(e)
	}
	fmt.Println("Chụp màn hình này gửi lại giúp nhé. Bấm Enter để đóng.")
	bufio.NewReader(os.Stdin).ReadString('\n')
	os.Exit(1)
}

func chay(ten string, tach bool, doi ...string) (string, error) {
	c := exec.Command(ten, doi...)
	an(c, tach)
	if tach { // pg_ctl: postgres giu lai dau ra, noi ong vao day thi cho mai khong xong
		return "", c.Run()
	}
	b, e := c.CombinedOutput()
	return string(b), e
}

func pg(ten string) string { return filepath.Join(may, "postgres", "bin", ten+".exe") }

func ban(cong string) bool { // cong da co chuong trinh dung
	c, e := net.DialTimeout("tcp", "127.0.0.1:"+cong, 400*time.Millisecond)
	if e == nil {
		c.Close()
	}
	return e == nil
}

func moKho() {
	kho := filepath.Join(dl, "kho")
	if _, e := os.Stat(filepath.Join(kho, "PG_VERSION")); e != nil {
		fmt.Println("Lần đầu chạy: đang tạo kho dữ liệu, chờ khoảng nửa phút...")
		tam := filepath.Join(dl, "tam.txt")
		if e := os.WriteFile(tam, []byte(r.Kho), 0600); e != nil {
			dung("không ghi được vào thư mục này", e)
		}
		s, e := chay(pg("initdb"), false, "-D", kho, "-U", "postgres", "-A", "scram-sha-256", "--pwfile="+tam, "-E", "UTF8", "--no-locale")
		os.Remove(tam)
		if e != nil {
			dung("tạo kho dữ liệu hỏng", fmt.Errorf("%s\n%v", s, e))
		}
	}
	if _, e := chay(pg("pg_ctl"), false, "status", "-D", kho); e == nil {
		return // lan truoc bi tat ngang, kho van con chay
	}
	if ban(congKho) {
		dung("cổng "+congKho+" đang có chương trình khác dùng", nil)
	}
	if _, e := chay(pg("pg_ctl"), true, "start", "-w", "-t", "60", "-D", kho, "-l", filepath.Join(dl, "kho.log"), "-o", "-p "+congKho+" -c listen_addresses=127.0.0.1"); e != nil {
		dung("kho dữ liệu không chạy, xem may_chu\\du_lieu\\kho.log", e)
	}
}

func tatKho() {
	chay(pg("pg_ctl"), true, "stop", "-w", "-t", "20", "-m", "fast", "-D", filepath.Join(dl, "kho"))
}

func quanTri(d map[string]any) {
	b, _ := json.Marshal(d)
	x, e := http.Post("http://127.0.0.1:7350/v2/rpc/quan_tri?unwrap&http_key="+r.Http, "application/json", bytes.NewReader(b))
	if e != nil {
		fmt.Println("Máy chủ không trả lời.")
		return
	}
	defer x.Body.Close()
	s, _ := io.ReadAll(x.Body)
	if x.StatusCode == 200 {
		if t := string(s); t != "{}" {
			fmt.Println(t)
		}
		fmt.Println("Xong.")
		return
	}
	var l struct{ Message string }
	json.Unmarshal(s, &l)
	fmt.Println("Không được:", l.Message)
}

func moGame(n int) {
	g := filepath.Join(goc, "GuiTroi.exe")
	for i := 1; i <= n; i++ {
		c := exec.Command(g, "--windowed", "--resolution", "912x513", "--position", fmt.Sprintf("%d,%d", 20+(i-1)*930, 60), "--", "--nguoi="+strconv.Itoa(i))
		c.Dir = goc
		if e := c.Start(); e != nil {
			fmt.Println("Không mở được GuiTroi.exe. Nó phải nằm cạnh THU_ONLINE.exe.")
			return
		}
	}
}

func diaChi() (ra []string) {
	as, _ := net.InterfaceAddrs()
	for _, a := range as {
		if n, ok := a.(*net.IPNet); ok && n.IP.To4() != nil && n.IP.IsPrivate() {
			ra = append(ra, n.IP.String())
		}
	}
	return
}

func main() {
	x, _ := os.Executable()
	goc = filepath.Dir(x)
	may = filepath.Join(goc, "may_chu")
	dl = filepath.Join(may, "du_lieu")
	fmt.Println("GÙI TRỜI: máy chủ thử trên máy này")
	if _, e := os.Stat(pg("postgres")); e != nil {
		dung("thiếu thư mục may_chu. Giải nén cả file zip ra trước rồi mới bấm.", nil)
	}
	for _, c := range goc {
		if c > 126 { // postgres tren Windows khong doc duoc duong dan co dau
			dung("thư mục này có dấu trong tên: "+goc+"\nChuyển sang thư mục tên không dấu, ví dụ D:\\GuiTroi", nil)
		}
	}
	if e := os.MkdirAll(dl, 0700); e != nil {
		dung("không ghi được vào thư mục này", e)
	}
	f := filepath.Join(dl, "rieng.json")
	if b, e := os.ReadFile(f); e == nil && json.Unmarshal(b, &r) == nil && r.Kho != "" {
	} else {
		r = rieng{khoa(16), khoa(24)}
		b, _ := json.Marshal(r)
		if e := os.WriteFile(f, b, 0600); e != nil {
			dung("không ghi được vào thư mục này", e)
		}
	}
	so := filepath.Join(dl, "nakama.pid")
	if ban("7350") { // lan truoc bi tat ngang, hoac bam dup hai lan: dung lai may chu dang chay
		b, _ := os.ReadFile(so)
		n, _ := strconv.Atoi(string(b))
		p, e := os.FindProcess(n)
		if n == 0 || e != nil {
			dung("cổng 7350 đang có chương trình khác dùng", nil)
		}
		fmt.Println("Máy chủ đang chạy sẵn, dùng tiếp luôn.")
		choi(func() { fmt.Println("Đang tắt máy chủ..."); p.Kill(); tatKho() })
		return
	}
	yml := filepath.Join(dl, "may_chu.yml")
	if _, e := os.Stat(yml); e != nil {
		t := fmt.Sprintf(`name: guitroi
logger: {level: warn, stdout: true}
session: {encryption_key: "%s", refresh_encryption_key: "%s", token_expiry_sec: 3600, refresh_token_expiry_sec: 2592000, single_socket: true, single_match: true, single_party: true}
socket: {server_key: "guitroi-1", port: 7350, max_message_size_bytes: 4096, max_request_size_bytes: 262144}
runtime: {http_key: "%s", js_entrypoint: "index.js", env: ["THU=1"]}
console: {address: "127.0.0.1", port: 7351, username: "quantri", password: "%s", signing_key: "%s"}
mfa: {storage_encryption_key: "%s"}
`, khoa(24), khoa(24), r.Http, khoa(16), khoa(24), khoa(16))
		if e := os.WriteFile(yml, []byte(t), 0600); e != nil {
			dung("không ghi được vào thư mục này", e)
		}
	}
	moKho()
	db := "postgres:" + r.Kho + "@127.0.0.1:" + congKho + "/nakama?sslmode=disable"
	nk := filepath.Join(may, "nakama.exe")
	fmt.Println("Đang mở máy chủ...")
	os.Setenv("NAKAMA_TELEMETRY", "0")
	if s, e := chay(nk, false, "migrate", "up", "--database.address", db); e != nil {
		tatKho()
		dung("máy chủ không vào được kho dữ liệu", fmt.Errorf("%s", s[max(0, len(s)-800):]))
	}
	lg, _ := os.Create(filepath.Join(dl, "may_chu.log"))
	c := exec.Command(nk, "--config", yml, "--database.address", db, "--runtime.path", filepath.Join(may, "mo_dun"), "--data_dir", dl)
	an(c, false)
	c.Stdout, c.Stderr = lg, lg
	if e := c.Start(); e != nil {
		tatKho()
		dung("nakama.exe không chạy (có thể bị phần mềm diệt virus chặn)", e)
	}
	os.WriteFile(so, []byte(strconv.Itoa(c.Process.Pid)), 0600)
	chet := make(chan bool, 1)
	go func() { c.Wait(); chet <- true }()
	het := func() {
		fmt.Println("Đang tắt máy chủ...")
		c.Process.Kill()
		tatKho()
	}
	for i := 0; ; i++ {
		select {
		case <-chet:
			tatKho()
			dung("máy chủ tự tắt, xem may_chu\\du_lieu\\may_chu.log", nil)
		default:
		}
		if x, e := http.Get("http://127.0.0.1:7350/healthcheck"); e == nil {
			x.Body.Close()
			break
		}
		if i > 120 {
			het()
			dung("máy chủ không trả lời", nil)
		}
		time.Sleep(500 * time.Millisecond)
	}
	choi(het)
}

func choi(het func()) {
	fmt.Println("\nMÁY CHỦ ĐÃ MỞ. Để cửa sổ này mở trong lúc chơi.")
	if os.Getenv("THU_KHONG_MO_GAME") == "" {
		moGame(2)
		fmt.Println("Hai cửa sổ game là hai người chơi khác nhau: mỗi bên bấm Chơi online, Tạo tài khoản.")
	}
	for _, a := range diaChi() {
		fmt.Println("Điện thoại chung wifi: ô Máy chủ gõ", a)
	}
	fmt.Print(`
Gõ lệnh ở đây rồi Enter:
  thong_bao Tối nay săn boss lúc 8 giờ      chữ chạy trên màn hình mọi người
  loi_chao Chào mừng cả nhà                 hiện khi vừa vào game
  cam_noi Tên = 5                           cấm chat 5 phút
  khoa Tên    /   mo_khoa Tên               khóa, mở tài khoản
  bao_xau     /   tinh_hinh                 xem báo xấu, xem ai đang ở phố
  manh Tên                                  Vùng Dữ, phó bản: cấp 50, 9 triệu xu, đồ Thần Thoại
  boss                                      gọi boss lớn ở Núi Bất Chu ra ngay
  game                                      mở lại hai cửa sổ game
  tat                                       tắt máy chủ
`)
	th := make(chan os.Signal, 1)
	signal.Notify(th, os.Interrupt, syscall.SIGTERM)
	go func() {
		<-th
		het()
		os.Exit(0)
	}()
	q := bufio.NewScanner(os.Stdin)
	for fmt.Print("> "); q.Scan(); fmt.Print("> ") {
		lam, a, _ := strings.Cut(strings.TrimSpace(strings.TrimPrefix(q.Text(), "\ufeff")), " ")
		a = strings.TrimSpace(a)
		switch lam {
		case "":
		case "tat":
			het()
			return
		case "game":
			moGame(2)
		case "thong_bao", "loi_chao":
			quanTri(map[string]any{"lam": lam, "chu": a})
		case "cam_noi":
			t, p, _ := strings.Cut(a, "=")
			n, e := strconv.ParseFloat(strings.TrimSpace(p), 64)
			if e != nil {
				fmt.Println("Viết như: cam_noi Tên = 5")
				break
			}
			quanTri(map[string]any{"lam": lam, "ten": strings.TrimSpace(t), "phut": n})
		case "khoa", "mo_khoa":
			quanTri(map[string]any{"lam": lam, "ten": a})
		case "manh":
			quanTri(map[string]any{"lam": "ht_thu", "ten": a, "cap": 50, "xu": 9000000, "do": []string{"riu5", "rong5", "trong5", "nhat5", "nguyet5"}})
		case "boss":
			quanTri(map[string]any{"lam": "gio_thu"})
		case "bao_xau", "tinh_hinh":
			quanTri(map[string]any{"lam": lam})
		default:
			fmt.Println("Không có lệnh này.")
		}
	}
	select {} // khong co ban phim (chay an): giu may chu mo
}
