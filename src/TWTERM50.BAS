' TWterm 5.5 communications and game display.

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
DECLARE SUB TogglePanel ()
DECLARE SUB GameLine ()
DECLARE SUB PromptMenu ()
DECLARE SUB ControlKey (Ch$, Port%, Flow%)
DECLARE SUB Options (Port%, Flow%)
DECLARE SUB PowerMenu (Port%, Flow%)
DECLARE SUB DialMenu (X%, Y%, Port%, Flow%)
DECLARE SUB FunctionKey (Ch$, Port%, Flow%)
DECLARE SUB Terminal (Text$, Chat%, Msg$, Echo%)
DECLARE SUB StartUp (Fg%, Bg%, Port%, Flow%)
DECLARE SUB OpenGame (Port%, Flow%)
DECLARE SUB Title ()
DECLARE SUB Status (Mode%)
DECLARE SUB Recorder ()
DECLARE SUB SaveGame (NewGame%, Port%, Flow%)
DECLARE SUB DosShell ()
DECLARE SUB ShipMenu (Port%, Flow%)
DECLARE SUB StarField (W%, H%, Top%, Count%)
DECLARE SUB Capture (Mode$, Rows%)
DECLARE SUB LibraryMenu ()
DECLARE SUB Shake (Effects%, Rows%, Ink%, Pic%())
DECLARE SUB Burst (Effects%, Pic%())
DECLARE SUB Flash (Rows%, Effects%)
DECLARE SUB InitSB ()
DECLARE SUB Beam (Effects%, Picture%(), BeamColor%)
DECLARE SUB PlaySnd (SoundFile$)
DECLARE SUB FreeSnd ()
DECLARE SUB Effect (SoundEffectNumber%)
DECLARE FUNCTION ReadLine$ (Spec$, Done%, Active%)
DECLARE SUB DecodePak (Text$)
DECLARE SUB Delay (Ticks%)
DECLARE SUB Picture (Op$, Pic$, X%, Y%, ScreenBuf%())
DECLARE SUB PutChar (Ch$, Buf$, Fg%, Bg%, Mode%, R%, C%)
DECLARE SUB Button (Num%, Hi%, Lo%)
DECLARE SUB Message (Text$, Ink%)
DECLARE SUB Choices (Text$, Normal%, Bg%, Hot%, Keys%)
DECLARE SUB Ask (Prompt$, Reply$, MaxLen%, Ink%, Fore%, Back%, Snd%)
DECLARE SUB QUITMSG ()
DECLARE FUNCTION GetKey% (Poll%, Wipe%)
DECLARE SUB GameMenu (Id%)
DECLARE SUB Offline ()
DECLARE SUB PrintFile (Pic%(), Lpt$)
DECLARE SUB CheckPak (Id%, Mode%)
DECLARE SUB Clock ()
DECLARE SUB Directory ()
DECLARE SUB Dial (Sec%, Expected$)
DECLARE SUB RestoreScreen (Pic%(), Y%)
DECLARE SUB ClearBusts (Game$)
DECLARE SUB Stars ()
DECLARE SUB Scroll (Top%, LeftCol%, Bottom%, RightCol%, Lines%, Fill%)
DECLARE SUB PageKeys (First%, Count%, Last%, Mode%)
DECLARE SUB Utilities (Cmd%, Mode%, Pic%(), Game$)
DECLARE SUB DataMenu (Game$, Pic%(), Menu%, ModeFlag%)
DECLARE SUB SavePort (SectorN%)
DECLARE SUB SaveWarps (Warps$)
DECLARE SUB FileChoice (Cmd%, Game$, Count%, Port%, Flow%, Logging$, Fed%)
DECLARE SUB ViewMap (Pic%(), Game$)
DECLARE SUB ResetData (Game$)
DECLARE FUNCTION Uncharted% ()
DECLARE SUB RecordKey (Msg$, Active%, Ch$)
DECLARE SUB RunMacro (K$, Mac$(), Id%, No%, Text$, M%, D%)
DECLARE SUB FindLine (Text$, Row%, Col%, Whole%, Lines%)
DECLARE SUB LoadMacros (ListText$(), Keys$(), Reload%)
DECLARE SUB MacroMenu (Id%, Rows%, Pic%(), ListText$(), Keys$())
DECLARE SUB BadSize (Game$)
DECLARE SUB CREDITS ()
DECLARE SUB PortKey ()
DECLARE SUB DataPanel (Online%)
DECLARE SUB Library ()
DECLARE SUB OrderForm (Rows%)
DECLARE SUB ShipPanel ()
DECLARE SUB Panel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
DECLARE FUNCTION CurPath$ ()
DECLARE FUNCTION Exists% (Mask$)
DECLARE SUB Box (X%, Y%, W%, H%, Light%, Shadow%, Interior%, Border%)
DECLARE SUB DrawText (StartColumn%, StartRow%, Caption$, Foreground%)
DECLARE FUNCTION SVAL% (Text$)
DECLARE SUB GPOINT (Mode%, Ink%, X%, Y%)
DECLARE FUNCTION FPRINT% (Mode%, Text$, X%, Y%, Fg%, Bg%, Pitch%)
DECLARE FUNCTION ISEGA% ()
DECLARE SUB OpenComm CDECL ALIAS "_open_comm" (BYVAL Port%, IRQ%, _
    BYVAL Wlen%, BYVAL Parity%, BYVAL Baud&, BYVAL HS%, BYVAL FOSSIL%)
DECLARE SUB CloseComm CDECL ALIAS "_close_comm" ()
DECLARE SUB ClearInputBuffer CDECL ALIAS "_clear_input_buffer" ()
DECLARE FUNCTION DataWaiting% CDECL ALIAS "_data_waiting" ()
DECLARE FUNCTION ReadChar% CDECL ALIAS "_readchar" ()
DECLARE SUB CarrierDetect CDECL ALIAS "_carrier_detect_flag" (BYVAL OnOff%)
DECLARE FUNCTION CarrierLost% CDECL ALIAS "_carrier_state" ()
DECLARE SUB Transmit CDECL ALIAS "_transmit_string" (addr$)
CONST FileDir$ = "TWTFILES\"
CONST BadUniv$ = _
    "ERROR! Need to reconfigure universe size (F8). Info Bypassed."
COMMON SHARED SectCutoff%, Percent%, Ansi%, Opt$(), Bust%(), SoundOn%, Board%
COMMON SHARED Xms%, Effects%, Depth%, Rows%, InLine$, Version%
COMMON SHARED Hist() AS STRING * 76, PageBuf() AS STRING * 76, ShortHop%
COMMON SHARED Home%(), SectRec AS STRING * 37, Pak() AS STRING * 25, MenuNo%
COMMON SHARED Fg%, Bg%, Lpt$, Pattern$, SolClass$, DockClass$, Logging$, Game$
COMMON SHARED LfCr$, License%, MacroNo%, Irq%, Baud&, Fed%, Update%, Busy%
COMMON SHARED Today$
DIM SHARED Spare1%, UnusedWord2%, UnusedWord3%, UnusedWord4%, UnusedWord5%
DIM SHARED UnusedWord6%, UnusedWord7%, UnusedWord8%, UnusedWord9%
DIM SHARED UnusedWord10%, SpareWord11%, SpareWord12%, SpareWord13%
DIM SHARED SpareWord14%, SpareWord15%, SpareWord16%, SpareWord17%, SpareWord18%
DIM SHARED SpareWord19%, SpareWord20%
  REDIM SHARED Macros$(1)
  REDIM SHARED HotKeys$(13 TO 25)
  REDIM Opt$(34)
  REDIM Bust%(1)
  REDIM Hist(1) AS STRING * 76
  REDIM PageBuf(1) AS STRING * 76
  ' keep a small picture handy for each kind of report
  REDIM SHARED TraderPic%(256)
  REDIM SHARED PlanetPic%(256)
  REDIM SHARED ShipPic%(256)
  REDIM SHARED PortPic%(256)
  REDIM SHARED MinePic%(256)
  REDIM SHARED Pic%(1 TO 32767)
  REDIM SHARED Icon%(256)
  REDIM Pak(8) AS STRING * 25
  REDIM Home%(1 TO 3)
  LfCr$ = CHR$(10) + CHR$(13)
  ' make the fill pattern for the panel
  Pattern$ = CHR$(191) + CHR$(191) + CHR$(191) + CHR$(72)
  Pattern$ = Pattern$ + CHR$(223) + CHR$(223) + CHR$(223) + CHR$(36)
  Pattern$ = Pattern$ + CHR$(239) + CHR$(239) + CHR$(239) + CHR$(18)
  Pattern$ = Pattern$ + CHR$(253) + CHR$(253) + CHR$(253) + CHR$(18)
  Pattern$ = Pattern$ + CHR$(251) + CHR$(251) + CHR$(251) + CHR$(36)
  Pattern$ = Pattern$ + CHR$(247) + CHR$(247) + CHR$(247) + CHR$(72)
  RANDOMIZE TIMER
  InitSB
  StartUp OldFg%, OldBg%, Port%, Flow%
  IF License% = 0 THEN
    PlaySnd "twtopen"
  ELSE
    PlaySnd "twopen"
  END IF
  LOCATE 1, 1
  IF CarrierLost% <> 1 THEN
    LOCATE 1, 1, 1
    Transmit CHR$(13)
    ' wake up the game if we're already on line
    Px% = FPRINT%(0, "Free Memory: " + STR$(FRE(-1)), 440, 337, 14, 9, 8)
    IF License% <> 3 THEN
      License% = 0
    END IF
  ELSEIF License% = 3 THEN
    F% = FREEFILE
    OPEN "O", #F%, FileDir$ + "twtpower.pak"
    CLOSE #F%
  END IF
  Fg% = 7
  DO
    KeyIn$ = INKEY$
    IF CarrierLost% THEN
      Offline
    ELSEIF Busy% = 0 AND MenuNo% = 1 THEN
      IF License% = 0 OR License% = 3 THEN
        IF DATE$ <> Today$ THEN
          RunMacro "3", Macros$(), License%, MacroNo%, InLine$, MenuNo%, Depth%
        END IF
        IF License% = 3 THEN
          Transmit "ATH0" + CHR$(13)
        END IF
      END IF
      Busy% = 1
      ' catch the stats in the log even if capture is off
      IF Update% = 1 THEN
        FileSpec$ = Game$ + ".LOG"
        SaveLog$ = Logging$
        IF SaveLog$ <> "ON" THEN
          OPEN "a", #6, FileSpec$
          Logging$ = "ON"
          IF Rows% = 24 THEN
            Button 13, 8, 15
          ELSE
            Effect 7
          END IF
        END IF
        ' look for the stats macro on any function key
        FOR F% = 1 TO 12
          IF LEFT$(Macros$(F%), 8) = "TWSTATS." THEN
            KeyIn$ = MID$("üxyz{|}~Çéâ", F%, 1)
            RunMacro KeyIn$, Macros$(), License%, MacroNo%, InLine$, MenuNo%, _
                Depth%
            KeyIn$ = ""
          END IF
        NEXT F%
        Logging$ = SaveLog$
        FileChoice 83, Game$, Cmd%, Port%, Flow%, Logging$, Fed%
        IF Rows% = 24 THEN
          Button 13, 15, 8
        ELSE
          Effect 7
        END IF
      END IF
    END IF
    Clock
    ' leave the modem alone until the caller confirms
    IF CHR$(24) = KeyIn$ THEN
      Effect 6
      LINE (4, 336)-(634, 344), 9, BF
      Px% = FPRINT%(0, "Do you really want to exit TWTERM?  y/N", 164, 337, _
          14, 9, 8)
      Px% = GetKey%(0, 1)
      IF Px% = 89 THEN EXIT DO
    END IF
    ' extended keys come back in pairs
    IF LEN(KeyIn$) = 2 THEN
      FunctionKey KeyIn$, Port%, Flow%
    ELSEIF KeyIn$ <> "" THEN
      ControlKey KeyIn$, Port%, Flow%
    END IF
    ' feed the flight recording through the terminal too
    IF MacroNo% = 1 THEN
      LINE INPUT #7, Text$
      IF EOF(7) THEN
        Recorder
      END IF
      Terminal Text$, Chat%, Msg$, Echo%
    END IF
    ' empty the receive buffer before checking the keys again
    DO WHILE DataWaiting%
      Text$ = CHR$(ReadChar%)
      IF MacroNo% = 2 THEN
        ' write the recording a line at a time
        IF LEFT$(Text$, 1) = CHR$(10) THEN
          IF OutText$ <> "" THEN
            PRINT #7, OutText$
          END IF
          PRINT #7, Text$
          OutText$ = ""
        ELSE
          OutText$ = OutText$ + Text$
        END IF
      END IF
      Terminal Text$, Chat%, Msg$, Echo%
    LOOP
  LOOP
  CloseComm
  ClearBusts Game$
  SaveGame 0, Port%, Flow%
  CLOSE
  ' discard the screen saved for the shell
  FileSpec$ = FileDir$ + "temp.gfx"
  IF Exists%(FileSpec$) THEN
    KILL FileSpec$
  END IF
  IF License% = 0 THEN
    OrderForm Rows%
  END IF
  SCREEN 0
  WIDTH 80, 25
  CREDITS
  COLOR OldFg%, OldBg%
  IF License% = 0 THEN
    Delay 36
  END IF
  LOCATE 24, 1
  END

