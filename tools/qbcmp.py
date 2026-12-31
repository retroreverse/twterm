"""qbcmp.py PROG MODULE [proc...]: compile work/gen/MODULE.BAS (or src) and compare it with the original image,
with the fixups resolved to the original addresses.  Prints per procedure status and a diff of the listings."""
import sys,os,struct,tempfile,shutil,difflib,re
import qb45,omf,qblib,qbcfg
from qbdec import Prog
H=qblib.H
def build(path,mod,opts='/O/AH/C:512',keep=None):
    t=keep or tempfile.mkdtemp(prefix='pr',dir=H+'/work')
    try:
        open(t+'/%s.BAS'%mod,'wb').write(open(path).read().replace('\n','\r\n').encode('cp437'))
        o,w=qb45.bc(t,mod,opts); return open(o,'rb').read(),w
    finally:
        if not keep: shutil.rmtree(t)
class Cmp:
    def __init__(s,prog):
        s.P=P=Prog(prog); P.codeend=qbcfg.END[prog]; P.scan(); s.syms=dict(P.syms); s.syms.update(qbcfg.CFG[prog].get('syms',{}))
        s.by={}
        for a,n in s.syms.items(): s.by.setdefault(n,a)
        for a,v in qbcfg.CFG[prog]['ext'].items(): s.by[v[0].upper()]=a; s.by['_'+v[0].lower()]=a
        if P.name in qbcfg.CFG and 'bseg' in qbcfg.CFG[P.name]: s.by['B$SEG']=P.dgs*16+qbcfg.CFG[P.name]['bseg']
        for m in P.mods:
            for p in m['procs']: s.by[qbcfg.CFG[prog].get('procs',{}).get(p.a,p.name).upper()]=p.a
    def resolve(s,obj,m):
        """object -> (segment name -> bytes, unresolved externals)"""
        P=s.P; o,_=omf.parse(obj); base={'BC_DATA':m['data'],'BC_CN':m['cn'],'BC_DS':m['ds'],'BC_FT':m['ft'],'COMMON':m['com']}
        out={}; unk=set(); L={}
        for g in o.segs[1:]:
            d=bytearray(g['data']); cov=set()
            for p,loc,mode,fr,tg,dp,sz in g['fix']:
                if tg[0]==0: 
                    n=o.segs[tg[1]]['name']; f=o.segs[tg[1]]['cls']
                    if n.endswith('_CODE') or f=='BC_CODE': lin=m['a']; 
                    elif n in base: lin=P.dgs*16+base[n]
                    else: unk.add('seg '+n); lin=0
                elif tg[0]==2:
                    n=o.ext[tg[1]]
                    if n.upper() in s.by: lin=s.by[n.upper()]
                    elif n in s.by: lin=s.by[n]
                    else: unk.add(n); lin=None
                else: lin=P.dgs*16
                L[(g['name'],p)]=(tg,dp)
                cov.update(range(p,p+sz))
                if lin is None: continue
                if loc==3: # far pointer
                    a=0x1000000 # taken from the original below
                    out.setdefault('far',[]).append((g['name'],p,lin+dp))
                elif loc==1: 
                    v=struct.unpack_from('<H',d,p)[0]
                    struct.pack_into('<H',d,p,(v+lin+dp-(P.dgs*16 if g['cls']!='BC_CODE' or tg[0]!=0 or not(o.segs[tg[1]]['cls']=='BC_CODE') else m['a']))&0xffff)
            out[g['name']]=(d,cov,g)
        return o,out,unk
def lst(P,im,a,e,rel,far,syms,org,q):
    """listing of [a,e) of im for the diff; jump targets relative to org"""
    M=qblib.md(); r=[]
    while a<e:
        x=im[a]
        if x==0x9a and a+5<=e:
            t=far(a+1); r.append((a,'call '+str(syms.get(t,'%x'%t if t else '?')))); a+=5; continue
        if x==0xcd and 0x34<=im[a+1]<=0x3d:
            if im[a+1]==0x3d: r.append((a,'fwait')); a+=2; continue
            b=(bytes([0x26,0xd8|(im[a+2]&7)])+im[a+3:a+10]) if im[a+1]==0x3c else bytes([0xd8+im[a+1]-0x34])+im[a+2:a+10]
            c=next(M.disasm(bytes(b),a,1),None); 
            if c: r.append((a,('F %x '%im[a+1])+c.mnemonic+' '+c.op_str)); a+=c.size+1; continue
        c=next(M.disasm(bytes(im[a:a+12]),a,1),None)
        if not c: r.append((a,'db %02x'%x)); a+=1; continue
        t=c.op_str
        if c.mnemonic[0]=='j' or c.mnemonic=='call':
            try: t='.%x'%(int(t,16)-org)
            except ValueError: pass
        r.append((a,c.mnemonic+' '+t.replace('word ptr ',''))); a+=c.size
    return r
