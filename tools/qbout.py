import re
"""Write recovered procedures as BASIC source."""
import struct,sys,re,collections,os,json
from qbgen import Gen,Bad,S
from qbdec import s16
import qbcfg,qblib
PREC={'^':12,'*':10,'/':10,'\\':9,'MOD':8,'+':7,'-':7,'AND':4,'OR':3,'XOR':2}
REC={}
def fnum(b):
    v=struct.unpack('<f' if len(b)==4 else '<d',b)[0]; suf='!' if len(b)==4 else '#'
    if v==int(v) and abs(v)<1e7: return '%d%s'%(int(v),suf)
    for n in range(1,18):
        t='%.*g'%(n,v)
        if struct.pack('<f' if len(b)==4 else '<d',float(t))==b: break
    t=t.upper().replace('E+','E')
    if 'E' in t: t=t.replace('E',{4:'E',8:'D'}[len(b)]); return t.replace('0.','.',1) if t.startswith('0.') else t
    if t.startswith('0.'): t=t[1:]
    if t.startswith('-0.'): t='-'+t[2:]
    return t+('#' if len(b)==8 else '')
class Out:
    def __init__(s,G): s.G=G; s.nm={}; s.let={}
    # names ------------------------------------------------------------
    def name(s,l):
        if l in s.nm: return s.nm[l]
        G=s.G; t=G.types.get(l) or '%'
        if l[0] in 'gl' and l not in G.udt:
            for b,u in G.udt.items():
                if b[:-1]==l[:-1] and b not in G.dims:
                    d=l[-1]-b[-1] if l[0]=='g' else b[-1]-l[-1]
                    if 0<=d<G.recsize[u]:
                        for f,o,t2 in G.recs[u]:
                            if o==d: return s.name(b)+'.'+f
        if t=='4': t='&'
        u=G.cfg.get('names',{}).get(l)
        if l[0]=='g':
            m=s.mod; base=u or ('C%X'%l[1] if m['com']<=l[1]<m['com']+max(x['comlen'] for x in G.mods) else 'V%X'%l[1])
        elif l[0]=='l': base=u or s.letter(l)+'L%X'%l[2]
        else: base=u or 'P%X'%l[2]
        if l in G.dims: t=G.types.get(('a',)+l) or '%'
        if l in G.udt or l in G.fixed: t=''
        return base+t
    def letter(s,l):
        """BC deletes local strings by the first letter of their names, newest first within a letter"""
        a=l[1]
        if a not in s.let:
            d=s.let[a]={}; x=s.G.result[a][0]
            for od in (getattr(x,'stdorder',[]),getattr(x,'erasorder',[])):
                c=ord('A'); pv=1<<20
                er={z for n,z in (getattr(x,'epi',None) or []) if n=='B$ERAS'}
                for q in od:
                    if q[2]>pv or q[2] in er and pv<1<<20: c+=1
                    d[q]=chr(c); pv=q[2]
        return s.let[a].get(l,'')
    def pname(s,a):
        G=s.G
        if a in G.ext: n=G.ext[a][0]; f=G.ext[a][2]; return n+(f or '')
        p=G.procs[a]; return G.pnames.get(a,p.name)+(p.func or '')
    # expressions ------------------------------------------------------
    def lit(s,b):
        parts=[];cur=''
        for c in b.decode('cp437'):
            if c=='"' : 
                if cur: parts.append('"'+cur+'"');cur=''
                parts.append('CHR$(34)')
            else: cur+=c
        if cur or not parts: parts.append('"'+cur+'"')
        return ' + '.join(parts)
    def e(s,n,p=0):
        r,q=s.ex(n); return '('+r+')' if q<p else r
    def ex(s,n):
        G=s.G;k=n[0];e=s.e
        if k=='k': return str(s16(n[1])),20 if not n[1]&0x8000 else 11
        if k=='kw': n=('k',struct.unpack_from('<H',G.dg,n[1])[0]); return s.ex(n)
        if k=='lea': return 'VARPTR('+s.name(('l',s.x.p.a,n[1]))+')',20
        if k=='pa': return 'VARPTR('+s.name(('p',s.x.p.a,n[1]))+')',20
        if k=='kl':
            v=n[1]-(1<<32) if n[1]>>31 else n[1]; return str(v)+('&' if -32768<=v<32768 else ''),20
        if k=='kf': return fnum(n[1]),20
        if k=='str': return s.lit(n[1]),20
        if k=='v':
            if n[1] in G.udt and n[1] not in G.dims: return s.name(n[1])+'.'+G.recs[G.udt[n[1]]][0][0],20
            return s.name(n[1])+('()' if n[1] in G.dims else ''),20
        if k=='arr': return s.name(n[1])+'('+', '.join(e(x) for x in n[2])+')',20
        if k=='tmp': return s.asarg(n[1],n[2]),20
        if k=='bin':
            q=PREC[n[1]]; a,b=n[2],n[3]
            f=n[4] in'!#'
            A=s.conv(a,n[4],n[1]); B=s.conv(b,n[4],n[1])
            if n[4]=='&' and all(z[0]=='k' or z[0]=='cvt' and s.G_ty(z[1])=='%' for z in(a,b)):       # long arithmetic on integers
                if b[0]=='k' or b[1][0]=='k': B=lambda q:s.e(b)+'&'
                elif a[0]=='k' or a[1][0]=='k': A=lambda q:s.e(a)+'&'
                else: B=lambda q:'CLNG('+s.e(b)+')'
            def whole(z,o):       # a float constant BC made of an integer one
                if z[0]!='kf' or o[0] in('kf','k','cvt') or s.G_ty(o)!=n[4]: return None
                v=struct.unpack('<f' if len(z[1])==4 else '<d',z[1])[0]
                return '%d'%v if v==int(v) and 0<=v<32768 else None
            if n[1] in '+-*/' and f:
                w=whole(b,a); u=whole(a,b)
                if w: B=lambda q:w
                elif u: A=lambda q:u
            if n[1]=='+' and b[0]=='kf' and b[1][-1]&0x80: return A(q)+' - '+fnum(b[1][:-1]+bytes([b[1][-1]&0x7f])),q
            if n[1]=='-' and a[0]=='bin' and a[1]=='+' and n[4]=='%' and b[0]!='k': q+=1; return A(q)+' - '+B(q),q-1     # BC turns a+b-c into a-c+b
            return A(q)+' '+n[1]+' '+B(q+1),q
        if k=='un': return n[1]+e(n[2],5 if n[1]=='NOT ' else 11),5 if n[1]=='NOT ' else 11
        if k=='rel': return e(n[2],7)+' '+n[1]+' '+e(n[3],7),6
        if k in('z','nz'): return e(n[1],7)+(' = 0' if k=='z' else ' <> 0'),6
        if k=='call': return s.fmt(n[1],n[2]),20
        if k=='cvt': return s.ex(n[1])
        if k=='ucall': return s.pname(n[1])+('('+', '.join(s.arg(n[1],i,x) for i,x in enumerate(n[2]))+')' if n[2] else ''),20
        if k=='byval': return e(n[1]),0
        if k=='seg_': return s.far(n[1]),20
        if k=='far': return s.far(n),20
        if k=='fix': return s.fixed(n),20
        if k=='desc': return s.name(n[1])+'()',20
        if k=='fld': return s.field(n),20
        raise Bad('render %r'%(n,))
    def conv(s,x,t,op):
        # an integer conversion of a float inside an expression has to be written out
        if x[0]=='cvt' and x[2]=='%': return lambda q:'CINT('+s.e(x[1])+')'
        if x[0]=='cvt' and x[2]=='&' and s.G_ty(x[1]) in'!#': return lambda q:'CLNG('+s.e(x[1])+')'
        return lambda q:s.e(x,q)
    def G_ty(s,n): return s.x.ty(n)
    def asarg(s,v,t):
        r=s.e(v)
        if v[0]=='kf' and r[-1:]=='!' and '.' in r: return r[:-1]
        if t=='&' and v[0]=='cvt': 
            return r+'&' if v[1][0]=='k' else 'CLNG('+r+')'
        if v[0]=='v' and t==s.G_ty(v) : return '('+r+')'
        if v[0]=='arr': return '('+r+')'
        return r
    def arg(s,f,i,x): return s.bn(x)
    def bn(s,b): return s.name(b[1]) if b[0]=='v' and b[1] in s.G.udt else s.e(b)
    def fmt(s,f,a):
        def sb(m): return s.e(a[int(m.group(1))])
        return re.sub(r'\{(\d+)\}',sb,f)
    def far(s,n):
        g,o=n[1],n[2]
        try: return s.e(s.x.addr2node(o))
        except Bad: return '?far%r'%(n,)
    # records ----------------------------------------------------------
    def field(s,n):
        G=s.G; b,off=n[1],n[2]; l=b[1]; u=G.udt.get(l)
        if u:
            for f,o,t in G.recs[u]:
                if o==off: return s.bn(b)+'.'+f
        return '?%s.F%X'%(s.bn(b),off)
    def fixed(s,n):
        G=s.G;b,ln=n[1],n[2]; off=0
        if b[0]=='arr' and G.fixarr.get(b[1])==ln and b[1] not in G.udt: G.fixed[b[1]]=ln; return s.e(b)
        if b[0]=='fld': b,off=b[1],b[2]
        if b[0]=='farv': return '?farv%r'%(n,)
        l=b[1]; u=G.udt.get(l)
        if u:
            if off==0 and ln==G.recsize[u]: return s.bn(b)
            for f,o,t in G.recs[u]:
                if o==off and t==ln: return s.bn(b)+'.'+f
        if u is None and off==0: G.fixed[l]=max(ln,G.fixed.get(l,0)); return s.bn(b)
        G.fldlog[l].add((off,ln)); return '?%s.F%X_%d'%(s.bn(b),off,ln)
    # statements -------------------------------------------------------
    def body(s,items,ind,x):
        s.x=x; out=[]; T='  '*ind; i=0; n=len(items); e=s.e
        def add(t): out.append(T+t)
        def pt(k,p): return ('STEP' if k[0]=='S' else '')+'('+e(p[0])+', '+e(p[1])+')'
        while i<n:
            it=items[i];k=it[0];i+=1
            if k=='let':
                d,v=it[1],it[2]
                if d[0]=='fix' and d[2]==0: d=d[1]
                r=e(v)
                if v[0]=='kf' and r[-1]=='!' : r=r[:-1]
                if x.p.fvar and d[0]=='v' and d[1]==x.p.fvar: add(s.pname(x.p.a)+' = '+r)
                else: add(e(d)+' = '+r)
            elif k=='stmt': add(s.fmt(it[1],it[2]))
            elif k=='sub':
                a=[s.arg(it[1],j,z) for j,z in enumerate(it[2])]; add(s.pname(it[1])+(' '+', '.join(a) if a else ''))
            elif k in('chan','lpr','using','pr','wri'):
                i-=1; h='PRINT';b='';sem=False;w=False;ch=None
                if items[i][0]=='chan': ch=e(items[i][1]); i+=1
                elif items[i][0]=='lpr': h='LPRINT'; i+=1
                if i<n and items[i][0]=='wri': h='WRITE';w=True;i+=1
                hd=h+(' #'+ch+',' if ch else '')
                us=False; dev=ch is not None or h=='LPRINT'
                endd=False
                while i<n and items[i][0] in('pr','using'):
                    if items[i][0]=='using': b+=' USING '+e(items[i][1])+';'; i+=1; continue
                    _,sep,v=items[i]; i+=1; r=e(v)
                    if v==('str',b'') and not sep and b.rstrip()[-1:] in(';',',',''): 
                        if b.rstrip()[-1:] in(';',','): b+=' ""'
                    else: b+=' '+r
                    if sep=='': endd=True; break
                    b+=(',' if w else sep)
                if not endd and dev:
                    if i<n and items[i][0]=='peos': i+=1
                    else: b+=' ?NOPEOS'
                if w and b.endswith(','): b=b[:-1]
                add((hd+b).rstrip() if b else hd)
            elif k=='opt':
                a=[e(z) if z else '' for z in it[2]]; add((it[1]+' '+', '.join(a)).rstrip())
            elif k=='dski':
                vs=[]
                if i<n and items[i][0]=='lnin': add('LINE INPUT #'+e(it[1])+', '+e(items[i][3])); i+=1; continue
                while i<n and items[i][0]=='rd': vs.append(e(items[i][1])); i+=1
                if i<n and items[i][0]=='peos': i+=1
                add('INPUT #'+e(it[1])+', '+', '.join(vs))
            elif k=='inpp':
                vs=[]
                while i<n and items[i][0]=='rd': vs.append(e(items[i][1])); i+=1
                if i<n and items[i][0]=='peos': i+=1
                pr=e(it[1]); fl=it[2][2]
                add('INPUT '+('; ' if fl&2 else '')+(pr+(', ' if fl&1 else '; ') if it[1]!=('str',b'') or fl&1 else '')+', '.join(vs))
            elif k=='rd': add('READ '+e(it[1]))
            elif k=='lnin':
                if it[1]==('k',1) or it[1][0]!='k' or it[1][1]!=0:
                    if it[2]==('str',b''): 
                        add('LINE INPUT #'+e(it[1])+', '+e(it[3])) if s.lnfile(items,it) else add('LINE INPUT '+e(it[3]))
                    else: add('LINE INPUT '+e(it[2])+'; '+e(it[3]))
                else: add('LINE INPUT '+e(it[2])+'; '+e(it[3]))
            elif k=='pt':
                pts=[it]; circ={}
                while i<n and items[i][0]=='pt': pts.append(items[i]); i+=1
                while i<n and items[i][0]=='circ': circ[items[i][1]]=e(items[i][2]); i+=1
                P=[pt(z[1],z[2]) for z in pts]; g=items[i] if i<n else('?',); i+=1
                if g[0]=='line':
                    c,st,bf=g[1]; q='LINE '+('-' if pts[0][1][1]=='2' else P[0]+'-'); q+=P[-1]
                    tail=['' if c==('k',0xffff) else e(c), {0:'',1:'B',2:'BF'}[bf[1]], '' if st==('k',0xffff) else e(st)]
                    while tail and tail[-1]=='': tail.pop()
                    add(q+(', '+', '.join(tail) if tail else ''))
                elif g[0]=='gfx':
                    if g[1]=='CIRCLE':
                        r,c=g[2]; t=['' if c==('k',0xffff) else e(c),circ.get('CSTT',''),circ.get('CSTO',''),circ.get('CASP','')]
                        while t and t[-1]=='': t.pop()
                        add('CIRCLE '+P[0]+', '+e(r)+(', '+', '.join(t) if t else ''))
                    elif g[1]=='GET': add('GET '+P[0]+'-'+P[1]+', '+s.gd(g[2][0]))
                    elif g[1]=='PUT': add('PUT '+P[0]+', '+s.gd(g[2][0])+{0:', OR',1:', AND',2:', PRESET',3:', PSET',4:''}[g[2][1][1]])
                    elif g[1]=='PAINT':
                        t=['' if z==('k',0xffff) else e(z) for z in g[2]]
                        while t and t[-1]=='': t.pop()
                        add('PAINT '+P[0]+(', '+', '.join(t) if t else ''))
                    else: add(g[1]+' '+P[0]+(', '+e(g[2][0]) if g[2] else ''))
                else: add('?pt %r'%(pts,)); i-=1
            elif k=='if':
                c=s.cnd(it[1])
                if it[3] is None and len(it[2])==1 and it[2][0][0]=='goto': add('IF '+c+' THEN '+s.jump(it[2][0][1]))
                else:
                    add('IF '+c+' THEN'); out+=s.body(it[2],ind+1,x)
                    el=it[3]
                    while el is not None and len([z for z in el if z[0]!='label' or z[1] in s.used])==1 and [z for z in el if z[0]!='label' or z[1] in s.used][0][0]=='if' and s.chain:
                        z=[z for z in el if z[0]!='label' or z[1] in s.used][0]
                        if len(z[2])==1 and z[2][0][0]=='goto' and z[3] is None: break
                        add('ELSEIF '+s.cnd(z[1])+' THEN'); out+=s.body(z[2],ind+1,x); el=z[3]
                    if el is not None: add('ELSE'); out+=s.body(el,ind+1,x)
                    add('END IF')
            elif k=='for':
                _,v,a,b,st,bd,en=it; s.ls.append(('FOR',en))
                add('FOR '+e(v)+' = '+e(a)+' TO '+e(b)+('' if st==('k',1) or st==('kf',struct.pack('<f',1)) else ' STEP '+e(st))); out+=s.body(bd,ind+1,x); s.ls.pop(); add('NEXT '+e(v))
            elif k=='doloop':
                _,c1,bd,c2,en=it; s.ls.append(('DO',en))
                add('DO'+(s.wh(c1) if c1 else '')); out+=s.body(bd,ind+1,x); s.ls.pop(); add('LOOP'+(s.wh(c2) if c2 else ''))
            elif k=='select':
                add('SELECT CASE '+e(it[1]))
                for ts,bd in it[2]:
                    add('CASE '+', '.join(e(t[1])+' TO '+e(t[2]) if t[0]=='to' else e(t[1]) if t[0]=='=' else 'IS '+t[0]+' '+e(t[1]) for t in ts)); out+=s.body(bd,ind+1,x)
                if it[3] is not None: add('CASE ELSE'); out+=s.body(it[3],ind+1,x)
                add('END SELECT')
            elif k=='goto': add(s.jump(it[1]))
            elif k=='gosub': s.used.add(it[1]); add('GOSUB '+s.label(it[1]))
            elif k=='return': add('RETURN')
            elif k=='label':
                if it[1] in s.used: out.append(s.label(it[1])+':')
            elif k=='stdl':
                if it[1][1] not in x.inl and it[1][1] not in x.tmpstr and it[1][1] not in s.G.seltemps: add('?STDL '+e(it[1]))
            elif k=='erase': add('ERASE '+s.name(it[1][1]))
            elif k=='dim':
                _,how,l,fl,es,b=it
                r=s.name(l)+'('+', '.join(('' if lo==('k',0) else e(lo)+' TO ')+e(hi) for lo,hi in b)+')'+s.asType(l,es,fl)
                add(('REDIM ' if how=='RDIM' else 'DIM ')+r)
            elif k=='io':
                _,op,ch,rec,g,ln=it
                q=op+' #'+e(ch)+','+(' '+e(rec) if rec else '')
                if g: q+=(', ' if rec else ', ')+s.iovar(g,ln)
                add(q)
            elif k=='peos': add('?PEOS')
            else: add('?? %r'%(it,))
        return out
    def lnfile(s,items,it): return True
    def asType(s,l,es,fl):
        u=s.G.udt.get(l)
        return ' AS '+u if u else ' AS STRING * %d'%s.G.fixed[l] if l in s.G.fixed else ''
    def iovar(s,g,ln):
        G=s.G
        try: n=s.x.addr2node(g[2])
        except Bad: return '?io%r'%(g,)
        if n[0]=='v' and s.x.ty(n)=='%' and ln[0]=='k' and ln[1]!=2:
            return s.fixed(('fix',n,ln[1]))
        if n[0]=='arr' and ln[0]=='k' and ln[1] not in(2,4): return s.fixed(('fix',n,ln[1]))
        return s.e(n)
    def gd(s,g):
        # GET/PUT graphics array: whole array or an element
        l=g[1]; f=g[2]; o=f[2]
        if o[0]=='arr': return s.e(o)
        return s.name(l)
    def wh(s,c):
        if c[0]=='z': return ' UNTIL '+s.e(c[1])
        return ' WHILE '+s.cnd(c)
    def cnd(s,c):
        if c[0]=='nz': return s.e(c[1])
        if c[0]=='z': return 'NOT?('+s.e(c[1])+')'
        return s.e(c)
    def label(s,a): return 'X%X'%a
    def jump(s,t):
        for q in 'DO','FOR':
            if t==s.x.bend and not s.G.im[t-1]==0x90: break
            c=[z for z in s.ls if z[0]==q]
            if c and (t==c[-1][1] or t==c[-1][1]+1 and s.G.dis(c[-1][1]).op=='nop') and t not in s.noexit: return 'EXIT '+q
        if t==s.x.bend: 
            if s.x.p.main: return 'GOTO '+s.label(t)
            return 'EXIT FUNCTION' if s.x.p.func else 'EXIT SUB'
        ex=s.x.exitmap.get(t)
        s.used.add(t); return 'GOTO '+s.label(t)
    def proc(s,a):
        x,b,err=s.G.result[a]; p=x.p; s.mod=p.m; s.x=x
        if b is None: return ['?? '+p.name+' '+err]
        s.used=set(); s.ls=[]; s.noexit=s.G.cfg.get('noexit',()); s.chain=True; x.exitmap={}
        try: s.body(b,1,x); s.body(b,1,x)
        except (Bad,TypeError,IndexError,KeyError) as er: return ['?? '+p.name+' '+str(er)]
        t=[]
        for z in s.body(b,1,x):      # second time: the labels in use are known
            if not(re.fullmatch('X[0-9A-F]+:',z) and z in t): t.append(z)
        if p.main: return t
        return [s.header(p)+(' STATIC' if p.static else '')]+t+['END FUNCTION' if p.func else 'END SUB']
    def extdecl(s,a):
        n,ks,t=s.G.ext[a]; cd=ks[:1]=='c'; ks=ks[1:] if cd else ks; r=[]
        for k,c in enumerate(ks):
            r.append({'n':'A%d%%','s':'A%d$','i':'BYVAL A%d%%','p':'SEG A%d AS ANY','A':'A%d AS ANY','l':'BYVAL A%d&','L':'A%d&'}[c]%k)
        if n in s.G.cfg.get('decl',()): return s.G.cfg['decl'][n]
        if (n) in s.G.cfg.get('anyargs',()): r=s.G.cfg['anyargs'][n]
        return 'DECLARE '+('FUNCTION ' if t else 'SUB ')+n+(t or '')+(' CDECL' if cd else '')+' ('+', '.join(r)+')'
    def header(s,p,decl=False):
        n=p.np-(1 if p.func in('!','#') else 0); hid=p.np-n; a=[]
        for k in range(n):
            l=('p',p.a,6+2*(p.np-1-k)); q=s.name(l); 
            if l in s.G.dims: q+='()'
            if l in s.G.udt: q+=' AS '+s.G.udt[l]
            a.append(q)
        return ('DECLARE ' if decl else '')+('FUNCTION ' if p.func else 'SUB ')+s.pname(p.a)+(' ('+', '.join(a)+')' if a or decl else '')