' Switch between the large terminal and the control panel.
SUB TogglePanel
  Effect 7
  IF Rows% = 24 THEN
    LINE (0, 200)-(639, 330), 0, BF
    Rows% = 40
    StarField 640, 112, 200, 50
  ELSE
    Rows% = 24
    Row% = CSRLIN
    Col% = POS(0)
    ' allow room for the large terminal window
    REDIM Pic%(1 TO 32767)
    IF Row% > 24 THEN
      Bottom% = Row% * 8
      TopY% = Bottom% - 192
    ELSE
      TopY% = 0
      Bottom% = 200
    END IF
    GET (0, TopY%)-(639, Bottom%), Pic%
    PCOPY 0, 1
    SCREEN 9, , 0, 1
    PUT (0, 0), Pic%, PSET
    LINE (0, 193)-(639, 200), 0, BF
    Picture "L", "TWSCRN1", 0, 201, Pic%()
    Status 2
    SCREEN 9, , 0, 0
    IF Row% > Rows% THEN
      Row% = Rows%
      IF Row% < 1 THEN
        Row% = 1
      END IF
    END IF
    LOCATE Row%, Col%
    MenuNo% = 0
  END IF
END SUB

' Look for sector reports and game events in the incoming line.
SUB GameLine STATIC
  ' weed out ordinary lines by the first two letters
  Tag% = INSTR("WaPoPlYoTrMiBlDiAlShFeQuLiPhWhThSe<AExEnGrAsFo-=(C", _
      LEFT$(InLine$, 2))
  IF Tag% = 0 OR InLine$ = "" THEN EXIT SUB
  Lost% = CarrierLost%
  Row% = CSRLIN
  Col% = POS(0)
  Y% = Row% * 8 - 31
  IF Y% < 1 THEN
    Y% = 1
  END IF
  IF LEFT$(InLine$, 9) = "Ports   :" THEN
    Z% = INSTR(12, InLine$, "Class")
    IF Z% <> 0 THEN
      Opt$(19) = MID$(InLine$, Z%, 7)
      IF Opt$(19) = SolClass$ OR Opt$(19) = DockClass$ THEN
        PUT (616, Y%), ShipPic%, PSET
        IF SoundOn% = 1 THEN
          PLAY "L4<<T180MNMNG8MSB8>D8G8MN<"
        END IF
      END IF
      ' the sector heading can be several lines back
      FindLine "Sector  :", Ln%, AtCol%, 0, Depth%
      IF Ln% <> 0 THEN
        Sector$ = MID$(Hist(Ln%), 11)
        Z% = INSTR(Sector$, " ")
        Sector$ = LEFT$(Sector$, Z% - 1)
        Z% = SVAL%(Sector$)
        IF SectCutoff% < Z% THEN
          Message BadUniv$, 1
          EXIT SUB
        ELSE
          SavePort Z%
        END IF
        ' warn before trying the same port again
        IF 1 = Bust%(Z%) THEN
          LINE (325, Row% * 8 - 25)-(408, Row% * 8 - 17), 14, BF
          Ink% = 143
          COLOR Ink%
          LOCATE Row% - 2, 42
          PRINT "<<BUSTED>>"
          LOCATE 1 + Row%, 1
        END IF
      END IF
    END IF
  ELSEIF LEFT$(InLine$, 8) = "Warps to" THEN
    FindLine "Sector  :", Ln%, AtCol%, 0, Depth%
    IF Ln% <> 0 THEN
      Sector$ = MID$(Hist(Ln%), 11)
      Z% = INSTR(Sector$, " ")
      Sector$ = LEFT$(Sector$, Z% - 1)
      Z% = SVAL%(Sector$)
      IF SectCutoff% < Z% THEN
        Message BadUniv$, 1
        EXIT SUB
      ELSE
        ' keep sector numbers four places wide
        DO WHILE LEN(Sector$) < 4
          Sector$ = " " + Sector$
        LOOP
        IF Opt$(18) <> Sector$ THEN
          Opt$(15) = Opt$(18) + " > " + Sector$
          Opt$(18) = Sector$
        END IF
        IF Rows% = 24 THEN
          DO WHILE LEN(Opt$(15)) <> 11
            Opt$(15) = "░" + Opt$(15)
          LOOP
          Px% = FPRINT%(0, Opt$(15), 183, 272, 14, 3, 8)
        END IF
        IF Uncharted% THEN
          Warps$ = ""
          Opt$(11) = ""
          Opt$(10) = MID$(InLine$, 22) + CHR$(45)
          FOR I% = 1 TO LEN(Opt$(10))
            IF ASC(MID$(Opt$(10), I%, 1)) > 47 AND ASC(MID$(Opt$(10), I%, _
                1)) < 58 THEN
              Opt$(11) = Opt$(11) + MID$(Opt$(10), I%, 1)
            ELSEIF ASC(MID$(Opt$(10), I%, 1)) = 45 THEN
              DO WHILE LEN(Opt$(11)) <> 5
                Opt$(11) = " " + Opt$(11)
              LOOP
              Warps$ = Warps$ + Opt$(11)
              Opt$(11) = ""
            END IF
          NEXT I%
          SaveWarps Warps$
        END IF
      END IF
    END IF
  ELSEIF LEFT$(InLine$, 7) = "Traders" OR LEFT$(InLine$, 7) = _
      "Ferreng" OR LEFT$(InLine$, 7) = "Aliens " THEN
    IF MenuNo% = 1 THEN
      PUT (570, Y%), MinePic%, PSET
      IF SoundOn% = 1 THEN
        PLAY ">>"
        PLAY "O0MST180G8P8.MNA16P32MSB-8.P32G"
      END IF
    END IF
  ELSEIF LEFT$(InLine$, 5) = "Mines" AND RIGHT$(InLine$, 12) = _
      "(NOT yours!)" THEN
    PUT (547, Y%), TraderPic%
    Effect 1
  ELSEIF LEFT$(InLine$, 7) = "Planets" THEN
    IF SoundOn% = 1 THEN
      SOUND 6000, 4!
      SOUND 5000, 2!
    END IF
    PUT (593, Y%), PlanetPic%, PSET
    IF SoundOn% = 1 THEN
      SOUND 6000, 4!
      SOUND 5000, 2!
    END IF
  ELSEIF LEFT$(InLine$, 7) = "Ships  " THEN
    PUT (514, Y%), PortPic%
    IF SoundOn% = 1 THEN
      FOR F% = 500 TO 2000 STEP 250
        SOUND F%, 1!
      NEXT F%
    END IF
  ELSEIF LEFT$(InLine$, 12) = "Blasting off" AND SoundOn% = 1 THEN
    Effect 2
  ELSEIF LEFT$(InLine$, 13) = "-=-=-=- Trans" THEN
    PlaySnd "twtwarp"
  ELSEIF LEFT$(InLine$, 13) = "Security code" THEN
    Effect 9
  ELSEIF LEFT$(InLine$, 8) = "You lost" OR LEFT$(InLine$, 8) = "You laun" THEN
    PlaySnd "twtphsr1"
    Beam Effects%, Pic%(), 4
    IF Board% = 0 THEN
      Effect 3
    END IF
    Flash Rows%, Effects%
  ELSEIF LEFT$(InLine$, 9) = "Expansion" THEN
    PlaySnd "TWTgenis"
    Beam Effects%, Pic%(), 14
    IF Board% = 0 THEN
      Effect 4
    END IF
    Flash Rows%, Effects%
  ELSEIF LEFT$(InLine$, 8) = "Quasar B" OR LEFT$(InLine$, 16) = _
      "Photon Missile l" THEN
    PlaySnd "twttorp1"
    Flash Rows%, Effects%
    IF Board% = 0 THEN
      Effect 5
    END IF
  ELSEIF LEFT$(InLine$, 8) = "As you g" THEN
    IF Version% > 0 THEN
      IF Board% = 0 THEN
        Effect 5
      END IF
      Shake Effects%, Rows%, 11, Pic%()
    ELSE
      PlaySnd "twttorp1"
      Beam Effects%, Pic%(), 11
      IF Lost% <> 1 THEN
        Transmit CHR$(13)
      END IF
    END IF
  ELSEIF LEFT$(InLine$, 4) = "For " THEN
    IF MID$(InLine$, 5, 4) = "blow" THEN
      IF Version% > 0 THEN
        PlaySnd "twttorp1"
        Beam Effects%, Pic%(), 11
        IF Lost% <> 1 THEN
          Transmit CHR$(13)
        END IF
      ELSE
        IF Board% = 0 THEN
          Effect 5
        END IF
        Shake Effects%, Rows%, 11, Pic%()
      END IF
    ELSEIF MID$(InLine$, 5, 4) = "robb" OR MID$(InLine$, 5, 4) = "stea" THEN
      Opt$(29) = Opt$(18)
      IF Rows% = 24 THEN
        LINE (580, 306)-(614, 314), 3, BF
        Px% = FPRINT%(0, Opt$(29), 581, 307, 14, 3, 8)
      END IF
    END IF
  ELSEIF LEFT$(InLine$, 18) = "Disruptor launched" THEN
    PlaySnd "twttorp1"
    Beam Effects%, Pic%(), 4
    IF Board% = 0 THEN
      Effect 5
    END IF
    Burst Effects%, Pic%()
  ELSEIF LEFT$(InLine$, 8) = "<Attack>" OR LEFT$(InLine$, 8) = "The battl" THEN
    PlaySnd "twtbatl"
  ELSEIF LEFT$(InLine$, 11) = "Greetings H" THEN
    IF License% = 1 THEN
      PlaySnd "TWTHUMN"
    END IF
  ELSEIF LEFT$(InLine$, 10) = "The port G" THEN
    Z% = SVAL%(Opt$(18))
    IF Z% > 0 THEN
      Bust%(Z%) = 1
    END IF
    Opt$(29) = Opt$(18)
    IF Rows% = 24 THEN
      LINE (580, 306)-(614, 314), 3, BF
      Px% = FPRINT%(0, Opt$(29), 581, 307, 14, 3, 8)
    END IF
  ELSEIF LEFT$(InLine$, 10) = "Enter mess" OR LEFT$(InLine$, 10) = _
      "Send radio" THEN
    IF License% = 1 THEN
      PlaySnd "twthail"
    END IF
  ELSEIF LEFT$(InLine$, 8) = "Alfred N" OR LEFT$(InLine$, 8) = _
      "Pornamou" OR LEFT$(InLine$, 8) = "The Nimo" THEN
    PlaySnd "twcine"
    MenuNo% = 7
  ELSEIF LEFT$(InLine$, 8) = "You brin" THEN
    PlaySnd "twalpha1"
  ELSEIF LEFT$(InLine$, 8) = "The griz" THEN
    PlaySnd "twsit"
  ELSEIF LEFT$(InLine$, 8) = "Life Sup" THEN
    IF Board% <> 0 THEN
      PlaySnd "twttorp1"
    ELSE
      Effect 5
    END IF
    Shake Effects%, Rows%, 12, Pic%()
  ELSEIF LEFT$(InLine$, 8) = "(C) Copy" THEN
    IF License% <> 3 THEN
      FindLine "Hello", Ln%, AtCol%, 1, Depth%
      IF Ln% <> 0 THEN
        Warps$ = RTRIM$(MID$(Hist(Ln%), AtCol% + 6))
        Px% = INSTR(Warps$, ",")
        IF Px% <> 0 THEN
          Warps$ = LEFT$(Warps$, Px% - 1)
          License% = 0
        END IF
        FOR Tag% = 2 TO 8 STEP 2
          Token$ = RTRIM$(UCASE$(Pak(Tag%)))
          IF INSTR(UCASE$(Warps$), Token$) THEN
            License% = 1
          END IF
        NEXT Tag%
      END IF
    END IF
  END IF
  AtCol% = 0