def cut(t): return t if len(t)<300 else t[:300]+' ...'
def main(prog,mod,only=(),path=None,verbose=True,obj=None):
    C=Cmp(prog); P=C.P; m=[x for x in P.mods if x['name']==mod][0]
    if obj is None:
        obj,w=build(path or H+'/work/gen/%s/%s.BAS'%(prog,mod),mod)
    o,out,unk=C.resolve(obj,m)
    if unk: print('unresolved',sorted(unk))
    code=[k for k in out if k!='far' and out[k][2]['cls']=='BC_CODE'][0]; d=out[code][0]
    fars={p:t for n,p,t in out.get('far',[]) if n==code}; opub={x[2]:x[0] for x in o.pub if x[1]==1}
    im=P.im; 
    # procedures of the object
    starts=[]; heads=sorted(p-1-3 for p,t in fars.items() if d[p-1]==0x9a and C.syms.get(t) in('B$ENRA','B$ENSA') and d[p-4]==0xb9)
    oe=(P.mods[P.mods.index(m)+1]['a'] if m is not P.mods[-1] else P.codeend); L=len(d)
    orgs=[(m['a']+0x30,'main')]+[(p.a,C.P.procs[p.a].name) for p in m['procs']]+[(oe,None)]
    news=[(0x30-0,'main')]+[(h,None) for h in heads]+[(L,None)]
    print('%s: code %x/%x, procs %d/%d'%(mod,L,oe-m['a'],len(news)-2,len(orgs)-2),'; '.join('%s %x/%x'%(n,out[n][2]['len'],z) for n,z in (('BC_DATA',0),('BC_CN',0),('BC_DS',0),('BC_FT',0),('COMMON',m['comlen'])) if n in out))
    farn=lambda a:fars.get(a)
    faro=lambda a:struct.unpack_from('<H',im,a+2)[0]*16+struct.unpack_from('<H',im,a)[0]
    good=0; n=min(len(orgs),len(news))-1; res=[]
    for k in range(n):
        a,nm=orgs[k];e=orgs[k+1][0]; b=news[k][0];f=news[k+1][0]
        x=bytes(im[a:e]);y=bytearray(d[b:f]); 
        for p,t in fars.items():
            if b<=p<f-3 and p-b+4<=len(x):
                if faro(a+p-b)==t and a+p-b+2 in P.I.rel: y[p-b:p-b+4]=x[p-b:p-b+4]
        if k==n-1 and len(y)<len(x)<len(y)+16 and not any(x[len(y):]): x=x[:len(y)]
        ok=bytes(y)==x; good+=ok; res.append((nm,ok))
        if only and not(nm in only): continue
        if ok: continue
        print('== %s @%x: size %x/%x'%(nm,a,f-b,e-a))
        if not verbose: continue
        A=lst(P,im,a,e,None,faro,C.syms,a,0);B=lst(P,d,b,f,None,farn,C.syms,b,0)
        sa=[re.sub(r'\.[0-9a-f]+$','.J',z[1]) for z in A];sb=[re.sub(r'\.[0-9a-f]+$','.J',z[1]) for z in B]
        nn=0
        for tag,i1,i2,j1,j2 in difflib.SequenceMatcher(None,sa,sb,autojunk=False).get_opcodes():
            if tag=='equal':
                ds=[(A[i1+q],B[j1+q]) for q in range(i2-i1) if A[i1+q][1]!=B[j1+q][1]]; continue
            print('  %x orig: %s\n        ours: %s'%(A[i1][0] if i1<len(A) else e,cut(' ; '.join(z[1] for z in A[i1:i2])),cut(' ; '.join(z[1] for z in B[j1:j2])))); nn+=1
            if nn>int(os.environ.get('N','12')): print('  ...'); break
    print('matching %d of %d'%(good,len(orgs)-1))
    return C,m,o,out,res
if __name__=='__main__':
    try: C,m,o,out,res=main(sys.argv[1],sys.argv[2],sys.argv[3:])
    except qb45.QBError as x: print(x)
