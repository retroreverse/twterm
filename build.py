#!/usr/bin/env python3
"""build.py: rebuild TWterm 5.5 (TWTERM.EXE, SETUP.EXE, INSTALL.EXE) from src/ and compare with the originals.

    build.py            delete build/, extract fresh reference copies, build everything, verify
    build.py TWTERM     only the named program(s)

The build reads src/, tools/ and toolchain/.  The reference copies (build/ref) are used for the comparison only."""
import sys,os,shutil,hashlib,subprocess,zipfile,io,time
from concurrent.futures import ThreadPoolExecutor
P=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,P+'/tools');sys.dont_write_bytecode=True
import qb45
B=P+'/build';SRC=P+'/src'
ARC=os.path.abspath(P+'/../../../research/door-trials/classic-doors/graphical-clients/tradewars-2002/TWTERM55.ZIP')
ARCHIVES={'TWTERM55.ZIP':(os.environ.get('TWTERM55_ZIP',ARC),'162d0903bd57479de5b0a7b56c87bd2b730c6bd5ac62b31064c8c793e7050744')}
WANT={'TWTERM.EXE':(208971,'4784bd767d0d29b21edf4f674bc004338e57c3f7125c4054bccf9d42d7d63dd2'),
      'SETUP.EXE':(69947,'1da6dbe7401f2cfad7817407958dbe479710017f1cd08c15605a56df0efcc5ac'),
      'INSTALL.EXE':(37211,'1720d7fdd94b32cc4dd2e7e249c74ec9c90efca12b7b3469c1c12b7c064e3ce6')}
sha=lambda b: hashlib.sha256(b).hexdigest()
def fresh(d): shutil.rmtree(d,ignore_errors=True);os.makedirs(d);return d
def references():
    """extract the originals; RESOURCE.001 is a self-extracting zip inside TWTERM55.ZIP"""
    R=fresh(B+'/ref')
    p,h=ARCHIVES['TWTERM55.ZIP']
    b=open(p,'rb').read()
    if sha(b)!=h: raise SystemExit('TWTERM55.ZIP: not the expected archive')
    z=zipfile.ZipFile(io.BytesIO(b))
    def put(zf,member,n): open(R+'/'+n,'wb').write(zf.read(member))
    put(z,'INSTALL.EXE','INSTALL.EXE')
    r=zipfile.ZipFile(io.BytesIO(z.read('RESOURCE.001')))
    for n in ('TWTERM.EXE','SETUP.EXE'): put(r,next(x for x in r.namelist() if x.upper()==n),n)
    return R
def basic(w,mods):
    """BC /O /AH /C:512 for every module, each in its own folder"""
    def one(m):
        t=fresh(w+'/_'+m);open(t+'/%s.BAS'%m,'wb').write(open(SRC+'/%s.BAS'%m).read().replace('\n','\r\n').encode('cp437'))
        qb45.bc(t,m,'/O/AH/C:512');shutil.copy(t+'/%s.OBJ'%m,w)
    with ThreadPoolExecutor(8) as ex: list(ex.map(one,mods))
def qblink(w,name,mods,libs,opts):
    p,o=qb45.link(w,mods,name,opts,libs)
    if p!=w+'/%s.EXE'%name: os.rename(p,w+'/%s.EXE'%name)
    shutil.copy(w+'/%s.EXE'%name,w+'/UNPACKED.EXE');return qb45.lzexe(w,name)
def INSTALL():
    w=fresh(B+'/install');basic(w,['INSTALL']);return qblink(w,'INSTALL',['INSTALL'],'BCOM45.LIB QB.LIB','/NOE /E')
def SETUP():
    w=fresh(B+'/setup');qb45.patch_library(qb45.TC+'/BCOM45.LIB',w+'/BCOM45.LIB');basic(w,['SETUP','WILLS']);A='FPRINT VMODE SVAL PIXADR EVGDATA'.split()
    for a in A: qb45.tasm(w,SRC+'/asm/%s.ASM'%a)
    qb45.lib(w,'WGFX',['WILLS']+A);return qblink(w,'SETUP',['SETUP'],'BCOM45.LIB QB.LIB WGFX.LIB','/NOE /E')
def TWTERM():
    w=fresh(B+'/twterm');qb45.patch_library(qb45.TC+'/BCOM45.LIB',w+'/BCOM45.LIB');M='TWTERM50 PLAYVOC TWEXTRA TWFEATS TWMACRO MAPER TWSCREEN'.split();basic(w,M+['WILLS'])
    for a in 'SVAL RUCKUS GPOINT FPRINT VMODE DOSMEM PIXADR EVGDATA'.split(): qb45.tasm(w,SRC+'/asm/%s.ASM'%a)
    shutil.copy(P+'/toolchain/qbser/QBSER.OBJ',w);qb45.lib(w,'TWLIB','WILLS SVAL RUCKUS GPOINT FPRINT VMODE QBSER DOSMEM PIXADR EVGDATA'.split())
    return qblink(w,'TWTERM',M,'BCOM45.LIB QB.LIB TWLIB.LIB','/NOE /E /SEG:512')
def main(argv):
    t=time.time();L=[a.upper().removesuffix('.EXE') for a in argv] or [n[:-4] for n in WANT];bad=[n for n in L if n+'.EXE' not in WANT]
    if bad: raise SystemExit('unknown: '+' '.join(bad))
    fresh(B);R=references();out=fresh(B+'/out');res=[]
    for n in L:
        print('building %s.EXE'%n,flush=True);f=out+'/%s.EXE'%n
        try: open(f,'wb').write(globals()[n]())
        except Exception as x: print('   failed: %s'%x);res.append((n,f,None));continue
        res.append((n,f,subprocess.run(['cmp','-s',f,R+'/%s.EXE'%n]).returncode))
    ok=True;print()
    for n,f,c in res:
        b=open(f,'rb').read() if os.path.exists(f) else b'';r=open(R+'/%s.EXE'%n,'rb').read();size,h=WANT[n+'.EXE']
        good=c==0 and sha(b)==sha(r)==h and len(b)==size;ok&=good;print('%-4s %-13s %7d bytes  sha256 %s  cmp -s exit %s\n     %s'%('OK' if good else 'BAD',n+'.EXE',len(b),sha(b),c,f))
    for n,(p,h) in ARCHIVES.items():
        if sha(open(p,'rb').read())!=h: ok=False;print(n,'changed!')
    print('\n%s in %.0f s'%('all identical' if ok else 'NOT identical',time.time()-t));return 0 if ok else 1
if __name__=='__main__': sys.exit(main(sys.argv[1:]))