END SUB

' Pick the command panel for this prompt.
SUB PromptMenu STATIC
  SELECT CASE MenuNo%
  CASE 1
    IF InLine$ = "Computer" THEN
      MenuNo% = 2
      GameMenu MenuNo%
    ELSEIF InLine$ = "Planet #" THEN
      MenuNo% = 3
      GameMenu MenuNo%
    ELSEIF InLine$ = "<StarDoc" THEN
      MenuNo% = 4
      GameMenu MenuNo%
    ELSEIF InLine$ = "Corporat" THEN
      MenuNo% = 5
      GameMenu MenuNo%
    END IF
  CASE 2, 5
    IF InLine$ = "Command " THEN
      MenuNo% = 1
      GameMenu MenuNo%
    ELSEIF InLine$ = "Citadel " THEN
      MenuNo% = 6
      GameMenu MenuNo%
    END IF
  CASE 3
    IF InLine$ = "Command " THEN
      MenuNo% = 1
      GameMenu MenuNo%
    ELSEIF InLine$ = "<Enter C" THEN
      MenuNo% = 6
      GameMenu MenuNo%
    END IF
  CASE 4
    IF InLine$ = "Command " THEN
      MenuNo% = 1
      GameMenu MenuNo%
      IF Board% > 0 THEN
        FreeSnd
      END IF
    ELSEIF InLine$ = "<Hardwar" THEN
      MenuNo% = 7
      GameMenu MenuNo%
    ELSEIF InLine$ = "<Tavern>" THEN
      MenuNo% = 8
      GameMenu MenuNo%
      PlaySnd "twtavrn"
    ELSEIF InLine$ = "<Shipyar" THEN
      MenuNo% = 9
      GameMenu 9
    ELSEIF LEFT$(InLine$, 1) = "<" AND InLine$ <> "<StarDoc" THEN
      IF InLine$ = "<Undergr" THEN
        PlaySnd "twunder"
      END IF
      MenuNo% = 7
      IF Rows% = 24 THEN
        LINE (285, 205)-(636, 293), 8, B
        PAINT (290, 210), Pattern$, 8
      END IF
    END IF
  CASE 6
    IF InLine$ = "Planet c" THEN
      MenuNo% = 3
      GameMenu MenuNo%
    ELSEIF InLine$ = "Corporat" THEN
      MenuNo% = 5
      GameMenu MenuNo%
    ELSEIF InLine$ = "Computer" THEN
      MenuNo% = 2
      GameMenu MenuNo%
    ELSEIF InLine$ = "Command " THEN
      MenuNo% = 1
      GameMenu MenuNo%
    END IF
  CASE 7, 8
    IF InLine$ = "<StarDoc" THEN
      MenuNo% = 4
      GameMenu MenuNo%
      GOSUB ChooseMenu
    ELSEIF InLine$ = "Command " THEN
      MenuNo% = 1
      GameMenu MenuNo%
    ELSEIF InLine$ = "<Tavern>" THEN
      PlaySnd "twtavrn"
    END IF
  CASE 9
    IF InLine$ = "<StarDoc" THEN
      MenuNo% = 4
      GameMenu MenuNo%
      GOSUB ChooseMenu
    END IF
  CASE 0
    IF InLine$ = "Command " THEN
      MenuNo% = 1
      GameMenu MenuNo%
    ELSEIF InLine$ = "Computer" THEN
      MenuNo% = 2
      GameMenu MenuNo%
    ELSEIF InLine$ = "Planet c" THEN
      MenuNo% = 3
      GameMenu MenuNo%
    ELSEIF InLine$ = "<StarDoc" THEN
      MenuNo% = 4
      GameMenu MenuNo%
      GOSUB ChooseMenu
    ELSEIF InLine$ = "Corporat" THEN
      MenuNo% = 5
      GameMenu MenuNo%
    END IF
  END SELECT
  EXIT SUB
' vary the menu display
ChooseMenu:
  Pick% = INT(RND * 4)
  SELECT CASE Pick%
  CASE 1
    Px$ = "TWSD1"
  CASE 2
    Px$ = "TWSD2"
  CASE ELSE
    Px$ = "TWSDBG"
  END SELECT
  PlaySnd Px$
  RETURN
END SUB

' Dispatch control keys.
SUB ControlKey (Ch$, Port%, Flow%)
  SELECT CASE Ch$
  CASE CHR$(12)
    Capture Logging$, Rows%
  CASE CHR$(2)
    Recorder
  CASE CHR$(3)
    DataMenu Game$, Pic%(), MenuNo%, 1
  CASE CHR$(16)
    PrintFile Pic%(), Lpt$
  CASE CHR$(26)
    TogglePanel
  CASE ELSE
    IF CarrierLost% <> 1 THEN
      Transmit Ch$
    END IF
  END SELECT
END SUB

' Change communications, sound and trading options.
SUB Options (Port%, Flow%)
  Change% = 0
  ResetPort% = 0
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  IF Rows% = 24 THEN
    Button 8, 8, 15
  ELSE
    Effect 7
  END IF
  Picture "L", "TWSCRN3", 77, 0, Pic%()
  GOSUB PaintOptions
  SCREEN 9, , 0, 0
  DO
    DO
      K% = GetKey%(1, 0)
    LOOP WHILE K% = 0
    IF K% = 13 OR K% = 27 THEN EXIT DO
    IF K% = 65 THEN
      GOSUB EditOpts
    ELSE
      GOSUB Pick
    END IF
  LOOP
  Game$ = LTRIM$(Game$)
  SaveGame 0, Port%, Flow%
  PCOPY 1, 0
  Effect 7
  IF Change% = 1 THEN
    OpenGame Port%, Flow%
    ResetData Game$
  END IF
  IF ResetPort% = 1 THEN
    ' change the scroll buffer to suit the new depth
    REDIM Hist(1 TO Depth%) AS STRING * 76
  END IF
  EXIT SUB
Pick:
  SELECT CASE K%
  CASE 66
    Port% = Port% + 1
    IF Port% = 5 THEN
      Port% = 0
    END IF
  CASE 67
    Flow% = Flow% + 1
    IF Flow% = 4 THEN
      Flow% = 0
    END IF
  CASE 68
    Irq% = Irq% + 1
    IF Irq% = 8 THEN
      Irq% = 2
    END IF
  CASE 69
    SELECT CASE Baud&
    CASE 2400
      Baud& = 9600&
    CASE 9600
      Baud& = 14400&
    CASE 14400
      Baud& = 19200&
    CASE 19200
      Baud& = 38400
    CASE 38400
      Baud& = 57600
    CASE 57600
      Baud& = 2400&
    END SELECT
  CASE 70
    IF Fed% = 1 THEN
      Fed% = 0
    ELSE
      Fed% = 1
    END IF
  CASE 71
    IF Xms% = 1 THEN
      Xms% = 0
    ELSE
      Xms% = 1
    END IF
  CASE 72
    Version% = Version% + 1
    IF Version% = 7 THEN
      Version% = 0
    END IF
    QUITMSG
  CASE 73
    IF Lpt$ = "LPT1" THEN
      Lpt$ = "LPT2"
    ELSE
      Lpt$ = "LPT1"
    END IF
  CASE 74
    LINE (490, 12)-(530, 22), 7, BF
    Ask "Enter the number of sectors in your universe:", Txt$, 4, 14, 0, 9, _
        SoundOn%
    N% = SVAL%(Txt$)
    IF N% > 0 AND N% < 5001 THEN
      IF SectCutoff% <> N% THEN
        IF Change% = 0 THEN
          Change% = 1
          ClearBusts Game$
        END IF
        SectCutoff% = N%
      END IF
    END IF
  CASE 75
    ClassNo% = SVAL%(RIGHT$(SolClass$, 1))
    ClassNo% = ClassNo% + 1
    IF ClassNo% = 10 THEN
      ClassNo% = 0
    END IF
    SolClass$ = "Class" + STR$(ClassNo%)
  CASE 76
    ClassNo% = SVAL%(RIGHT$(DockClass$, 1))
    ClassNo% = ClassNo% + 1
    IF ClassNo% = 10 THEN
      ClassNo% = 0
    END IF
    DockClass$ = "Class" + STR$(ClassNo%)
  CASE 77
    IF Board% <> 0 THEN
      Board% = 0
    ELSE
      Env% = 1
      DO WHILE UCASE$(LEFT$(ENVIRON$(Env%), 8)) <> "BLASTER="
        Env% = Env% + 1
        IF ENVIRON$(Env%) = "" THEN EXIT DO
      LOOP
      Blaster$ = UCASE$(ENVIRON$(Env%))
      IF Blaster$ = "" THEN
        Board% = 0
      ELSE
        Card% = VAL(MID$(Blaster$, INSTR(8, Blaster$, "T") + 1, 1))
        IF Card% = 4 THEN
          Board% = 5
        ELSE
          Board% = 4
        END IF
      END IF
    END IF
  CASE 78
    IF SoundOn% = 0 THEN
      SoundOn% = 1
    ELSE
      SoundOn% = 0
    END IF
  CASE 79
    IF Effects% = 1 OR Effects% = 2 THEN
      IF Effects% = 1 THEN
        Effects% = 3
      ELSE
        Effects% = 0
      END IF
    ELSEIF Effects% = 0 THEN
      Effects% = 2
    ELSE
      Effects% = 1
    END IF
  CASE 80
    IF Effects% = 1 OR Effects% = 3 THEN
      IF Effects% = 1 THEN
        Effects% = 2
      ELSE
        Effects% = 0
      END IF
    ELSEIF Effects% = 0 THEN
      Effects% = 3
    ELSE
      Effects% = 1
    END IF
  CASE 81
    ResetPort% = 1
    Depth% = Depth% + 2
    IF Depth% > 200 THEN
      Depth% = 100
    END IF
  CASE 82
    IF Update% = 1 THEN
      Update% = 0
    ELSE
      Update% = 1
    END IF
  END SELECT
  IF K% > 65 AND K% < 74 THEN
    LINE (257, 40)-(327, 145), 7, BF
  ELSE
    LINE (486, 12)-(550, 145), 7, BF
  END IF
  GOSUB PaintOptions
  RETURN
