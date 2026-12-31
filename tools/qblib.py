"""Common helpers for the QuickBASIC 4.5 programs: image loading, runtime entry names, disassembly."""
import struct,os,sys,pickle
H=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,H+'/tools')
import omf,libscan
class Img:
    def __init__(s,n,libs=('toolchain/qb45/BCOM45.LIB','toolchain/qb45/QB.LIB')):
        d=open(n if '/' in n else H+'/work/unp/%s.UNP'%n,'rb').read(); h=struct.unpack_from('<14H',d); s.im=d[h[4]*16:]
        s.rel={struct.unpack_from('<HH',d,h[12]+4*i) for i in range(h[3])}; s.rel={o+g*16 for o,g in s.rel}
        c=H+'/work/syms_%s.pkl'%os.path.basename(n)
        if os.path.exists(c): s.sym,s.mods=pickle.load(open(c,'rb')); return
        s.sym={};s.mods=[]
        for l in libs:
            for m in omf.lib(open(H+'/'+l,'rb').read()):
                for i,g in enumerate(m.segs):
                    if not g or g['len']<8 or g['cls'] not in('CODE',) and 'TEXT' not in g['name']: continue
                    r=libscan.find(s.im,g)
                    if not r or sum(libscan.pat(g))<8:
                        # tiny segment: accept only a unique hit with a relocation at every segment fixup
                        if not r: continue
                        r=[x for x in r if all((x+f[0]+(2 if f[1] in(3,11) else 0) in s.rel) for f in g['fix'] if f[1] in(2,3,11))]
                        if len(r)!=1 or len(g['fix'])==0: continue
                    s.mods.append((r[0],g['len'],m.name,len(r)))
                    for f in g['fix']:
                        if f[1]==3 and f[4][0]==2 and len(r)==1 and r[0]+f[0]+2 in s.rel:
                            oo,ss=struct.unpack_from('<HH',s.im,r[0]+f[0]); s.sym.setdefault(ss*16+oo-f[5],m.ext[f[4][1]])
                    for n2,k,o in m.pub:
                        if k==i: s.sym.setdefault(r[0]+o,n2)
        pickle.dump((s.sym,s.mods),open(c,'wb'))
def md():
    import capstone; m=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_16); m.detail=False; return m
