"""qbfix.py PROG MODULE [start.EXT]: like qbpad.py, but one pad after the other.
The names a pad byte depends on form a chain (all names declared before that point), so the lengths can be set
interval by interval: change only names between the previous pad's point and this one, recompile, go on."""
import sys,os,pickle,random
import qbpad; from qbpad import *
def main(prog,mod,start=None):
    src=open(H+'/work/gen/%s/%s.BAS'%(prog,mod)).read(); qbpad.MOD=mod; P=Prog(prog); m=[x for x in P.mods if x['name']==mod][0]
    secs=sections(src); nm,glob=names(secs); ex=ThreadPoolExecutor(12); ext={k:2 for k in nm}
    base=cn(comp(apply(secs,glob,ext))); org=zero(P.dg[m['cn']:m['cn']+len(base)],base.ptr); pd=pads(base); last={}; lastpad=set()
    def eff2(k):
        d=cn(comp(apply(secs,glob,ext,{k:'Q'}))); return [i for i,a in enumerate(pd) if d[a]!=base[a] and d[a]==ord('Q')|128]
    for k,r in zip(nm,ex.map(eff2,nm)):
        for i in r:
            lastpad.add(i); c=org[pd[i]]
            if chr(c&127).isalnum() and c>127: last[k]=chr(c&127)
            else: print('pad %x wants last letter %02x of %s'%(pd[i],c,k))
    if start and os.path.exists(start):
        e0=pickle.load(open(start,'rb'))[0]; ext={k:e0.get(k,2) for k in nm}
    def build(e): return cn(comp(apply(secs,glob,e,last)))
    base=build(ext)
    def eff(k):
        e=dict(ext); s=8 if len(k[1])+e[k]<30 else -8; e[k]+=s
        d=build(e); return {i:((d[a]-base[a]+128&255)-128)/s for i,a in enumerate(pd) if i not in lastpad and d[a]!=base[a]}
    E=dict(zip(nm,ex.map(eff,nm)))
    dep={i:frozenset(k for k in nm if i in E[k]) for i in range(len(pd))}
    order=sorted([i for i in range(len(pd)) if dep[i]],key=lambda i:len(dep[i])); done=set(); fail=[]
    lim=lambda k:(2,38)
    for i in order:
        free=[k for k in dep[i] if k not in done]; a=pd[i]
        best=None
        for t in range(60):
            r=(org[a]-base[a])&255
            if not r: break
            if best is None or min(r,256-r)<best[0]: best=(min(r,256-r),dict(ext))
            if t>5:
                ext.clear(); ext.update(best[1])
                for k in random.sample(free,min(len(free),1+t%5)): ext[k]=max(2-len(k[1]),min(38-len(k[1]),ext[k]+random.choice((-3,-2,-1,1,2,3,5,8))))
                base=build(ext); r=(org[a]-base[a])&255
                if not r: break
                if min(r,256-r)>6: continue
            wk=[k for k in free if E[k][i]==int(E[k][i]) and E[k][i]>0]; wk=random.sample(wk,min(len(wk),10))
            st={0:()}
            for k in wk:
                w=int(E[k][i]); L=len(k[1])+ext[k]; n2={}
                for v,c in st.items():
                    for dl in sorted(range(max(2,L-12)-L,min(38,L+24)-L+1),key=abs):
                        x=(v+w*dl)&255; q=c+(dl,)
                        if x not in n2 or sum(map(abs,q))<sum(map(abs,n2[x])): n2[x]=q
                st=n2
            if t<12 and r in st:
                for k,dl in zip(wk,st[r]): ext[k]+=dl
                base=build(ext); continue
            up=sum(38-len(k[1])-ext[k] for k in free); mn=2; dn=sum(len(k[1])+ext[k]-mn for k in free)
            if r>up and 256-r>dn: mn=1; dn=sum(len(k[1])+ext[k]-mn for k in free)
            if r<=up and (r<=256-r or 256-r>dn): s=1;n=r
            elif 256-r<=dn: s=-1;n=256-r
            else: fail.append((pd[i],r,len(free),up,dn)); break
            while n:
                c=[k for k in free if (len(k[1])+ext[k]<38 if s>0 else len(k[1])+ext[k]>mn)]
                if not c: break
                for k in sorted(c,key=lambda k:s*(len(k[1])+ext[k]))[:n]: ext[k]+=s; n-=1
            base=build(ext)
            if t>3: print('%x want %02x is %02x free %d'%(a,org[a],base[a],len(free)),flush=True)
        else: fail.append((pd[i],'loop',(org[a]-base[a])&255))
        done|=dep[i]
    res=apply(secs,glob,ext,last); d=cn(comp(res)); left=[a for a in pd if d[a]!=org[a]]
    print('%s: %d pads, %d names; failed %s; differing %s'%(mod,len(pd),len(nm),[tuple('%x'%x if isinstance(x,int) and q==0 else x for q,x in enumerate(f)) for f in fail],['%x:%02x/%02x'%(a,d[a],org[a]) for a in left]),flush=True)
    return res,len(left),(ext,last,lastpad)
if __name__=='__main__':
    p,mo=sys.argv[1:3]; r,n,x=main(p,mo,sys.argv[3] if len(sys.argv)>3 else None); open(H+'/work/gen/%s/%s.PAD'%(p,mo),'w').write(r); pickle.dump(x,open(H+'/work/gen/%s/%s.EXT'%(p,mo),'wb'))