EditOpts:
  ' save the panel under the option window
  REDIM Pic%(1 TO 23172)
  GET (77, 0)-(563, 164), Pic%
  Box 84, 6, 473, 162, 8, 15, 7, 0
  Meter$ = "                               %"
  Px% = FPRINT%(0, "1)  When SELLING to a port, how much higher do you want", _
      94, 12, 6, 7, 8)
  Px% = FPRINT%(0, _
      "    your initial offer to be compared to the ports offer?", 94, 22, 6, _
      7, 8)
  Px% = FPRINT%(0, Meter$, 94, 33, 6, 7, 8)
  Px% = FPRINT%(0, "2)  When BUYING from a port, how much lower do you want", _
      94, 45, 6, 7, 8)
  Px% = FPRINT%(0, _
      "    your initial offer to be compared to the ports offer?", 94, 55, 6, _
      7, 8)
  Px% = FPRINT%(0, Meter$, 94, 66, 6, 7, 8)
  Px% = FPRINT%(0, "3)  If your first offer isn't accepted, what percent do", _
      94, 78, 6, 7, 8)
  Px% = FPRINT%(0, "    you want to increment your counter offers by?", 94, _
      88, 6, 7, 8)
  Px% = FPRINT%(0, Meter$, 94, 99, 6, 7, 8)
  Px% = FPRINT%(0, "4)  When listing Paired-Ports 1-3, a star is added to", _
      94, 111, 6, 7, 8)
  Px% = FPRINT%(0, "    the best ports based upon the % of product on hand.", _
      94, 121, 6, 7, 8)
  Px% = FPRINT%(0, "    What percent do you want flagged?       %", 94, 132, _
      6, 7, 8)
  DO
    Px% = FPRINT%(0, Opt$(30), 308, 33, 9, 7, 8)
    Px% = FPRINT%(0, Opt$(31), 308, 66, 9, 7, 8)
    Px% = FPRINT%(0, Opt$(32), 308, 99, 9, 7, 8)
    Px% = FPRINT%(0, Opt$(33), 416, 132, 9, 7, 8)
    DO
      K% = GetKey%(1, 0)
    LOOP WHILE K% = 0
    SELECT CASE K%
    CASE 49
      LINE (306, 33)-(337, 43), 7, BF
      Ask "Enter a % from 2 to 20. (Fractions OK):", Opt$(30), 4, 14, 0, 9, _
          SoundOn%
      Pct! = VAL(Opt$(30))
      IF Pct! > 20! THEN
        Pct! = 20
        IF Pct! < 2! THEN
          Pct! = 2
        END IF
      END IF
      Opt$(30) = LTRIM$(STR$(Pct!))
      IF LEN(Opt$(30)) > 4 THEN
        Opt$(30) = LEFT$(Opt$(30), 4)
      END IF
    CASE 50
      LINE (306, 66)-(337, 76), 7, BF
      Ask "Enter a % from 1 to 20. (Fractions OK):", Opt$(31), 4, 14, 0, 9, _
          SoundOn%
      Pct! = VAL(Opt$(31))
      IF Pct! > 20! THEN
        Pct! = 20
        IF Pct! < 1! THEN
          Pct! = 1
        END IF
      END IF
      Opt$(31) = LTRIM$(STR$(Pct!))
      IF LEN(Opt$(31)) > 4 THEN
        Opt$(31) = LEFT$(Opt$(31), 4)
      END IF
    CASE 51
      LINE (306, 99)-(337, 109), 7, BF
      Ask "Enter a % from 0 to 7. (Fractions OK):", Opt$(32), 4, 14, 0, 9, _
          SoundOn%
      Pct! = VAL(Opt$(32))
      IF Pct! > 7! THEN
        Pct! = 7
        IF Pct! < 0! THEN
          Pct! = 0
        END IF
      END IF
      Opt$(32) = LTRIM$(STR$(Pct!))
      IF LEN(Opt$(32)) > 4 THEN
        Opt$(32) = LEFT$(Opt$(32), 4)
      END IF
    CASE 52
      Ask "Enter a % from 20 to 100:", Opt$(33), 4, 14, 0, 9, SoundOn%
      ClassNo% = VAL(Opt$(33))
      IF ClassNo% < 20 THEN
        ClassNo% = 20
      END IF
      IF ClassNo% > 100 THEN
        ClassNo% = 100
      END IF
      Opt$(33) = STR$(ClassNo%)
      IF ClassNo% = 100 THEN
        Opt$(33) = LTRIM$(Opt$(33))
      END IF
    END SELECT
    LINE (4, 336)-(634, 344), 9, BF
  LOOP UNTIL K% = 27 OR K% = 13
  PUT (77, 0), Pic%, PSET
PaintOptions:
  SELECT CASE Flow%
  CASE 0
    Txt$ = "NONE"
  CASE 1
    Txt$ = "XON/XOFF"
  CASE 2
    Txt$ = "CTS/RTS"
  CASE 3
    Txt$ = "ALL"
  END SELECT
  Ink% = 9
  Px% = FPRINT%(0, STR$(Port%), 258, 43, Ink%, 7, 8)
  Px% = FPRINT%(0, Txt$, 258, 58, Ink%, 7, 8)
  Px% = FPRINT%(0, STR$(Irq%), 258, 73, Ink%, 7, 8)
  Px% = FPRINT%(0, LTRIM$(STR$(Baud&) + " "), 264, 88, Ink%, 7, 8)
  IF Fed% = 0 THEN
    Txt$ = "NO "
  ELSE
    Txt$ = "YES"
  END IF
  Px% = FPRINT%(0, Txt$, 264, 103, Ink%, 7, 8)
  IF Xms% = 1 THEN
    Txt$ = "XMS "
  ELSE
    Txt$ = "CONV"
  END IF
  Px% = FPRINT%(0, Txt$, 264, 118, Ink%, 7, 8)
  SELECT CASE Version%
  CASE 0
    Txt$ = "DOOR"
  CASE 1
    Txt$ = "2.01ß"
  CASE 2
    Txt$ = "2.00P"
  CASE 3
    Txt$ = "2.00O"
  CASE 4
    Txt$ = "2.00N"
  CASE 5
    Txt$ = "2.00M"
  CASE 6
    Txt$ = "2.00L"
  END SELECT
  Px% = FPRINT%(0, Txt$, 264, 133, Ink%, 7, 8)
  Px% = FPRINT%(0, Lpt$, 264, 148, Ink%, 7, 8)
  Px% = FPRINT%(0, STR$(SectCutoff%), 488, 13, Ink%, 7, 8)
  Px% = FPRINT%(0, SolClass$, 488, 28, Ink%, 7, 8)
  Px% = FPRINT%(0, DockClass$, 488, 43, Ink%, 7, 8)
  SELECT CASE Board%
  CASE 0
    Txt$ = "PC SPKR"
  CASE 4
    Txt$ = " SB    "
  CASE 5
    Txt$ = "SB PRO "
  END SELECT
  Px% = FPRINT%(0, Txt$, 488, 58, Ink%, 7, 8)
  IF SoundOn% = 1 THEN
    Txt$ = "ON "
  ELSE
    Txt$ = "OFF"
  END IF
  Px% = FPRINT%(0, Txt$, 496, 73, Ink%, 7, 8)
  IF Effects% = 1 OR Effects% = 2 THEN
    Txt$ = "ON "
  ELSE
    Txt$ = "OFF"
  END IF
  Px% = FPRINT%(0, Txt$, 496, 88, Ink%, 7, 8)
  IF Effects% = 1 OR Effects% = 3 THEN
    Txt$ = "ON "
  ELSE
    Txt$ = "OFF"
  END IF
  Px% = FPRINT%(0, Txt$, 496, 103, Ink%, 7, 8)
  Px% = FPRINT%(0, STR$(Depth%), 488, 118, Ink%, 7, 8)
  IF Update% = 1 THEN
    Txt$ = "ON "
  ELSE
    Txt$ = "OFF"
  END IF
  Px% = FPRINT%(0, Txt$, 496, 133, Ink%, 7, 8)
  RETURN
END SUB

' Bring up the PowerPak selections.
SUB PowerMenu (Port%, Flow%)
  Row% = CSRLIN
  Col% = POS(0)
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  Delay 2
  Effect 7
  DataPanel License%
  SCREEN 9, , 0, 0
  Height% = Rows%
  Rows% = 41
  DO
    LINE (4, 336)-(634, 344), 9, BF
    Px% = FPRINT%(0, "Choose An Option...", 244, 337, 15, 9, 9)
    K% = GetKey%(0, 1)
    IF K% = 13 OR K% = 27 THEN EXIT DO
    IF License% = 0 THEN
      SELECT CASE K%
      CASE 67, 77, 83, 68, 65, 84
        FileChoice K%, Game$, Cmd%, Port%, Flow%, Logging$, Fed%
      CASE ELSE
        Message _
  "Sorry, you need to purchase a PowerPak module to access this feature.", 1
      END SELECT
    ELSE
      FileChoice K%, Game$, Cmd%, Port%, Flow%, Logging$, Fed%
    END IF
    SELECT CASE Cmd%
    CASE -1
      Hit% = 1
    CASE 5
      Busy% = 0
      Cmd% = 0
    END SELECT
  LOOP
  Rows% = Height%
  PCOPY 1, 0
  IF Rows% = 24 AND Hit% = 1 THEN
    Button 13, 15, 8
  END IF
  Snd% = SoundOn%
  SoundOn% = 0
  Status 0
  SoundOn% = Snd%
  Hit% = 0
  Effect 7
  LOCATE Row%, Col%
