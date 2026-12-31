"""qbpad.py PROG MODULE: choose the lengths of the variable names of work/gen/MODULE.BAS.

BC writes string constants straight out of its symbol table.  The pad byte behind a constant of odd length is
the first byte of the following symbol table entry, usually the low byte of a pointer to an earlier entry, so it
depends on the total length of the names declared before; if the next entry is a new variable, it is the last
letter of that variable's name with the high bit set.  First letters are fixed by the order in which
local strings are deleted; the lengths are chosen here so that every pad byte agrees with the original."""
import sys,re,itertools,struct,os,json,tempfile,shutil
from concurrent.futures import ThreadPoolExecutor
import qb45,omf,qblib
from qbdec import Prog
H=qblib.H; OPT='/O/AH/C:512'
RES=set('''ABS ACCESS ALIAS AND ANY APPEND AS ASC ATN BASE BEEP BINARY BLOAD BSAVE BYVAL CALL CALLS CASE CDBL CDECL CHAIN CHDIR CHR CINT CIRCLE CLEAR CLNG CLOSE CLS COLOR COM COMMAND COMMON CONST COS CSNG CSRLIN CVD CVI CVL CVS DATA DATE DECLARE DEF DEFDBL DEFINT DEFLNG DEFSNG DEFSTR DIM DO DOUBLE DRAW ELSE ELSEIF END ENDIF ENVIRON EOF EQV ERASE ERDEV ERL ERR ERROR EXIT EXP FIELD FILEATTR FILES FIX FOR FRE FREEFILE FUNCTION GET GOSUB GOTO HEX IF IMP INKEY INP INPUT INSTR INT INTEGER IOCTL IS KEY KILL LBOUND LCASE LEFT LEN LET LINE LIST LOC LOCAL LOCATE LOCK LOF LOG LONG LOOP LPOS LPRINT LSET LTRIM MID MKD MKDIR MKI MKL MKS MOD NAME NEXT NOT OCT OFF ON OPEN OPTION OR OUT OUTPUT PAINT PALETTE PCOPY PEEK PEN PLAY PMAP POINT POKE POS PRESET PRINT PSET PUT RANDOM RANDOMIZE READ REDIM REM RESET RESTORE RESUME RETURN RIGHT RMDIR RND RSET RTRIM RUN SADD SCREEN SEEK SEG SELECT SETMEM SGN SHARED SHELL SIGNAL SIN SINGLE SLEEP SOUND SPACE SPC SQR STATIC STEP STICK STOP STR STRIG STRING SUB SWAP SYSTEM TAB TAN THEN TIME TIMER TO TROFF TRON TYPE UBOUND UCASE UEVENT UNLOCK UNTIL USING VAL VARPTR VARSEG VIEW WAIT WEND WHILE WIDTH WINDOW WRITE XOR'''.split())
FILL='NAMEVALUESTRINGBUFFERCOUNTERINDEXPOINTER'
def cn(obj):
    """constants of an object with the self pointers of the strings cleared"""
    o,_=omf.parse(obj); g=[x for x in o.segs[1:] if x['name'].endswith('BC_CN')]
    if not g: return b''
    d=Con(g[0]['data']); ptr=sorted(f[0] for f in g[0]['fix']); d=bytearray(d)
    for p in ptr: d[p:p+2]=b'\0\0'
    d=Con(d); d.ptr=ptr; return d
class Con(bytes): pass
def pads(d):
    r=[]
    for p in d.ptr:
        n=struct.unpack_from('<H',d,p-2)[0]
        if n&1: r.append(p+2+n)
    return r
def zero(d,ptr):
    d=bytearray(d)
    for p in ptr: d[p:p+2]=b'\0\0'
    return bytes(d)
MOD='T'
def comp(src,opts=OPT):
    t=tempfile.mkdtemp(prefix='pr',dir=H+'/work')
    try:
        open(t+'/%s.BAS'%MOD,'wb').write(src.replace('\n','\r\n').encode('cp437')); return open(qb45.bc(t,MOD,opts)[0],'rb').read()
    finally: shutil.rmtree(t)
