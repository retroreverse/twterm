' Game settings, serial port and dialing directory.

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
CONST SCROLLBACK = 120
DECLARE FUNCTION GetText$ (Size%, Row%, Col%, Ink%, X%, Y%)
DECLARE FUNCTION DialLine$ (FileSpec$, Done%)
DECLARE SUB Idle (KeyNum%)
DECLARE SUB Center (Text$, Fg%, Bg%, Row%)
DECLARE SUB Welcome ()
DECLARE SUB Settings ()
DECLARE SUB DialSetup ()
DECLARE SUB ShowPic (Picture$, X%, Y%)
DECLARE SUB EditField (Row%, Col%, Ch$, Text$, Lo%, Hi%)
DECLARE SUB ReadDial (Path$)
DECLARE FUNCTION Tile$ ()
DECLARE SUB AskValue (Prompt$, Reply$, Size%, Tone%, Fore%, Back%, Row%, Y%)
DECLARE SUB CheckArgs (Fore%, Back%)
DECLARE FUNCTION ReadKey% (Poll%, Wipe%)
DECLARE SUB PutText (Txt$, Fg%, Bg%)
DECLARE SUB SaveCfg ()
DECLARE SUB ShipSetup ()
DECLARE SUB DialPanel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
DECLARE FUNCTION Texture$ ()
DECLARE SUB Panel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
DECLARE FUNCTION Exists% (FileName$)
DECLARE SUB Box (X%, Y%, W%, H%, Light%, Shadow%, Interior%, Border%)
DECLARE SUB SmallText (X%, Y%, Text$, Ink%)
DECLARE SUB INTERRUPTX (N%, I AS RegTypeX, O AS RegTypeX)
DECLARE FUNCTION FPRINT% (Mode%, Text$, X%, Y%, Fg%, Bg%, Pitch%)
DECLARE FUNCTION ISEGA% ()
COMMON SHARED Sectors%, Slot1%, Slot2%, Opt$(), Slot3%, Slot4%, Slot5%, Slot6%
COMMON SHARED Slot7%, Slot8%, Slot9%, Slot10%, Slot11%, Slot12%, Slot13%
COMMON SHARED Slot14%, Slot15%, Slot16%, Slot17%, Slot18%, Slot19%, Slot20%
COMMON SHARED Slot21%, Slot22%, Slot23%, Slot24%, Slot25%, SoundOn%, Board%
COMMON SHARED Xms%, Flow%, IRQ%, Baud&, ComPort%, Rate%, Fed%, Effects%
COMMON SHARED LinesBack%, Update%, Slot26%, Slot27%, Slot28%, Slot29%, Slot30%
COMMON SHARED Slot31%, Slot32%, Slot33%, Dial$(), Game$, Lpt$
DIM SHARED Reg AS RegTypeX, Result AS RegTypeX
  REDIM SHARED Pic%(1)
  REDIM Dial$(1 TO 14)
  REDIM Backup$(1 TO 14)
  REDIM Opt$(20 TO 33)
  ' use stars until the ship options have been set
  FOR I% = 20 TO 22
    Opt$(I%) = "*"
  NEXT I%
  CheckArgs OldFg%, OldBg%
  CLS
  Welcome
  IF NOT Exists%(Game$ + ".cfg") THEN
    Settings
    SaveCfg
  END IF
  DialFile$ = "twtfiles\TWTdial.cfg"
  IF Exists%(DialFile$) THEN
    ReadDial DialFile$
  ELSE
    ' supply hayes commands for a new dialing file
    Dial$(1) = "AT M0"
    Dial$(2) = "AT H0"
    Dial$(3) = "AT DT"
    Dial$(4) = "35"
  END IF
  DialSetup
  Row% = 9
  Col% = 31
  DO
    LOCATE Row%, Col%
    PutText "█", 2, 1
    K% = ReadKey%(0, 0)
    SELECT CASE K%
    CASE -72
      GOSUB MoveUp
    CASE -80
      GOSUB MoveDown
    CASE 27
      EXIT DO
    CASE ELSE
      SELECT CASE Row%
      CASE 9, 10, 11, 12
        Idx% = Row% - 8
        Lo% = 31
        Hi% = 62
      CASE IS > 14
        ' phone names and numbers are five entries apart
        Idx% = Row% - 10
        IF Col% = 41 THEN
          Idx% = Idx% + 5
          Lo% = 41
          Hi% = 62
        ELSE
          Lo% = 18
          Hi% = 31
        END IF
      END SELECT
      EditField Row%, Col%, CHR$(I%), Dial$(Idx%), Lo%, Hi%
    END SELECT
  LOOP
  CLOSE
  ' save the modem commands ahead of the phone list
  OPEN "O", #1, DialFile$
  PRINT #1, "  Modem Init String: " + Dial$(1)
  PRINT #1, "Modem Hangup String: " + Dial$(2)
  PRINT #1, "  Modem Dial String: " + Dial$(3)
  PRINT #1, "          Dial Time: " + Dial$(4)
  PRINT #1, "-------------------------- Phone Numbers"
  PRINT #1, Dial$(5) + ":" + Dial$(10)
  PRINT #1, Dial$(6) + ":" + Dial$(11)
  PRINT #1, Dial$(7) + ":" + Dial$(12)
  PRINT #1, Dial$(8) + ":" + Dial$(13)
  PRINT #1, Dial$(9) + ":" + Dial$(14)
  CLOSE
  SCREEN 0
  WIDTH 80, 25
  COLOR OldFg%, OldBg%
  END
