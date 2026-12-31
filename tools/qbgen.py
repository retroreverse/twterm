"""Structure recovery and BASIC output."""
import struct,sys,re,collections
from qbdec import Prog,Bad,s16
from qbexec import Ex,K,isk,REL,NEG,FLIP
class S(Ex):
    """structured parser of one procedure"""
    def start(s):
        P=s.P;p=s.p; s.ins=[];s.inj=set();a=p.a; s.labels={};s.done=[];s.inl=set();s.stdorder=[]
        a=p.a if p.main else p.a+8
        s.end=p.ret if p.ret else p.e
        while a<s.end:
            i=P.dis(a); s.ins.append(a)
            if i.op=='callf' and P.syms.get(i.t)=='B$INPP': a=P.dis(i.end).t; s.ins.append(i.end); s.inj.add(i.end); continue
            a=i.end
        s.pos={x:k for k,x in enumerate(s.ins)}
        s.back=collections.defaultdict(list); s.fwd=collections.defaultdict(list)
        for x in s.ins:
            i=P.dis(x)
            if x in s.inj: continue
            if i.op in REL and P.dis(i.end).op=='jmp' and P.dis(i.end).end==i.t: continue
            if i.op in REL and P.dis(i.end).op=='dec' and P.dis(i.end).end==i.t: continue
            if i.op in('je','jge'):         # SGN()
                q=P.dis(i.end); q=P.dis(P.dis(q.end).end) if i.op=='je' and q.op=='mov' and q.o==[('r','ax'),('i',1)] and P.dis(q.end).op=='jge' else q
                if q.op=='neg' and q.o==[('r','ax')] and q.end==i.t: continue
            if i.op[0]=='j' and i.t is not None: (s.back if i.t<=x else s.fwd)[i.t].append(x)
            elif i.op=='call' and i.t!=i.end: s.labels.setdefault(i.t,'sub')
        s.fors={}; s.exits=[]; s.ctx=[]; s.find_for(); s.reset(); s.items=[]
        # epilogue of a procedure
        body_end=s.end; s.epi=None
        if not p.main: body_end=s.epilogue()
        s.bend=body_end
        r=s.seq(s.ins[0] if s.ins else s.end,body_end); return r
    def prev(s,a): return s.P.dis(s.ins[s.pos[a]-1]) if a in s.pos else s.P.dis(s.ins[-1])
    def epilogue(s):
        """STDL/ERAS calls and the result load before B$EXSA; returns the end of the user's code"""
        P=s.P;p=s.p; k=len(s.ins)-1
        if P.syms.get(P.dis(s.ins[k]).t)!='B$EXSA': raise Bad('no EXSA')
        k-=1; e=s.ins[k+1]; I=lambda k:P.dis(s.ins[k])
        nm=lambda k:P.syms.get(I(k).t) if I(k).op=='callf' else None
        if nm(k)=='B$SCPF':
            d=I(k-2).o[1] if I(k-2).op=='lea' else I(k-2).o[1]
            l=('l',p.a,-d[4]) if d[0]=='m' else ('g',d[1]); p.func='$'; p.fvar=l; s.note(l,'$'); k-=3; e=s.ins[k+1]
        elif I(k).op=='mov' and I(k).o[0]==('r','ax'):
            o=I(k).o[1]
            if o[0]=='i' and p.static: p.func='$';p.fvar=('g',o[1]); s.note(p.fvar,'$'); k-=1
            elif o[0]=='m' and s.loc(o):
                l=s.loc(o)
                if l[0]=='p': 
                    p.fvar=l; p.func=P.types.get(l) if P.types.get(l) in('!','#') else '!'; k-=1
                else: p.func='%'; p.fvar=l; k-=1
            e=s.ins[k+1]
        elif I(k).op=='mov' and I(k).o[0]==('r','dx') and I(k-1).o[0]==('r','ax'):
            p.func='&'; p.fvar=s.loc(I(k-1).o[1]); s.note(p.fvar,'&'); k-=2; e=s.ins[k+1]
        std=[]
        while e not in s.fwd and k>=2 and nm(k) in('B$STDL','B$ERAS') and I(k-1).op=='push' and (I(k-2).op=='lea' or p.static and I(k-2).op=='mov' and I(k-2).o[1][0]=='i'):
            std.append((nm(k),-I(k-2).o[1][4] if I(k-2).op=='lea' else None)); k-=3; e=s.ins[k+1]
        std.reverse(); s.epi=std; s.stdorder=[('l',p.a,x) for n,x in std if x is not None]
        return e
    def find_for(s):
        """FOR loops:  jmp T ; body: ... ; step ; T: mov [v],ax ; cmp ; jcc body"""
        P=s.P
        for x in s.ins:
            i=P.dis(x)
            if i.op!='jmp' or i.t<=x or i.t not in s.pos: continue
            try: s.isfor(x,i)
            except Bad: pass
        for f in s.fors.values():
            for k in('lim','step'):
                if k in f and f[k][0]=='m':
                    l=s.loc(f[k])
                    if l and s.refs[l]==(2 if k=='lim' else 3): s.temp.add(l)
            if f['kind']=='i' and f['up'] is None:
                l=s.loc(f['lim']) if f['lim'][0]=='m' else None
                if l and s.refs[l]==3: s.temp.add(l)
    def isfor(s,x,i):
        P=s.P
        if 1:
            b=i.end; b=b+1 if P.dis(b).op=='nop' else b
            T=P.dis(i.t); pv=None
            if T.op=='mov' and T.o[0]==('r','si') and T.o[1][0]=='m' and T.o[1][3]==('bp',) and T.o[1][4]>0:
                pv=('v',('p',s.p.a,T.o[1][4])); T=P.dis(T.end)      # loop variable is a parameter
                if T.o[0][0]!='m' or T.o[0][3]!=('si',): return
            if T.op=='mov' and T.o[0][0]=='m' and T.o[1]==('r','ax'):
                v=pv or T.o[0]; c=P.dis(T.end)
                if c.op=='cmp' and c.o[0]==('r','ax'):
                    j=P.dis(c.end)
                    if j.op in('jle','jge') and j.t==b: s.fors[x]=dict(b=b,T=i.t,v=v,lim=c.o[1],end=j.end,kind='i',up=j.op=='jle'); 
                    elif j.op in('jg','jl') and P.dis(j.end).op=='jmp' and P.dis(j.end).t==b: s.fors[x]=dict(b=b,T=i.t,v=v,lim=c.o[1],end=P.dis(j.end).end,kind='i',up=j.op=='jg')
                elif c.op=='cmp' and c.o[0][0]=='m' and c.o[1]==('i',0):
                    # variable step
                    j=P.dis(c.end); j2=P.dis(j.end)
                    if j.op!='jl' or j2.op!='jmp': return
                    c1=P.dis(j2.end); q=P.dis(c1.end); 
                    if c1.op!='cmp': return
                    en=j2.t; c2=P.dis(en); q2=P.dis(c2.end); e=q2.end if q2.t==b else P.dis(q2.end).end
                    s.fors[x]=dict(b=b,T=i.t,v=v,lim=c1.o[1],end=e,kind='i',up=None,step=c.o[0])
            elif T.op=='mov' and T.o[0][0]=='m' and T.o[1][0]=='r':
                pass
            elif T.op=='fstp' and T.o[0][0]=='m':
                # floating: fstp v ; fwait; fld lim ; fld v ; fwait ; FCMP ; jae body
                k=s.pos[i.t]; seq=[P.dis(z) for z in s.ins[k:k+10]]
                for z in seq:
                    if z.op in('jbe','jae') and z.t==b: s.fors[x]=dict(b=b,T=i.t,v=T.o[0],end=z.end,kind='f',up=z.op=='jbe',seq=seq); break
                    if z.op in('ja','jb'):
                        z2=P.dis(z.end)
                        if z2.op=='jmp' and z2.t==b: s.fors[x]=dict(b=b,T=i.t,v=T.o[0],end=z2.end,kind='f',up=z.op=='ja',seq=seq); break
    # ---- 
    def sv(s): return ({k:v for k,v in s.r.items()},list(s.st),list(s.f),dict(s.val))
    def rs(s,x): s.r=dict(x[0]);s.st=list(x[1]);s.f=list(x[2]);s.val=dict(x[3])
    def seq(s,a,e):
        """parse [a,e) into a list of statements"""
        save=s.items; s.items=[]; P=s.P
        while a<e:
            if a in s.labels or a in s.fwd or a in s.back: 
                keep=None
                if a in s.fwd or [x for x in s.back[a] if not any(f['b']==a and f['T']<x<f['end'] for f in s.fors.values())] or a in s.labels: s.joined()
                s.items.append(('label',a))
            h=a+1 if P.dis(a).op=='nop' and a+1 in s.back else a
            if h in s.back:
                c=[x for x in s.back[h] if h<=x<e and (h,x) not in s.exits]
                c.sort(reverse=True); done=False
                for x in c:
                    s.exits.append((h,x))
                    if s.loopok(h,x,e):
                        a=s.loop(h,x,e); done=True; break
                if done: continue
            a=s.stmt(a,e)
        r=s.items; s.items=save; return r
    def joined(s):
        if s.st or s.f: raise Bad('values live across a join (stack %r)'%(s.st,))
        s.reset()
    def loopend(s,x):
        i=s.P.dis(x); return i.end
    def loopok(s,h,x,e):
        i=s.P.dis(x)
        for f in s.fors.values():
            if f['b']==h and f['T']<x: return False
        end=i.end; end+=s.P.im[end]==0x90
        for q in s.ins[s.pos[h]:s.pos[x]]:
            j=s.P.dis(q)
            if j.op=='jmp' and j.t>end and j.t<=e and not s.isexit(j.t):
                pv=s.prev(q)
                if pv.op in REL and pv.t==j.end and not(h-1 in s.pos and s.P.im[h-1]==0x90): return False
        return True
    def isexit(s,t): return t==s.bend or any(t==c[1] for c in s.ctx)
    def loop(s,h,x,e):
        P=s.P; i=P.dis(x); end=i.end; s.joined()
        s.ctx.append(('DO',end))
        try:
            if i.op=='jmp':
                pv=s.prev(x)
                if pv.op in REL and pv.t==end:
                    # jcc +3 ; jmp head
                    b=s.seq(h,pv.a+0) if False else s.condtail(h,pv.a)
                    c=s.cond(REL[pv.op]); w=s.neg(c); s.items.append(('doloop',None,b,w,end)); return end
                # top tested?
                save=s.items; s.items=[]; a=h; top=None; st=s.sv()
                try:
                    while a<x:
                        j=P.dis(a)
                        if j.op in REL:
                            k=P.dis(j.end)
                            if j.t==k.end and k.op=='jmp' and (k.t==end or k.t==end+1 and P.im[end]==0x90) and not s.items: top=s.cond(REL[j.op]); a=k.end
                            break
                        if j.op in('jmp','ret') or (a!=h and (a in s.back or a in s.fwd)): break
                        if j.op=='call': break
                        a=s.step(a,x)
                        if s.items: break
                except Bad: pass
                s.items=save
                if top:
                    b=s.seq(a,x); s.items.append(('doloop',top,b,None,end))
                else:
                    s.rs(st); b=s.seq(h,x); s.items.append(('doloop',None,b,None,end))
                s.reset(); return end
            b=s.condtail(h,x); c=s.cond(REL[i.op]); s.items.append(('doloop',None,b,c,end)); return end
        finally: s.ctx.pop()
    def condtail(s,h,x):
        """body of a bottom tested loop: statements up to the test, whose value stays in the flags"""
        return s.seq(h,x)
    def neg(s,c):
        if c[0]=='nz': return ('z',c[1])
        if c[0]=='z': return ('nz',c[1])
        return ('rel',NEG[c[1]],c[2],c[3])
    def stmt(s,a,e):
        """one instruction or one structured statement"""
        P=s.P;i=P.dis(a)
        if a in s.fors and s.fors[a]['end']<=e+0: return s.forloop(a,e)
        if i.op in REL: 
            j=P.dis(i.end)
            if j.op!='jmp' or i.t!=j.end:
                if s.isexit(i.t) or 1: s.items.append(('if',s.cond(REL[i.op]),[('goto',i.t)],None)); s.want(i.t); return i.end
            return s.iff(a,i,j,e)
        if i.op=='jmp':
            if i.t==i.end: return i.end
            s.goto(i.t); s.resetlive(); return i.end
        if i.op=='call' and i.t==i.end: s.st.append(('ip',)); return i.end
        if i.op=='call':
            s.items.append(('gosub',i.t)); s.clob(); return i.end
        if i.op=='ret': s.items.append(('return',)); return i.end
        n=len(s.items)
        r=s.step(a,e)
        return r
    def resetlive(s): s.reset()
    def goto(s,t): s.items.append(('goto',t)); s.want(t)
    def want(s,t): s.labels.setdefault(t,'goto')
    def iff(s,a,i,j,e):
        P=s.P; c=s.cond(REL[i.op]); X=j.t; p=j.end
        si=list(s.items); sv=s.sv(); fl=s.fl; xs=list(s.exits); so=list(s.stdorder)
        try: sel=s.select(a,c,i,j,e)
        except Bad as x:
            sel=None
        if sel is None: s.items[:]=si; s.rs(sv); s.fl=fl; s.exits[:]=xs; s.stdorder[:]=so
        if sel: return sel
        if c[0]=='z' or X>e or X<p:
            s.items.append(('if',s.neg(c),[('goto',X)],None)); s.want(X); return p
        st=s.sv(); L=s.prev(X) if X<s.end else s.P.dis(s.ins[-1])
        if X in s.pos or X==s.end:
            if L.op=='jmp' and L.a>=p and L.t>X and L.t<=e and not (any(L.t==z[1] for z in s.ctx) and L.t!=e and 0):
                F=L.t
                if not s.crosses(X,F):
                    b=s.seq(p,L.a); s.joined0(); el=s.seq(X,F); s.items.append(('if',c,b,el)); s.joined0(); return F
        b=s.seq(p,X); s.items.append(('if',c,b,None)); s.joined0(); return X
    def crosses(s,X,F): return False
    def joined0(s): 
        if s.st or s.f: raise Bad('live values after IF')
        s.reset()
    def select(s,a,c,i,j,e):
        P=s.P
        if c[0]!='rel': return None
        if s.items and s.items[-1][0]=='let' and c[3]==s.items[-1][1] and not(s.ty(c[3])=='$' and c[2][0] in('v','str')): c=('rel',FLIP[c[1]],c[3],c[2])
        if c[2][0]!='v' or c[2][1][0]=='p': return None
        T=c[2][1]; it=s.items[-1] if s.items else None
        if not it or it[0]!='let' or it[1]!=c[2]: return None
        t=s.ty(c[2]).replace('4','&'); k=s.pos[a]
        if t=='%':
            cm=P.dis(s.ins[k-1]); mv=P.dis(s.ins[k-2])
            if not(cm.op=='cmp' and cm.o[0][0]=='m' and mv.op=='mov' and mv.o[0]==cm.o[0]): return None
            if mv.o[1][0]!='r' and T not in s.temp: return None
        elif t=='$':
            n=sum(1 for z in s.ins if s.refsin(z,T)); 
            if T[0]=='g' and s.refs[T]!=n: return None
            if n<2 and T not in s.temp: return None
            total=n
        elif t=='&':
            total=sum(1 for z in s.ins if s.refsin(z,T))
            if total<3 and T not in s.temp: return None
        else: return None
        # collect the cases
        v=s.items.pop()[2]; cases=[]; p=a; end=None; r0=dict(s.r); r0={x:(v if y==('v',T) else y) for x,y in r0.items()}
        while True:
            tests=[]
            # p is at the jcc of a test
            while True:
                i=P.dis(p);j=P.dis(i.end)
                if i.op not in REL or j.op!='jmp' or i.t!=j.end: raise Bad('select test %x'%p)
                r,k1=s.tst(REL[i.op],T); q=j.end
                nx=s.peek(q,T)
                if nx:
                    p2,(r2,k2)=nx; i2=P.dis(p2);j2=P.dis(i2.end)
                    if r=='>=' and r2=='<=' and j2.t==j.t: tests.append(('to',k1,k2)); body=j2.end; nextc=j.t; break
                    if r=='>=' and r2=='>' and j.t==j2.end: 
                        tests.append(('to',k1,k2)); nx=s.peek(j2.end,T); 
                        if not nx: raise Bad('select')
                        p=nx[0]; continue
                    tests.append((NEG[r],k1)); p=p2; continue
                tests.append((r,k1)); body=q; nextc=j.t; break
            if nextc<=p or nextc>e: raise Bad('case jumps back %x'%p)
            L=s.prev(nextc)
            if L.op!='jmp': raise Bad('case end %x'%nextc)
            if L.t<nextc or L.t>e and not s.isexit(L.t): raise Bad('case end backwards %x'%nextc)
            if end is None: end=L.t
            elif L.t!=end: raise Bad('case ends differ %x'%nextc)
            s.reset(); s.r.update(r0 if not cases and len(tests)==1 and t=='%' else {}); s.ctx.append(('SELECT',None)); b=s.seq(body,L.a); s.ctx.pop(); s.joined0(); cases.append((tests,b))
            if nextc==end: el=None; break
            nx=s.peek(nextc,T)
            if not nx: el=s.seq(nextc,end); s.joined0(); break
            p=nx[0]
        if t=='$':
            nt=sum(2 if z[0]=='to' else 1 for q in cases for z in q[0])
            std=sum(1 for z in s.ins if s.refsin(z,T) and P.syms.get(P.dis(P.dis(P.dis(z).end).end).t)=='B$STDL')
            if total!=1+nt+std: raise Bad('select temp used elsewhere')
            if T in s.stdorder: s.stdorder.remove(T)
        if t=='&' and total!=1+sum(2 if z[0]=='to' else 1 for q in cases for z in q[0]): raise Bad('select temp used elsewhere')
        s.P.seltemps.add(T)
        s.items.append(('select',v,cases,el)); s.reset(); return end
    def refsin(s,z,T):
        return s.P.irefs(s.p,z)==T
    def tst(s,rel,T):
        c=s.cond(rel)
        return (c[1],c[3]) if c[2]==('v',T) else (FLIP[c[1]],c[2])
    def peek(s,a,T):
        """is there a further test of T at a?  returns address of its jcc and the constant"""
        save=s.items; s.items=[]; st=s.sv(); q=a
        try:
            for _ in range(40):
                i=s.P.dis(q)
                if i.op in REL:
                    f=s.fl
                    if s.items or not f or f[0] not in 'islf' or ('v',T) not in f[1:3] : return None
                    j=s.P.dis(i.end)
                    if j.op!='jmp' or i.t!=j.end: return None
                    s.last=f; return q,s.tst(REL[i.op],T)
                if i.op[0]=='j' or i.op in('call','ret'): return None
                if i.op=='cmp' and i.o[0]!=None and i.o[0][0]=='m' and s.loc(i.o[0])!=T: return None
                q=s.step(q,s.end)
                if s.items: return None
        except Bad: return None
        finally: s.items=save; f=s.fl; s.rs(st); s.fl=f
        return None
    def forloop(s,a,e):
        P=s.P;f=s.fors[a];i=P.dis(a); pv=f['v'][0]=='v'; v=None if pv else s.loc(f['v']); vn=f['v'] if pv else ('v',v) if v else s.mem(f['v'])
        if f['kind']=='i':
            init=s.reg('ax'); lim=s.val_(f['lim']); sf=s.val_(f['step']) if 'step' in f else None
        else:
            init=s.f.pop(); s.typed(vn,'!' if f['v'][1]==4 else '#'); sf=None
            z=s.sv(); q=P.dis(f['T']).end; sit=s.items; s.items=[]
            while P.dis(q).op not in REL: q=s.step(q,e)
            fl=s.fl; s.items=sit; s.rs(z); lim=fl[1] if fl[2]==vn else fl[2]
        s.joined0(); 
        s.ctx.append(('FOR',f['end']))
        s.r['ax']=vn if v and f['kind']=='i' else None
        b=s.seq(f['b'],f['T']); n=s.reg('ax') if f['kind']=='i' else s.f.pop()
        if n[0]!='bin' or n[1] not in '+-' or n[2]!=vn: raise Bad('for step %r'%(n,))
        step=n[3] if n[1]=='+' else K(-n[3][1]) if n[3][0]=='k' else ('un','-',n[3],s.ty(n[3]))
        s.ctx.pop(); s.items.append(('for',vn,init,lim,step,b,f['end'])); s.reset(); s.r['ax']=vn if v and f['kind']=='i' else None
        return f['end']