SIZE={'%':2,'&':4,'!':4,'4':4,'#':8,'$':4}
class Mod:
    """whole module text"""
    def __init__(s,O,m): s.O=O;s.G=O.G;s.m=m
    def size(s,l):
        G=s.G
        if l in G.dims: return 46 if l[1]<s.m['data'] else G.descsize.get(l,10+4*G.dims[l]+4)
        if l in G.udt: return G.recsize[G.udt[l]]
        if l in G.fixed: return G.fixed[l]
        return SIZE[G.types.get(l) or '%']
    def users(s,bodies):
        u=collections.defaultdict(set)
        for a,t in bodies.items():
            for l in t:
                for x in re.findall(r'\b[CV]([0-9A-F]+)\b',re.sub(r'"[^"]*"','',l)): u[('g',int(x,16))].add(a)
        return u
    def decl(s,l):
        O=s.O;G=s.G; n=O.name(l)
        if l in G.dims: n+='()'
        if l in G.udt: n+=' AS '+G.udt[l]
        elif l in G.fixed: n+=' AS STRING * %d'%G.fixed[l]
        return n
    def region(s,a,e,have):
        """declarations covering [a,e) in address order; holes are filled with unused integers"""
        r=[]
        while a<e:
            l=('g',a)
            if l in have or l in s.G.udt: r.append(s.decl(l)); a+=s.size(l)+1&~1
            else: r.append('U%X%%'%a); a+=2
        return r
    def render(s):
        O=s.O; O.mod=s.m; s.bodies={p.a:O.proc(p.a) for p in s.m['procs']}; s.main=O.proc(s.m['main'].a)
    def text(s,only=None):
        """the module; with only=address just that procedure and the declarations"""
        O=s.O;G=s.G;m=s.m; O.mod=m; out=[]
        if not hasattr(s,'bodies'): s.render()
        bodies=s.bodies; main=s.main
        u=s.users({**bodies,m['main'].a:main}); lo,hi=m['data']+6,max([m2['data'] for m2 in G.mods]+[m['cn']])
        nx=[x['data'] for x in G.mods if x['data']>m['data']]; hi=min(nx+[m['ft']])
        G.dimd=set()
        shared=[l for l,ps in u.items() if lo<=l[1]<hi and (len(ps)>1 or (list(ps)[0]!=m['main'].a and not G.procs[list(ps)[0]].static)) and not G.isconst(m,l[1])]
        used=set(); 
        for u2 in G.udt.values(): used.add(u2)
        for t in G.recs:
            out+=['TYPE '+t]+['  %s AS %s'%(f,{'%':'INTEGER','&':'LONG','!':'SINGLE','#':'DOUBLE'}.get(ty) or 'STRING * %d'%ty) for f,o,ty in G.recs[t]]+['END TYPE']
        out+=G.cfg.get('head0',{}).get(m['name'],[])
        called=set()
        for p in m['procs']+[m['main']]:
            for z in G.linear(p):
                i=G.dis(z)
                if i.op=='callf' and (i.t in G.procs or i.t in G.ext): called.add(i.t)
        for a in sorted(called|({p.a for p in m['procs']} if m['name'] not in G.cfg.get('undecl',()) else set())): out.append(O.extdecl(a) if a in G.ext else O.header(G.procs[a],True))
        have={l for l in u}
        com=s.region(m['com'],m['com']+m['comlen'],have) if m['comlen'] else []
        for k in range(0,len(com),8): out.append('COMMON SHARED '+', '.join(com[k:k+8]))
        if shared:
            e=max(l[1]+s.size(l) for l in shared); d=s.region(lo,e,have); cur=[]
            def flush():
                for k in range(0,len(cur),8): out.append('DIM SHARED '+', '.join(cur[k:k+8]))
                cur.clear()
            for z in d:
                if z.endswith('()'):
                    flush(); k=[k for k,t in enumerate(main) if t.strip().startswith('REDIM '+z[:-1])]
                    if k and k[0]<60: out+=main[:k[0]]+[main[k[0]].replace('REDIM ','REDIM SHARED ',1)]; main=main[k[0]+1:]
                    else: out.append('?? '+z)
                else: cur.append(z)
            flush()
        out+=G.cfg.get('head',{}).get(m['name'],[])
        rs=set(); 
        def res(z):
            q=re.fullmatch(r'(\s*)RESTORE (\d+)',z)
            if not q: return z
            rs.add(int(q[2])-48); return '%sRESTORE D%d'%(q[1],int(q[2])-48)
        bodies={a:[res(z) for z in b] for a,b in bodies.items()}; main=[res(z) for z in main]
        a=G.dgs*16+m['ds']-2; k=0
        while struct.unpack_from('<H',G.im,a)[0]==48+k and G.im[a+2] not in(1,):
            z=G.im.index(b'\0',a+2); q=G.im[a+2:z].decode('cp437'); out.append(('D%d: '%k if k in rs else '')+'DATA'+q); a=z+1; k+=1
        if only is None or only==m['main'].a: out+=main
        for p in m['procs']:
            if only is not None and p.a!=only: continue
            b=bodies[p.a]; loc=[l for l in sorted(set(G.fixed)|set(G.udt)) if l not in G.dims and not(l[0]=='g' and l[1]<m['data']) and ((l[0]=='l' and l[1]==p.a) or l[0]=='g' and l not in shared and u.get(l)=={p.a} and p.static)]
            loc=sorted(set(G.cfg.get('dim',{}).get(p.a,()))|set(loc),key=lambda l:l[-1]); out+=['']+b[:1]+['  DIM '+s.decl(l) for l in loc]+b[1:]
        return out