MoveUp:
  LOCATE Row%, Col%
  PutText "█", 2, 1
  Row% = Row% - 1
  IF Row% = 8 THEN
    Row% = 19
    Col% = 41
  END IF
  IF Row% = 14 THEN
    IF Col% = 41 THEN
      Row% = 19
      Col% = 18
    ELSE
      Row% = 12
      Col% = 31
    END IF
  END IF
  RETURN
MoveDown:
  LOCATE Row%, Col%
  PutText "█", 2, 1
  Row% = Row% + 1
  IF Row% = 13 THEN
    Row% = 15
    Col% = 18
  END IF
  IF Row% = 20 THEN
    IF Col% = 18 THEN
      Row% = 15
      Col% = 41
    ELSE
      Row% = 9
      Col% = 31
    END IF
  END IF
  RETURN

' Edit a field in the graphics window.
FUNCTION GetText$ (Size%, Row%, Col%, Ink%, X%, Y%)
  CONST EnterKey = 13
  CONST BackSpace = 8
  LOCATE Row%, Col%
  COLOR Ink%
  DO
    DO
      KeyIn$ = INKEY$
    LOOP WHILE KeyIn$ = ""
    IF LEN(KeyIn$) = 2 THEN
      Extended% = 1
      Code% = ASC(RIGHT$(KeyIn$, 1))
    ELSE
      Extended% = 0
      Code% = ASC(KeyIn$)
    END IF
    IF Extended% = 0 AND Code% = EnterKey THEN
      GetText$ = Answer$
      EXIT FUNCTION
    ELSEIF Extended% = 0 AND Code% = _
        BackSpace AND Used% > 0 AND CurPos% > 0 THEN
      TextLeft$ = LEFT$(Answer$, CurPos% - 1)
      RightPart$ = RIGHT$(Answer$, Used% - CurPos%)
      Answer$ = TextLeft$ + RightPart$
      CurPos% = CurPos% - 1
      Used% = Used% - 1
      LOCATE Row%, Col%, 1
      LINE (X%, Y%)-(X% + 60, Y% + BackSpace), BackSpace, BF
      PRINT Answer$ + SPACE$(1);
      LOCATE Row%, CurPos% + Col%
    ELSEIF Extended% = 0 AND Code% > 31 AND Code% < 127 AND Size% > Used% THEN
      TextLeft$ = LEFT$(Answer$, CurPos%)
      RightPart$ = RIGHT$(Answer$, Used% - CurPos%)
      Answer$ = TextLeft$ + CHR$(Code%) + RightPart$
      Used% = Used% + 1
      CurPos% = CurPos% + 1
      LOCATE Row%, Col%, 1
      LINE (X%, Y%)-(X% + 60, Y% + BackSpace), BackSpace, BF
      PRINT Answer$;
      LOCATE Row%, Used% + Col%
    ELSE
      BEEP
    END IF
  LOOP
END FUNCTION

' Read the next line from a binary file.
FUNCTION DialLine$ (FileSpec$, Done%) STATIC
  IF NOT Active% THEN
    Active% = -1
    Done% = 0
    Eol% = 0
    Cr$ = CHR$(13)
    F% = FREEFILE
    OPEN FileSpec$ FOR BINARY AS #F%
    Remaining& = LOF(F%)
    BlockSize% = 4096
    InputBlock$ = SPACE$(BlockSize%)
  END IF
  DO WHILE Remaining&
    IF Eol% = 0 THEN
      IF BlockSize% > Remaining& THEN
        BlockSize% = Remaining&
        IF BlockSize% < 1 THEN EXIT DO
        InputBlock$ = SPACE$(BlockSize%)
      END IF
      GET #F%,, InputBlock$
      StartPos% = 1
    END IF
    DO
      Eol% = INSTR(StartPos%, InputBlock$, Cr$)
      IF Eol% THEN
        LastCr% = Eol%
        DialLine$ = MID$(InputBlock$, StartPos%, Eol% - StartPos%)
        StartPos% = Eol% + 2
        EXIT FUNCTION
      ELSE
        IF SEEK(F%) >= LOF(F%) THEN
          Tail$ = MID$(InputBlock$, LastCr% + 2)
          IF RIGHT$(Tail$, 1) = CHR$(26) THEN
            Tail$ = LEFT$(Tail$, LEN(Tail$) - 1)
          END IF
          DialLine$ = Tail$
          Remaining& = BlockSize%
          EXIT DO
        END IF
        Overlap% = BlockSize% - LastCr% - 1
        Remaining& = Overlap% + Remaining&
        SEEK #F%, SEEK(F%) - Overlap%
      END IF
    LOOP WHILE Eol%
    Remaining& = -(BlockSize% - Remaining&)
  LOOP
  Done% = 1
  Active% = 0
  CLOSE #F%
END FUNCTION

' Leave a hook for the keyboard loop.
SUB Idle (K%)
END SUB

