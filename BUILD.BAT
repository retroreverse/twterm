@echo off
rem TWterm 5.5 (TWTERM.EXE, SETUP.EXE, INSTALL.EXE)
rem Run from the root of the DOS work disk prepared by tools/dosbuild.py
set TWL=WILLS+SVAL+RUCKUS+GPOINT+FPRINT+VMODE+QBSER+DOSMEM+PIXADR+EVGDATA
set TWO=TWTERM50+PLAYVOC+TWEXTRA+TWFEATS+TWMACRO+MAPER+TWSCREEN
set GFX=WILLS+FPRINT+VMODE+SVAL+PIXADR+EVGDATA
set BCOPT=/O/AH/C:512
if "%1"=="ALL" goto twterm
if "%1"=="TWTERM" goto twterm
if "%1"=="SETUP" goto setup
if "%1"=="INSTALL" goto install
echo BUILD ALL, TWTERM, SETUP or INSTALL
goto end

:twterm
rem QuickBASIC 4.5, Turbo Assembler 3.0 and QBSerial
BC TWTERM50.BAS%BCOPT% TWTERM50.OBJ;
if errorlevel 1 goto failed
BC PLAYVOC.BAS%BCOPT% PLAYVOC.OBJ;
if errorlevel 1 goto failed
BC TWEXTRA.BAS%BCOPT% TWEXTRA.OBJ;
if errorlevel 1 goto failed
BC TWFEATS.BAS%BCOPT% TWFEATS.OBJ;
if errorlevel 1 goto failed
BC TWMACRO.BAS%BCOPT% TWMACRO.OBJ;
if errorlevel 1 goto failed
BC MAPER.BAS%BCOPT% MAPER.OBJ;
if errorlevel 1 goto failed
BC TWSCREEN.BAS%BCOPT% TWSCREEN.OBJ;
if errorlevel 1 goto failed
TASM /ml RUCKUS.ASM;
if errorlevel 2 goto failed
TASM /ml GPOINT.ASM;
if errorlevel 2 goto failed
TASM /ml DOSMEM.ASM;
if errorlevel 2 goto failed

:setup
rem Graphics routines used by both programs
BC WILLS.BAS%BCOPT% WILLS.OBJ;
if errorlevel 1 goto failed
TASM /ml SVAL.ASM;
if errorlevel 2 goto failed
TASM /ml FPRINT.ASM;
if errorlevel 2 goto failed
TASM /ml VMODE.ASM;
if errorlevel 2 goto failed
TASM /ml PIXADR.ASM;
if errorlevel 2 goto failed
TASM /ml EVGDATA.ASM;
if errorlevel 2 goto failed
if "%1"=="SETUP" goto setlink
if exist TWLIB.LIB del TWLIB.LIB
LIB TWLIB.LIB/PAGESIZE:16+%TWL%;
if errorlevel 2 goto failed
echo /NOE /E /SEG:512 %TWO%>TW.RSP
echo TWTERM.EXE>>TW.RSP
echo TWTERM.MAP>>TW.RSP
echo BCOLOR.LIB+QB.LIB+TWLIB.LIB>>TW.RSP
LINK @TW.RSP
if errorlevel 2 goto failed
if exist TWTERM.OLD del TWTERM.OLD
LZEXE TWTERM.EXE
if errorlevel 1 goto failed
if "%1"=="TWTERM" goto done

:setlink
BC SETUP.BAS%BCOPT% SETUP.OBJ;
if errorlevel 1 goto failed
if exist WGFX.LIB del WGFX.LIB
LIB WGFX.LIB/PAGESIZE:16+%GFX%;
if errorlevel 2 goto failed
LINK /NOE /E SETUP,SETUP.EXE,SETUP.MAP,BCOLOR.LIB+QB.LIB+WGFX.LIB;
if errorlevel 2 goto failed
if exist SETUP.OLD del SETUP.OLD
LZEXE SETUP.EXE
if errorlevel 1 goto failed
if "%1"=="SETUP" goto done

:install
BC INSTALL.BAS%BCOPT% INSTALL.OBJ;
if errorlevel 1 goto failed
LINK /NOE /E INSTALL,INSTALL.EXE,INSTALL.MAP,BCOM45.LIB+QB.LIB;
if errorlevel 2 goto failed
if exist INSTALL.OLD del INSTALL.OLD
LZEXE INSTALL.EXE
if errorlevel 1 goto failed
if "%1"=="INSTALL" goto done

:failed
echo Build stopped. Check the work disk and compiler messages.
goto end
:done
echo Build complete.
:end
set TWL=
set TWO=
set GFX=
set BCOPT=