END SUB

' Pick a number from the dialing directory.
SUB DialMenu (X%, Y%, Port%, Flow%)
  IF CarrierLost% <> 0 THEN
    IF Rows% = 24 THEN
      Button 3, 8, 15
    END IF
    PCOPY 0, 1
    ClearInputBuffer
    IF X% <> 1 THEN
      X% = 1
      Y% = Y% + 2
    END IF
    IF Y% > Rows% THEN
      Y% = Rows%
    END IF
    LOCATE Y%, X%
    DialFile$ = FileDir$ + "twtdial.cfg"
    GOSUB Dialing
    PCOPY 1, 0
    IF Phone$ <> "" THEN
      CarrierDetect 0
      DO
        Transmit Init$ + LfCr$
        Sec% = 0
        Dial Sec%, "OK"
        IF Sec% = -2 THEN
          CloseComm
          OpenComm Port%, Irq%, 8, 0, Baud&, Flow%, 0
          EXIT DO
        END IF
        Btn$ = INKEY$
        IF Sec% >= 0 THEN EXIT DO
        SLEEP 2
      LOOP WHILE CHR$(27) <> Btn$
      IF Sec% >= 0 THEN
        DO
          Transmit DialCmd$ + Phone$ + LfCr$
          Sec% = Limit%
          Dial Sec%, "CONNECT"
          IF Sec% >= 0 THEN
            License% = 0
            EXIT DO
          END IF
          SLEEP 3
          Btn$ = INKEY$
        LOOP WHILE CHR$(27) <> Btn$
        IF CHR$(27) = Btn$ THEN
          ClearInputBuffer
          Transmit ModemHang$ + LfCr$
          Sec% = 0
          Dial Sec%, "OK"
          CarrierDetect 2
        END IF
        LINE (4, 336)-(634, 344), 9, BF
      ELSE
        CarrierDetect 2
      END IF
    END IF
    IF Rows% = 24 THEN
      Button 3, 15, 8
    END IF
    EXIT SUB
Dialing:
    IF Exists%(DialFile$) THEN
      ' the first four lines are modem settings
      FOR I% = 1 TO 4
        Entry$ = ReadLine$(DialFile$, Done%, Opened%)
        SELECT CASE I%
        CASE 1
          Init$ = MID$(Entry$, 22)
        CASE 2
          ModemHang$ = MID$(Entry$, 22)
        CASE 3
          DialCmd$ = MID$(Entry$, 22)
        CASE 4
          Limit% = VAL(MID$(Entry$, 22))
        END SELECT
      NEXT I%
      Entry$ = ReadLine$(DialFile$, Done%, Opened%)
      REDIM Names$(1 TO 5)
      FOR I% = 1 TO 5
        Names$(I%) = ReadLine$(DialFile$, Done%, Opened%)
        IF Done% THEN
          I% = 5
        END IF
      NEXT I%
      Xpos% = 260
      Y% = 10
      Box Xpos% - 3, Y% - 3, 346, 96, 15, 8, 7, 0
      Box Xpos%, Y%, 340, 90, 8, 15, 7, 0
      Px% = FPRINT%(0, "Choose BBS To Dial", Xpos% + 100, Y% + 6, 4, 7, 8)
      Y% = Y% + 30
      FOR I% = 1 TO 5
        Gap% = INSTR(Names$(I%), ":")
        IF Gap% <> 0 THEN
          Px% = FPRINT%(0, STR$(I%) + ">", Xpos% + 10, Y%, 4, 7, 8)
          Px% = FPRINT%(0, LEFT$(Names$(I%), Gap% - 1), Xpos% + 45, Y%, 1, 7, _
              8)
          Px% = FPRINT%(0, MID$(Names$(I%), 1 + Gap%), Xpos% + 181, Y%, 1, 7, _
              8)
          Names$(I%) = MID$(Names$(I%), 1 + Gap%)
        END IF
        Y% = Y% + 9
      NEXT I%
      K% = GetKey%(0, 0)
      K% = K% - 48
      Phone$ = ""
      IF K% > 0 AND K% < 6 THEN
        FOR I% = 1 TO LEN(Names$(K%))
          IF MID$(Names$(K%), I%, 1) <> "-" THEN
            Phone$ = Phone$ + MID$(Names$(K%), I%, 1)
          END IF
        NEXT I%
      END IF
    ELSE
      Message "You need to run SETUP.EXE first!", SoundOn%
      EXIT SUB
    END IF
    RETURN
  END IF
END SUB

' Dispatch extended keys.
SUB FunctionKey (Ch$, Port%, Flow%)
  SELECT CASE RIGHT$(Ch$, 1)
  CASE ";"
    LibraryMenu
  CASE "<"
    ShipMenu Port%, Flow%
  CASE "="
    DialMenu POS(0), CSRLIN, Port%, Flow%
  CASE ">"
    PowerMenu Port%, Flow%
  CASE "?"
    ViewMap Pic%(), Game$
  CASE "@"
    Effect 6
    Choices "Level Diagram &Warps    Run Ether &Probe Routines", 14, 9, 0, 2
    K% = GetKey%(0, 1)
    IF K% = 87 THEN
      DataMenu Game$, Pic%(), MenuNo%, 2
    ELSEIF K% = 80 THEN
      DataMenu Game$, Pic%(), MenuNo%, 3
    END IF
  CASE "A"
    MacroMenu License%, Rows%, Pic%(), Macros$(), HotKeys$()
  CASE "B"
    Row% = CSRLIN
    Col% = POS(0)
    Options Port%, Flow%
    LOCATE Row%, Col%
  CASE "C"
    DosShell
  CASE "D"
    Utilities Action%, Page%, Pic%(), Game$
    Action% = 0
  CASE ELSE
    RunMacro Ch$, Macros$(), License%, MacroNo%, InLine$, MenuNo%, Depth%
  END SELECT
  Ch$ = ""
END SUB

' Handle incoming characters and ANSI escape sequences.
SUB Terminal (Text$, Chat%, Msg$, Echo%) STATIC
  ' a recorded line can start with a line feed
  IF LEN(Text$) > 2 THEN
    Cut% = INSTR(Text$, LfCr$)
    Text$ = MID$(Text$, Cut% + 1)
  END IF
  FOR I% = 1 TO LEN(Text$)
    IF Version% > 0 AND Echo% = 1 THEN
      Btn$ = INKEY$
      IF Btn$ <> "" THEN
        RecordKey Msg$, Chat%, Btn$
      END IF
    END IF
    Ch$ = MID$(Text$, I%, 1)
    IF EscSeq% THEN
      ' keep an unfinished escape until the next character arrives
      IF LEFT$(Esc$, 2) = "[M" OR LEFT$(Esc$, 2) = "[m" THEN
        IF ASC(Ch$) = 14 THEN
          Esc$ = ""
          EscSeq% = 0
        ELSE
          Esc$ = Esc$ + Ch$
        END IF
      ELSEIF INSTR("ABCDEFGHIJKLMNOPQRSTUVWXYZ", UCASE$(Ch$)) THEN
        ' the final letter tells us which ansi command to use
        SELECT CASE Ch$
        CASE "A"
          GOSUB MoveUp
        CASE "B"
          GOSUB MoveDown
        CASE "C"
          GOSUB MoveRight
        CASE "D"
          GOSUB MoveLeft
        CASE "H", "f"
          GOSUB LocateCursor
        CASE "s"
          GOSUB SaveCursorPosition0
        CASE "u"
          GOSUB RestoreCursorPosition0
        CASE "J"
          GOSUB ClearTerminalWindow0
        CASE "K"
          GOSUB EraseToEndOfLine0
        CASE "h", "l"
        CASE "m"
          GOSUB Attr0
        CASE ELSE
          PRINT Esc$;
          EscSeq% = 0
          Esc$ = ""
        END SELECT
        Esc$ = ""
        EscSeq% = 0
      ELSEIF ASC(Ch$) <= 32 OR LEN(Esc$) > 60 THEN
        EscSeq% = 0
        Esc$ = ""
      ELSE
        Esc$ = Esc$ + Ch$
      END IF
    ELSEIF ASC(Ch$) = 27 THEN
      EscSeq% = -1
      Esc$ = ""
    ELSE
      IF MenuNo% = 2 THEN
        IF LEN(InLine$) > 80 THEN
          Y% = CSRLIN
          Cut% = POS(0)
          IF Logging$ = "ON" THEN
            PRINT #6, InLine$
          END IF
          GOSUB Push
          InLine$ = " "
          Scroll 1, 1, Y%, 80, 1, 0
          IF Flag% = 0 THEN
            Scroll 1, 1, Y%, 80, 1, 0
            Flag% = 1
          END IF
          LOCATE Y% - 1, Cut%
        END IF
      ELSE
        Flag% = 0
      END IF
      IF CHR$(10) = Ch$ THEN
        IF Ansi% = 0 THEN
          PRINT Ch$;
          GameLine
          IF Logging$ = "ON" THEN
            PRINT #6, InLine$
          END IF
          GOSUB Push
        ELSE
          SELECT CASE Ansi%
          CASE 12
            SectRec = InLine$
            Sect% = SVAL%(LEFT$(InLine$, 4))
            IF Sect% <> 0 THEN
              PUT #9, Sect%, SectRec
            END IF
            Stars
          CASE 13
            PRINT #5, InLine$
            Stars
          END SELECT
          IF R% > Rows% THEN
            R% = Rows%
          END IF
          LOCATE R%, C%
        END IF
        C% = POS(0)
        R% = CSRLIN
        IF Rows% < R% THEN
          Scroll 1, 1, Rows%, 80, 1, 0
          IF Rows% = 24 THEN
            J% = 184
          ELSE
            J% = 312
          END IF
          StarField 640, 8, J%, 5
          LOCATE Rows%, 1
        END IF
        InLine$ = ""
      ELSEIF CHR$(13) <> Ch$ THEN
        PutChar Ch$, InLine$, Fg%, Bg%, Ansi%, R%, C%
        IF Ansi% = 0 AND LEN(InLine$) = 8 THEN
          PromptMenu
        END IF
        LOCATE R%, C%
      END IF
    END IF
  NEXT I%
  EXIT SUB
Push:
  ' drop the oldest line to make room at the bottom
  FOR J% = 1 TO Depth% - 1
    Hist(J%) = Hist(J% + 1)
  NEXT J%
  Hist(Depth%) = InLine$
  RETURN
MoveUp:
  N% = SVAL%(MID$(Esc$, 2))
  ' no count means move one row
  IF N% < 1 THEN
    N% = 1
  END IF
  Row% = CSRLIN
  Col% = POS(0)
  Row% = Row% - N%
  IF Row% < 1 THEN
    Row% = 1
  END IF
  LOCATE Row%, Col%
  RETURN
MoveDown:
  N% = SVAL%(MID$(Esc$, 2))
  IF N% < 1 THEN
    N% = 1
  END IF
  Row% = CSRLIN
  Col% = POS(0)
  Row% = Row% + N%
  IF Row% > 25 THEN
    Row% = 25
  END IF
  LOCATE Row%, Col%
  RETURN