' Center a heading on an 80 column screen.
SUB Center (Text$, Fg%, Bg%, Row%)
  Col% = 40 - LEN(Text$) \ 2
  Fg% = Fg% + 128 XOR Bg%
  COLOR Fg%
  LOCATE Row%, Col%
  PRINT Text$
END SUB

' Put up the opening panel.
SUB Welcome
  SCREEN 9, , 0, 1
  WIDTH 80, 25
  CLS
  PAINT (317, 175), Texture$, 8
  BoxX% = 132
  BoxY% = 100
  DialPanel BoxX%, BoxY%, 359, 124, 15, 8, 7
  SCREEN 9, , 0, 0
  Center "WELCOME TO TWTERM'S SET-UP PROGRAM", 4, 7, 9
  Ink% = 135
  COLOR Ink%
  LOCATE 11, 18
  PRINT "  Use this utility to configure your game"
  LOCATE 12, 19
  PRINT "to work with TWTERM. Also use this utility"
  LOCATE 13, 19
  PRINT "whenever you wish to modify your dial list"
  Center "Press any key to continue..", 4, 7, 15
  ContinueKeyCode% = ReadKey%(0, 0)
END SUB

' Get the modem and universe options.
SUB Settings
  CONST SettingsPictureStartX = 75
  WIDTH 80, 43
  COLOR 7, 0
  CLS
  SCREEN 9, , 0, 1
  ShowPic "TWscrn3", SettingsPictureStartX, 3
  LINE (74, 2)-(563, 177), 15, B
  PAINT (1, 1), 8, 15
  LINE (74, 2)-(563, 177), 8, B
  LINE (80, 177)-(565, 180), 0, BF
  LINE (563, 7)-(565, 180), 0, BF
  SCREEN 9, , 0, 0
  Center "MODEM SETTINGS", 11, 8, 25
  Center "Tell me a little bit about your modem. Is it:", 15, 8, 27
  MenuColor% = 135
  COLOR MenuColor%
  Column% = 30
  LOCATE 29, Column%
  PRINT "a 2400"
  LOCATE 31, Column%
  PRINT "a 9600"
  Column% = 48
  LOCATE 29, Column%
  PRINT "a 14.4"
  LOCATE 31, Column%
  PRINT "a 28.8"
  MenuColor% = 134
  COLOR MenuColor%
  Row% = 29
  Column% = 30
  FOR Choice% = 1 TO 4
    LOCATE Row%, Column% - 5
    PRINT STR$(Choice%) + ">"
    Row% = Row% + 2
    IF Choice% = 2 THEN
      Row% = 29
      Column% = 48
    END IF
  NEXT Choice%
  DO
    K% = ReadKey%(0, 0)
  LOOP UNTIL K% > 48 AND K% < 53
  SELECT CASE K%
  CASE 49
    Rate% = 0
    Baud& = 2400&
  CASE 50
    Rate% = 2
    Baud& = 9600&
  CASE 51, 52
    Rate% = 2
    Baud& = 19200&
  END SELECT
  SELECT CASE Rate%
  CASE 0
    Text$ = "NONE"
  CASE 1
    Text$ = "XON/XOFF"
  CASE 2
    Text$ = "CTS/RTS"
  CASE 3
    Text$ = "ALL"
  END SELECT
  PrintX% = FPRINT%(0, Text$, 258, 61, 9, 7, 8)
  PrintX% = FPRINT%(0, STR$(Baud&), 258, 91, 9, 7, 8)
  LINE (130, 205)-(500, 280), 8, BF
  Center "What Port is it connected to", 15, 8, 27
  MenuColor% = 135
  COLOR MenuColor%
  Column% = 31
  LOCATE 29, Column%
  PRINT "COM1"
  LOCATE 31, Column%
  PRINT "COM2"
  Column% = 49
  LOCATE 29, Column%
  PRINT "COM3"
  LOCATE 31, Column%
  PRINT "COM4"
  MenuColor% = 134
  COLOR MenuColor%
  Row% = 29
  Column% = 31
  FOR Choice% = 1 TO 4
    LOCATE Row%, Column% - 5
    PRINT STR$(Choice%) + ">"
    Row% = Row% + 2
    IF Choice% = 2 THEN
      Row% = 29
      Column% = 49
    END IF
  NEXT Choice%
  DO
    K% = ReadKey%(0, 0)
  LOOP UNTIL K% > 48 AND K% < 53
  ComPort% = K% - 48
  SELECT CASE ComPort%
  CASE 1
    IRQ% = 4
  CASE 2
    IRQ% = 3
  CASE ELSE
    IRQ% = 5
  END SELECT
  PrintX% = FPRINT%(0, STR$(ComPort%), 258, 45, 9, 7, 8)
  LINE (130, 205)-(500, 280), 8, BF
  MenuColor% = 135
  COLOR MenuColor%
  Column% = 26
  LOCATE 27, Column%
  PRINT "By default, COM" + LTRIM$(STR$(ComPort%)) + " uses IRQ" + STR$(IRQ%)
  LOCATE 28, Column% + 3
  PRINT "Shall we use this IRQ?"
  MenuColor% = 135
  COLOR MenuColor%
  Column% = 36
  LOCATE 30, Column% + 5
  PRINT "Yes"
  LOCATE 32, Column% + 5
  PRINT "No"
  MenuColor% = 134
  COLOR MenuColor%
  LOCATE 30, Column%
  PRINT "1>"
  LOCATE 32, Column%
  PRINT "2>"
  DO
    K% = ReadKey%(0, 0)
  LOOP UNTIL K% > 48 AND K% < 51
  IF K% = 50 THEN
    LINE (130, 200)-(500, 260), 8, BF
    AskValue "Enter the IRQ you wish to use: ", Irq$, 2, 15, 11, 8, 27, 223
    IRQ% = VAL(Irq$)
  END IF
  PrintX% = FPRINT%(0, STR$(IRQ%), 258, 75, 9, 7, 8)
  LINE (130, 190)-(500, 280), 8, BF
  Center "GAME SETTINGS", 11, 8, 25
  Center "Tell me a little bit about your game. Is it:", 15, 8, 27
  Center _
 "(Choose Martech for the Door version or HVS for MBBS/World Group systems)", _
      7, 8, 28
  MenuColor% = 135
  COLOR MenuColor%
  Column% = 35
  LOCATE 30, Column%
  PRINT "Beta 3 or later, by Martech"
  LOCATE 32, Column%
  PRINT "v. 2.01ß by HVS"
  LOCATE 33, Column%
  PRINT "v. 2.00P by HVS"
  LOCATE 34, Column%
  PRINT "v. 2.00O by HVS"
  LOCATE 35, Column%
  PRINT "v. 2.00N by HVS"
  LOCATE 36, Column%
  PRINT "v. 2.00M by HVS"
  LOCATE 37, Column%
  PRINT "v. 2.00L by HVS"
  Column% = 31
  MenuColor% = 134
  COLOR MenuColor%
  LOCATE 30, Column%
  PRINT "0>"
  LOCATE 32, Column%
  PRINT "1>"
  LOCATE 33, Column%
  PRINT "2>"
  LOCATE 34, Column%
  PRINT "3>"
  LOCATE 35, Column%
  PRINT "4>"
  LOCATE 36, Column%
  PRINT "5>"
  LOCATE 37, Column%
  PRINT "6>"
  DO
    K% = ReadKey%(0, 0)
  LOOP UNTIL K% > 47 AND K% < 54
  Flow% = K% - 48
  SELECT CASE Flow%
  CASE 0
    Text$ = "DOOR"
  CASE 1
    Text$ = "2.01ß"
  CASE 2
    Text$ = "2.00P"
  CASE 3
    Text$ = "2.00O"
  CASE 4
    Text$ = "2.00N"
  CASE 5
    Text$ = "2.00M"
  CASE 6
    Text$ = "2.00L"
  END SELECT
  PrintX% = FPRINT%(0, Text$, 264, 136, 9, 7, 8)
  LINE (20, 200)-(620, 320), 8, BF
  Center "How many sectors are in your universe?", 14, 8, 27
  AskValue "  ", Text$, 4, 14, 8, 15, 29, 223
  Sectors% = VAL(Text$)
  PrintX% = FPRINT%(0, STR$(Sectors%), 488, 16, 9, 7, 8)
  LINE (20, 200)-(620, 320), 8, BF
  Center "This switch is used  in determining  whether Fed Beacons", 11, 8, 32
  Center "should be treated as deployed  fighters when calculating", 11, 8, 33
  Center "Transwarp Paths. If you have the ability and want to use", 11, 8, 34
  Center "Fedspace in your calculations, enter Y, else enter N.   ", 11, 8, 35
  Center "N is the default should you enter any other value.", 11, 8, 36
  AskValue "Have you been Commissioned by the Feds? ", Text$, 1, 14, 15, 8, _
      28, 223
  IF UCASE$(Text$) = "Y" THEN
    Fed% = 1
    Text$ = "YES"
  ELSE
    Fed% = 0
    Text$ = "NO"
  END IF
  PrintX% = FPRINT%(0, Text$, 264, 106, 9, 7, 8)
  LINE (30, 185)-(600, 290), 8, BF
  Center "TWTERM SETTINGS", 11, 8, 25
  Center "This is how you want TWTERM to perform.", 15, 8, 27
  Center "The MEMORY setting is used to tell TWTERM what memory to", 15, 8, 29
  Center "use for playing of the sounds. ", 15, 8, 30
  Index% = 1
  DO WHILE UCASE$(LEFT$(ENVIRON$(Index%), 8)) <> "BLASTER="
    Index% = Index% + 1
    IF ENVIRON$(Index%) = "" THEN EXIT DO
  LOOP
  EnvSB$ = UCASE$(ENVIRON$(Index%))
  IF EnvSB$ = "" THEN
    Board% = 0
  ELSE
    TypeNo% = VAL(MID$(EnvSB$, INSTR(8, EnvSB$, "T") + 1, 1))
    IF TypeNo% = 4 THEN
      Board% = 5
    ELSE
      Board% = 4
    END IF
  END IF
  SELECT CASE Board%
  CASE 0
    Text$ = "PC SPKR"
  CASE 4
    Text$ = " SB    "
  CASE 5
    Text$ = "SB PRO "
  END SELECT
  PrintX% = FPRINT%(0, Text$, 488, 60, 9, 7, 8)
  IF Board% = 0 THEN
    Center _
    "Since only a PC-Speaker was found, we'll set memory for Conventional.", _
      11, 8, 32
    Xms% = 0
    Text$ = "CONV"
    Center "Press any key to continue..", 14, 8, 34
    SLEEP 0
  ELSE
    Center "A digitized sound card has been detected..", 11, 8, 32
    AskValue "Shall we use XMS for sound files? ", Text$, 1, 14, 15, 8, 34, 264
    IF UCASE$(Text$) = "N" THEN
      Xms% = 0
      Text$ = "CONV"
    ELSE
      Xms% = 1
      Text$ = "XMS"
    END IF
  END IF
  PrintX% = FPRINT%(0, Text$, 264, 121, 9, 7, 8)
  SoundOn% = 1
  PrintX% = FPRINT%(0, "ON", 496, 76, 9, 7, 8)
  LINE (30, 205)-(600, 290), 8, BF
  Center " AUTO UPDATE:   Allows automatic gathering of current stats", 11, _
      8, 31
  Center "on your game ( except CIM files ) when you first log in to ", 11, _
      8, 32
  Center "your game. Auto Update will open a LOG file and capture all", 11, _
      8, 33
  Center "game stats,  close LOG file,  scan LOG for data,  then save", 11, _
      8, 34
  Center "all found data into the .DAT file.   Uses the TWSTATS macro", 11, _
      8, 35
  Center "for displaying of data.                                    ", 11, _
      8, 36
  AskValue "Shall we turn AUTO UPDATE on? ", Text$, 1, 14, 15, 8, 29, 223
  IF UCASE$(Text$) = "Y" THEN
    Update% = 1
    Text$ = "YES"
  ELSE
    Update% = 0
    Text$ = "NO"
  END IF
  PrintX% = FPRINT%(0, Text$, 496, 136, 9, 7, 8)
  LINE (30, 205)-(600, 290), 8, BF
  Center "We'll use default settings for the rest now. Later, if you", 15, 8, _
      27
  Center "want to change them you may do so by hitting F8 in TWTERM.", 15, 8, _
      28
  Center "PORT ALERTS - Alerts you to the port class's you want to find.", _
      11, 8, 30
  Center "RADAR GRAPHICS - Displays flashing lights on console.         ", _
      11, 8, 31
  Center "SPACE GRAPHICS - Displays Stars, Explosions, Alerts, etc.     ", _
      11, 8, 32
  Center "(Radar/Space graphics can be turned off to speed up TWTERM)", 7, 8, _
      33
  Center "SCROLLBACK - Set how many lines to keep in scrollback buffer. ", _
      11, 8, 34
  Center _
    "(smaller scrollback = more memory/string space for TWTERM's features)", _
      7, 8, 35
  Center "Press any key to continue..", 14, 8, 41
  Port1$ = "Class 0"
  Port2$ = "Class 9"
  Lpt$ = "LPT1"
  LinesBack% = SCROLLBACK
  Effects% = 1
  PrintX% = FPRINT%(0, Port1$, 488, 31, 9, 7, 8)
  PrintX% = FPRINT%(0, Port2$, 488, 46, 9, 7, 8)
  PrintX% = FPRINT%(0, "ON", 496, 91, 9, 7, 8)
  PrintX% = FPRINT%(0, "ON", 496, 106, 9, 7, 8)
  PrintX% = FPRINT%(0, STR$(LinesBack%), 488, 121, 9, 7, 8)
  PrintX% = FPRINT%(0, Lpt$, 264, 151, 9, 7, 8)
  SLEEP 0
  ShipSetup
  Center "SHIP SETTINGS", 11, 8, 29
  Center "Tell me a little bit about your ship..", 15, 8, 31
  Center "Does your ship have a Planet Scanner?  Y/N", 14, 8, 33
  Center "  This switch is used by any macros that deal with landing", 11, 8, _
      36
  Center "on a planet.   Tells TWTERM what type of prompt to expect.", 11, 8, _
      37
  Center "So if a macro hangs when landing, toggling this will help.", 11, 8, _
      38
  DO
    PrintX% = ReadKey%(1, 0)
  LOOP UNTIL PrintX% = 89 OR PrintX% = 78
  IF PrintX% = 89 THEN
    Opt$(22) = "YES"
  ELSE
    Opt$(22) = "NO"
  END IF
  PrintX% = FPRINT%(0, Opt$(22), 342, 183, 9, 7, 8)
  LINE (15, 250)-(615, 310), 8, BF
  Center "Does your ship have a Transwarp Drive?  Y/N", 14, 8, 33
  Center "  This switch is used by any macros that deal with moving.", 11, 8, _
      36
  Center "Tells macros whether to expect the transwarp prompt or not.", 11, _
      8, 37
  DO
    PrintX% = ReadKey%(1, 0)
  LOOP UNTIL PrintX% = 89 OR PrintX% = 78
  IF PrintX% = 89 THEN
    Opt$(21) = "YES"
  ELSE
    Opt$(21) = "NO "
  END IF
  PrintX% = FPRINT%(0, Opt$(21), 180, 183, 9, 7, 8)
  LINE (15, 250)-(615, 310), 8, BF
  Center "As for SHIP PASSWORD, I recommend you use none. However, if you", _
      11, 8, 33
  Center "are using passwords,  go to F2 in TWTERM to set your password.", _
      11, 8, 34
  Center "Macros that transport you will need it.", 11, 8, 35
  Center "Press any key to continue..", 14, 8, 39
  SLEEP 0
