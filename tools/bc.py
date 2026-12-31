"""Run Borland C++ 3.1 (BCC, TASM, TLINK) under dosbox-staging, headless.  T: is the kit, C: the work folder."""
import os,subprocess
H=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); KIT=os.environ.get('BCKIT',H+'/toolchain/bc31')
CONF='[sdl]\noutput=texture\n[dosbox]\nmemsize=32\nstartup_verbosity=quiet\n[cpu]\ncore=dynamic\ncputype=pentium\ncpu_cycles=max\n[mixer]\nnosound=true\n'
def run(cwd,cmds,timeout=600):
    """run DOS commands in cwd; DONE.TXT is written last, so a killed run is noticed"""
    cwd=os.path.abspath(cwd); done=cwd+'/DONE.TXT'
    if os.path.exists(done): os.unlink(done)
    open(cwd+'/RUN.BAT','w',newline='\r\n').write('\n'.join(['@echo off','set PATH=T:\\BIN;Z:\\']+cmds+['echo ok > C:\\DONE.TXT',''])) 
    open(cwd+'/dosbox.conf','w').write(CONF)
    env=dict(os.environ,SDL_VIDEODRIVER='dummy',SDL_AUDIODRIVER='dummy',XDG_CONFIG_HOME=cwd+'/xdg')
    for v in ('DISPLAY','WAYLAND_DISPLAY'): env.pop(v,None)
    r=subprocess.run(['dosbox-staging','--noprimaryconf','--nolocalconf','--conf',cwd+'/dosbox.conf','-c','mount t "%s" -ro'%KIT,
        '-c','mount c "%s"'%cwd,'-c','c:','-c','call RUN.BAT','-c','exit'],env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=timeout)
    if not os.path.exists(done): raise RuntimeError('DOS run did not finish: '+r.stdout.decode('latin1')[-800:])
