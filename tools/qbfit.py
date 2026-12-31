"""qbfit.py PROG [MODULE [proc]]: settle, by compiling, what the machine code leaves open.

BC keeps by-value arguments, saved registers and named variables in the same kind of stack slots.  For each
procedure that does not compile to the original code the undecided slots are switched between "temporary" and
"variable" and variables are given an explicit DIM, as long as that brings the listing closer to the original.
The decisions are kept in tools/fit_PROG.json."""
import sys,os,struct,json,re,difflib,collections
import qb45,omf,qblib,qbcfg,qbout,qbcmp,qbgen
from qbdec import Bad
from qbpad import comp
import qbpad
H=qblib.H
class Fit:
    def __init__(s,prog):
        s.G,s.O=qbout.make(prog); s.C=qbcmp.Cmp(prog); s.P=s.C.P; s.prog=prog; s.M=qblib.md(); s.mods={}
        s.org={}
    def cstr(s,dg,a,sz):
        n,p=struct.unpack_from('<HH',dg,a) if a+4<=len(dg) else (0,1)
        return 'K'+repr(bytes(dg[a+4:a+4+n])) 
    def norm(s,m,im,a,e,far,opnd,org):
        """normalised listing"""
        r=[]; sy=s.C.syms
        while a<e:
            x=im[a]
            if x==0x9a: t=far(a+1); r.append((a,'call '+str(sy.get(t,'%x'%t if t else '?')))); a+=5; continue
            c=None; n=0
            if x==0xcd and 0x34<=im[a+1]<=0x3d:
                if im[a+1]==0x3d: r.append((a,'fwait')); a+=2; continue
                b=(bytes([0x26,0xd8|(im[a+2]&7)])+im[a+3:a+10]) if im[a+1]==0x3c else bytes([0xd8+im[a+1]-0x34])+im[a+2:a+10]
                c=next(s.M.disasm(bytes(b),a,1),None); n=1
            if not c: c=next(s.M.disasm(bytes(im[a:a+12]),a,1),None); n=0
            if not c: r.append((a,'db %02x'%x)); a+=1; continue
            t=c.op_str; sz=c.size+n
            if c.mnemonic[0]=='j' or c.mnemonic=='call': t='.'
            else: t=opnd(a,sz,c.mnemonic,t)
            if c.mnemonic=='nop': a+=sz; continue
            r.append((a,('F ' if n else '')+c.mnemonic+' '+t.replace('word ptr ',''))); a+=sz
        return r
    def lim(s,m): return min([x['cn'] for x in s.P.mods if x['cn']>m['cn']]+[s.P.mods[0]['ds']])
    def original(s,p):
        if p.a in s.org: return s.org[p.a]
        P=s.P;m=p.m; e=p.e; im=P.im; lim=s.lim(m)
        far=lambda a:struct.unpack_from('<H',im,a+2)[0]*16+struct.unpack_from('<H',im,a)[0]
        def op(a,sz,mn,t):
            def f(q):
                v=int(q.group(),16)
                if not m['cn']<=v<lim: return q.group()
                if 'dword' in t or 'qword' in t: return 'K'+bytes(P.dg[v:v+(4 if 'dword' in t else 8)]).hex()
                if mn=='mov' and t.startswith('ax, 0x') or mn=='mov' and '[' not in t:
                    n,pt=struct.unpack_from('<HH',P.dg,v); return 'K'+repr(bytes(P.dg[v+4:v+4+n])) if pt==v+4 or n==0 else q.group()
                if '['+q.group()+']' in t: return 'W%04x'%struct.unpack_from('<H',P.dg,v)[0]
                return q.group()
            return re.sub(r'(?<!- )(?<!\+ )\b0x[0-9a-f]+\b',f,t)
        r=s.norm(m,im,p.a,e,far,op,p.a); s.org[p.a]=s.dnorm(p,r); return s.org[p.a]
    def dnorm(s,p,r):
        """number the private static variables of a STATIC procedure"""
        if not p.static: return [t for a,t in r]
        lo=s.lo[p.m['name']]; hi=p.m['cn']; seen={}
        def f(q):
            v=int(q.group(),16)
            return seen.setdefault(v,'D%d'%len(seen)) if lo<=v<hi else q.group()
        return [re.sub(r'(?<=\[)0x[0-9a-f]+(?=\])|(?<=[ab]x, )0x[0-9a-f]+\b',f,t) for a,t in r]
    def ours(s,p,src):
        m=p.m; qbpad.MOD=m['name']; obj=comp(src); o,out,unk=s.C.resolve(obj,m)
        code=[k for k in out if k!='far' and out[k][2]['cls']=='BC_CODE'][0]; d=out[code][0]; g=out[code][2]
        cn=out.get('BC_CN',(b'',0,0))[0]; fars={q:t for n,q,t in out.get('far',[]) if n==code}
        fx={q:dp for q,loc,mode,fr,tg,dp,sz in g['fix'] if loc==1 and tg[0]==0 and o.segs[tg[1]]['name']=='BC_CN'}
        dg=s.P.dg; lim=s.lim(m)
        def op(a,sz,mn,t):
            z=re.match(r'^[a-z]x, (0x[0-9a-f]+)$',t)
            if mn=='mov' and z and not any(q in fx for q in range(a,a+sz)):
                v=int(z.group(1),16)
                if m['cn']<=v<lim:
                    n,pt=struct.unpack_from('<HH',dg,v)
                    if pt==v+4 or n==0: return t.replace(z.group(1),'K'+repr(bytes(dg[v+4:v+4+n])))
            for q in range(a,a+sz):
                if q in fx:
                    v=struct.unpack_from('<H',d,q)[0]; c=v-m['cn']
                    w='K'+bytes(cn[c:c+(4 if 'dword' in t else 8)]).hex() if 'dword' in t or 'qword' in t else 'W%04x'%struct.unpack_from('<H',cn,c)[0] if '[' in t else 'K'+repr(bytes(cn[c+4:c+4+struct.unpack_from('<H',cn,c)[0]]))
                    return re.sub(r'\b%s\b|\b%d\b'%(hex(v),v),lambda z:w,t)
            return t
        hd=sorted(q-1-3 for q,t in fars.items() if d[q-1]==0x9a and s.C.syms.get(t) in('B$ENRA','B$ENSA') and d[q-4]==0xb9)
        a,e=(0x30,hd[0]-3 if hd else len(d)) if p.main else (hd[0],s.jend(d,hd[0]))
        if p.main and not hd:
            pass
        return s.dnorm(p,s.norm(m,d,a,e,lambda q:fars.get(q),op,a))
    def jend(s,d,h):
        return h-3+3+struct.unpack_from('<H',d,h-2)[0]
    def mod(s,m):
        n=m['name']
        if n not in s.mods:
            M=s.mods[n]=qbout.Mod(s.O,m); M.render(); t=M.text(); 
            x=[int(q,16)+4 for l in t if l.startswith('DIM SHARED') or 'SHARED' in l for q in re.findall(r'\bV([0-9A-F]+)\b',l)]
            s.lo=getattr(s,'lo',{}); s.lo[n]=max(x+[m['data']+6])
        return s.mods[n]
    def reproc(s,p):
        """decompile p again under its present decisions"""
        x=qbgen.S(s.G,p)
        try: s.G.result[p.a]=(x,x.start(),None)
        except (Bad,IndexError,KeyError,TypeError) as e: return False
        s.O.let.pop(p.a,None); M=s.mod(p.m); s.O.nm={k:v for k,v in s.O.nm.items() if k[1:2]!=(p.a,)}
        s.O.mod=p.m
        if p.main: M.main=s.O.proc(p.a)
        else: M.bodies[p.a]=s.O.proc(p.a)
        return True
    def score(s,p):
        A=s.original(p)
        t='\n'.join(s.mod(p.m).text(p.a))+'\n'
        for a,b in s.G.cfg.get('edit',{}).get(p.m['name'],()): t=t.replace(a,b)
        try: B=s.ours(p,t)
        except (qb45.QBError,IndexError) as e: s.err=str(e); return 9999,[]
        if A==B: return 0,[]
        if len(B)>4*len(A): return 9998,[]
        ops=[z for z in difflib.SequenceMatcher(None,A,B,autojunk=False).get_opcodes() if z[0]!='equal']
        return sum(max(i2-i1,j2-j1) for t,i1,i2,j1,j2 in ops),[(A[i1:i2],B[j1:j2]) for t,i1,i2,j1,j2 in ops]
    def cands(s,p):
        """slots that could be either"""
        x=s.G.result[p.a][0]; st=collections.Counter(); r=set()
        for z in s.G.linear(p):
            i=s.G.dis(z)
            if i.op=='mov' and i.o[0][0]=='m':
                l=x.loc(i.o[0])
                if l and l[0]=='l' or l and (p.main or p.static) and l[1]>=p.m['data']: st[l]+=1
            if i.op=='lea' and i.o[0]==('r','ax') and s.G.syms.get(s.G.dis(s.G.dis(i.end).end).t)=='B$SASS': st[x.loc(i.o[1])]+=1
        return [l for l in sorted(st,key=lambda l:l[-1]) if st[l]==1]
    def fit(s,p,maxit=int(os.environ.get('IT','400'))):
        s.mod(p.m)
        if p.main and p.e-p.a<4: return 0,[]
        ok=s.reproc(p); best,df=s.score(p)
        if best==0: return 0,df
        n=0; imp=True
        while imp and best and n<maxit:
            imp=False; off=self_offsets(df)
            C=s.cands(p); x=s.G.result[p.a][0]; mv=[]
            for l in C: 
                near=0 if l[-1] in off else 1
                mv+=[(near,k,l) for k in ('temp','keep') if (l in getattr(p,k))==False]
            mv+=[(0 if l[-1] in off else 1,'dim',l) for l in s.locals(p)]
            for near,k,l in sorted(mv,key=lambda z:z[0]):
                n+=1
                if n>maxit: break
                sv=(set(p.temp),set(p.keep),list(s.G.cfg.setdefault('dim',{}).get(p.a,[])))
                if k=='dim':
                    d=list(sv[2]); d.remove(l) if l in d else d.append(l); s.G.cfg['dim'][p.a]=sorted(d,key=lambda q:q[-1])
                else:
                    p.temp.discard(l);p.keep.discard(l); getattr(p,k).add(l)
                if s.reproc(p):
                    b,d2=s.score(p)
                    if b<best: best=b;df=d2;imp=True;break
                p.temp,p.keep=sv[0],sv[1]; s.G.cfg['dim'][p.a]=sv[2]; s.reproc(p)
        return best,df
    def locals(s,p):
        t='\n'.join(s.mod(p.m).bodies.get(p.a,[])); r=set()
        if p.main or p.static: return []
        for q in re.findall(r'\b[A-Z]?L([0-9A-F]+)\b',re.sub(r'"[^"]*"','',t)): r.add(('l',p.a,int(q,16)))
        return sorted(r,key=lambda l:l[-1])
    def save(s):
        d={'temp':{},'keep':{},'dim':{}}
        for p in s.G.procs.values():
            for k in('temp','keep'):
                if getattr(p,k): d[k]['%x'%p.a]=sorted(getattr(p,k))
        for a,v in s.G.cfg.get('dim',{}).items():
            if v: d['dim']['%x'%a]=v
        json.dump(d,open(H+'/tools/fit_%s.json%s'%(s.prog,os.environ.get('OUT','')),'w'),indent=0)
def self_offsets(df):
    r=set()
    for a,b in df:
        for t in a: r.update(int(q,16) for q in re.findall(r'bp - (0x[0-9a-f]+|\d+)',t)) if 'bp - ' in t else r.update(int(q,16) for q in re.findall(r'\[(0x[0-9a-f]+)\]',t))
    return r
if __name__=='__main__':
    F=Fit(sys.argv[1]); bad=0;tot=0
    for m in F.G.mods:
        if len(sys.argv)>2 and m['name']!=sys.argv[2]: continue
        for p in [m['main']]+m['procs']:
            if len(sys.argv)>3 and p.name not in sys.argv[3:]: continue
            F.err=''; b,df=F.fit(p); tot+=1
            if b:
                bad+=1; print('%s %s: %d %s'%(m['name'],p.name,b,F.err[-200:] if b>9000 else ''))
                for a,c in df[:int(os.environ.get('N','4'))]: print('    orig',' ; '.join(a)[:260]); print('    ours',' ; '.join(c)[:260])
    print('%d of %d procedures match'%(tot-bad,tot)); F.save()
