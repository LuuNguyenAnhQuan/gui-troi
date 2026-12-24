#!/usr/bin/env python3
"""tat_ngang.py thu_muc_ra so_lan [luu.json] [hat]: robot dang choi thi bi giet ngang (kill -9), mo lai, so truoc voi sau."""
import json,os,random,shutil,signal,subprocess,sys,time
ra,n=sys.argv[1],int(sys.argv[2]); luu=sys.argv[3] if len(sys.argv)>3 else None
random.seed(int(sys.argv[4]) if len(sys.argv)>4 else 1)
H=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game_hd'); os.makedirs(ra,exist_ok=True)
if luu and os.path.exists(luu): shutil.copy(luu,ra+'/vao.json')
def tt(p): return [json.loads(l[3:]) for l in open(p,errors='replace') if l.startswith('TT ') and l.endswith(']\n')]
truoc=None; hong=0; dem={'di':0,'danh quai':0,'truyen':0}
for i in range(n):
    log=f'{ra}/l{i}.txt'; a=[os.environ.get('GODOT','/home/user/tools/godot'),'--headless','--path',H,'--fixed-fps','60','--','--choi='+ra,'--tay=0.6','--toi=53','--gio=20000','--che=pl','--ghi']+(['--cay'] if os.environ.get('CAY') else [])
    if os.path.exists(ra+'/vao.json'): a.append('--luu='+ra+'/vao.json')
    p=subprocess.Popen(a,stdout=open(log,'w'),stderr=subprocess.STDOUT,env={**os.environ,'XDG_DATA_HOME':ra+'/d'})
    time.sleep(random.uniform(*([5,14] if os.environ.get('CAY') else [4,9]))); p.send_signal(signal.SIGKILL); p.wait()
    t=tt(log)
    if 'SCRIPT ERROR' in open(log,errors='replace').read(): print('LOI SCRIPT',log); hong+=1
    if not t: print(i,'chua vao duoc van'); hong+=bool(truoc); continue
    if truoc:
        a,b=truoc,t[0]; loi=[]
        if b[0]<a[0]: loi.append('lui giai doan')
        if b[2]!=a[2]: loi.append('khac vung')
        d=((a[3]-b[3])**2+(a[4]-b[4])**2)**.5
        k='danh quai' if a[11] else 'truyen' if a[8] else 'di'; dem[k]+=1
        if k=='di':
            if d>500: loi.append('lech cho %d'%d)      # chay toi da ~4 giay
            if a[10]!=b[10] and d<5: loi.append('khac so bay quai')
        if k!='truyen' and (b[6]<a[6]-3 or b[1]<a[1]-400): loi.append('mat do/kinh nghiem')
        print(i,k,'truoc',a[:7],'sau',b[:7],'lech %d'%d,'HONG '+','.join(loi) if loi else 'dat'); hong+=bool(loi)
    truoc=t[-1]; shutil.copy(ra+'/luu.json',ra+'/vao.json')
print('KET',dem,'hong',hong)