TOK=re.compile(r"\"[^\"\n]*\"|'[^\n]*|[A-Za-z][A-Za-z0-9.]*[%&!#$]?")
VAR=re.compile(r'^(?:[A-Z]?L|[CVPUX])[0-9A-F]+(?=[.%&!#$]|$)')
def sections(s):
    """(name, text) for the module level code and each procedure"""
    r=[];cur='';nm='';
    for l in s.split('\n'):
        m=re.match(r'(SUB|FUNCTION) ([A-Za-z0-9.]+)',l)
        if m: r.append([nm,cur]);cur='';nm=m.group(2)
        cur+=l+'\n'
    r.append([nm,cur[:-1]]); return r
def isvar(t): return VAR.match(t) and not re.match(r'^P[0-9A-F]{5}',t)
def names(secs):
    seen={};glob=set()
    for t in TOK.findall(secs[0][1]):
        if isvar(t): glob.add(VAR.match(t).group())
    for n,x in secs:
        for t in TOK.findall(x):
            if isvar(t):
                b=VAR.match(t).group(); k=('',b) if b in glob and b[0] in 'CV' else (n,b); seen.setdefault(k,1)
    return list(seen),glob
def apply(secs,glob,ext,last={}):
    out=[]; done={}
    for n,x in secs:
        def f(m):
            t=m.group()
            if not isvar(t): return t
            b=VAR.match(t).group(); k=('',b) if b in glob and b[0] in 'CV' else (n,b)
            if k not in done:
                L=len(b)+ext.get(k,0); z=last.get(k,''); v=b+fill(b,L-len(b)); v=v[:-1]+z if z else v; used=done.setdefault(('',),{'V'})
                if v in RES: v=v[:1]+'Q'+v[2:]
                if L<len(b) or v in used:
                    if L==1:
                        us=done.setdefault(('1',n),set())|done.setdefault(('1',''),set()); o=[c for c in (b[0] if t[-1]=='$' or n=='' else 'IXNKJTABCDEFGHLMOPQRSUVWYZ') if c+t[len(b):] not in us and (n or c not in used) and (not z or c==z)]
                        if o: v=o[0]; done['1',n].add(v+t[len(b):])
                        else: L=2
                    while L>1:
                        for c in (''.join(q) for q in itertools.product('1234567890XYZJKWQ',repeat=min(L,4)-1)):
                            c+='A'*(L-1-len(c)); v=b[0]+c; v=v[:-1]+z if z else v
                            if v not in used and v not in RES: break
                        else: L+=1; continue
                        break
                used.add(v); done[k]=v
            return done[k]+t[len(b):]
        out.append(TOK.sub(f,x))
    return ''.join(out)
def fill(b,e): return (FILL*2)[:e]
def milp_(nm,ext,E,need,pd,last):
    import numpy as np
    from scipy.optimize import milp,LinearConstraint,Bounds
    from scipy.sparse import lil_matrix
    # length change = up - down; residue handled by an integer multiple of 256; slack marks unsatisfiable pads
    n=len(nm); c=len(pd); N=2*n+c+2*c; A=lil_matrix((c,N)); lo=np.zeros(N); hi=np.zeros(N); cost=np.zeros(N)
    for i,k in enumerate(nm):
        for j in range(c):
            if E[k][j]: A[j,i]=E[k][j]; A[j,n+i]=-E[k][j]
        hi[i]=39-len(k[1])-ext[k]; hi[n+i]=len(k[1])+ext[k]-(2 if k in last else 1); cost[i]=cost[n+i]=1
    for j in range(c):
        A[j,2*n+j]=-256; lo[2*n+j]=-40;hi[2*n+j]=40
        A[j,2*n+c+j]=1;A[j,2*n+2*c+j]=-1; hi[2*n+c+j]=hi[2*n+2*c+j]=255; 
    B=np.array(need,float); T=N+c+n; one=N+c
    A=lil_matrix(np.hstack([A.toarray(),np.zeros((c,c+n))])); cost=np.concatenate([cost,150*np.ones(c),2*np.ones(n)]); lo=np.concatenate([lo,np.zeros(c+n)]); hi=np.concatenate([hi,np.ones(c+n)])
    G={}
    for i,k in enumerate(nm): G.setdefault(k[1][0],[]).append(i)
    grp=[]                      # at most one single letter name per letter and scope
    for q,v in G.items():
        gl=[i for i in v if nm[i][0]=='']; lc={}
        for i in v:
            if nm[i][0]: lc.setdefault(nm[i][0],[]).append(i)
        grp+=[gl+x for x in lc.values()] or [gl]
    st=lil_matrix((2*c+n+len(grp),T)); ub=np.zeros(2*c+n+len(grp))
    for j in range(c): st[j,2*n+c+j]=1; st[j,N+j]=-255; st[c+j,2*n+2*c+j]=1; st[c+j,N+j]=-255
    for i,k in enumerate(nm):   # length >= 2 - single
        r=2*c+i; st[r,n+i]=1; st[r,i]=-1; st[r,one+i]=-1; ub[r]=len(k[1])+ext[k]-2
    for q,v in enumerate(grp):
        for i in v: st[2*c+n+q,one+i]=1
        ub[2*c+n+q]=1
    r=milp(cost,constraints=[LinearConstraint(A.tocsr(),B,B),LinearConstraint(st.tocsr(),-np.inf,ub)],integrality=np.ones(T),bounds=Bounds(lo,hi),options=dict(time_limit=int(os.environ.get('MT','90')),mip_rel_gap=0.0))
    if r.x is None: raise SystemExit('no solution '+r.message)
    x=np.rint(r.x).astype(int); return {k:int(ext[k]+x[i]-x[n+i]) for i,k in enumerate(nm)},[pd[j] for j in range(c) if x[N+j]]