sys.setrecursionlimit(20000)
SFX='%&!#$'
class Gen(Prog):
    def __init__(s,name,codeend,cfg):
        super().__init__(name); s.codeend=codeend; s.scan(); s.cfg=cfg
        s.ext={}; s.dims={}; s.fixarr={}; s.elsize={}; s.notlong=set(); s.tempg=set(); s.seltemps=set(); s.changed=False; s.bseg=cfg.get('bseg'); s.names={}
        for a,v in cfg.get('ext',{}).items(): s.ext[a]=v
        s.syms.update(cfg.get('syms',{}))
        for a,t in cfg.get('types',{}).items(): s.types[a]=t
        s.pnames=dict(cfg.get('procs',{})); s.sarr=cfg.get('arrays',{}); s.result={}
        s.refs=collections.Counter()
        for p in s.procs.values():
            for z in s.linear(p):
                l=s.irefs(p,z)
                if l and l[0]=='g' and l[1]>=s.mods[0]['data'] and not p.m['data']<=l[1]<min([x['data'] for x in s.mods if x['data']>p.m['data']]+[1<<16]): continue   # just a number
                if l: s.refs[l]+=1
            p.temp=set(cfg.get('temp',{}).get(p.a,())); p.keep=set(cfg.get('keep',{}).get(p.a,()))
    def linear(s,p):
        a=p.a if p.main else p.a+8; e=p.ret or p.e
        while a<e:
            i=s.dis(a); yield a; a=i.end
            if i.op=='callf' and s.syms.get(i.t)=='B$INPP': a=s.dis(a).t
    def irefs(s,p,z):
        i=s.dis(z)
        for o in i.o:
            if o[0]=='m':
                if o[3]==() and o[2]!='es:': return ('g',o[4]&0xffff)
                if o[3]==('bp',): return ('l',p.a,-o[4]) if o[4]<0 else ('p',p.a,o[4])
        if i.op=='mov' and i.o[0][0]=='r' and i.o[1][0]=='i' and i.o[1][1]>=0x30: return ('g',i.o[1][1])
        return None
    def starr(s,c,terms): 
        return None
    def solve(s,only=None):
        for n in range(8):
            s.changed=False; s.result={}
            for a,p in s.procs.items():
                if only and a not in only: continue
                x=S(s,p)
                try: s.result[a]=(x,x.start(),None)
                except (Bad,IndexError,KeyError,TypeError) as e:
                    import traceback
                    s.result[a]=(x,None,'%s: %s @%s'%(type(e).__name__,e,' '.join('%s:%d'%(t.filename[-8:-3],t.lineno) for t in traceback.extract_tb(e.__traceback__)[-3:])))
            if not s.changed: break
        return s.result
