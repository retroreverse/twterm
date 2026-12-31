"""Compile and link with QuickBASIC 4.5 under emu2."""
import os,subprocess,shutil,tempfile
H=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); TC=H+'/toolchain/qb45'; EMU=H+'/toolchain/bin/emu2'
class QBError(Exception): pass
def run(cwd,args,timeout=300):
    r=subprocess.run([EMU]+args,cwd=cwd,stdin=subprocess.DEVNULL,capture_output=True,timeout=timeout,env=dict(os.environ,EMU2_DRIVE_C=cwd))
    return (r.stdout+r.stderr).decode('cp437','replace')
def put(cwd,*n):
    for f in n:
        if not os.path.exists(cwd+'/'+f): os.symlink(TC+'/'+f,cwd+'/'+f)
def bc(cwd,mod,opts='/O',lst=False):
    put(cwd,'BC.EXE'); o=cwd+'/'+mod+'.OBJ'
    for f in os.listdir(cwd):
        if f.upper()==mod+'.OBJ': os.unlink(cwd+'/'+f)
    out=run(cwd,['BC.EXE',mod+'.BAS'+opts]+[mod+'.OBJ'+(','+mod+'.LST' if lst else '')+';'])
    f=[x for x in os.listdir(cwd) if x.upper()==mod+'.OBJ']
    if '0 Severe' not in out or not f: raise QBError(out)
    if f[0]!=mod+'.OBJ': os.rename(cwd+'/'+f[0],o)
    return o,out
def link(cwd,objs,exe,opts='/E',libs='BCOM45.LIB QB.LIB'):
    put(cwd,'LINK.EXE','BCOM45.LIB','QB.LIB')
    a='%s %s,%s.EXE,%s.MAP,%s;'%(opts,'+'.join(objs),exe,exe,'+'.join(libs.split()))
    for f in os.listdir(cwd):
        if f.upper()==exe+'.EXE': os.unlink(cwd+'/'+f)
    open(cwd+'/L.RSP','wb').write((' '.join([opts]+[' '])+'+'.join(objs)+'\r\n%s.EXE\r\n%s.MAP\r\n%s\r\n'%(exe,exe,'+'.join(libs.split()))).encode())
    out=run(cwd,['LINK.EXE','@L.RSP'])
    f=[x for x in os.listdir(cwd) if x.upper()==exe+'.EXE']
    if not f: raise QBError(out)
    return cwd+'/'+f[0],out
def lzexe(cwd,exe):
    """pack EXE in place with LZEXE 0.91"""
    shutil.copy(H+'/toolchain/bin/LZEXE.EXE',cwd+'/LZEXE.EXE')
    subprocess.run(['script','-qec','%s LZEXE.EXE %s.EXE'%(EMU,exe),'/dev/null'],cwd=cwd,env=dict(os.environ,EMU2_DEFAULT_DRIVE='C',EMU2_DRIVE_C=cwd),stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,timeout=300)
    p=[x for x in os.listdir(cwd) if x.upper()==exe+'.EXE'][0]; b=open(cwd+'/'+p,'rb').read()
    if b[0x1c:0x20]!=b'LZ91': raise QBError('LZEXE did not pack '+exe)
    if p!=exe+'.EXE': os.rename(cwd+'/'+p,cwd+'/'+exe+'.EXE')
    return b
def tasm(cwd,src,opts='/ml'):
    """assemble a source file with TASM 3.0 (Borland C++ 3.0)"""
    t=os.path.dirname(TC)+'/bc30/BIN/TASM.EXE'
    if not os.path.exists(cwd+'/TASM.EXE'): os.symlink(t,cwd+'/TASM.EXE')
    for f in [src]+[x for x in os.listdir(os.path.dirname(src)) if x.endswith('.INC')]:
        f=os.path.join(os.path.dirname(src),os.path.basename(f))
        open(cwd+'/'+os.path.basename(f),'wb').write(open(f,encoding='cp437',newline='').read().replace('\r','').replace('\n','\r\n').encode('cp437'))
    m=os.path.basename(src)[:-4]; o=cwd+'/'+m+'.OBJ'
    for f in os.listdir(cwd):
        if f.upper()==m+'.OBJ': os.unlink(cwd+'/'+f)
    out=run(cwd,['TASM.EXE',opts,m+'.ASM'])
    f=[x for x in os.listdir(cwd) if x.upper()==m+'.OBJ']
    if not f or 'Error messages:    None' not in out: raise QBError(out)
    if f[0]!=m+'.OBJ': os.rename(cwd+'/'+f[0],o)
    return o
def lib(cwd,name,objs):
    """make a library with LIB 3.x"""
    put(cwd,'LIB.EXE')
    if os.path.exists(cwd+'/'+name+'.LIB'): os.unlink(cwd+'/'+name+'.LIB')
    out=run(cwd,['LIB.EXE',name+'.LIB/PAGESIZE:16'+''.join('+'+o for o in objs)+';'])
    f=[x for x in os.listdir(cwd) if x.upper()==name+'.LIB']
    if not f: raise QBError(out)
    if f[0]!=name+'.LIB': os.rename(cwd+'/'+f[0],cwd+'/'+name+'.LIB')
    return out
# The author's BCOM45.LIB had two run-time colour range checks disabled (both SETUP.EXE and
# TWTERM.EXE contain the changed instructions; INSTALL.EXE does not use these modules).
# (library module, original code, changed code, offset of the changed bytes)
COLOUR_PATCH=[('llega.asm',bytes.fromhex('3806000072335051ff36'),b'\x90\x90',4),   # jb  -> nop nop
              ('llegasup.asm',bytes.fromhex('503a0600007603a0'),b'\xeb',5),          # jbe -> jmp
              ('llvga.asm',bytes.fromhex('3a060000770d8af8883e'),b'\x90\x90',4)]  # ja  -> nop nop
def patch_library(src,dst):
    """copy BCOM45.LIB with the author's three run-time changes applied"""
    d=bytearray(open(src,'rb').read()); page=int.from_bytes(d[1:3],'little')+3; done=[]
    o=page
    while d[o]==0x80:
        name=d[o+4:o+4+d[o+3]].decode('latin1').lower().replace('\\','/').rsplit('/',1)[-1]
        while True:
            n=3+int.from_bytes(d[o+1:o+3],'little'); t=d[o]
            for m,old,new,at in COLOUR_PATCH:
                if m==name and t==0xa0:
                    i=d.find(old,o,o+n)
                    if i>=0:
                        d[i+at:i+at+len(new)]=new; d[o+n-1]=(-sum(d[o:o+n-1]))&255; done.append(m)
            o+=n
            if t in(0x8a,0x8b): break
        o+=-o%page
    if sorted(done)!=sorted(m for m,*_ in COLOUR_PATCH): raise QBError('BCOM45.LIB: unexpected contents %s'%done)
    open(dst,'wb').write(d)