END SUB

' Edit the modem commands and phone numbers.
SUB DialSetup
  WIDTH 80, 25
  SCREEN 9, , 0, 1
  PAINT (251, 101), Tile$, 8
  DialPanel 85, 41, 460, 266, 15, 8, 7
  Box 231, 108, 273, 60, 8, 15, 1, 0
  Box 131, 194, 122, 75, 8, 15, 1, 0
  Box 308, 194, 198, 75, 8, 15, 1, 0
  SCREEN 9, , 0, 0
  PCOPY 0, 1
  Center "DIAL  SETTINGS", 4, 7, 5
  Center "Here is where you configure your", 6, 7, 6
  Center "modem commands and phone numbers.", 6, 7, 7
  C% = 135
  COLOR C%
  X% = 15
  LOCATE 9, X%
  PRINT "  Init String:"
  LOCATE 10, X%
  PRINT "Hangup String:"
  LOCATE 11, X%
  PRINT "  Dial String:"
  LOCATE 12, X%
  PRINT "    Dial Time:"
  LOCATE 14, 21
  PRINT "BBS Name"
  LOCATE 14, 46
  PRINT "Phone Number"
  Center "Hit <ESC> to Exit", 4, 7, 21
  C% = 143
  COLOR C%
  I% = 1
  FOR X% = 9 TO 12
    LOCATE X%, 31
    PRINT Dial$(I%)
    I% = I% + 1
  NEXT X%
  FOR X% = 5 TO 9
    LOCATE X% + 10, 18
    PRINT Dial$(X%)
    LOCATE X% + 10, 41
    PRINT Dial$(X% + 5)
  NEXT X%