def solve(prog,mod,src,log=print):
    global MOD
    MOD=mod; P=Prog(prog); m=[x for x in P.mods if x['name']==mod][0]
    secs=sections(src); nm,glob=names(secs); ex=ThreadPoolExecutor(os.cpu_count())
    ext={k:2 for k in nm}; base=cn(comp(apply(secs,glob,ext))); org=zero(P.dg[m['cn']:m['cn']+len(base)],base.ptr); pd=pads(base)
    bad=[a for a in range(len(base)) if base[a]!=org[a] and a not in pd]
    if bad: log('constants differ at',['%x'%a for a in bad[:10]]); return None
    last={}; lastpad=set()
    def eff2(k):
        d=cn(comp(apply(secs,glob,ext,{k:'Q'}))); return [i for i,a in enumerate(pd) if d[a]!=base[a] and d[a]==ord('Q')|128]
    for k,r in zip(nm,ex.map(eff2,nm)):
        for i in r:
            lastpad.add(i); c=org[pd[i]]
            if chr(c&127).isalnum() and c>127: last[k]=chr(c&127)
            else: log('pad %x wants last letter %02x of %s'%(pd[i],c,k))
    best=None; X=H+'/work/gen/%s/%s.EXT'%(prog,mod)
    if os.environ.get('WARM') and os.path.exists(X):
        e0,last,lastpad=__import__('pickle').load(open(X,'rb')); ext={k:e0.get(k,2) for k in nm}
    for it in range(int(os.environ.get('ITER','4'))):
        def eff(k):
            e=dict(ext); s=1 if len(k[1])+e[k]<39 else -1; e[k]+=s
            try: d=cn(comp(apply(secs,glob,e,last)))
            except qb45.QBError: return [0]*len(pd)
            return [s*(((d[a]-base[a]+128)&255)-128) for a in pd]
        base=cn(comp(apply(secs,glob,ext,last)))
        E=dict(zip(nm,ex.map(eff,nm)))
        for k in nm:
            for i in lastpad: E[k][i]=0
        need=[0 if i in lastpad else (org[a]-base[a])&255 for i,a in enumerate(pd)]
        ext,unsat=milp_(nm,ext,E,need,pd,last)
        res=apply(secs,glob,ext,last); d=cn(comp(res)); left=[a for a in pd if d[a]!=org[a]]
        log('%s: %d pads, %d names, unsatisfied %d, differing after %s'%(mod,len(pd),len(nm),len(unsat),['%x:%02x/%02x %r'%(a,d[a],org[a],bytes(d[max(0,a-20):a])) for a in left[:12]]))
        if best is None or len(left)<len(best[0]): best=(left,res); __import__('pickle').dump((ext,last,lastpad),open(H+'/work/gen/%s/%s.EXT'%(prog,mod),'wb'))
        if len(left)<=len(unsat): break
    return best[1]
if __name__=='__main__':
    p=H+'/work/gen/%s/%s.BAS'%tuple(sys.argv[1:3]); r=solve(sys.argv[1],sys.argv[2],open(p).read())
    if r: open(H+'/work/gen/%s/%s.PAD'%tuple(sys.argv[1:3]),'w').write(r)