MoveLeft:
  N% = SVAL%(MID$(Esc$, 2))
  IF N% < 1 THEN
    N% = 1
  END IF
  Row% = CSRLIN
  Col% = POS(0)
  Col% = Col% - N%
  IF Col% < 1 THEN
    Col% = 1
  END IF
  LOCATE Row%, Col%
  RETURN
MoveRight:
  N% = SVAL%(MID$(Esc$, 2))
  IF N% < 1 THEN
    N% = 1
  END IF
  Row% = CSRLIN
  Col% = POS(0)
  Col% = Col% + N%
  IF Col% > 80 THEN
    Col% = 80
  END IF
  LOCATE Row%, Col%
  RETURN
LocateCursor:
  Row% = SVAL%(MID$(Esc$, 2))
  ' a semicolon separates row and column
  N% = INSTR(Esc$, ";")
  IF N% THEN
    Col% = SVAL%(MID$(Esc$, N% + 1))
  ELSE
    Col% = 1
  END IF
  IF Row% < 1 THEN
    Row% = 1
  ELSEIF Row% > 25 THEN
    Row% = 25
  END IF
  IF Col% < 1 THEN
    Col% = 1
  ELSEIF Col% > 80 THEN
    Col% = 80
  END IF
  LOCATE Row%, Col%
  RETURN
SaveCursorPosition0:
  IF Ansi% = 0 THEN
    OldY% = CSRLIN
    OldX% = POS(0)
  END IF
  RETURN
RestoreCursorPosition0:
  IF OldY% > 0 THEN
    LOCATE OldY%, OldX%
  END IF
  RETURN
ClearTerminalWindow0:
  ' stop short of the ship panel
  IF Rows% = 24 THEN
    J% = 200
  ELSE
    J% = 330
  END IF
  LINE (0, 0)-(639, J%), 0, BF
  StarField 640, J% - 16, 1, 100
  LOCATE 1, 1
  RETURN
EraseToEndOfLine0:
  Row% = CSRLIN
  Col% = POS(0)
  ' change from screen positions to dots
  Py% = Row% * 8 - 8
  Count% = 80 - Col%
  FOR J% = 1 TO Count% + 1
    X% = Col% * 8 - 8
    Px% = FPRINT%(0, " ", X%, Py%, Fg%, Bg%, 8)
    Col% = Col% + 1
  NEXT J%
  IF Col% > 80 THEN
    Col% = 80
  END IF
  LOCATE Row%, Col%
  RETURN
Attr0:
  Esc$ = MID$(Esc$, 2)
  ' take the colour settings in order
  DO WHILE LEN(Esc$)
    N% = SVAL%(Esc$)
    SELECT CASE N%
    CASE 0
      Fg% = 7
      Bg% = 0
    CASE 1
      Fg% = Fg% OR 8
    CASE 2
      Fg% = Fg% AND 23
    CASE 5
      Fg% = Fg% OR 16
    CASE 7
      Fg% = 0
      Bg% = 7
    CASE 8
      Fg% = 0
      Bg% = 0
      CASE 30
      ' leave the intensity and blink bits alone
      Fg% = Fg% AND 24
    CASE 31
      Fg% = Fg% AND 24 OR 4
    CASE 32
      Fg% = Fg% AND 24 OR 2
    CASE 33
      Fg% = Fg% AND 24 OR 6
    CASE 34
      Fg% = Fg% AND 24 OR 1
    CASE 35
      Fg% = Fg% AND 24 OR 5
    CASE 36
      Fg% = Fg% AND 24 OR 3
    CASE 37
      Fg% = Fg% OR 7
    CASE 40
      Bg% = 0
    CASE 41
      Bg% = 4
    CASE 42
      Bg% = 2
    CASE 43
      Bg% = 6
    CASE 44
      Bg% = 1
    CASE 45
      Bg% = 5
    CASE 46
      Bg% = 3
    CASE 47
      Bg% = 7
    END SELECT
    N% = INSTR(Esc$, ";")
    IF N% THEN
      Esc$ = MID$(Esc$, N% + 1)
    ELSE
      Esc$ = ""
    END IF
  LOOP
  RETURN
END SUB

' Check the display, game files and command line.
SUB StartUp (Fg%, Bg%, Port%, Flow%)
  IF NOT ISEGA% THEN
    CLS
    BEEP
    PRINT "Sorry, EGA graphic card required to run TWTERM."
    END
  END IF
  IF Exists%(FileDir$ + "twscrn0.gfx") THEN
    Pics% = Pics% + 1
  END IF
  IF Exists%(FileDir$ + "twscrn1.gfx") THEN
    Pics% = Pics% + 1
  END IF
  IF Exists%(FileDir$ + "twscrn2.gfx") THEN
    Pics% = Pics% + 1
  END IF
  IF Exists%(FileDir$ + "twscrn3.gfx") THEN
    Pics% = Pics% + 1
  END IF
  IF Exists%(FileDir$ + "twscrn4.gfx") THEN
    Pics% = Pics% + 1
  END IF
  IF Exists%(FileDir$ + "twscrn5.gfx") THEN
    Pics% = Pics% + 1
  END IF
  IF Pics% <> 6 THEN
    CLS
    BEEP
    PRINT "Sorry, you are missing one or more of TWTERM's graphic files."
    END
  END IF
  License% = 0
  PakFile$ = FileDir$ + "twtpower.pak"
  IF Exists%(PakFile$) THEN
    OPEN "i", #1, PakFile$
    LINE INPUT #1, Game$
    IF LOF(1) > 227 THEN
      INPUT #1, Code%
    END IF
    CLOSE #1
    DecodePak Game$
    CheckPak License%, Code%
    SELECT CASE Code%
    CASE 3
      License% = 3
    CASE IS > 3
      OPEN "A", #1, PakFile$
      PRINT #1, Code%
      CLOSE #1
    END SELECT
  END IF
  Game$ = UCASE$(COMMAND$)
  IF LEN(Game$) > 8 THEN
    Game$ = LEFT$(Game$, 8)
  END IF
  IF Game$ = "" THEN
    CLS
    DO
      INPUT "You forgot to enter a GameName.  Please do so now: ", Game$
    LOOP WHILE Game$ = ""
    Game$ = UCASE$(Game$)
  END IF
  IF NOT Exists%(Game$ + ".cfg") THEN
    PRINT UCASE$(Game$) + ".CFG not found! Please run SETUP first!"
    BEEP
    END
  END IF
  SCREEN 0
  SHELL "CLS"
  ' save the dos colours from the first character cell
  DEF SEG = -18432
  Attr% = PEEK(1)
  Fg% = Attr% AND 15
  Bg% = Attr% \ 16 AND 7
  DEF SEG
  LOCATE 1, 1, 0
  Title
  OpenGame Port%, Flow%
  REDIM Hist(1 TO Depth%) AS STRING * 76
  ' wait for the game settings before sizing scrollback
  QUITMSG
  Px% = FPRINT%(0, Opt$(29), 581, 307, 14, 3, 8)
  Px% = FPRINT%(0, Opt$(16), 237, 244, 14, 3, 8)
  OpenComm Port%, Irq%, 8, Parity%, Baud&, Flow%, 0
  ResetData Game$
  IF SoundOn% = 1 THEN
    PLAY "mb l32 o0 ccccccccc"
  END IF
  LINE (0, 199)-(639, 201), 0, BF
  Tone% = 192
  FOR Pics% = 25 TO 2 STEP -1
    Scroll 1, 1, Pics%, 80, 1, 0
    FOR I% = 1 TO 3000
    NEXT I%
    IF Pics% <> 25 THEN
      StarField 640, 8, Tone%, 5
    END IF
    Tone% = Tone% - 8
  NEXT Pics%
  LINE (0, 0)-(639, 9), 0, BF
  LoadMacros Macros$(), HotKeys$(), 0
END SUB

' Open the game files and load the saved settings.
SUB OpenGame (Port%, Flow%)
  Bits% = 8
  Parity% = 0
  Logging$ = "OFF"
  Rows% = 24
  Config$ = Game$ + ".cfg"
  SaveGame 1, Port%, Flow%
  ' keep a flag for every port where we've been busted
  REDIM Bust%(1 TO SectCutoff%)
  Config$ = Game$ + ".DAT"
  IF Exists%(Config$) THEN
    DO
      Record$ = ReadLine$(Config$, Done%, Active%)
      IF RIGHT$(Record$, 8) = "e Ports:" THEN
        Record$ = ReadLine$(Config$, Done%, Active%)
        DO
          Record$ = ReadLine$(Config$, Done%, Active%)
          Record$ = LTRIM$(Record$) + " "
          DO WHILE LEN(Record$) >= 2
            SpaceAt% = INSTR(Record$, " ")
            Sect% = SVAL%(LEFT$(Record$, SpaceAt% - 1))
            IF SectCutoff% < Sect% THEN
              BadSize Game$
            END IF
            Bust%(Sect%) = 1
            Record$ = LTRIM$(MID$(Record$, SpaceAt%))
          LOOP
        LOOP UNTIL Done%
      END IF
    LOOP UNTIL Done%
  END IF
END SUB

' Show the opening screen and license line.
SUB Title
  WIDTH 80, 43
  SCREEN 9, , 0, 1
  Picture "L", "TWSCRN1", 0, 201, Pic%()
  Picture "L", "TWSCRN0", 8, 10, Pic%()
  X% = 42
  Y% = 10
  GET (X%, Y%)-(X% + 24, Y% + 23), TraderPic%
  X% = 91
  Y% = 10
  GET (X%, Y%)-(X% + 24, Y% + 23), PlanetPic%
  X% = 115
  Y% = 10
  GET (X%, Y%)-(X% + 23, Y% + 23), ShipPic%
  X% = 67
  Y% = 10
  GET (X%, Y%)-(X% + 23, Y% + 23), MinePic%
  X% = 8
  Y% = 10
  GET (X%, Y%)-(X% + 34, Y% + 23), PortPic%
  FOR I% = 6 TO 196 STEP 7
    Box 0, I%, 640, 6, 15, 8, 7, 0
  NEXT I%
  X% = 7
  LINE (149, 94)-(491, X% + 104), 7, BF
  LINE (149, 90)-(149, X% + 110), 15
  LINE (491, 90)-(491, X% + 110), 8
  X% = 10
  DrawText 222, X% + 103, "COPYRIGHT 1995 BY WILL BOYETT", 8
  SCREEN 9, , 0, 0
  Buyer$ = RTRIM$(Pak(0))
  IF ASC(Pak(0)) = 0 THEN
    Buyer$ = "Unregistered"
  END IF
  TitleLine$ = "Licensed To: " + Buyer$
  ColL% = 134
  Y% = (81 - LEN(TitleLine$)) / 2!
  COLOR ColL%
  LOCATE 13, 1 + Y%
  PRINT TitleLine$
  X% = (92 - LEN(Game$) * 8) / 2! + 126
  Px% = FPRINT%(0, Game$, X%, 244, 1, 3, 8)
  IF CarrierLost% THEN
    X% = (640 - LEN(TitleLine$) * 8) \ 2
  ELSE
    X% = 40
  END IF
  Px% = FPRINT%(0, TitleLine$, X%, 337, 14, 9, 8)
END SUB