END SUB

' Load a picture at the given screen position.
SUB ShowPic (Picture$, X%, Y%)
  Picture$ = "TWTFILES\" + Picture$ + ".GFX"
  REDIM Pic%(1 TO 32767)
  DEF SEG = VARSEG(Pic%(1))
  BLOAD Picture$, VARPTR(Pic%(1))
  DEF SEG
  PUT (X%, Y%), Pic%, PSET
  REDIM Pic%(1)
END SUB

' Handle insert, delete and cursor keys in a dial field.
SUB EditField (Row%, Col%, Ch$, Text$, Lo%, Hi%)
  Edge% = Hi% * 8
  DO
    KeyIn$ = Ch$
    IF CHR$(8) = KeyIn$ THEN
      Y% = Row% * 14 - 14
      LINE (Lo% * 8 - 8, Y%)-(Edge%, Y% + 13), 1, BF
      IF Lo% = Col% THEN
        BEEP
        Col% = Col% + 1
      ELSE
        Text$ = LEFT$(Text$, Col% - Lo% - 1) + MID$(Text$, Col% - Lo% + 1)
      END IF
      Col% = Col% - 1
      LOCATE Row%, Lo%
      PutText Text$, 14, 1
      LOCATE Row%, Col%
      PutText "█", 2, 1
    ELSEIF CHR$(0) + "M" = KeyIn$ THEN
      LOCATE Row%, Col%
      PutText "█", 2, 1
      Col% = Col% + 1
      IF Hi% < Col% THEN
        Col% = Hi%
        BEEP
      END IF
      LOCATE Row%, Col%
      PutText "█", 2, 1
    ELSEIF CHR$(0) + "K" = KeyIn$ THEN
      LOCATE Row%, Col%
      PutText "█", 2, 1
      Col% = Col% - 1
      IF Lo% > Col% THEN
        Col% = Lo%
        BEEP
      END IF
      LOCATE Row%, Col%
      PutText "█", 2, 1
    ELSEIF CHR$(0) + "G" = KeyIn$ THEN
      LOCATE Row%, Col%
      PutText "█", 2, 1
      Col% = Col% - LEN(Text$) + 1
      IF Lo% > Col% THEN
        Col% = Lo%
        BEEP
      END IF
      IF Col% > Hi% THEN
        Col% = Hi%
        BEEP
      END IF
      LOCATE Row%, Col%
      PutText "█", 2, 1
    ELSEIF CHR$(0) + "O" = KeyIn$ THEN
      LOCATE Row%, Col%
      PutText "█", 2, 1
      Col% = LEN(Text$) + Col% - 1
      IF Hi% < Col% THEN
        Col% = Hi%
        BEEP
      END IF
      IF Col% < Lo% THEN
        Col% = Lo%
        BEEP
      END IF
      LOCATE Row%, Col%
      PutText "█", 2, 1
    ELSE
      IF CHR$(31) < Ch$ AND CHR$(123) > Ch$ THEN
        IF LEN(Text$) + Lo% > Hi% THEN
          BEEP
        ELSE
          Y% = Row% * 14 - 14
          LINE (Lo% * 8 - 8, Y%)-(Edge%, Y% + 13), 1, BF
          Gap% = (Lo% + LEN(Text$)) - Col%
          IF Gap% < 1 THEN
            TailX$ = ""
          ELSE
            TailX$ = RIGHT$(Text$, Gap%)
          END IF
          Text$ = LEFT$(Text$, Col% - Lo%) + Ch$ + TailX$
          LOCATE Row%, Lo%
          PutText Text$, 14, 1
          Col% = Col% + 1
          IF Hi% < Col% THEN
            Col% = Hi%
            BEEP
          END IF
          LOCATE Row%, Col%
          PutText "█", 2, 1
        END IF
      END IF
      IF CHR$(0) + "S" = Ch$ THEN
        Y% = Row% * 14 - 14
        LINE (Lo% * 8 - 8, Y%)-(Edge%, Y% + 13), 1, BF
        Text$ = LEFT$(Text$, Col% - Lo%) + MID$(Text$, Col% - Lo% + 2)
        LOCATE Row%, Lo%
        PutText Text$, 14, 1
        LOCATE Row%, Col%
        PutText "█", 2, 1
      END IF
    END IF
    IF CHR$(0) + "H" = Ch$ OR CHR$(0) + "P" = Ch$ THEN EXIT DO
    Ch$ = INKEY$
  LOOP WHILE CHR$(27) <> Ch$
  LOCATE Row%, Col%
  PutText "█", 2, 1
