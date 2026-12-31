"""Symbolic execution and structuring of one procedure.  Used by qbgen.py."""
import struct,collections,re
from qbdec import Bad,s16
from qbsig import SIG,PRINTS
REL={'je':'=','jne':'<>','jl':'<','jle':'<=','jg':'>','jge':'>=','jb':'<','jbe':'<=','ja':'>','jae':'>='}
FLIP={'=':'=','<>':'<>','<':'>','>':'<','<=':'>=','>=':'<='}
NEG={'=':'<>','<>':'=','<':'>=','>=':'<','>':'<=','<=':'>'}
RANK={None:0,'%':1,'&':2,'4':2.5,'!':3,'#':4,'$':5}
SMALL=('ax','bx','cx','dx','si','di')
def K(n): return ('k',n&0xffff)
def isk(n,v=None): return n[0]=='k' and (v is None or n[1]==v)
def sub(n,f):
    """rebuild a node with f applied to children"""
    return tuple(f(x) if isinstance(x,tuple) and x and isinstance(x[0],str) else [f(y) for y in x] if isinstance(x,list) else x for x in n)
class Ex:
    def __init__(s,P,p):
        s.P=P;s.p=p;s.m=p.m;s.dg=P.dg
        s.temp=set(getattr(p,'temp',()));s.keep=set(getattr(p,'keep',()));s.val={};s.tm={};s.tv={};s.inlat={};s.tmpstr=set()
        s.refs=P.refs
    # ---- variables
    def loc(s,mem):
        """location named by a direct memory operand, or None"""
        _,sz,sg,regs,d=mem
        if regs==(): return ('g',d&0xffff)
        if regs==('bp',):
            if d>0: return ('p',s.p.a,d)
            return ('l',s.p.a,-d)
        return None
    def note(s,loc,t):
        o=s.P.types.get(loc)
        if RANK.get(t,0)>RANK.get(o,0): s.P.types[loc]=t; s.P.changed=True
    def ty(s,n):
        k=n[0]
        if k=='v':
            l=n[1]; t=s.P.types.get(l); return t or '%'
        if k=='k': return '%'
        if k=='kl': return '&'
        if k=='kf': return '!' if len(n[1])==4 else '#'
        if k=='str': return '$'
        if k in('bin','un','cvt'): return n[-1]
        if k=='rel': return '%'
        if k in('call','ucall'): return n[3]
        if k=='arr': return s.P.types.get(('a',)+n[1]) or '%'
        if k=='fix': return '$'
        return '%'
    def addr2node(s,n,kind=None):
        """a pushed near address -> the thing it points at"""
        if n[0]=='k':
            a=n[1]
            if s.P.isconst(s.m,a):
                if kind=='$': return ('str',s.P.cstr(a))
                return ('cref',a)
            return ('v',('g',a))
        if n[0]=='lea': return ('v',('l',s.p.a,n[1]))
        if n[0]=='pa': return ('v',('p',s.p.a,n[1]))
        if n[0]=='arr' or n[0]=='call' or n[0]=='ucall' or n[0]=='fix': return n
        if n[0]=='bin': return n if n[-1]=='$' else s.effaddr(n)
        if n[0]=='desc': return ('v',n[1])
        raise Bad('address? %r @%x'%(n,s.cur))
    def effaddr(s,n):
        c=[0];terms=[]
        def walk(x,k):
            if x[0]=='k': c[0]+=s16(x[1])*k
            elif x[0]=='bin' and x[1]=='+': walk(x[2],k);walk(x[3],k)
            elif x[0]=='bin' and x[1]=='-' : walk(x[2],k);walk(x[3],-k)
            elif x[0]=='bin' and x[1]=='*' and x[3][0]=='k': walk(x[2],k*s16(x[3][1]))
            else: terms.append((x,k))
        walk(n,1)
        if len(terms)==1 and terms[0][0][0] in('pa','lea') and terms[0][1]==1: return ('fld',s.addr2node(terms[0][0]),c[0]&0xffff)
        if len(terms)==1 and terms[0][0][0]=='arr' and terms[0][1]==1: return ('fld',terms[0][0],c[0]&0xffff)
        r=s.P.starr(c[0]&0xffff,terms)
        return r if r else ('ea',c[0]&0xffff,tuple(terms))
    # ---- execution of a run of instructions
    def reset(s): s.r={x:None for x in SMALL+('es',)}; s.st=[]; s.f=[]; s.fl=None; s.val={}
    prevst=0
    def out(s,*it):
        s.items.append(it)
        if it[0]!='stdl': s.prevst=s.cur
    def reg(s,x):
        if x in('al',): 
            v=s.r['ax']
            return v
        if x=='sp': return ('sp',)
        v=s.r.get(x)
        if v is None:
            if x in ('ds','es','cs'): return ('seg',x)
            return ('?',x)
        return v
    def mem(s,o):
        """node for the contents of a memory operand"""
        _,sz,sg,regs,d=o; l=s.loc(o)
        if l:
            if l[0]=='p': return ('pa',l[2]) if sz==2 else ('v',l)
            if l in s.val: return s.val[l]
            if l[0]=='g' and s.P.isconst(s.m,l[1]):
                n=sz if sz>2 else 0
                if n: return ('kf',bytes(s.dg[l[1]:l[1]+n]))
                return ('kw',l[1])
            hl=(l[0],)+l[1:-1]+((l[-1]-2) if l[0]=='g' else l[-1]+2,)
            if sz==2 and hl in s.val and s.ty(s.val[hl]) in ('&','4','!'): return ('hi',s.val[hl])
            if sz==2 and s.P.types.get(hl) in('&','4','!') and s.P.types.get(l) in(None,'%') and hl not in s.P.notlong: return ('hi',('v',hl))
            if sz==4: s.note(l,'!')
            if sz==8: s.note(l,'#')
            return ('v',l)
        base=[s.reg(x) for x in regs]
        if len(base)==1:
            b=base[0]
            if b[0]=='pa':
                l=('p',s.p.a,b[1]); 
                if d==0:
                    if sz==4: s.note(l,'!')
                    if sz==8: s.note(l,'#')
                    return ('v',l)
                if d==2 and sz==2 and s.P.types.get(l) in ('&','4','!'): return ('hi',('v',l))
                return ('fld',('v',l),d)
            if b[0]=='arr':
                l=('a',)+b[1]
                if sg!='es:' and not s.P.types.get(l): pass
                if d==0:
                    if sz==4: s.note(l,'!')
                    elif sz==8: s.note(l,'#')
                    return b
                if d==2 and sz==2 and s.P.types.get(l) in('&','4','!'): return ('hi',b)
                return ('fld',b,d)
            if b[0]=='ptr': return b[1]     # pointer returned by a float function
            if b[0]=='k' and sg!='es:': return s.mem(('m',sz,sg,(),b[1]+d))
            if b[0]=='desc': return ('dw',b[1],d)
            if sg=='es:' and s.r['es']==('segv',): return ('call','PEEK({0})',[b if not d else ('bin','+',b,K(d),'%')],'%')
            if b[0]=='call' and b[3] in('@!','@#'): return ('call',b[1],b[2],b[3][1])
            if sg!='es:': return s.addr2node(('bin','+',b,K(d),'%') if d else b)
        raise Bad('mem %r %r'%(o,base))
    def val_(s,o):
        if o[0]=='i': return K(o[1])
        if o[0]=='r': return s.reg(o[1])
        return s.mem(o)
    def comb(s,hi,lo):
        """dx:ax pair -> long node"""
        if hi[0]=='hi': return hi[1] if lo[0]!='k' or hi[1][0]!='kl' else hi[1]
        if hi[0]=='sx': return ('cvt',hi[1],'&')
        if hi[0]=='k' and lo[0]=='k': return ('kl',hi[1]<<16|lo[1])
        if hi[0]=='v' and lo[0]=='v':
            a,b=hi[1],lo[1]
            if a[:-1]==b[:-1] and (a[-1]-b[-1] in((2,) if a[0]=='g' else (-2,))): s.note(b,'4'); return ('v',b)
        if hi[0]=='kw' and lo[0]=='kw' and hi[1]==lo[1]+2: return ('k4',lo[1])
        if hi[0]=='fld' and hi[1]==lo and hi[2]==2:
            if lo[0]=='v': s.note(lo[1],'4')
            if lo[0]=='arr': s.note(('a',)+lo[1],'4')
            return lo
        if hi[0]=='ph' and hi[1]==lo: return lo
        raise Bad('pair %r %r'%(hi,lo))
    def typed(s,n,t):
        """record that node n is used as type t"""
        if n[0]=='v': s.note(n[1],t)
        elif n[0]=='arr': s.note(('a',)+n[1],t)
        elif n[0]=='k4': return ('kf',bytes(s.dg[n[1]:n[1]+4])) if t=='!' else ('kl',struct.unpack_from('<I',s.dg,n[1])[0])
        return n
    def pop(s): 
        if not s.st: raise Bad('stack empty')
        return s.st.pop()
    def arg(s,k):
        """pop one runtime argument of kind k"""
        if k=='i': return s.pop()
        if k=='s': 
            n=s.pop(); n=s.addr2node(n,'$')
            if n[0]=='v' and n[1] in s.val: return s.val[n[1]]
            return s.typed(n,'$')
        if k=='l': 
            lo=s.pop();hi=s.pop(); return s.typed(s.comb(hi,lo),'&')
        if k=='f':
            lo=s.pop()
            if lo[0]=='fst': return lo[1]
            hi=s.pop(); return s.typed(s.comb(hi,lo),'!')
        if k=='d':
            lo=s.pop()
            if lo[0]=='fst': return lo[1]
            w=[lo]+[s.pop() for _ in range(3)]
            if lo[0]=='kw': return ('kf',bytes(s.dg[lo[1]:lo[1]+8]))
            if lo[0]=='v': s.note(lo[1],'#'); return lo
            if lo[0]=='arr': s.note(('a',)+lo[1],'#'); return lo
            raise Bad('double arg %r'%(w,))
        if k=='p': 
            o=s.pop();g=s.pop(); return ('far',g,o)
        if k=='q':
            n=s.pop();o=s.pop();g=s.pop()
            if isk(n,0): return s.typed(s.addr2node(o,'$'),'$')
            if g[0]=='call' and g[1]=='VARSEG({0})' and o[0]=='arr' and g[2][0]==o:
                s.P.fixarr.setdefault(o[1],n[1]); return ('fix',o,n[1])
            return ('fix',s.addr2node(o) if g==('seg','ds') else ('farv',g,o),n[1])
        if k=='a':
            o=s.pop(); return ('desc',s.dloc(o))
        if k=='n': return s.addr2node(s.pop())
        if k=='c': return s.pop()
        raise Bad('kind '+k)
    def dloc(s,o):
        n=s.addr2node(o)
        if n[0]=='cref': return ('g',n[1])
        if n[0]!='v': raise Bad('descriptor %r'%(o,))
        return n[1]
    def args(s,ks):
        r=[s.arg(k) for k in reversed(ks)]; r.reverse(); return r
    def istemp(s,l,ins):
        if l in s.keep: return False
        if l in s.temp: return True
        if (s.p.main or s.p.static) and l[0]=='l': return True
        if s.st or s.f: return l[0]=='l'
        return False
    def store(s,l,v,ins):
        """assignment of node v to location l"""
        for k in [k for k in s.val if k==l]: del s.val[k]
        if v[0]=='ucall' and not any(v is z for z in s.done) or s.istemp(l,ins) or (l[0]=='l' and s.refs[l]==1 and l not in s.keep and v[0]!='ucall' and ins.op=='mov' and ins.o[1][0]=='r' and s.tm.get(ins.o[1][1],0)<s.prevst):
            if v[0]=='ucall': s.done.append(v)
            s.val[l]=v; return True
        s.let(('v',l),v); return False
    def sm(s,a,b):
        """same expression up to the order of commutative operands"""
        if a==b: return True
        if not(isinstance(a,tuple) and isinstance(b,tuple)) : return isinstance(a,list) and isinstance(b,list) and len(a)==len(b) and all(map(s.sm,a,b))
        def fl(n):
            if n[0]=='bin' and n[1]=='+' and n[4]=='%': return fl(n[2])+fl(n[3])
            if n[0]=='bin' and n[1]=='-' and n[4]=='%' and n[3][0]=='k': return fl(n[2])+[K(-n[3][1])]
            return [n]
        if a[:1]==('bin',) and b[:1]==('bin',) and a[1] in'+-' and a[4]=='%': return sorted(map(repr,fl(a)))==sorted(map(repr,fl(b)))
        return len(a)==len(b) and all(map(s.sm,a,b))
    def copyout(s,d,v):
        """t$ = a$(i) ; call(t$) ; a$(i) = t$  is what BC makes of call(a$(i))"""
        if d[0] not in('arr','fix') or v[0]!='v': return False
        if v[1] in s.inlat:
            a,k=s.inlat[v[1]]
            if a[k][0]=='tmp' and a[k][1]==d: a[k]=d; return True
        c=[it[2] for it in s.items[-1:] if it[0]=='sub']+[x[2] for x in [s.r.get('ax')]+list(s.val.values())+s.st if isinstance(x,tuple) and x and x[0]=='ucall']
        for a in c:
            if v in a:
                for k in range(len(s.items)-1,-1,-1):
                    it=s.items[k]
                    if it[0]=='let' and it[1]==v and s.sm(it[2],d): del s.items[k]; a[a.index(v)]=it[2]; s.inl.add(v[1]); return True
                    pv=s.items[k-1] if k else ('',)
                    if it[0]=='let' and it[1]==v and pv[0]=='let' and s.sub_(it[2],pv[1],pv[2])==d: del s.items[k]; a[a.index(v)]=d; s.inl.add(v[1]); return True
                    if it[0] not in('let','sub','stdl'): break
        return False
    def sub_(s,n,a,b):
        if n==a: return b
        if isinstance(n,(tuple,list)): return type(n)(s.sub_(x,a,b) for x in n)
        return n
    def let(s,d,v):
        if s.copyout(d,v): return
        s.out('let',d,v)
        # an assignment makes copies of the old value stale: keep them as they are (CSE), the
        # compiler only reuses values that are still valid
    def fixlet(s): pass
    def run(s,a,e):
        """execute [a,e); returns list of items.  Control flow instructions are not allowed here."""
        while a<e: a=s.step(a,e)
        return a
    def step(s,a,e):
        i=s.P.dis(a); op=i.op; o=i.o; r=s.r; s.cur=a
        if op=='mov' and o[0][0]=='r': s.tm[o[0][1]]=s.time(o[1],a)
        if op=='mov' and o[0][0]=='m' and o[1][0]=='r' and s.loc(o[0]): s.tv[s.loc(o[0])]=s.tm.get(o[1][1],a)
        if op=='nop' or op=='fwait': return i.end
        if op=='mov':
            d,v=o[0],o[1]
            if d[0]=='r':
                if d[1]=='es':
                    if v[0]=='m' and s.loc(v)==('g',s.P.bseg): r['es']=('segv',); return i.end
                    r['es']=s.val_(v); return i.end
                if d[1]=='bl' and v[0]=='m': 
                    r['bx']=s.mem(v); return i.end
                n=s.val_(v)
                # boolean from flags:  mov r,0 ; jcc +1 ; dec r
                j=s.P.dis(i.end)
                if v==('i',0) and j.op in REL and s.P.dis(j.end).op=='dec' and s.P.dis(j.end).o[0]==d and j.t==s.P.dis(j.end).end and s.fl:
                    r[d[1]]=s.cond(NEG[REL[j.op]]); return j.t
                if d==('r','ax') and v[0]=='i' and s.P.mods[0]['data']<=v[1]<s.P.mods[0]['cn'] and j.op=='mov' and j.o[0][0]=='m' and j.o[1]==d: n=('call','VARPTR({0})',[('v',('g',v[1]))],'%')
                r[d[1]]=n; return i.end
            # to memory
            n=s.val_(v) if v[0]!='r' or v[1]!='al' else ('byte',r['ax'])
            l=s.loc(d)
            if v==('r','dx') and n[0] in('sx','ph','hi') and l:
                j=s.P.dis(i.end); l2=s.loc(j.o[0]) if j.op=='mov' and j.o[0][0]=='m' else None
                if l2 and l2==l[:-1]+(l[-1]+(2 if l[0]=='l' else -2),) and j.o[1]==('r','ax'):
                    v2=s.comb(n,r['ax']); s.note(l2,'&'); s.store(l2,v2,i); return j.end
            if n==('seg','ds'):
                j=s.P.dis(i.end); tv=getattr(s,'lastsadd',None); s.lastsadd=None
                if tv is None and j.op=='lea': tv=('v',('l',s.p.a,-j.o[1][4]))
                if tv is None and j.op=='mov' and j.o[0]==('r','ax') and j.o[1][0]=='i': tv=('v',('g',j.o[1][1])); s.vptr=j.o[1][1]
                n=('call','VARSEG({0})',[tv or ('v',l)],'%')
            if v[0]=='r' and n[0]=='k' and n[1]==getattr(s,'vptr',None): n=('call','VARPTR({0})',[('v',('g',n[1]))],'%'); s.vptr=None
            if d[1]==2 and l is None:
                t=s.memd(d)
                j=s.P.dis(i.end)
                # long store:  mov [m],ax ; mov [m+2],dx
                if j.op=='mov' and j.o[0][0]=='m' and j.o[0][2:4]==d[2:4] and j.o[0][4]==d[4]+2 and (s.isdx(j.o[1],n) ):
                    v2=s.comb(s.val_(j.o[1]),n)
                    if t[0]=='v': s.note(t[1],s.ty(v2) if s.ty(v2) in('&','!') else '&')
                    if t[0]=='arr': s.note(('a',)+t[1],'&' if s.ty(v2)!='!' else '!')
                    s.out('let',t,v2); s.wr(t); return j.end
                s.out('let',t,n); s.wr(t); 
                if v[0]=='r': pass
                return i.end
            if d[1]==1: 
                b=s.reg(d[3][0]); s.out('stmt','POKE {0}, {1}',[b,n[1]]); return i.end
            j=s.P.dis(i.end)
            if j.op=='mov' and j.o[0][0]=='m' and j.o[0][1]==2:
                l2=s.loc(j.o[0]); w=-2 if l and l[0]=='l' else 2
                if l2 and l and l2[:-1]==l[:-1] and l2[-1]==l[-1]+w and s.isdx(j.o[1],n,l):
                    v2=s.comb(s.val_(j.o[1]),n)
                    if v2[0]=='cvt' or v2[0]=='kl' or s.ty(v2)=='&' : s.note(l,'&')
                    elif s.ty(v2)=='!': s.note(l,'!')
                    s.store(l,v2,i) or s.wr(('v',l)); return j.end
            if not s.store(l,n,i):
                s.wr(('v',l))
                if v[0]=='r':
                    r[v[1]]=('v',l) if n[0]!='desc' else n
            return i.end
        if op=='xor' and o[0]==o[1]: r[o[0][1]]=K(0); return i.end
        if op=='xor' and o[0]==('r','bh'): return i.end
        if op=='lea':
            if o[1][3]!=('bp',): raise Bad('lea')
            r[o[0][1]]=('lea',-o[1][4]) if o[1][4]<0 else ('pa',o[1][4]); return i.end
        if op=='push':
            v=o[0]; s.st.append(s.val_(v)); return i.end
        if op=='pop': r[o[0][1]]=s.pop(); return i.end
        if op=='cdq':
            r['dx']=('sx',r['ax']); return i.end
        if op in('add','sub','and','or','xor','inc','dec','shl','neg','not','adc','sbb'): return s.arith(i,e)
        if op=='imul':
            x=r['ax'];y=s.val_(o[0])
            r['ax']=('bin','*',y,x,'%') if s.reversed_(x,y,o[0],'ax') else ('bin','*',x,y,'%'); r['dx']=None; return i.end
        if op=='idiv':
            v=s.val_(o[0]); x=r['ax']; r['ax']=('bin','\\',x,v,'%'); r['dx']=('bin','MOD',x,v,'%'); return i.end
        if op=='cmp':
            x=s.val_(o[0]);y=s.val_(o[1]); s.fl=('i',y,x,1) if o[0][0]=='r' and s.reversed_(x,y,o[1],o[0][1]) else ('i',x,y); return i.end
        if op=='xchg':
            if o[0][0]=='m': r[o[1][1]]=('xc',s.memd(o[0]),r[o[1][1]]); return s.swap(i)
        if op[0]=='f': return s.fpu(i)
        if op=='callf': return s.call(i,e)
        if op=='in': r['ax']=('call','INP({0})',[r['dx']],'%'); return i.end
        if op=='xor' : pass
        if op=='out': s.out('stmt','OUT {0}, {1}',[r['dx'],r['ax']]); return i.end
        raise Bad('%r'%i)
    def time(s,o,a):
        """address at which the value of operand o was first evaluated"""
        if o[0]=='r': return s.tm.get(o[1],a)
        if o[0]=='m':
            l=s.loc(o)
            if l in s.val: return s.tv.get(l,a)
        return a
    def simple(s,n): return n[0]=='v' and n[1][0] in 'gl'
    def reversed_(s,x,y,o,d):
        """x (in register d, evaluated first) op y (operand o): BC evaluates the more complex operand first and,
        of two plain variables, the right one.  True if the source order is y op x"""
        if s.simple(x) and s.simple(y) and not(o[0]=='m' and s.loc(o) in s.val): return True
        return s.time(o,s.cur)<s.tm.get(d,s.cur) and o[0] in('r','m') and y[0]!='k'
    def swap(s,i):
        # mov ax,[a]; xchg [b],ax; mov [a],ax   (2 words for 4 byte variables)
        j=s.P.dis(i.end)
        x=s.r[i.o[1][1]]; A,B=x[2],x[1]
        if j.op=='xchg':
            k=s.P.dis(j.end);k2=s.P.dis(k.end); s.note(A[1],'4');s.note(B[1],'4'); end=k2.end
        else: end=j.end
        s.out('stmt','SWAP {0}, {1}',[A,B]); s.r['ax']=None; s.r['dx']=None
        return end
    def isdx(s,o,lo,l=None):
        if o[0]=='r': return o[1]=='dx' and s.r['dx'] is not None and (s.r['dx'][0] in('hi','sx','ph') or s.r['dx'][0]=='kw' or (s.r['dx'][0] in('v','fld') and lo[0] in('v','arr') and s.r['dx']!=lo and s.pairish(s.r['dx'],lo)))
        if o[0]=='i' and lo[0]=='k':
            if l is None: return True
            return s.P.types.get(l) in('&','4')
        return False
    def pairish(s,hi,lo):
        try: s.comb(hi,lo); return True
        except Bad: return False
    def memd(s,o):
        n=s.mem(o)
        if n[0]=='pa': raise Bad('store to parameter pointer')
        return n
    def wr(s,t): pass
    def arith(s,i,e):
        op=i.op;o=i.o;r=s.r
        if o[0]==('r','sp'): return i.end
        if op=='or' and o==[('r','ax'),('r','dx')] and s.pairish(r['dx'],r['ax']):
            s.fl=('nz',s.comb(r['dx'],r['ax'])); return i.end
        if op=='and' and o[0]==o[1]==('r','ax'):
            # SGN():  and ax,ax ; je L ; mov ax,1 ; jge L ; neg ax ; L:
            q=[i]
            for _ in range(4): q.append(s.P.dis(q[-1].end))
            if [z.op for z in q[1:]]==['je','mov','jge','neg'] and q[1].t==q[3].t==q[4].end: r['ax']=('call','SGN({0})',[r['ax']],'%'); return q[4].end
        if op in('and','or') and o[0]==o[1]: 
            s.fl=('nz' if op=='and' else 'z',s.val_(o[0])); return i.end        # or: compare with 0 of a value in a register
        BOP={'add':'+','sub':'-','and':'AND','or':'OR','xor':'XOR'}
        # 32-bit pairs
        j=s.P.dis(i.end)
        if op in('add','sub','and','or','xor','neg') and i.o[0]==('r','ax') and r['dx'] is not None and r['dx'][0] in('hi','sx','ph') and ((j.op in('adc','sbb') and op in('add','sub','neg')) or (j.op==op and j.o[0]==('r','dx'))):
            if op=='neg':
                k=s.P.dis(j.end); x=s.comb(r['dx'],r['ax']); n=('un','-',x,'&'); r['ax']=n; r['dx']=('ph',n); return k.end
            x=s.comb(r['dx'],r['ax']); lo=s.val_(o[1]);hi=s.val_(j.o[1]); y=s.comb(hi,lo)
            n=('bin',BOP[op],x,y,'&'); r['ax']=n; r['dx']=('ph',n); return j.end
        if op=='or' and o[0]==('r','ax') and r['ax'] is not None and s.pairish(s.val_(o[1]),r['ax']) and o[1][0]=='m' and s.val_(o[1])[0] in('hi','fld'):
            s.fl=('nz',s.comb(s.val_(o[1]),r['ax'])); return i.end
        if op=='xor' and o[1]==('r','dx') and r['dx'] and r['dx'][0]=='sx':
            x=r['ax']; n=('call','ABS({0})',[x],'%'); r['ax']=n; return j.end
        if o[0][0]=='r':
            d=o[0][1]
            if op=='inc': n=('bin','+',r[d],K(1),'%')
            elif op=='dec': n=('bin','-',r[d],K(1),'%')
            elif op=='neg':
                x=r[d]; n=('bin','-',x[3],x[2],'%') if x and x[0]=='bin' and x[1]=='-' and getattr(s,'lastsub',None)==(i.a,d) else ('un','-',x,'%')
            elif op=='not': n=('un','NOT ',r[d],'%')
            elif op=='shl':
                x=r[d]; k=1
                n=('bin','*',x[2],K(x[3][1]*2),'%') if x[0]=='bin' and x[1]=='*' and x[3][0]=='k' and x[3][1]&(x[3][1]-1)==0 and getattr(s,'lastshl',None)==(i.a,d) else ('bin','*',x,K(2),'%')
                s.lastshl=(i.end,d)
            else:
                v=s.val_(o[1])
                if op=='sub': s.lastsub=(i.end,d)
                if op in('add','and','or','xor') and o[1]!=o[0] and s.reversed_(r[d],v,o[1],d): s.tm[d]=min(s.tm.get(d,s.cur),s.time(o[1],s.cur)); n=('bin',BOP[op],v,r[d],'%'); r[d]=n; s.fl=('z',n); return i.end
                n=('bin','-',r[d],K(-v[1]),'%') if op=='add' and v[0]=='k' and v[1]&0x8000 and v[1]!=0x8000 and d!='bx_' else ('bin',BOP[op],r[d],v,'%')
            r[d]=n; s.fl=('z',n); return i.end
        d=s.memd(o[0])
        if op=='inc': n=('bin','+',d,K(1),'%')
        elif op=='dec': n=('bin','-',d,K(1),'%')
        elif op=='neg': n=('un','-',d,'%')
        elif op=='not': n=('un','NOT ',d,'%')
        elif op=='shl': n=('bin','*',d,K(2),'%')
        else:
            v=s.val_(o[1])
            j=s.P.dis(i.end)
            if j.op in('adc','sbb') and op in('add','sub'):
                hi=s.val_(j.o[1]); y=s.comb(hi,v); n=('bin',BOP[op],d,y,'&'); s.typed(d,'&'); s.out('let',d,n); return j.end
            n=('bin','-',d,K(-v[1]),'%') if op=='add' and v[0]=='k' and v[1]&0x8000 else ('bin',BOP[op],d,v,'%')
        s.out('let',d,n); return i.end
    def fpu(s,i):
        op=i.op;o=i.o;f=s.f
        if op=='fld': 
            if o[0][0]=='m': f.append(s.mem(o[0]) if s.mem(o[0])[0]!='ptr' else s.mem(o[0]))
            else: f.append(f[-1-int(o[0][1][3]) if o[0][1]!='st' else -1])
            return i.end
        if op in('fst','fstp','fst') and o[0][0]=='m':
            v=f.pop() if op=='fstp' else f[-1]
            m=o[0]
            if m[3] and s.reg(m[3][0])==('sp',): s.st.append(('fst',v)); return i.end
            l=s.loc(m)
            if l:
                s.note(l,'!' if m[1]==4 else '#')
                s.store(l,v,i); return i.end
            t=s.memd(m); s.typed(t,'!' if m[1]==4 else '#'); s.out('let',t,v); return i.end
        T=lambda a,b:'!' if (s.ty(a),s.ty(b)).count('#')==0 else '#'
        A={'fadd':'+','fmul':'*','fsub':'-','fdiv':'/'}
        if op in A and o and o[0][0]=='m': x=f.pop();y=s.mem(o[0]); f.append(('bin',A[op],x,y,T(x,y))); return i.end
        if op in('fsubr','fdivr') and o[0][0]=='m': x=f.pop();y=s.mem(o[0]); f.append(('bin',A[op[:4]],y,x,T(x,y))); return i.end
        if op in('faddp','fmulp','fsubp','fdivp','fsubrp','fdivrp'):
            y=f.pop();x=f.pop(); 
            q=A[op[:4]]; 
            if op in('fsubrp','fdivrp'): x,y=y,x
            f.append(('bin',q,x,y,T(x,y))); return i.end
        if op=='fchs': x=f.pop(); f.append(('un','-',x,s.ty(x))); return i.end
        if op=='fabs': x=f.pop(); f.append(('call','ABS({0})',[x],s.ty(x))); return i.end
        if op=='fsqrt': x=f.pop(); f.append(('call','SQR({0})',[x],s.ty(x))); return i.end
        if op=='fxch': f[-1],f[-2]=f[-2],f[-1]; return i.end
        raise Bad('%r'%i)
    def cond(s,rel):
        fl=s.fl; s.prevst=s.cur
        if fl is None: raise Bad('flags')
        if fl[0]=='nz':
            if rel=='<>': return ('nz',fl[1])
            if rel=='=': return ('z',fl[1])
            return ('rel',rel,fl[1],K(0))
        if fl[0]=='z': return ('rel',rel,fl[1],K(0))
        return ('rel',FLIP[rel] if len(fl)>3 else rel,fl[1],fl[2])
    def clob(s):
        for x in('ax','bx','cx','dx'): s.r[x]=None
        s.r['es']=None
    def clob2(s): s.r['ax']=s.r['dx']=None
    def call(s,i,e):
        n=s.P.syms.get(i.t); r=s.r
        s.tm['ax']=i.a
        if n is None or i.t in s.P.procs or i.t in s.P.ext: return s.ucall(i,e)
        if n in('B$ENRA','B$ENSA','B$EXSA','B$CENP'): return i.end
        if n=='B$SASS':
            d=s.pop(); v=s.arg('s'); d=s.addr2node(d); s.typed(d,'$')
            if d[0]=='v' and (v[0]=='ucall' and not any(v is z for z in s.done) or d[1] in s.temp or (d[1][0]=='l' and s.p.main) or (s.st and d[1][0]=='l' and d[1] not in s.keep)):
                if v[0]=='ucall': s.done.append(v)
                s.val[d[1]]=v; s.tmpstr.add(d[1])
            else:
                if d[0]=='v': s.val.pop(d[1],None)
                s.let(d,v)
            s.clob(); return i.end
        if n in('B$STDL',):
            d=s.addr2node(s.pop()); s.clob(); s.out('stdl',d); return i.end
        if n=='B$SCPF':
            d=s.addr2node(s.pop()); s.typed(d,'$'); s.clob(); r['ax']=d; return i.end
        if n=='B$ERAS':
            d=('desc',s.dloc(s.pop())); s.out('erase',d); s.clob(); return i.end
        if n in('B$HARY',):
            c=s.pop()[1]; ix=[s.pop() for _ in range(c)]; ix.reverse(); b=r['bx']
            l=s.dloc(b); s.P.dims[l]=c; r['bx']=('arr',l,ix); r['es']=('call','VARSEG({0})',[r['bx']],'%'); 
            return i.end
        if n in('B$RDIM','B$DDIM'):
            l=s.dloc(s.pop()); fl=s.pop()[1]; es=s.pop()[1]; nd=fl&0xff; b=[]
            for _ in range(nd): hi=s.pop();lo=s.pop(); b.append((lo,hi))
            b.reverse(); s.P.dims[l]=nd; t='$' if fl&0x8000 else {2:'%',8:'#'}.get(es); t and s.note(('a',)+l,t); s.P.elsize[l]=es; s.out('dim',n[2:],l,fl,es,b); s.clob()
            return i.end
        if n=='B$SCMP':
            b=s.arg('s');a=s.arg('s'); s.clob2(); s.fl=('s',a,b); return i.end
        if n=='B$FCMP': b=s.f.pop();a=s.f.pop(); s.r['ax']=None; s.fl=('f',b,a); return i.end
        if n=='B$CPI4': b=s.arg('l');a=s.arg('l'); s.clob2(); s.fl=('l',a,b); return i.end
        if n=='B$FIL2': x=r['ax']; s.f.append(('cvt',x,'!')); return i.end
        if n=='B$FILD': x=s.comb(r['dx'],r['ax']); s.typed(x,'&'); s.f.append(('cvt',x,'!')); s.clob(); return i.end
        if n=='B$FIS2': x=s.f.pop(); r['ax']=('cvt',x,'%'); return i.end
        if n=='B$FIST': x=s.f.pop(); s.clob(); r['ax']=('cvt',x,'&'); r['dx']=('ph',r['ax']); return i.end
        if n in('B$INT4','B$FIX4','B$INT8','B$FIX8'): x=s.f.pop(); s.f.append(('call',n[2:5]+'({0})',[x],s.ty(x))); s.clob(); return i.end
        if n in('B$SIN4','B$COS4','B$TAN4','B$ATN4','B$LOG4','B$EXP4'): x=s.f.pop(); s.f.append(('call',n[2:5]+'({0})',[x],'!')); s.clob(); return i.end
        if n=='B$POW4': x=s.f.pop();y=s.f.pop(); s.f.append(('bin','^',x,y,'!')); s.clob(); return i.end
        if n in('B$ASSN','B_ASSN'):
            a=s.args('qq'); s.let(a[1],a[0]); s.clob(); return i.end
        if n=='B$LDFS': r2=s.arg('q'); s.clob(); r['ax']=r2; return i.end
        if n in('B$LSET','B$RSET'): d=s.arg('q');v=s.arg('s'); s.out('stmt',n[2:]+' {0} = {1}',[d,v]); s.clob(); return i.end
        if n=='B$SMID':
            st=s.pop();ln=s.pop();v=s.arg('s');d=s.arg('q'); s.out('stmt','MID$({0}, {1}) = {2}' if ln==K(0x7fff) else 'MID$({0}, {1}, {3}) = {2}',[d,st,v,ln]); s.clob(); return i.end
        if n=='B$FMID':
            a=s.args('sii'); s.clob(); r['ax']=('call','MID$({0}, {1})' if a[2]==K(0x7fff) else 'MID$({0}, {1}, {2})',a,'$'); return i.end
        if n=='B$SCAT': a=s.args('ss'); s.clob(); r['ax']=('bin','+',a[0],a[1],'$'); return i.end
        if n in PRINTS:
            sep,k=PRINTS[n]; v=s.arg(k); s.out('pr',sep,v); s.clob(); return i.end
        if n=='B$FTAB': s.out('pr',';',('call','TAB({0})',[s.pop()],'$')); s.clob(); return i.end
        if n=='B$FSPC': s.out('pr',';',('call','SPC({0})',[s.pop()],'$')); s.clob(); return i.end
        if n=='B$CHOU': s.out('chan',s.pop()); s.clob(); return i.end
        if n=='B$LPRT': s.out('lpr'); s.clob(); return i.end
        if n=='B$WRIT': s.out('wri'); s.clob(); return i.end
        if n=='B$USNG': s.out('using',s.arg('s')); s.clob(); return i.end
        if n=='B$PEOS': s.out('peos'); s.clob(); return i.end
        if n=='B$DSKI': s.out('dski',s.pop()); s.clob(); return i.end
        if n in('B$RDSD',): s.out('rd',s.arg('q')); s.clob(); return i.end
        if n in('B$RDI2','B$RDI4','B$RDR4','B$RDR8'):
            g=s.arg('p'); v=s.addr2node(g[2]); s.typed(v,{'I2':'%','I4':'&','R4':'!','R8':'#'}[n[-2:]]); s.out('rd',v); s.clob(); return i.end
        if n=='B$LNIN':
            k=s.pop(); d=s.arg('q'); pr=s.arg('s'); s.out('lnin',k,pr,d); s.clob(); return i.end
        if n=='B$INPP':
            s.pop();s.pop(); pr=s.arg('s'); j=s.P.dis(i.end); 
            s.out('inpp',pr,bytes(s.P.im[i.end+j.n:j.t])); s.clob(); return j.t
        if n in('B$N1I2','B$N2I2','B$S1I2','B$S2I2'):
            a=s.args('ii'); s.out('pt',n[2:4],a); s.clob(); return i.end
        if n=='B$LINE': a=s.args('iii'); s.out('line',a); s.clob(); return i.end
        if n in('B$PSTC','B$PRSC'): a=s.args('i'); s.out('gfx','PSET',a); s.clob(); return i.end
        if n in('B$PSET','B$PRST'): s.out('gfx',{'B$PSET':'PSET','B$PRST':'PRESET'}[n],[]); s.clob(); return i.end
        if n in('B$CASP','B$CSTT','B$CSTO'): s.out('circ',n[2:],s.arg('f')); s.clob(); return i.end
        if n=='B$CIRC': c=s.pop(); a=s.arg('f'); s.out('gfx','CIRCLE',[a,c]); s.clob(); return i.end
        if n=='B$PAIN': a=s.args('ii'); s.out('gfx','PAINT',a); s.clob(); return i.end
        if n=='B$PNTC': a=s.args('sii'); s.out('gfx','PAINT',a[:2] if a[2]==K(0xffff) else a); s.clob(); return i.end
        if n in('B$GPUT','B$GGET'):
            act=s.pop() if n=='B$GPUT' else None; ds=s.dloc(s.pop()); g=s.arg('p'); s.out('gfx','PUT' if act else 'GET',[('gdesc',ds,g),act]); s.clob(); return i.end
        if n in('B$LOCT','B$COLR','B$CSCN'):
            c=s.pop()[1]; w=[s.pop() for _ in range(c)]; w.reverse(); a=[]
            while w:
                x=w.pop(0)
                a.append(w.pop(0) if isk(x,1) else None)
                if not isk(x,1) and not isk(x,0): raise Bad('optional arg %r'%(x,))
            s.out('opt',{'B$LOCT':'LOCATE','B$COLR':'COLOR','B$CSCN':'SCREEN'}[n],a); s.clob(); return i.end
        if n=='B$CLOS':
            c=s.pop()[1]; a=[s.pop() for _ in range(c)]; a.reverse(); s.out('stmt','CLOSE'+(' ' if a else '')+', '.join('#{%d}'%k for k in range(c)),a); s.clob(); return i.end
        if n=='B$OOPN':
            a=s.args('sisi'); s.out('stmt','OPEN {0}, #{1}, {2}' if a[3]==K(0xffff) else 'OPEN {0}, #{1}, {2}, {3}',a); s.clob(); return i.end
        if n=='B$OPEN':
            a=s.args('siii'); m=a[3][1]; md={1:'INPUT',2:'OUTPUT',4:'RANDOM',8:'APPEND',0x20:'BINARY'}[m&0x3f]; ac={0:'',1:' ACCESS READ',2:' ACCESS WRITE',3:' ACCESS READ WRITE'}[m>>8&3]; sh={0:'',1:' LOCK READ WRITE',2:' LOCK WRITE',3:' LOCK READ',4:' SHARED'}[m>>12&7]
            s.out('stmt','OPEN {0} FOR '+md+ac+sh+' AS #{1}'+('' if a[2]==K(0xffff) else ' LEN = {2}'),a); s.clob(); return i.end
        if n in('B$GET4','B$GET3','B$PUT4','B$PUT3'):
            ln=s.pop(); g=s.arg('p'); rec=s.arg('l') if n[-1]=='4' else None; ch=s.pop(); s.out('io',n[2:5],ch,rec,g,ln); s.clob(); return i.end
        if n in('B$GET2','B$PUT2','B$GET1','B$PUT1'):
            rec=s.arg('l') if n[-1]=='2' else None; ch=s.pop(); s.out('io',n[2:5],ch,rec,None,None); s.clob(); return i.end
        if n=='B$SCLS': a=s.pop(); s.out('stmt','CLS' if a==K(0xffff) else 'CLS {0}',[a]); s.clob(); return i.end
        if n=='B$VWPT': a=s.args('ii'); s.out('stmt','VIEW PRINT' if a[0]==K(0xffff) else 'VIEW PRINT {0} TO {1}',a); s.clob(); return i.end
        if n=='B$FINP':
            a=s.args('ii'); s.clob(); r['ax']=('call','INPUT$({0})' if a[1]==K(0x7fff) else 'INPUT$({0}, #{1})',a,'$'); return i.end
        if n=='B$BSAV':
            a=s.args('sii'); a[1]=('call','VARPTR({0})',[a[1]],'%') if a[1][0]=='arr' else a[1]; a[2]=('call','%d'%a[2][1],[],'&') if a[2][0]=='k' else a[2]
            s.out('stmt','BSAVE {0}, {1}, {2}',a); s.clob(); return i.end
        if n=='B$BLOD':
            a=s.args('sii'); a[1]=('call','VARPTR({0})',[a[1]],'%') if a[1][0]=='arr' else a[1]; s.out('stmt','BLOAD {0}, {1}' if a[2]==K(1) else 'BLOAD {0}',a); s.clob(); return i.end
        if n=='B$SWSD':
            a=s.addr2node(r['si'],'$');b=s.addr2node(r['di'],'$'); s.typed(a,'$');s.typed(b,'$'); s.out('stmt','SWAP {0}, {1}',[a,b]); s.clob(); return i.end
        if n=='B$SWPN':
            l=s.pop();o1=s.pop();g1=s.pop();l2=s.pop();o2=s.pop();g2=s.pop(); s.out('stmt','SWAP {0}, {1}',[s.addr2node(o2),s.addr2node(o1)]); s.clob(); return i.end
        if n=='B$LWID' : s.out('stmt','WIDTH LPRINT {0}',s.args('i')); s.clob(); return i.end
        if n=='B$SPACE': pass
        if n in SIG:
            ks,t,fm=SIG[n]; 
            if fm is None: raise Bad('sig '+n)
            a=s.args(ks); s.clob()
            if n=='B$SADD': s.lastsadd=a[0]
            if t is None: s.out('stmt',fm,a); return i.end
            v=('call',fm,a,t) if len(fm)>4 or '{' in fm or fm.isalpha() or fm.endswith('$') else ('bin',fm,a[1],a[0],t)
            r['ax']=v
            if t=='&': r['dx']=('ph',v)
            return i.end
        raise Bad('runtime '+n)
    def optlist(s,e,kinds): pass
    def ucall(s,i,e):
        r=s.r; P=s.P
        q=P.procs.get(i.t)
        if q:
            np=q.np; raw=[s.pop() for _ in range(np)]; raw.reverse(); a=[]
            hid=q.func in('!','#')
            for k,n in enumerate(raw):
                pl=('p',q.a,6+2*(np-1-k)); t=P.types.get(pl)
                n=s.addr2node(n,'$' if t=='$' else None)
                if n[0]=='v':
                    l=n[1]; t2=P.types.get(l)
                    if t: s.note(l,t)
                    if t2: s.note(pl,t2)
                    if P.dims.get(pl): P.dims.setdefault(l,P.dims[pl]); 
                    if P.dims.get(l): P.dims.setdefault(pl,P.dims[l])
                    for x,y in((l,pl),(pl,l)):
                        if ('a',)+x in P.types: s.note(('a',)+y,P.types[('a',)+x])
                elif n[0] in('arr',):
                    if t: s.note(('a',)+n[1],t)
                    s.note(pl,s.ty(n)) if P.types.get(('a',)+n[1]) else None
                elif n[0] in('call','ucall','bin','str','fix'): 
                    if s.ty(n)=='$' : s.note(pl,'$')
                a.append(n)
            node_a=a
            if hid:
                res=a.pop(); n=('ucall',i.t,a,q.func); s.P.tempg.add(res[1]) ; s.val[res[1]]=n; s.done.append(n); s.clob(); s.inline(n[2]); return i.end
            if q.func is None: s.inline(a); s.out('sub',i.t,a); s.clob(); return i.end
            s.inline(a); n=('ucall',i.t,a,q.func); s.clob(); r['ax']=n
            if q.func=='&': r['dx']=('ph',n)
            return i.end
        x=P.ext.get(i.t)
        if x is None: raise Bad('call to unknown %05x (stack %r)'%(i.t,s.st))
        name,ks,t=x; a=[]; cd=ks[:1]=='c'; ks=ks[1:] if cd else ks
        for k in (ks if cd else reversed(ks)):
            if k=='n':  a.append(s.addr2node(s.pop()))
            elif k in 'sS': a.append(s.typed(s.addr2node(s.pop(),'$'),'$'))
            elif k=='L': n=s.addr2node(s.pop()); s.typed(n,'&'); a.append(n)
            elif k=='A': a.append(('desc',s.dloc(s.pop())))
            elif k=='p': 
                g=s.arg('p'); a.append(('seg_',g))
            else: a.append(('byval',s.arg(k)))
        if not cd: a.reverse()
        if name=='INTERRUPTX':
            for z in a[1:]:
                if z[0]=='v' and z[1] not in P.udt: P.udt[z[1]]='RegTypeX'; P.changed=True
        s.inline(a); s.clob()
        if t is None: s.out('sub',i.t,a)
        else:
            n=('ucall',i.t,a,t); r['ax']=n
            if t=='&': r['dx']=('ph',n)
        return i.end
    def inline(s,a):
        """by-value arguments: the assignment to the argument's temporary goes back into the call"""
        low=1<<20       # temporaries are allocated in argument order, before the named variables of the block
        for k in range(len(a)-1,-1,-1):
            n=a[k]
            if n[0]=='v' and n[1][0] in 'lg' and n[1] not in s.temp:
                if n[1][-1]>low: continue
            if n[0]!='v' or n[1][0]=='p': continue
            l=n[1]
            if l[0]=='g' and l[1]<s.P.mods[0]['data']: continue
            if l in s.val: a[k]=s.val.pop(l); continue
            for x in range(len(s.items)-1,-1,-1):
                it=s.items[x]
                if it[0]!='let': 
                    if it[0]=='stdl': continue
                    break
                if it[1]==n:
                    if l in s.keep: break
                    w=4 if s.ty(n) in '%&!#' and it[2][0]=='kl' or (s.ty(n)=='&') else 2
                    c=s.refs[l]; 
                    lim=3 if s.ty(n)=='$' else 2
                    if c<=lim or l in s.temp:
                        a[k]=('tmp',it[2],s.ty(n)); s.inl.add(l); s.inlat[l]=(a,k); low=min(low,l[-1]); del s.items[x]
                    break
