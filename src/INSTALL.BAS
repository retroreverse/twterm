' Install TWterm and unpack any extra kits on the disk.

TYPE RegTypeX
  ax AS INTEGER
  bx AS INTEGER
  cx AS INTEGER
  dx AS INTEGER
  bp AS INTEGER
  si AS INTEGER
  di AS INTEGER
  flags AS INTEGER
  ds AS INTEGER
  es AS INTEGER
END TYPE
DECLARE SUB Finish ()
DECLARE FUNCTION Found% (Fs$)
DECLARE SUB AskDir (D$)
DECLARE FUNCTION GetDir$ (D$)
DECLARE FUNCTION Drive$ ()
DECLARE FUNCTION EditDir$ (N%, R%, C%, I%)
DECLARE SUB Unpack ()
DECLARE SUB MkPath ()
DECLARE SUB INTERRUPTX (N%, I AS RegTypeX, O AS RegTypeX)
COMMON SHARED ToD$, ToP$, SrcD$, SrcP$, Dest$, Src$
DIM SHARED Reg AS RegTypeX, Ans AS RegTypeX
  Path$ = COMMAND$
  IF Path$ = "" THEN
    AskDir Path$
  END IF
  Path$ = UCASE$(Path$)
  I% = INSTR(Path$, "\")
  ToD$ = LEFT$(Path$, I% - 1)
  ToP$ = MID$(Path$, I%)
  Dest$ = ToD$ + ToP$
  SrcD$ = Drive$
  SrcP$ = GetDir$("")
  Src$ = SrcD$ + SrcP$
  MkPath
  Unpack
  PRINT
  COLOR 14, 1
  ' put any extra kits under twtfiles
  IF Found%(Src$ + "\twtpower.pak") THEN
    PRINT "Installing TWTPOWER.PAK"
    SHELL "copy " + Src$ + "\twtpower.pak " + Dest$ + "\twtfiles"
    ' clear the loose copy on an installation in place
    IF Dest$ = Src$ THEN
      KILL Src$ + "\twtpower.pak"
    END IF
  END IF
  IF Found%(Src$ + "\Twsoundb.exe") THEN
    PRINT "Installing TWSOUNDB.EXE"
    SHELL "copy " + Src$ + "\twsoundb.exe " + Dest$ + "\twtfiles"
    IF Dest$ = Src$ THEN
      KILL Src$ + "\twsoundb.exe"
    END IF
  END IF
  IF Found%(Src$ + "\Twtmac.exe") THEN
    PRINT "Installing TWTMAC.EXE"
    SHELL "copy " + Src$ + "\twtmac.exe " + Dest$ + "\twtfiles"
    IF Dest$ = Src$ THEN
      KILL Src$ + "\twtmac.exe"
    END IF
  END IF
  IF Found%(Src$ + "\Twtmac21.exe") THEN
    PRINT "Installing TWTMAC21.EXE"
    SHELL "copy " + Src$ + "\twtmac21.exe " + Dest$ + "\twtfiles"
    IF Dest$ = Src$ THEN
      KILL Src$ + "\twtmac2.exe"
    END IF
  END IF
  IF Found%(Src$ + "\XFM0495.exe") THEN
    SHELL "mkdir xfm"
    PRINT "Installing Xeulian Field Manual"
    SHELL "copy " + Src$ + "\Xfm0495.exe " + Dest$ + "\xfm"
    IF Dest$ = Src$ THEN
      KILL Src$ + "\xfm0495.exe"
    END IF
    CHDIR "xfm"
    SHELL "xfm0495"
    KILL "xfm0495.exe"
  END IF
  CHDIR Dest$ + "\twtfiles"
  IF Found%("Twsoundb.exe") THEN
    SHELL "TWSOUNDB -o"
    KILL "twsoundb.exe"
  END IF
  IF Found%("Twtmac.exe") THEN
    SHELL "twtmac"
    KILL "TWTMAC.EXE"
  END IF
  IF Found%("Twtmac2.exe") THEN
    SHELL "twtmac2"
    KILL "TWTMAC2.EXE"
  END IF
  CHDIR Dest$
  Finish
  END

' Tell the caller where to start after installation.
SUB Finish
  COLOR 7, 0
  CLS
  PRINT "╔─────────────────────────╗"
  PRINT "│  Installation Complete  │"
  PRINT "╚─────────────────────────╝"
  PRINT
  PRINT " Before you can use TWTERM on-line, you'll need to configure it to"
  PRINT " work with your modem and game. Please read all the documentation"
  PRINT " BEFORE running TWTERM and AFTER you have played with TWTERM for a"
  PRINT " few days to gain the best understanding of all the power TWTERM has."
  PRINT
  PRINT " But first, press a key to see some important new info on TWTERM."
  SLEEP 0
  SHELL "type !read.1st |more"
END SUB

' Look for a normal DOS file with our own DTA.
FUNCTION Found% (Mask$)
  DtaArea$ = STRING$(80, " ")
  Reg.ax = 6656
  Reg.dx = SADD(DtaArea$)
  Reg.ds = VARSEG(DtaArea$)
  INTERRUPTX 33, Reg, Ans
  FileZ$ = Mask$ + CHR$(0)
  Reg.ax = 19968
  Reg.cx = 0
  Reg.dx = SADD(FileZ$)
  Reg.ds = VARSEG(FileZ$)
  INTERRUPTX 33, Reg, Ans
  Found% = Ans.ax = 0
END FUNCTION

' Ask for a directory if the command line is empty.
SUB AskDir (DirName$)
  CLS
  PRINT _
  "  ╔══════════════════════════════════════════════════════════════════════╗"
  PRINT _
  "  ║                     TWTERM Installation Program                      ║"
  PRINT _
  "  ╠══════════════════════════════════════════════════════════════════════╣"
  PRINT _
  "  ║     This program installs the TWTERM files onto your hard drive      ║"
  PRINT _
  "  │               or upgrades your existing TWTERM files.                │"
  PRINT _
  "  │                                                                      │"
  PRINT
  PRINT "                 Where do you want the files installed at?  "
  PRINT
  COLOR 15, 1
  LOCATE 10, 25
  PRINT "C:\TWTERM                   "
  DirName$ = EditDir$(30, 10, 25, 15)
END SUB

' Use the current drive if the drive letter is blank.
FUNCTION GetDir$ (Disk$) STATIC
  DIM DirBuf AS STRING * 64
  Reg.ax = 18176
  IF Disk$ > "" THEN
    Reg.dx = ASC(UCASE$(Disk$)) - 64
  ELSE
    Reg.dx = 0
  END IF
  Reg.ds = VARSEG(DirBuf)
  Reg.si = VARPTR(DirBuf)
  INTERRUPTX 33, Reg, Ans
  GetDir$ = "\" + LEFT$(DirBuf, INSTR(DirBuf, CHR$(0)) - 1)
END FUNCTION

' Return the default drive with its colon.
FUNCTION Drive$ STATIC
  Reg.ax = 6400
  INTERRUPTX 33, Reg, Ans
  Drive$ = CHR$((Ans.ax AND 255) + 65) + ":"
END FUNCTION

' Start the cursor just past the suggested directory.
FUNCTION EditDir$ (MaxLen%, Row%, Col%, Ink%)
  LOCATE Row%, Col% + 9
  COLOR Ink%
  Answer$ = "C:\TWTERM"
  CurPos% = 9
  Used% = 9
  DO
    DO
      KeyStroke$ = INKEY$
    LOOP WHILE KeyStroke$ = ""
    IF LEN(KeyStroke$) = 2 THEN
      Extended% = 1
      KeyCode% = ASC(RIGHT$(KeyStroke$, 1))
    ELSE
      Extended% = 0
      KeyCode% = ASC(KeyStroke$)
    END IF
    IF Extended% = 0 AND KeyCode% = 13 THEN
      EditDir$ = Answer$
      EXIT FUNCTION
    ELSEIF Extended% = 0 AND KeyCode% = 8 AND Used% > 0 AND CurPos% > 0 THEN
      TextLeft$ = LEFT$(Answer$, CurPos% - 1)
      RightPart$ = RIGHT$(Answer$, Used% - CurPos%)
      Answer$ = TextLeft$ + RightPart$
      CurPos% = CurPos% - 1
      Used% = Used% - 1
      LOCATE Row%, Col%, 1
      PRINT Answer$ + SPACE$(1);
      LOCATE Row%, CurPos% + Col%
    ELSEIF Extended% = 0 AND KeyCode% > 31 AND KeyCode% < 127 AND MaxLen% > _
        Used% THEN
      TextLeft$ = LEFT$(Answer$, CurPos%)
      RightPart$ = RIGHT$(Answer$, Used% - CurPos%)
      Answer$ = TextLeft$ + CHR$(KeyCode%) + RightPart$
      Used% = Used% + 1
      CurPos% = CurPos% + 1
      LOCATE Row%, Col%, 1
      PRINT Answer$;
      LOCATE Row%, Used% + Col%
    ELSE
      BEEP
    END IF
  LOOP
END FUNCTION

' Save the user's macros across an upgrade.
SUB Unpack
  Archive$ = "Resource.001"
  IF NOT Found%(Src$ + "\" + Archive$) THEN
    COLOR 7, 0
    CLS
    BEEP
    PRINT "ERROR!"
    PRINT Archive$ + " is missing. Installation Aborting."
    END
  END IF
  COLOR 14, 1
  PRINT
  PRINT "Now Installing TWTERM Program Files"
  PRINT
  IF Dest$ <> Src$ THEN
    PRINT Src$ + "\RESOURCE.001"
    COLOR 15, 1
    SHELL "copy " + Src$ + "\Resource.001 " + Dest$
  ELSE
    IF Found%("file_id.diz") THEN
      KILL "file_ID.diz"
    END IF
  END IF
  NAME "resource.001" AS "twterm52.exe"
  IF Found%(Dest$ + "\twtfiles\twstats.mac") THEN
    NAME Dest$ + "\twtfiles\twstats.mac" AS Dest$ + "\twtfiles\twstats.001"
  END IF
  IF Found%(Dest$ + "\twtfiles\twmacros.fil") THEN
    NAME Dest$ + "\twtfiles\twmacros.fil" AS Dest$ + "\twtfiles\twmacros.001"
  END IF
  SHELL "twterm52 -d -o"
  KILL "twterm52.exe"
  IF Found%("*.cfg") THEN
    BEEP
    PRINT
    INPUT "Are you upgrading from a version earlier then 5.0?  Y/N "; OldQ$
    PRINT
    IF UCASE$(OldQ$) = "Y" THEN
      KILL "*.CFG"
      IF Found%("*.LV*") THEN
        KILL "*.LV*"
      END IF
    END IF
  END IF
  CHDIR "twtfiles"
  IF Found%("twstats.001") THEN
    KILL "twstats.mac"
    NAME "twstats.001" AS "twstats.mac"
  END IF
  IF Found%("twmacros.001") THEN
    KILL "twmacros.fil"
    NAME "twmacros.001" AS "twmacros.fil"
  END IF
  CHDIR ".."
END SUB

' Make each directory before going down to the next.
SUB MkPath
  COLOR 15, 1
  CLS
  COLOR 14, 1
  PRINT "Now Creating " + Dest$
  PRINT
  IF ToD$ <> SrcD$ THEN
    SHELL ToD$ + CHR$(13)
  END IF
  CHDIR ToD$ + "\"
  Saved$ = ToP$
  Slash% = INSTR(2, ToP$, "\")
  DO WHILE Slash% <> 0
    Part$ = LEFT$(ToP$, Slash% - 1)
    Part$ = MID$(Part$, 2)
    SHELL "MKDIR " + Part$
    CHDIR Part$
    ToP$ = MID$(ToP$, Slash%)
    Slash% = INSTR(2, ToP$, "\")
  LOOP
  Part$ = MID$(ToP$, 2)
  SHELL "MKDIR " + Part$
  CHDIR Part$
  ToP$ = Saved$
END SUB