END SUB

' Read the modem strings before the phone list.
SUB ReadDial (Path$)
  FOR I% = 1 TO 4
    Entry$ = DialLine$(Path$, Done%)
    SELECT CASE I%
    CASE 1
      Dial$(1) = MID$(Entry$, 22)
    CASE 2
      Dial$(2) = MID$(Entry$, 22)
    CASE 3
      Dial$(3) = MID$(Entry$, 22)
    CASE 4
      Dial$(4) = MID$(Entry$, 22)
    END SELECT
  NEXT I%
  Entry$ = DialLine$(Path$, Done%)
  FOR I% = 5 TO 9
    Entry$ = DialLine$(Path$, Done%)
    Colon% = INSTR(Entry$, ":")
    Dial$(I%) = LEFT$(Entry$, Colon% - 1)
    Dial$(I% + 5) = MID$(Entry$, Colon% + 1)
    IF Done% THEN
      I% = 9
    END IF
  NEXT I%
END SUB

' Make the fill pattern for the heading.
FUNCTION Tile$
  Fill$ = CHR$(255) + CHR$(255) + CHR$(255) + CHR$(0)
  Fill$ = Fill$ + CHR$(255) + CHR$(255) + CHR$(255) + CHR$(124)
  Fill$ = Fill$ + CHR$(251) + CHR$(251) + CHR$(251) + CHR$(68)
  Fill$ = Fill$ + CHR$(251) + CHR$(251) + CHR$(251) + CHR$(68)
  Fill$ = Fill$ + CHR$(251) + CHR$(251) + CHR$(251) + CHR$(68)
  Fill$ = Fill$ + CHR$(251) + CHR$(251) + CHR$(251) + CHR$(68)
  Fill$ = Fill$ + CHR$(195) + CHR$(195) + CHR$(195) + CHR$(124)
  Fill$ = Fill$ + CHR$(255) + CHR$(255) + CHR$(255) + CHR$(0)
  Tile$ = Fill$
