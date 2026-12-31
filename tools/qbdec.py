"""Decompiler for QuickBASIC 4.5 (BC /O /AH) code: machine code -> statements -> structured BASIC.

A first pass finds the procedures, then every basic block is executed symbolically.  Types of
variables are collected over repeated passes.  See qbsig.py for the runtime entry points.
"""
import sys,struct,re,collections,os
import qblib
from qbsig import SIG,PRINTS
class Bad(Exception): pass
R=re.compile
def s16(x): return x-0x10000 if x&0x8000 else x
MEM=R(r'^(?:(byte|word|dword|qword) ptr )?(es:|ds:)?\[(.*)\]$')
class Ins:
    __slots__=('a','n','op','o','t','end')
    def __repr__(s): return '%05x %s %s'%(s.a,s.op,s.o)
def operand(t):
    m=MEM.match(t)
    if m:
        regs=[];d=0
        for sg,p in re.findall(r'([+-]?)\s*([^\s+-]+)',m.group(3)):
            if p[0].isdigit(): d+=(-1 if sg=='-' else 1)*int(p,0)
            else: regs.append(p)
        return ('m',{'byte':1,'word':2,'dword':4,'qword':8,None:2}[m.group(1)],m.group(2) or '',tuple(regs),d)
    if re.match(r'^-?(0x)?[0-9a-f]+$',t) and (t[0].isdigit() or t[0]=='-'): return ('i',int(t,0)&0xffff)
    return ('r',t)
class Prog:
    def __init__(s,name):
        s.name=name; s.I=qblib.Img(name); s.im=s.I.im; s.M=qblib.md(); s.mods=[]
        for m in re.finditer(rb'bl[A-Z0-9_]{1,8} *\x00\x00',s.im):
            h=struct.unpack_from('<17H',s.im,m.start()+12)
            s.mods.append(dict(a=m.start(),name=m.group()[2:10].decode().strip(),ds=h[0],data=h[1],ft=h[2],com=h[6],comlen=h[7],cn=h[10]))
        C=collections.Counter(struct.unpack_from('<H',s.im,r)[0] for r in s.I.rel); k=s.mods[0]['cn']; im=s.im
        s.dgs=max([x for x,_ in C.most_common(400)],key=lambda g:sum(1 for a in range(k,k+0x600,2) if g*16+a+4<len(im) and struct.unpack_from('<H',im,g*16+a+2)[0]==a+4))
        s.dg=im[s.dgs*16:]
        s.syms=dict(s.I.sym); s.types={}; s.sigs={}; s.arr={}; s.procs={}; s.cache={}
    def dis(s,a):
        if a in s.cache: return s.cache[a]
        im=s.im; i=Ins(); i.a=a; x=im[a]; i.t=None; i.o=[]
        if x==0x9a and a+3 in s.I.rel:
            o,g=struct.unpack_from('<HH',im,a+1); i.n=5; i.op='callf'; i.t=g*16+o
        elif x==0xcd and 0x34<=im[a+1]<=0x3d:
            if im[a+1]==0x3d: i.op='fwait'; i.n=2
            else:
                if im[a+1]==0x3c: q=bytes([0x26 if False else 0x26,0xd8|(im[a+2]&7)])+im[a+3:a+10]; ex=1
                else: q=bytes([0xd8+im[a+1]-0x34])+im[a+2:a+10]; ex=1
                c=next(s.M.disasm(bytes(q),a,1),None)
                if not c: raise Bad('fp %x'%a)
                i.op=c.mnemonic; i.n=c.size+1; i.o=[operand(z) for z in c.op_str.split(', ')] if c.op_str else []
        else:
            c=next(s.M.disasm(im[a:a+12],a,1),None)
            if not c: raise Bad('undecodable %x'%a)
            i.op=c.mnemonic; i.n=c.size; i.o=[operand(z) for z in c.op_str.split(', ')] if c.op_str else []
            if i.op[0]=='j' or i.op=='call':
                rel=struct.unpack_from('<b',im,a+1)[0] if c.size==2 else struct.unpack_from('<h',im,a+c.size-2)[0]
                base=max([x['a'] for x in s.mods if x['a']<=a] or [0]); i.t=base+((a+c.size-base+rel)&0xffff)
                if i.op=='call' and c.size!=3: raise Bad('call %x'%a)
                if i.op=='jmp' and i.o and i.o[0][0]!='i': raise Bad('jmp %x'%a)
        i.end=a+i.n; s.cache[a]=i; return i
    def word(s,a): return struct.unpack_from('<H',s.dg,a)[0]
    def isconst(s,m,a): 
        n=[x['cn'] for x in s.mods if x['cn']>m['cn']]+[m['ds'] if s.mods[-1] is m else s.mods[0]['ds']]
        return m['cn']<=a<min(n)
    def cstr(s,a):
        n=s.word(a); p=s.word(a+2)
        if p!=a+4 and n: raise Bad('not a string constant %x'%a)
        return bytes(s.dg[p:p+n])
    # --- procedures
    def scan(s):
        """walk each module linearly; every ENRA/ENSA starts a procedure"""
        ends=[m['a'] for m in s.mods[1:]]+[s.codeend]
        for m,e in zip(s.mods,ends):
            st=m['a']+0x30; m['start']=st; m['procs']=[]
            p=st; m['end']=e; heads=[]
            for r in sorted(s.I.rel):
                if st<=r<e and s.im[r-3]==0x9a and s.syms.get(struct.unpack_from('<H',s.im,r)[0]*16+struct.unpack_from('<H',s.im,r-2)[0]) in('B$ENRA','B$ENSA') and s.im[r-6]==0xb9: heads.append(r-6)
            m['heads']=heads
            for h in heads:
                j=s.dis(h-3)
                if j.op!='jmp' or j.n!=3: raise Bad('no jump before proc %x'%h)
                P=Proc(s,m,h,j.t); s.procs[h]=P; m['procs'].append(P); P.static=s.syms[s.dis(h+3).t]=='B$ENSA'; P.frame=struct.unpack_from('<H',s.im,h+1)[0]
                q=s.im.rfind(b'\xca',h,j.t); q=[x for x in (j.t-3,j.t-4) if s.im[x]==0xca][0]; P.ret=q; P.np=struct.unpack_from('<H',s.im,q+1)[0]//2
            P=Proc(s,m,st,heads[0]-3 if heads else e); P.main=True; m['main']=P; s.procs[st]=P; P.ret=None
class Proc:
    def __init__(s,P,m,a,e):
        s.P=P;s.m=m;s.a=a;s.e=e;s.main=False;s.func=None;s.fvar=None;s.static=False;s.frame=0;s.name='P%05X'%a;s.np=0;s.ptypes={}
        s.ltypes={}