def make(n):
    cfg=dict(qbcfg.CFG[n]); f=qblib.H+'/tools/fit_%s.json'%n
    if os.path.exists(f):
        for k,v in json.load(open(f)).items():
            d=dict(cfg.get(k,{})); d.update({int(a,16):[tuple(z) for z in x] for a,x in v.items()}); cfg[k]=d
    G=Gen(n,qbcfg.END[n],cfg); G.descsize={}; G.udt=dict(G.cfg.get('udt',{})); G.recs=G.cfg.get('recs',{}); G.recsize={u:r[-1][1]+({'%':2,'&':4,'!':4,'#':8}.get(r[-1][2]) or r[-1][2]) for u,r in G.recs.items()}; G.fixed=dict(G.cfg.get('fixed',{})); G.fldlog=collections.defaultdict(set)
    G.solve(); return G,Out(G)
def final0(t): return t
def final(G,m,t):
    # BC converts whole-number literals itself, so the type suffixes the decompiler writes are not needed
    if m['name'] in G.cfg.get('plain',()):
        f=lambda x: x if x.startswith('DATA') else re.sub(r'(?<=[ (,-])(\d*\.?\d+)[!#](?![\w]| / 8)',lambda q: '.1' if q[1]=='.10000000149011612' else q[1],x)
        t='\n'.join(map(f,t.split('\n')))
    # strings that were named constants: the pad byte behind such a string is the last letter of the next constant's name
    c=G.cfg.get('cstr',{}).get(m['name'],())
    if c:
        k=t.index('DECLARE '); l=[]
        for n,s in c:
            if n.endswith('$'):
                if '"%s"'%s not in t: print('cstr: no %r'%s)
                t=t.replace('"%s"'%s,n); l.append('CONST %s = "%s"\n'%(n,s))
            else: l.append('CONST %s = %s\n'%(n,s))
        t=t[:k]+''.join(l)+t[k:]
    for a,b in G.cfg.get('edit',{}).get(m['name'],()):
        if t.count(a)!=1 and 'LOWNOTE' not in b: print('edit: %d hits for %r'%(t.count(a),a))
        t=t.replace(a,b)
    # BC releases the strings of a procedure in the order of the first letters of their names
    for sub,mp in G.cfg.get('letters',{}).get(m['name'],{}).items():
        i=t.index('\nSUB '+sub); j=t.index('\nEND SUB',i)
        t=t[:i]+re.sub(r'\b([A-K])(L[0-9A-F]+\$)',lambda q:mp.get(q[1]+q[2],mp.get(q[1],q[1]))+q[2],t[i:j])+t[j:]
    return t
if __name__=='__main__':
    G,O=make(sys.argv[1]); 
    for m in G.mods:
        if len(sys.argv)<3 or m['name']==sys.argv[2]: open(qblib.H+'/work/gen/%s/%s.BAS'%(sys.argv[1],m['name']),'w').write(final(G,m,'\n'.join(Mod(O,m).text())+'\n'))