END FUNCTION

' Center a prompt with room for the reply.
SUB AskValue (Msg$, Reply$, Size%, Tone%, Fore%, Back%, Row%, Y%)
  Column% = LEN(Msg$) + Size% + 2
  Column% = (80 - Column%) / 2!
  Attr% = Tone% + 128 XOR Back%
  COLOR Attr%
  LOCATE Row%, Column%
  PRINT Msg$
  Xpos% = LEN(Msg$) + Column%
  Reply$ = GetText$(Size%, Row%, Xpos%, Fore% + 128 XOR Back%, Xpos% * 8 - 8, _
      Y%)
END SUB

' Check the display and pick the setup page.
SUB CheckArgs (Fore%, Back%)
  IF NOT ISEGA% THEN
    CLS
    BEEP
    PRINT "Sorry, EGA graphic card required to run SETUP.EXE."
    END
  END IF
  SCREEN 0
  SHELL "CLS"
  DEF SEG = -18432
  Mode% = PEEK(1)
  Fore% = Mode% AND 15
  Back% = Mode% \ 16 AND 7
  DEF SEG
  Game$ = UCASE$(COMMAND$)
  IF Game$ = "" THEN
    CLS
    LOCATE 1, 1
    PRINT "Ooops.. you forgot to specify a GameName."
    PRINT
    PRINT _
        "If you wish to edit your dial settings, type the name of an existing database."
    PRINT _
  "If you wish to create a new game database, type a unique name for it now."
    LOCATE 9, 1
    PRINT _
  "You can bypass this screen by specifying the GameName on the command line"
    PRINT "when invoking SETUP."
    PRINT
    PRINT _
  "EX: SETUP <GameName>  to create a database with the same name as GameName."
    DO
      IF Game$ = "" THEN
        LOCATE 7, 1
        INPUT "> ", Game$
      END IF
    LOOP WHILE Game$ = ""
    IF LEN(Game$) > 8 THEN
      Game$ = LEFT$(Game$, 8)
    END IF
  END IF
END SUB