' Refresh the game information on the panel.
SUB Status (Mode%)
  IF Rows% = 24 THEN
    Row% = CSRLIN
    Col% = POS(0)
    X% = (92 - LEN(Game$) * 8) / 2! + 126
    LINE (128, 242)-(218, 251), 3, BF
    Px% = FPRINT%(0, Game$, X%, 244, 1, 3, 8)
    LINE (231, 243)-(271, 251), 3, BF
    Px% = FPRINT%(0, Opt$(16), 237, 244, 14, 3, 8)
    LINE (580, 306)-(614, 314), 3, BF
    Px% = FPRINT%(0, Opt$(29), 581, 307, 14, 3, 8)
    Px% = FPRINT%(0, Opt$(15), 183, 272, 14, 3, 8)
    Ink% = 141
    COLOR Ink%
    LOCATE 35, 16
    LINE (127, 270)-(167, 280), 3, BF
    PRINT USING "####%"; Percent%
    IF Mode% <> 0 THEN
      X% = SoundOn%
      SoundOn% = 0
      IF Logging$ = "ON" THEN
        Button 13, 8, 15
      END IF
      IF MacroNo% <> 0 THEN
        Button 14, 8, 15
      END IF
      SoundOn% = X%
    END IF
    LOCATE Row%, Col%
  END IF
END SUB

' Switch the flight recorder on or off.
SUB Recorder STATIC
  RecFile$ = Game$ + ".rec"
  IF RecOn% = 0 THEN
    IF Rows% = 24 THEN
      Button 14, 8, 15
    END IF
    IF CarrierLost% THEN
      IF Exists%(RecFile$) THEN
        OPEN "i", #7, RecFile$
        MacroNo% = 1
        RecOn% = 1
        IF LOF(7) = 0 THEN
          Cmd% = 2
          GOSUB Act
          Cmd% = 1
          GOSUB Act
          KILL RecFile$
        END IF
      ELSE
        Cmd% = 2
        GOSUB Act
      END IF
    ELSE
      OPEN "o", #7, RecFile$
      MacroNo% = 2
      RecOn% = 1
    END IF
  ELSE
    Cmd% = 1
    GOSUB Act
  END IF
  EXIT SUB
Act:
  SELECT CASE Cmd%
  CASE 1
    CLOSE #7
    MacroNo% = 0
    RecOn% = 0
    IF Ansi% <> 0 THEN
      Button 12, 15, 8
      Ansi% = 0
      LINE (4, 336)-(634, 344), 9, BF
    END IF
  CASE 2
    Message "No Flight Recording Found!", 1
  END SELECT
  IF Rows% = 24 THEN
    Button 14, 15, 8
  ELSE
    Effect 7
  END IF
  RETURN
END SUB

' Write the current settings to disk.
SUB SaveGame (NewGame%, Port%, Flow%)
  Spec$ = Game$ + ".cfg"
  DO WHILE LEFT$(Spec$, 1) = "."
    Spec$ = MID$(Spec$, 2)
  LOOP
  FOR I% = 20 TO 22
    IF Opt$(I%) = "" THEN
      Opt$(I%) = "*"
    END IF
  NEXT I%
  F% = FREEFILE
  IF NewGame% = 0 THEN
    OPEN "O", #F%, Spec$
    PRINT #F%, SoundOn%, Effects%, Board%, Fed%, Home%(2)
    PRINT #F%, Port%, Flow%, Irq%, Baud&, Update%
    PRINT #F%, SectCutoff%, Xms%, Version%, Depth%, Home%(3)
    WRITE #F%, DATE$, SolClass$, DockClass$, Lpt$
    WRITE #F%, Opt$(16), Blank$
    WRITE #F%, Opt$(22), Opt$(21), Opt$(20), Opt$(29)
    WRITE #F%, Opt$(30), Opt$(31), Opt$(32), Opt$(33)
  ELSE
    OPEN "I", #F%, Spec$
    INPUT #F%, SoundOn%, Effects%, Board%, Fed%, Home%(2)
    INPUT #F%, Port%, Flow%, Irq%, Baud&, Update%
    INPUT #F%, SectCutoff%, Xms%, Version%, Depth%, Home%(3)
    INPUT #F%, Today$, SolClass$, DockClass$, Lpt$
    INPUT #F%, Opt$(16), Blank$
    INPUT #F%, Opt$(22), Opt$(21), Opt$(20), Opt$(29)
    INPUT #F%, Opt$(30), Opt$(31), Opt$(32), Opt$(33)
    IF Version% <> 1 THEN
      ShortHop% = 600
    ELSE
      ShortHop% = SectCutoff% / 10! + 100
    END IF
  END IF
  FOR I% = 20 TO 22
    IF RTRIM$(Opt$(I%)) = "*" THEN
      Opt$(I%) = ""
    END IF
  NEXT I%
  CLOSE #F%
END SUB

' Restore the game screen after returning from DOS.
SUB DosShell
  Row% = CSRLIN
  Col% = POS(0)
  Effect 7
  ClearBusts Game$
  IF Row% > 24 THEN
    Bottom% = Row% * 8
    Bottom% = Bottom% - 192
  END IF
  Picture "S", "temp", 0, Bottom%, Pic%()
  Path$ = CurPath$
  WIDTH 80, 25
  SCREEN 0
  COLOR 14, 0
  PRINT "Type EXIT to return to TWTERM"
  SHELL ""
  IF CurPath$ <> Path$ THEN
    CHDIR Path$
  END IF
  SCREEN 9
  RestoreScreen Pic%(), Bottom%
  IF NOT Exists%(Game$ + ".sct") THEN
    ResetData Game$
  END IF
  MenuNo% = 0
  LOCATE Row%, Col%
END SUB

' Change ship settings and check nearby ships.
SUB ShipMenu (Port%, Flow%)
  Row% = CSRLIN
  Col% = POS(0)
  IF Rows% = 24 THEN
    Button 2, 8, 15
  ELSE
    Effect 7
  END IF
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  ShipPanel
  GOSUB Ships
  SCREEN 9, , 0, 0
  IF RIGHT$(Opt$(20), 1) = ";" THEN
    Opt$(20) = LEFT$(Opt$(20), LEN(Opt$(20)) - 1)
  END IF
  IF LEFT$(Opt$(21), 1) = ";" THEN
    Opt$(21) = ""
  END IF
  IF LEFT$(Opt$(22), 1) = ";" THEN
    Opt$(22) = ""
  END IF
  DO
    Px% = FPRINT%(0, Opt$(20), 430, 16, 1, 7, 8)
    Px% = FPRINT%(0, Opt$(21), 181, 180, 1, 7, 8)
    Px% = FPRINT%(0, Opt$(22), 344, 180, 1, 7, 8)
    K% = GetKey%(0, 0)
    SELECT CASE K%
    CASE 80
      Ask "Enter Ships Password (max of 15 characters) :", Opt$(20), 15, 14, _
          0, 9, SoundOn%
      LINE (423, 14)-(555, 24), 7, BF
    CASE 83, 84
      IF K% = 84 THEN
        Max% = 21
      ELSE
        Max% = 22
      END IF
      IF Opt$(Max%) = "YES" THEN
        Opt$(Max%) = "NO "
      ELSE
        Opt$(Max%) = "YES"
      END IF
    CASE 78
      IF Cmd% <> 0 THEN
        FileChoice 0, Game$, Cmd%, Port%, Flow%, Logging$, Fed%
      END IF
    END SELECT
  LOOP UNTIL K% = 27 OR K% = 13
  SaveGame 0, Port%, Flow%
  PCOPY 1, 0
  IF Rows% = 24 THEN
    Button 2, 15, 8
  ELSE
    Effect 7
  END IF
  REDIM PageBuf(1) AS STRING * 76
  LOCATE Row%, Col%
  EXIT SUB
Ships:
  ' pick up the end of the ship location heading
  Tag$ = "ocation:"
  Cmd% = 0
  Max% = 15
  REDIM PageBuf(1 TO Max%) AS STRING * 76
  PageBuf(1) = "NO INFORMATION AVAILABLE!"
  DFile$ = Game$ + ".DAT"
  IF Exists%(DFile$) THEN
    DO
      Rec$ = ReadLine$(DFile$, Done%, Opened%)
    LOOP UNTIL RIGHT$(Rec$, 8) = Tag$ OR Done%
    IF RIGHT$(Rec$, 8) = Tag$ THEN
      DO
        Rec$ = ReadLine$(DFile$, Done%, Opened%)
        IF Done% THEN EXIT DO
        Sec% = VAL(LEFT$(Rec$, 4))
        IF Sec% <> 0 THEN
          Cmd% = Cmd% + 1
          PageBuf(Cmd%) = Rec$
        END IF
      LOOP UNTIL Cmd% = Max% OR RIGHT$(Rec$, 8) = "--------"
      IF NOT Done% THEN
        DO
          Rec$ = ReadLine$(DFile$, Done%, Opened%)
        LOOP UNTIL Done%
      END IF
      IF Cmd% = 0 THEN
        PageBuf(3) = "When you ran `SCAN A LOG' there was no data found on"
        PageBuf(4) = "your ships locations. Thus this info was not found"
        PageBuf(5) = "in the DAT file."
      END IF
    END IF
  ELSE
    PageBuf(3) = "You need to create a .DAT file. Go to F4, then run"
    PageBuf(4) = "`SCAN A LOG' on a capture file that has your fleet"
    PageBuf(5) = "data. You will then have a database to use here."
  END IF
  Y% = 47
  FOR I% = 1 TO Max%
    IF Cmd% = 0 THEN
      Tag$ = LEFT$(PageBuf(I%), 53)
    ELSE
      Tag$ = LEFT$(PageBuf(I%), 10) + "  " + MID$(PageBuf(I%), 37, 27) + _
          "  " + MID$(PageBuf(I%), 64, 8)
    END IF
    Px% = FPRINT%(0, Tag$, 92, Y%, 8, 7, 8)
    Y% = Y% + 8
  NEXT I%
  RETURN
END SUB

' Scatter stars across the window.
SUB StarField (W%, H%, Top%, Count%)
  IF Effects% = 0 OR Effects% = 2 THEN EXIT SUB
  FOR I% = 1 TO Count%
    X% = INT(RND * W%)
    Y% = INT(RND * H%) + Top%
    Ink% = INT(RND * 14) + 1
    SELECT CASE Ink%
    CASE 2, 4, 5
      Ink% = 8
    CASE 10, 13, 12
      Ink% = 7
    CASE 14, 1
      Ink% = 3
    CASE 9
      Ink% = 15
    END SELECT
    GPOINT 0, Ink%, X%, Y%
  NEXT I%
END SUB