' Return extended keys as negative scan codes.
FUNCTION ReadKey% (Poll%, Wipe%)
  DO
    KeyIn$ = UCASE$(INKEY$)
  LOOP UNTIL Poll% OR LEN(KeyIn$)
  SELECT CASE LEN(KeyIn$)
  CASE 1
    ReadKey% = ASC(KeyIn$)
  CASE 2
    ReadKey% = -ASC(RIGHT$(KeyIn$, 1))
  END SELECT
  IF Wipe% = 1 THEN
    LINE (4, 336)-(634, 344), 9, BF
  END IF
END FUNCTION

' Write characters with the BIOS colour attribute.
SUB PutText (Txt$, Fg%, Bg%)
  Col% = POS(0) - 1
  Reg.bx = Fg% XOR Bg% XOR 128
  Reg.cx = 1
  FOR I% = 1 TO LEN(Txt$)
    Reg.ax = ASC(MID$(Txt$, I%, 1)) + 2304
    LOCATE , Col% + I%
    INTERRUPTX 16, Reg, Result
  NEXT I%
END SUB

' Write the game configuration.
SUB SaveCfg
  GameFn$ = Game$ + ".cfg"
  Opt$(30) = "5"
  Opt$(31) = "4"
  Opt$(33) = " 92"
  Opt$(32) = "1.2"
  Port$ = "Class 0"
  Port9$ = "Class 9"
  F% = FREEFILE
  OPEN "O", #F%, GameFn$
  PRINT #F%, SoundOn%, Effects%, Board%, Fed%, Dock%
  PRINT #F%, ComPort%, Rate%, IRQ%, Baud&, Update%
  PRINT #F%, Sectors%, Xms%, Flow%, LinesBack%, Aux%
  WRITE #F%, DATE$, Port$, Port9$, Lpt$
  WRITE #F%, FileLog$, DateText$
  WRITE #F%, Opt$(22), Opt$(21), Opt$(20), Opt$(29)
  WRITE #F%, Opt$(30), Opt$(31), Opt$(32), Opt$(33)
END SUB

' Put up the ship control panel.
SUB ShipSetup
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  LINE (0, 0)-(639, 349), 8, BF
  Panel 70, 3, 500, 201, 15, 8, 7
  Box 77, 9, 487, 189, 8, 15, 7, 0
  Box 300, 15, 257, 14, 8, 15, 7, 0
  Px% = FPRINT%(0, "Ship Password:", 310, 19, 6, 7, 8)
  Px% = FPRINT%(0, "P", 350, 19, 0, 7, 8)
  Box 84, 179, 130, 14, 8, 15, 7, 0
  Px% = FPRINT%(0, "Transwarp:", 94, 183, 6, 7, 8)
  Px% = FPRINT%(0, "T", 94, 183, 0, 7, 8)
  Box 220, 179, 150, 14, 8, 15, 7, 0
  Px% = FPRINT%(0, "Planet Scanner:", 230, 183, 6, 7, 7)
  Px% = FPRINT%(0, "S", 278, 183, 0, 7, 7)
  Box 419, 179, 115, 14, 15, 8, 7, 0
  Px% = FPRINT%(0, "Nearby Ships", 431, 183, 6, 7, 8)
  Px% = FPRINT%(0, "N", 430, 183, 0, 7, 8)
  Px% = FPRINT%(0, "#  SECT      SHIP CLASS        FIGHTERS  SHIELDS  DIST", _
      114, 36, 6, 7, 8)
  Box 84, 46, 473, 128, 8, 15, 7, 0
  Box 84, 14, 196, 16, 8, 15, 7, 0
  SmallText 98, 26, "SHIP CONTROL CENTER", 0
  SmallText 97, 25, "SHIP CONTROL CENTER", 14
  LINE (75, 205)-(575, 209), 0, BF
  LINE (570, 7)-(575, 209), 0, BF
  SCREEN 9, , 0, 0
END SUB

' Draw a raised panel and clear the text area.
SUB DialPanel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
  REDIM Pic%(1 TO 4096)
  Top% = Y% / 14! + 2!
  Bottom% = (Y% + H%) / 14!
  Edge% = (X% + W%) / 8! + 1!
  Col% = X% / 8! + 1!
  Attr% = 135
  COLOR Attr%
  LOCATE 1 + Bottom%, 1 + Col%
  PRINT STRING$(Edge% - Col%, CHR$(223))
  FOR Col% = Top% TO Bottom%
    LOCATE Col%, Edge%
    PRINT CHR$(219)
  NEXT Col%
  Panel X%, Y%, W%, H%, Lite%, Dark%, Fill%
  Box X% + 4, Y% + 4, W% - 8, H% - 8, Dark%, Lite%, Fill%, 0
END SUB

' Make the background pattern.
FUNCTION Texture$
  Fill$ = CHR$(224) + CHR$(111) + CHR$(127) + CHR$(239)
  Fill$ = Fill$ + CHR$(112) + CHR$(183) + CHR$(191) + CHR$(247)
  Fill$ = Fill$ + CHR$(56) + CHR$(219) + CHR$(223) + CHR$(251)
  Fill$ = Fill$ + CHR$(56) + CHR$(219) + CHR$(223) + CHR$(251)
  Fill$ = Fill$ + CHR$(112) + CHR$(183) + CHR$(191) + CHR$(247)
  Fill$ = Fill$ + CHR$(224) + CHR$(111) + CHR$(127) + CHR$(239)
  Texture$ = Fill$
END FUNCTION