' Open or close the Starlog.
SUB Capture (Mode$, Rows%) STATIC
  Row% = CSRLIN
  Col% = POS(0)
  IF Mode$ = "OFF" THEN
    Mode$ = "ON"
    IF Rows% = 24 THEN
      Button 13, 8, 15
    ELSE
      Effect 7
    END IF
    Ask _
    "Enter the filename (an ext of .LOG will be added) for your Starlog: ", _
      Spec$, 8, 14, 0, 9, 0
    IF Spec$ <> "" THEN
      Spec$ = LTRIM$(Spec$)
      IF LEN(Spec$) > 8 THEN
        Spec$ = LEFT$(Spec$, 8)
      END IF
      Dot% = INSTR(Spec$, ".")
      IF Dot% <> 0 THEN
        Spec$ = LEFT$(Spec$, Dot% - 1)
        Dot% = 0
      END IF
      Spec$ = Spec$ + ".LOG"
      IF Exists%(Spec$) THEN
        Effect 6
        Px% = FPRINT%(0, _
            "LOG File already exists, Overwrite .LOG file (Y/n)?", 95, 337, _
            14, 9, 8)
        K% = GetKey%(0, 1)
        IF K% = 78 THEN
          OPEN "A", #6, Spec$
        ELSE
          OPEN "o", #6, Spec$
        END IF
      ELSE
        OPEN "o", #6, Spec$
      END IF
      PRINT #6, DATE$ + "      *****************************"
    ELSE
      Mode$ = "OFF"
      Spec$ = ""
    END IF
  ELSE
    Mode$ = "OFF"
    Spec$ = ""
    CLOSE #6
  END IF
  IF Mode$ = "OFF" THEN
    IF Rows% = 24 THEN
      Button 13, 15, 8
    ELSE
      Effect 7
    END IF
  END IF
  LOCATE Row%, Col%
END SUB

' Browse the reports for this game.
SUB LibraryMenu
  Row% = CSRLIN
  Col% = POS(0)
  IF Rows% = 24 THEN
    Button 1, 8, 15
  ELSE
    Effect 7
  END IF
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  Panel 0, 0, 640, 200, 15, 8, 7
  Box 7, 6, 627, 189, 8, 15, 7, 0
  Library
  SCREEN 9, , 0, 0
  DO
    DO
      K% = GetKey%(1, 0)
    LOOP WHILE K% = 0
    IF K% = 13 OR K% = 27 THEN EXIT DO
    LINE (9, 8)-(622, 193), 7, BF
    SELECT CASE K%
    CASE 72
      GOSUB Leave
    CASE 67
      PortKey
    CASE 83
      REDIM PageBuf(1 TO Depth%) AS STRING * 76
      FOR I% = 1 TO Depth%
        PageBuf(I%) = Hist(I%)
      NEXT I%
      N% = Depth%
      Ink% = 16
      Last% = N%
      Top% = Last% - 21
      GOSUB Redraw
    CASE 88, 80, 76, 70, 77, 73
      DFile$ = Game$ + ".DAT"
      IF Exists%(DFile$) THEN
        SELECT CASE K%
        CASE 88
          Tag$ = "e Ports:"
          Ink% = 52
        CASE 73
          Tag$ = "ventory:"
          Ink% = 27
        CASE 80
          Tag$ = "Planets:"
          Ink% = 250
        CASE 76
          Tag$ = "ocation:"
          Ink% = 52
        CASE 70
          Tag$ = "ighters:"
          Ink% = 202
        CASE 77
          Tag$ = "d Mines:"
          Ink% = 250
        END SELECT
        DO
          Rec$ = ReadLine$(DFile$, Done%, Active%)
        LOOP UNTIL RIGHT$(Rec$, 8) = Tag$ OR Done%
        IF RIGHT$(Rec$, 8) = Tag$ THEN
          IF Mem& <> 1 THEN
            GOSUB More
          END IF
          REDIM PageBuf(1 TO Ink%) AS STRING * 76
          PageBuf(1) = Rec$
          I% = 1
          DO
            Rec$ = ReadLine$(DFile$, Done%, Active%)
            I% = I% + 1
            PageBuf(I%) = Rec$
            IF I% = Ink% THEN EXIT DO
          LOOP UNTIL RIGHT$(Rec$, 8) = "--------" OR Done%
          IF NOT Done% THEN
            DO
              Rec$ = ReadLine$(DFile$, Done%, Active%)
            LOOP UNTIL Done%
          END IF
          Top% = 1
          Last% = 22
          Ink% = I% - 1
          N% = Ink%
          IF Last% > N% THEN
            Last% = N%
          END IF
          Ink% = 16
          GOSUB Redraw
        ELSE
          Px% = FPRINT%(0, "Data Not Found In The .DAT File For This Game!", _
              17, 16, 4, 7, 8)
          K% = GetKey%(0, 0)
        END IF
      ELSE
        Px% = FPRINT%(0, _
            "DATABASE NOT FOUND!  Use F4 and run SCAN A LOG FILE first.", 17, _
            16, 4, 7, 8)
        K% = GetKey%(0, 0)
      END IF
    CASE 90, 84, 79, 66, 68, 71, 87, 86, 65, 69, 78, 85, 82, 74
      IF K% = 90 THEN
        Tag$ = ""
        Directory
        Px% = FPRINT%(0, "List of files in current directory.", 176, 177, 0, _
            7, 8)
        Px% = FPRINT%(0, _
            "To access other files, enter path along with file name on the command bar below.", 38, 185, 4, 7, 7)
        Ask "Enter name of file to view:", DFile$, 34, 14, 0, 9, SoundOn%
      ELSE
        Id% = INSTR(" T   O   B   D   G   A   E   N   R   J", CHR$(K%))
        IF Id% <> 0 THEN
          Tag$ = ".Trd.One.Bst.End.Dat.Ast.EP .Not.Chg.Upg"
          DFile$ = RTRIM$(Game$ + MID$(Tag$, Id% - 1, 4))
        ELSE
          IF K% = 87 THEN
            DFile$ = "TWPLANET.LIB"
          ELSE
            DFile$ = "TWSHIP.LIB"
          END IF
          IF K% = 85 THEN
            DFile$ = "!TROUBLE.DOC"
          END IF
          DFile$ = FileDir$ + DFile$
        END IF
      END IF
      IF Exists%(DFile$) THEN
        Ink% = 0
        Top% = 1
        Last% = 22
        DO
          Rec$ = ReadLine$(DFile$, Done%, Active%)
          Ink% = Ink% + 1
        LOOP UNTIL Done%
        IF Ink% < Last% THEN
          Last% = Ink%
        ELSEIF Mem& <> 1 THEN
          GOSUB More
        END IF
        IF Ink% > 1700 THEN
          Ink% = 1700
        END IF
        REDIM PageBuf(1 TO Ink%) AS STRING * 76
        I% = 0
        DO
          Rec$ = ReadLine$(DFile$, Done%, Active%)
          I% = I% + 1
          IF I% <= Ink% THEN
            PageBuf(I%) = Rec$
          END IF
        LOOP UNTIL Done%
        LINE (9, 9)-(630, 193), 7, BF
        N% = Ink%
        Ink% = 16
        GOSUB Redraw
      ELSE
        SELECT CASE K%
        CASE 86, 87, 85
          Tag$ = "You are missing TWTERM's " + DFile$ + " file."
        CASE 69
          Tag$ = "Use F6 first, to create the .EP file."
        CASE 90
          IF DFile$ <> "" THEN
            Tag$ = "File Not Found!"
          END IF
        CASE ELSE
          Tag$ = "Use F4 first, to create this data!"
        END SELECT
        Px% = FPRINT%(0, Tag$, 17, 16, 4, 7, 8)
        K% = GetKey%(0, 0)
      END IF
    END SELECT
    Library
  LOOP
  REDIM PageBuf(1) AS STRING * 76
  IF Mem& = 1 THEN
    ResetData Game$
  END IF
  PCOPY 1, 0
  IF Rows% = 24 THEN
    Button 1, 15, 8
  ELSE
    Effect 7
  END IF
  LOCATE Row%, Col%
  EXIT SUB
More:
  ' check string space before taking another page
  Mem& = Ink% * 152&
  IF FRE(-1) < Mem& THEN
    Mem& = (FRE(-1) + -2000&) / 152#
    IF Ink% > Mem& THEN
      Ink% = Mem&
    END IF
    Mem& = 1&
  END IF
  RETURN
Redraw:
  FOR I% = Top% TO Last%
    Px% = FPRINT%(0, PageBuf(I%), 17, Ink%, 8, 7, 8)
    Ink% = Ink% + 8
  NEXT I%
  LINE (4, 336)-(634, 344), 9, BF
  Px% = FPRINT%(0, "[     PageUp  PageDown ]      Any Other Key To Return", _
      90, 337, 14, 9, 8)
  PageKeys Top%, Last%, N%, SoundOn%
  RETURN
Leave:
  ' the icons need the lower panel
  IF Rows% <> 24 THEN
    Message "Can only view Icons in 24 line mode (CTRL Z)", 1
    RETURN
  END IF
  GET (20, 216)-(54, 237), Icon%
  PUT (55, 138), Icon%, PSET
  GET (61, 216)-(95, 237), Icon%
  PUT (150, 138), Icon%, PSET
  GET (20, 243)-(54, 264), Icon%
  PUT (259, 138), Icon%, PSET
  GET (61, 243)-(95, 264), Icon%
  PUT (359, 138), Icon%, PSET
  GET (20, 270)-(54, 291), Icon%
  PUT (459, 138), Icon%, PSET
  GET (61, 270)-(95, 291), Icon%
  PUT (564, 138), Icon%, PSET
  GET (22, 304)-(54, 325), Icon%
  PUT (59, 16), Icon%, PSET
  GET (77, 304)-(109, 325), Icon%
  PUT (173, 16), Icon%, PSET
  GET (132, 304)-(164, 325), Icon%
  PUT (297, 16), Icon%, PSET
  GET (187, 304)-(219, 325), Icon%
  PUT (436, 16), Icon%, PSET
  GET (242, 304)-(274, 325), Icon%
  PUT (558, 16), Icon%, PSET
  GET (297, 304)-(329, 325), Icon%
  PUT (52, 79), Icon%, PSET
  GET (352, 304)-(384, 325), Icon%
  PUT (177, 79), Icon%, PSET
  GET (407, 304)-(439, 325), Icon%
  PUT (303, 79), Icon%, PSET
  GET (462, 304)-(495, 325), Icon%
  PUT (437, 79), Icon%, PSET
  GET (521, 304)-(549, 325), Icon%
  PUT (554, 79), Icon%, PSET
  Px% = FPRINT%(0, _
   "  Ship's         Ship            Dial             Data          Display", _
      36, 48, 8, 7, 8)
  Px% = FPRINT%(0, _
  " Library        Control          BBS              Menu            Map   ", _
      36, 56, 8, 7, 8)
  Px% = FPRINT%(0, _
      " Exploration     Macro Menu    Configuration     Shell To DOS   Run Another", 18, 109, 8, 7, 8)
  Px% = FPRINT%(0, _
 "    Menu                            Menu                          Program", _
      18, 117, 8, 7, 8)
  Px% = FPRINT%(0, _
    "Exit       Toggle        Print       Capture     Capture       Flight", _
      56, 170, 8, 7, 8)
  Px% = FPRINT%(0, _
  " TWTERM   Display Mode     Files      CIM Files    LOG File     Recorder", _
      40, 178, 8, 7, 8)
  LINE (4, 336)-(634, 344), 9, BF
  Px% = FPRINT%(0, "PRESS ANY KEY TO RETURN TO MENU", 162, 337, 15, 9, 10)
  DO
    K% = GetKey%(1, 0)
  LOOP WHILE K% = 0
  RETURN
END SUB
