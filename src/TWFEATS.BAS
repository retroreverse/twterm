' Universe downloads, route searches and port reports.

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
CONST ONLINE$ = "You need to be on-line to run this feature."
CONST PROMPT$ = "Need to be at TW's Computer or Main prompt first."
CONST ABORT$ = "Search Aborted. No path found to destination."
CONST VIEWI$ = "   Use F1 when done to view file."
CONST TRUE = -1
DECLARE SUB Terminal (Text$, Chat%, Msg$, Echo%)
DECLARE SUB OpenGame (Port%, Flow%)
DECLARE SUB Status (Mode%)
DECLARE SUB SaveGame (NewGame%, Port%, Flow%)
DECLARE SUB StarField (W%, H%, Top%, Count%)
DECLARE SUB FreeSnd ()
DECLARE SUB Effect (SoundEffectNumber%)
DECLARE FUNCTION ReadLine$ (Spec$, Done%, Active%)
DECLARE SUB TrimTraders (Game$)
DECLARE SUB Picture (Op$, Pic$, X%, Y%, ScreenBuf%())
DECLARE SUB Button (Num%, Hi%, Lo%)
DECLARE SUB Message (Text$, Ink%)
DECLARE SUB ProbeList (Game$)
DECLARE SUB FormatPorts (Game$)
DECLARE SUB Choices (Text$, Normal%, Bg%, Hot%, Keys%)
DECLARE FUNCTION InputText$ (MaxLength%, Row%, Col%, Fore%, Back%)
DECLARE SUB Ask (Prompt$, Reply$, MaxLen%, Ink%, Fore%, Back%, Snd%)
DECLARE SUB QUITMSG ()
DECLARE FUNCTION GetKey% (Poll%, Wipe%)
DECLARE SUB Offline ()
DECLARE SUB Directory ()
DECLARE SUB ScanLog (Game$, Log$)
DECLARE SUB ScanTraders (Spec$)
DECLARE SUB RestoreScreen (Pic%(), Y%)
DECLARE SUB ClearBusts (Game$)
DECLARE SUB Reminder (Game$)
DECLARE SUB Route (Game$, Kind%)
DECLARE SUB DeadEnds (Game$)
DECLARE SUB FindPath (Src$, Dst$, Hops%)
DECLARE SUB LoadLevels (Game$, Flag%)
DECLARE SUB ResetData (Game$)
DECLARE SUB ReadFigs (Game$, Have%, Map%())
DECLARE SUB MergeData (Spec$, Game$)
DECLARE SUB NearPorts (Game$)
DECLARE SUB OneWays (Game$)
DECLARE SUB PortChanges (Game$)
DECLARE SUB PortPairs (Game$)
DECLARE SUB RobPorts (Game$)
DECLARE SUB Explore ()
DECLARE SUB FindLine (Text$, Row%, Col%, Whole%, Lines%)
DECLARE SUB DoCommand (Cmd$, Source$, Arg$, Tag$, Bid$)
DECLARE SUB StarMap (Game$)
DECLARE SUB BadSize (Game$)
DECLARE SUB ProbeHelp ()
DECLARE SUB LevelPanel (Game$, Have%(), Pic%())
DECLARE SUB Panel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
DECLARE FUNCTION Exists% (Mask$)
DECLARE SUB Box (X%, Y%, W%, H%, Light%, Shadow%, Interior%, Border%)
DECLARE FUNCTION SVAL% (Text$)
DECLARE FUNCTION FPRINT% (Mode%, Text$, X%, Y%, Fg%, Bg%, Pitch%)
DECLARE FUNCTION DataWaiting% CDECL ALIAS "_data_waiting" ()
DECLARE FUNCTION ReadChar% CDECL ALIAS "_readchar" ()
DECLARE FUNCTION CarrierLost% CDECL ALIAS "_carrier_state" ()
DECLARE SUB Transmit CDECL ALIAS "_transmit_string" (addr$)
COMMON SHARED Sectors%, Percent%, Mode%, Opt$(), Bust%(), SoundOn%, Board%
COMMON SHARED Sp1%, Sp2%, Depth%, Rows%, InLine$, Version%
COMMON SHARED Hist() AS STRING * 76, PageBuf() AS STRING * 76, Sp3%, Home%()
COMMON SHARED SectRec AS STRING * 37, Sp4%, Sp5%, Sp6%, Sp7%, Sp8%, Sp9%, Sp10%
COMMON SHARED Sp11%, Sp12%, Sp13%, Sp14%, Sp15%, Sp16%, Sp17%, Sp18%, Sp19%
COMMON SHARED Sp20%, Sp21%, Sp22%, Sp23%, Sp24%, Res25%, Res26%, MenuNo%
  REDIM SHARED Fighters%(1)

' Handle the data menu and the on-line survey.
SUB DataMenu (Game$, Pic%(), Menu%, ModeFlag%)
  IF ModeFlag% = 1 THEN
    IF CarrierLost% THEN
      Message ONLINE$, 1
      EXIT SUB
    END IF
    Selected% = 0
    IF Menu% = 1 OR Menu% = 2 THEN
      Selected% = 1
    END IF
    IF Selected% <> 1 THEN
      Message PROMPT$, 1
      EXIT SUB
    END IF
    IF Rows% = 24 THEN
      Button 12, 8, 15
    ELSE
      Effect 7
    END IF
    GOSUB ChooseDownload
    IF Rows% = 24 THEN
      Button 12, 15, 8
    ELSE
      Effect 7
    END IF
  ELSEIF ModeFlag% = 2 THEN
    SavedRow% = CSRLIN
    SavedCol% = POS(0)
    IF Rows% = 24 THEN
      CONST COUNTFMT$ = "####%"
      Button 6, 8, 15
    ELSE
      Effect 7
    END IF
    REDIM LevelsFound%(1 TO 8)
    LevelPanel Game$, LevelsFound%(), Pic%()
    CONST PanelRows = 24
    CONST LevelButton = 6
    CONST ButtonClick = 7
    GOSUB SelectLevel
    PCOPY 1, 0
    IF Rows% = PanelRows THEN
      Button LevelButton, 15, 8
    ELSE
      Effect ButtonClick
    END IF
    LOCATE SavedRow%, SavedCol%
    LINE (4, 336)-(634, 344), 9, BF
    IF Completed% = 1 THEN
      Mode% = 0
      LOCATE SavedRow%, SavedCol%
      Macro$ = "{s Q}{%9}"
      GOSUB ChooseRoute
    END IF
  ELSE
    IF CarrierLost% THEN
      Message ONLINE$, 1
      EXIT SUB
    END IF
    Selected% = 0
    IF Menu% = 1 OR Menu% = 2 THEN
      Selected% = 1
    END IF
    IF Selected% <> 1 THEN
      Message PROMPT$, 1
      EXIT SUB
    END IF
    IF Rows% = PanelRows THEN
      Button 6, 8, 15
    ELSE
      PALETTE 9, 21
      Effect 7
    END IF
    GOSUB CollectSectorPaths
    ProbeHelp
    GOSUB ProbeListRun
    IF Rows% = PanelRows THEN
      Button 6, 15, 8
    ELSE
      CONST APPENDTO$ = "A"
      PALETTE 9, 57
      CONST MenuClick = 7
      Effect MenuClick
    END IF
  END IF
  COLOR 7, 0
  CLOSE #5
  EXIT SUB
ChooseDownload:
  ' ask which half of the survey to collect
  Choices "Download   .&SCT  .&PRT  &BOTH", 14, 9, 0, 3
  CONST PortKeyCode = 80
  CONST SectorKeyCode = 83
  CONST BothKeyCode = 66
  MenuPick% = GetKey%(0, 1)
  SELECT CASE MenuPick%
  CASE PortKeyCode, SectorKeyCode, BothKeyCode
    SavedMenuNumber% = Menu%
    GOSUB CollectSectorPaths
    Mode% = 12
    DownloadCmd$ = ""
    CONST LineSize = 80
    LimitLines% = Sectors% + Sectors% * .4
    LimitLines% = LimitLines% \ LineSize
    PCOPY 0, 1
    IF Rows% <> PanelRows THEN
      IF Board% <> 0 THEN
        FreeSnd
      END IF
      Picture "L", "TWSCRN1", 0, 201, Pic%()
      ModeFlag% = Rows%
      Rows% = PanelRows
      Status 2
      Rows% = ModeFlag%
      ModeFlag% = SoundOn%
      SoundOn% = 0
      Button 12, 8, 15
      SoundOn% = ModeFlag%
    ELSE
      LINE (190, 209)-(272, 217), 3, BF
    END IF
    LINE (0, 0)-(639, 200), 0, BF
    StarField 640, 192, 0, 90
    Selected% = FPRINT%(0, _
        "Please wait while your universe is being scanned.", 110, 337, 14, 9, _
        8)
    IF MenuPick% <> LineSize THEN
      LinesProcessed% = 0
      Attr% = 189
      Macro$ = "{s I}{:}"
      GOSUB ChooseRoute
      IF MenuPick% = 83 THEN
        LINE (190, 209)-(272, 217), 3, BF
        ResetData Game$
      END IF
    END IF
    IF MenuPick% <> 83 THEN
      IF CHR$(27) <> DownloadCmd$ THEN
        Cache$ = Game$ + ".OLD"
        ChartFile$ = Game$ + ".PRT"
        IF Exists%(Cache$) THEN
          ' throw out the old list before a new download
          KILL Cache$
        END IF
        IF Exists%(ChartFile$) THEN
          NAME ChartFile$ AS Cache$
        END IF
        Mode% = 13
        CLOSE #5
        OPEN "o", #5, ChartFile$
        IF MenuPick% = LineSize THEN
          LinesProcessed% = 0
          Attr% = 189
          LimitLines% = LimitLines% / 2
        END IF
        InLine$ = ""
        Macro$ = "{s R}{:}"
        GOSUB ChooseRoute
        CLOSE #5
        IF Version% > 0 THEN
          FormatPorts Game$
        END IF
        IF SoundOn% = 1 THEN
          FOR Tone% = 500 TO 2000 STEP 250
            SOUND Tone%, 1
          NEXT Tone%
        END IF
        LINE (190, 209)-(272, 217), 3, BF
        ResetData Game$
      END IF
    END IF
    Mode% = 0
    PCOPY 1, 0
    IF Rows% = PanelRows THEN
      Ink% = 141
      COLOR Ink%
      LOCATE 35, 16
      LINE (127, 270)-(167, 280), 3, BF
      PRINT USING COUNTFMT$; Percent%
    END IF
    LOCATE SavedRow%, SavedCol%
    Macro$ = "{s Q}{%9}"
    IF SavedMenuNumber% = 1 THEN
      Macro$ = Macro$ + "{s q}{%0}"
    END IF
    GOSUB ChooseRoute
  END SELECT
  RETURN
SelectLevel:
  ' let the caller pick up at a later level
  DO
    MenuPick% = GetKey%(0, 0)
    IF MenuPick% <> 13 THEN
      MenuPick% = MenuPick% - 48
    END IF
    SELECT CASE MenuPick%
    CASE 1, 2, 3, 4, 5, 6
      IF 1 <> LevelsFound%(MenuPick%) THEN
        SELECT CASE MenuPick%
        CASE 1
          X% = 46
          Y% = 85
        CASE 2
          X% = 46
          Y% = 115
        CASE 3
          X% = 46
          Y% = 145
        CASE 4
          X% = 156
          Y% = 85
        CASE 5
          X% = 156
          Y% = 115
        CASE 6
          X% = 156
          Y% = 145
        END SELECT
        LINE (X%, Y%)-(X% + 78, Y%), 8
        LINE (X% + 78, Y%)-(X% + 78, Y% - 21), 8
        IF LevelsFound%(MenuPick%) = 0 THEN
          TextColorNumber% = 11
          LevelsFound%(MenuPick%) = 2
        ELSE
          TextColorNumber% = 3
          LevelsFound%(MenuPick%) = 0
        END IF
        PAINT (X% + 1, Y% - 1), TextColorNumber%, 8
        LINE (X%, Y%)-(X% + 78, Y%), 15
        LINE (X% + 78, Y%)-(X% + 78, Y% - 21), 15
      END IF
    CASE 7
      GOSUB ReadPorts
    CASE 8
      GOSUB ReadSectors
    END SELECT
  LOOP WHILE MenuPick% <> 13
  IF LevelsFound%(1) = 2 THEN
    GOSUB LevelOne
  END IF
  IF LevelsFound%(2) = 2 THEN
    GOSUB LevelTwo
  END IF
  IF LevelsFound%(3) = 2 THEN
    GOSUB LevelThree
  END IF
  IF LevelsFound%(4) = 2 THEN
    GOSUB LevelFour
  END IF
  IF LevelsFound%(5) = 2 THEN
    GOSUB LevelFive
  END IF
  IF LevelsFound%(6) = 2 THEN
    GOSUB LevelSix
  END IF
  RETURN
LevelOne:
  CONST StopRequest = 1
  GOSUB StartLevel
  IF StopNow% = StopRequest THEN
    RETURN
  END IF
  ChartFile$ = Game$ + ".LV1"
  Entry$ = "Level 1"
  GOSUB BeginList
  ' mark each sector as we come to it
  REDIM Chart%(1 TO Sectors%)
  Opt$(10) = "1"
  Median% = Sectors% / 2
  Limit% = Sectors% + 1
  GOSUB WaitPrompt
  Hop% = 1
  GOSUB CloseData
  RETURN
LevelTwo:
  ' need the first set of warps before going farther
  IF LevelsFound%(1) = 0 OR LevelsFound%(1) = 2 THEN
    Message "Do Level 1 First!", 1
    RETURN
  END IF
  Cache$ = Game$ + ".LV1"
  ChartFile$ = Game$ + ".LV2"
  Entry$ = "Level 2"
  IF 1 = LevelsFound%(1) THEN
    GOSUB FinishList
  ELSE
    GOSUB ShowProgress
  END IF
  Opt$(10) = "1"
  Limit% = Sectors% / 2 + 1
  Median% = 1
  GOSUB WaitPrompt
  Hop% = 2
  GOSUB CloseData
  RETURN
LevelThree:
  GOSUB StartLevel
  IF StopNow% = 1 THEN
    RETURN
  END IF
  ChartFile$ = Game$ + ".LV3"
  Entry$ = "Level 3"
  IF LevelsFound%(2) <> 3 THEN
    GOSUB BeginList
  ELSE
    GOSUB ShowProgress
  END IF
  REDIM Chart%(1 TO Sectors%)
  Opt$(10) = LTRIM$(Opt$(16))
  IF Opt$(10) = "" THEN
    DO
      GOSUB FromHere
    LOOP WHILE VAL(Opt$(10)) <= 1
  END IF
  Median% = Sectors% / 2
  Limit% = Sectors% + 1
  GOSUB WaitPrompt
  Hop% = 3
  GOSUB CloseData
  RETURN
LevelFour:
  ' start with the sectors found on the last pass
  IF LevelsFound%(3) = 0 OR LevelsFound%(3) = 2 THEN
    Message "Do Level 3 First!", 1
    RETURN
  END IF
  Cache$ = Game$ + ".LV3"
  ChartFile$ = Game$ + ".LV4"
  Entry$ = "Level 4"
  IF 1 = LevelsFound%(3) THEN
    GOSUB FinishList
  ELSE
    GOSUB ShowProgress
  END IF
  Opt$(10) = LTRIM$(Opt$(16))
  IF Opt$(10) = "" THEN
    DO
      GOSUB FromHere
    LOOP WHILE VAL(Opt$(10)) <= 1
  END IF
  Limit% = Sectors% / 2 + 1
  Median% = 1
  GOSUB WaitPrompt
  Hop% = 4
  GOSUB CloseData
  RETURN
LevelFive:
  ' check the earlier levels before asking for more courses
  IF LevelsFound%(4) = 0 OR LevelsFound%(4) = 2 THEN
    Message "Do Level 1 thru 4 First!", 1
    RETURN
  END IF
  GOSUB StartLevel
  IF StopNow% = 1 THEN
    RETURN
  END IF
  ChartFile$ = Game$ + ".LV5"
  Entry$ = "Level 5"
  LoadLevels Game$, 1
  IF 1 = LevelsFound%(4) THEN
    GOSUB BeginList
  ELSE
    GOSUB ShowProgress
  END IF
  REDIM Chart%(1 TO Sectors%)
  Limit% = 0
  Median% = Sectors% / 2 + 1
  GOSUB WriteLevel
  Hop% = 5
  GOSUB CloseData
  IF LevelsFound%(6) = 0 THEN
    ResetData Game$
  END IF
  RETURN
LevelSix:
  ' the sixth pass fills in the last warp slot
  IF LevelsFound%(5) = 0 OR LevelsFound%(5) = 2 THEN
    Message "Do Level 5 First!", 1
    RETURN
  END IF
  ChartFile$ = Game$ + ".LV6"
  Entry$ = "Level 6"
  IF 1 = LevelsFound%(5) THEN
    GOSUB StartLevel
    IF StopNow% = 1 THEN
      RETURN
    END IF
    LoadLevels Game$, 1
    GOSUB BeginList
    REDIM Chart%(1 TO Sectors%)
  ELSE
    GOSUB ShowProgress
  END IF
  Limit% = Sectors% / 2
  Median% = Sectors%
  GOSUB WriteLevel
  Hop% = 6
  GOSUB CloseData
  ResetData Game$
  RETURN
WaitPrompt:
  ' clear any reply left over from the last command
  InLine$ = ""
  Chart%(SVAL%(Opt$(10))) = 1
  PRINT #5, Entry$
  DO
    Count% = 0
    DO
      Limit% = Limit% - 1
      IF Chart%(Limit%) = 0 THEN
        Opt$(11) = LTRIM$(STR$(Limit%))
        Chart%(Limit%) = 1
        LINE (205, 165)-(245, 173), 3, BF
        Selected% = FPRINT%(0, Opt$(11), 209, 167, 1, 3, 10)
        Count% = 1
      END IF
      IF Count% = 1 THEN EXIT DO
    LOOP WHILE Limit% <> Median%
    IF Count% = 0 THEN EXIT DO
    Macro$ = "{s F}{FM >}{s %10;}{TO >}{s %11;}{:}"
    PRINT #5, "]";
    GOSUB ChooseRoute
    IF CHR$(27) = DownloadCmd$ THEN EXIT DO
  LOOP WHILE Limit% <> Median%
  RETURN
ReadPorts:
  StopNow% = 0
  ' allow for all six ways out
  FOR Hop% = 1 TO 6
    IF 1 = LevelsFound%(Hop%) OR LevelsFound%(Hop%) = 3 THEN
      StopNow% = StopNow% + 1
    END IF
  NEXT Hop%
  IF StopNow% = 6 THEN
    LoadLevels Game$, 2
    ResetData Game$
  ELSE
    Message "You need to finish all 6 levels first.", 1
  END IF
  RETURN
ReadSectors:
  StopNow% = 0
  IF 1 = LevelsFound%(2) OR 1 = LevelsFound%(4) THEN
    StopNow% = 1
  END IF
  IF StopNow% = 1 THEN
    ProbeList Game$
  ELSE
    Message "You need to run level 2 or 4 first.", 1
  END IF
  RETURN
StartLevel:
  StopNow% = 0
  ' quit the survey if the line drops
  IF CarrierLost% THEN
    Message ONLINE$, 1
    StopNow% = 1
  END IF
  Selected% = 0
  IF Menu% = 1 OR Menu% = 2 THEN
    Selected% = 1
  END IF
  IF Selected% <> 1 THEN
    Message PROMPT$, 1
    StopNow% = 1
  END IF
  RETURN
ProbeListRun:
  GOSUB FromHere
  IF ModeFlag% = 2 THEN
    Transmit "Q"
    RETURN
  END IF
  StopNow% = SVAL%(Opt$(11)) - 1
RunProbes:
  ' keep up to 25 probe destinations handy
  REDIM Hops%(1 TO 25)
  TargetCount% = 0
  DO
    Count% = 0
    DO
      StopNow% = StopNow% + 1
      IF StopNow% > Sectors% THEN EXIT DO
      GET #9, StopNow%, SectRec
      IF MID$(SectRec, 6, 4) = "   0" THEN
        Opt$(11) = LTRIM$(STR$(StopNow%))
        Count% = 1
        EXIT DO
      END IF
    LOOP WHILE StopNow% <> Sectors%
    IF Count% = 0 THEN EXIT DO
    Macro$ = "{s F}{>}{s %10;}{>}{s %11;}{:}"
    GOSUB ChooseRoute
    Choices "Save this route?  &Yes  &No  &Save Rest  &Quit", 14, 9, 0, 4
    MenuPick% = GetKey%(0, 1)
    SELECT CASE MenuPick%
    CASE 89
      GOSUB NextProbe
    CASE 83
      GOSUB NextProbe
      DO
        StopNow% = StopNow% + 1
        IF StopNow% > Sectors% THEN EXIT DO
        GET #9, StopNow%, SectRec
        IF MID$(SectRec, 6, 4) = "   0" THEN
          TargetCount% = TargetCount% + 1
          IF TargetCount% < 26 THEN
            Hops%(TargetCount%) = StopNow%
          ELSE
            StopNow% = StopNow% - 1
            EXIT DO
          END IF
        END IF
      LOOP WHILE StopNow% <> Sectors%
      DownloadCmd$ = CHR$(27)
    CASE 81
      DownloadCmd$ = CHR$(27)
    END SELECT
  LOOP WHILE CHR$(27) <> DownloadCmd$
  IF RIGHT$(InLine$, 3) = "FM >" THEN
    Macro$ = "{s 1;}{>}{s 2;}{:}"
    GOSUB ChooseRoute
  ELSEIF RIGHT$(InLine$, 3) = "TO >" THEN
    Macro$ = "{s 2;}{:}"
    GOSUB ChooseRoute
  END IF
  DownloadCmd$ = ""
  Macro$ = "{s q}{%9}{s q}{%0}"
  GOSUB ChooseRoute
  Selected% = FPRINT%(0, "Shall we launch Ether Probes?   Y/n", 184, 337, 14, _
      9, 8)
  MenuPick% = GetKey%(0, 1)
  IF TargetCount% > 25 THEN
    TargetCount% = 25
  END IF
  IF MenuPick% <> 78 THEN
    ChartFile$ = "avoid" + ".TMP"
    CONST ProbeSector = 11
    CONST NoKeyCode = 78
    CONST ProbeTextStart = 25
    FOR ProbeListIdx% = 1 TO TargetCount%
      Opt$(ProbeSector) = LTRIM$(STR$(Hops%(ProbeListIdx%)))
      Macro$ = "{s e}{e :}{s %11;}{%0}"
      GOSUB ChooseRoute
      FindLine "Probe D", FoundLine%, FoundColumn%, 2, Depth%
      IF Depth% - 5 < FoundLine% THEN
        FindLine "Probe e", FoundLine%, FoundColumn%, 2, Depth%
        Macro$ = MID$(Hist(FoundLine%), ProbeTextStart)
        Selected% = FREEFILE
        ' add the new courses to those already saved
        OPEN "a", #Selected%, ChartFile$
        PRINT #Selected%, Macro$
        CLOSE #Selected%
        Opt$(12) = Macro$
        Macro$ = "{s c}{%9}{s v}{]}{s %12;}{%9}{s q}{%0}"
        GOSUB ChooseRoute
      END IF
      IF CHR$(27) = DownloadCmd$ THEN
        ProbeListIdx% = TargetCount%
      END IF
    NEXT ProbeListIdx%
    IF Opt$(16) = Opt$(18) THEN
      Selected% = FPRINT%(0, "Want to purchase and launch another 25?   Y/n", _
          152, 337, 14, 9, 8)
      K% = GetKey%(0, 1)
      IF K% <> NoKeyCode THEN
        Macro$ = _
            "{s p}{?}{s s}{p)}{s h}{ ?}{s e}{ ?}{s 25;}{ ?}{s q}{p)}{s q}{%0}"
        GOSUB ChooseRoute
        GOSUB CollectSectorPaths
        GOTO RunProbes
      END IF
    END IF
    IF Exists%(ChartFile$) THEN
      Selected% = FPRINT%(0, "Want to reset avoided sectors?   Y/n", 178, _
          337, 14, 9, 8)
      Ch% = GetKey%(0, 1)
      IF Ch% <> 78 THEN
        Macro$ = "{s c}{%9}"
        DownloadCmd$ = ""
        GOSUB ChooseRoute
        Selected% = FREEFILE
        OPEN "I", #Selected%, ChartFile$
        DO
          LINE INPUT #Selected%, Opt$(12)
          StepNo% = 1
          Macro$ = "{s v}{]}{s 0;}{]}{s y}{]}{s n}{ar}{s %12;}{%9}"
          GOSUB ChooseRoute
        LOOP UNTIL EOF(Selected%)
        CLOSE #Selected%
        Macro$ = "{s q}{%0}"
        GOSUB ChooseRoute
      END IF
      KILL ChartFile$
    END IF
  END IF
  RETURN
NextProbe:
  TargetCount% = TargetCount% + 1
  ' check the limit before getting the next target
  IF TargetCount% > 25 THEN
    Message "Sorry, you've already selected 25 routes.", 1
    DownloadCmd$ = CHR$(27)
    TargetCount% = 25
  ELSE
    Hops%(TargetCount%) = SVAL%(Opt$(11))
  END IF
  RETURN
ChooseRoute:
  DO
    FoundColumn% = 0
    Btn$ = INKEY$
    DO
      IF FoundColumn% = 0 THEN
        DoCommand Macro$, ExecCmd$, Field$, EndLabel$, DataStr$
        IF Field$ <> "" THEN
          Transmit Field$
          FoundColumn% = 1
        END IF
        IF EndLabel$ = "" THEN
          FoundColumn% = 0
        END IF
      END IF
      IF CarrierLost% THEN
        Offline
      END IF
      IF CHR$(27) = DownloadCmd$ THEN EXIT DO
      IF RIGHT$(InLine$, 4) = "ds? " THEN
        IF StepNo% <> 1 THEN
          Transmit CHR$(13)
          InLine$ = InLine$ + " "
          StepNo% = 0
        END IF
      ELSEIF LEFT$(InLine$, 7) = "Mined S" THEN
        Transmit "N"
        InLine$ = " " + InLine$
      END IF
      DownloadCmd$ = INKEY$
      DO WHILE DataWaiting%
        FromCom$ = CHR$(ReadChar%)
        Terminal FromCom$, Chat%, Msg$, Echo%
        IF LEFT$(FromCom$, 1) = CHR$(13) THEN
          SELECT CASE Mode%
          CASE 12, 13
            LinesProcessed% = LinesProcessed% + 1
            IF LinesProcessed% = LimitLines% THEN
              LinesProcessed% = 0
              Attr% = Attr% + 1
              IF Attr% > 272 THEN
                Attr% = 272
              END IF
              LINE (Attr%, 210)-(Attr%, 217), 12
            END IF
          CASE 6
            IF LEFT$(InLine$, 2) <> "FM" AND MID$(InLine$, 3, 2) <> "TO" THEN
              GOSUB GetCourse
            END IF
          END SELECT
        END IF
        IF RIGHT$(InLine$, LEN(EndLabel$)) = EndLabel$ THEN
          FoundColumn% = 0
        END IF
      LOOP
    LOOP WHILE FoundColumn% <> 0
  LOOP WHILE CHR$(27) <> DownloadCmd$ AND Macro$ <> ""
  RETURN
GetCourse:
  ' the arrows divide the course into sectors
  ProbeListIdx% = INSTR(InLine$, ">")
  IF Limit% < 1 THEN
    RETURN
  END IF
  IF ProbeListIdx% <> 0 THEN
    PRINT #5, InLine$
    InLine$ = MID$(InLine$, ProbeListIdx% + 2)
    DO
      Hop% = INSTR(InLine$, ">")
      Code% = ASC(InLine$)
      IF Hop% = 0 THEN
        IF Code% <> 40 THEN
          Count% = SVAL%(InLine$)
        ELSE
          Count% = SVAL%(MID$(InLine$, 2))
        END IF
        InLine$ = ""
      ELSE
        IF Code% <> 40 THEN
          Count% = SVAL%(LEFT$(InLine$, Hop% - 1))
        ELSE
          Count% = SVAL%(MID$(InLine$, 2, Hop% - 4))
        END IF
        InLine$ = MID$(InLine$, Hop% + 2)
      END IF
      IF Count% > 0 AND Sectors% + 1 > Count% THEN
        Chart%(Count%) = 1
      END IF
    LOOP WHILE InLine$ <> ""
  ELSEIF InLine$ <> "" AND LEFT$(InLine$, 1) <> ":" THEN
    PRINT #5, InLine$
  END IF
  RETURN
BeginList:
  GOSUB ShowProgress
CollectSectorPaths:
  ' get to the computer prompt first
  IF Menu% <> 2 THEN
    Macro$ = "{s c}{%9}"
    GOSUB ChooseRoute
  END IF
  Macro$ = "{s ╚╔╩╦╠═}{:}"
  GOSUB ChooseRoute
  SavedRow% = CSRLIN
  SavedCol% = POS(0)
  RETURN
CloseData:
  ' close the list before using it off line
  CLOSE #5
  IF SoundOn% = 1 THEN
    PLAY "l16 b g"
  END IF
  LINE (4, 336)-(634, 344), 9, BF
  IF CHR$(27) = DownloadCmd$ THEN
    Message "LD Mapping Aborted!", 0
    IF Exists%(ChartFile$) THEN
      KILL ChartFile$
    END IF
    MenuPick% = 0
  ELSE
    LevelsFound%(Hop%) = 3
    Message Entry$ + " - All Done!", 0
  END IF
  RETURN
FromHere:
  ' try the current sector for the starting point
  Opt$(10) = Opt$(18)
  IF SVAL%(Opt$(10)) < 1 THEN
    ModeFlag% = 2
  END IF
  IF ModeFlag% = 2 THEN
    RETURN
  END IF
  DO
    Ask "What sector to start our search at?", Opt$(11), 4, 14, 0, 9, SoundOn%
  LOOP UNTIL SVAL%(Opt$(11)) > 0 AND SVAL%(Opt$(11)) <= Sectors%
  IF SVAL%(Opt$(11)) = Sectors% THEN
    Opt$(11) = "1"
  END IF
  RETURN
ShowProgress:
  ' keep the progress message below the display
  LINE (4, 336)-(634, 344), 9, BF
  Selected% = FPRINT%(0, Entry$ + " Scanner, now engaged!", 194, 337, 14, 9, 8)
  CLOSE #5
  OPEN "o", #5, ChartFile$
  Mode% = 6
  Completed% = 1
  RETURN
FinishList:
  GOSUB StartLevel
  IF StopNow% = 1 THEN
    RETURN
  END IF
  REDIM Chart%(1 TO Sectors%)
  Limit% = -1
  DO
    InLine$ = ReadLine$(Cache$, LinesProcessed%, EndFile%)
    ProbeListIdx% = INSTR(InLine$, ">")
  LOOP UNTIL ProbeListIdx% > 0 AND ProbeListIdx% < 9
  DO
    GOSUB GetCourse
    InLine$ = ReadLine$(Cache$, LinesProcessed%, EndFile%)
  LOOP UNTIL LinesProcessed%
  GOSUB BeginList
  RETURN
WriteLevel:
  ' save the level heading with the survey
  PRINT #5, Entry$
  InLine$ = ""
  Opt$(11) = "1"
  DO
    Count% = 0
    DO
      Limit% = Limit% + 1
      IF StopNow% > Sectors% THEN EXIT DO
      IF Limit% > Median% THEN EXIT DO
      GET #9, Limit%, SectRec
      IF MID$(SectRec, 6, 4) = "   0" THEN
        Opt$(10) = LTRIM$(STR$(Limit%))
        Count% = 1
        EXIT DO
      END IF
    LOOP
    IF Count% = 0 THEN EXIT DO
    LINE (205, 165)-(245, 173), 3, BF
    Selected% = FPRINT%(0, Opt$(10), 209, 167, 1, 3, 10)
    IF Chart%(SVAL%(Opt$(10))) = 0 THEN
      Macro$ = "{s F}{FM >}{s %10;}{TO >}{s %11;}{:}"
      PRINT #5, "]";
      GOSUB ChooseRoute
    END IF
  LOOP WHILE CHR$(27) <> DownloadCmd$
  RETURN
END SUB

' Put the port class in the last two columns of the record.
SUB SavePort (SectorN%)
  ClassNo$ = RIGHT$(Opt$(19), 1)
  CONST ClassColumn = 35
  ' leave the warp columns alone
  GET #9, SectorN%, SectRec
  SectRec = LEFT$(SectRec, ClassColumn) + "P" + ClassNo$
  PUT #9, SectorN%, SectRec
  SELECT CASE ClassNo$
  CASE "9"
    ' remember the first sighting of stardock
    IF Opt$(16) = "" THEN
      Opt$(16) = LTRIM$(STR$(SectorN%))
      DO WHILE LEN(Opt$(16)) <> 4
        Opt$(16) = " " + Opt$(16)
      LOOP
      Px% = FPRINT%(0, Opt$(16), 237, 244, 14, 3, 8)
    END IF
  CASE "0"
    ' sol already has the first class zero entry
    IF SectorN% <> 1 THEN
      IF Home%(2) = 0 THEN
        Home%(2) = SectorN%
      ELSEIF Home%(2) <> SectorN% THEN
        Home%(3) = SectorN%
      END IF
    END IF
  END SELECT
END SUB

' Add a reminder to the game's note file.
SUB Reminder (Game$)
  CONST MessageRow = 337
  FileSpec$ = Game$ + ".NOT"
  Px% = FPRINT%(0, "Enter Reminder: ", 7, MessageRow, 14, 9, 8)
  Attr% = 137
  CONST ReminderSize = 60
  CONST ReminderLine = 43
  TextMsg$ = InputText$(ReminderSize, ReminderLine, 18, Attr%, 132)
  IF TextMsg$ <> "" THEN
    X% = FREEFILE
    OPEN "A", #X%, FileSpec$
    ' add this note to the others for this game
    PRINT #X%, TextMsg$
    CLOSE #X%
  END IF
  LINE (4, 336)-(634, 344), 9, BF
END SUB

' Keep the port entry when replacing the warp list.
SUB SaveWarps (Warps$)
  Sector% = SVAL%(Opt$(18))
  GET #9, Sector%, SectRec
  ' save the port while changing the course information
  PortType$ = RIGHT$(SectRec, 2)
  SectRec = LEFT$(SectRec, 5) + MID$(Warps$, 2)
  SectRec = LEFT$(SectRec, 35) + PortType$
  PUT #9, Sector%, SectRec
END SUB

' See if the destination is next door.
SUB CheckWarp (Found%, Source$, Target$)
  CONST FirstWarp = 6
  CONST LastWarp = 31
  Found% = 0
  Sector% = SVAL%(Source$)
  GET #9, Sector%, SectRec
  Destination$ = Target$
  ' a macro may have supplied a carriage return
  IF RIGHT$(Destination$, 1) = CHR$(13) THEN
    Destination$ = LEFT$(Destination$, LEN(Destination$) - 1)
  END IF
  ' line up the number with the four place fields on disk
  DO WHILE LEN(Destination$) < 4
    Destination$ = " " + Destination$
  LOOP
  ' skip the space following each warp
  FOR I% = FirstWarp TO LastWarp STEP 5
    IF MID$(SectRec, I%, 4) = Destination$ THEN
      Found% = 1
      I% = 36
    END IF
  NEXT I%
END SUB

' Select a report or change the active game.
SUB FileChoice (Cmd%, Game$, Count%, Port%, Flow%, Logging$, Fed%)
  CONST TraderKey = 84
  SELECT CASE Cmd%
  CASE TraderKey
    ResetData Game$
  CASE 90
    Choices "Now saving as: " + Game$ + ".UPG", 14, 9, 0, 0
    SLEEP 1
    Cfg$ = Game$ + ".PRT"
    IF Exists%(Cfg$) THEN
      CLOSE #5
      OPEN "a", #5, Game$ + ".UPG"
      PRINT #5, DATE$
      N% = 0
      DO
        Rec$ = ReadLine$(Cfg$, Done%, Live%)
        Fuel% = SVAL%(MID$(Rec$, 7, 5))
        Org% = SVAL%(MID$(Rec$, 19, 5))
        Equip% = SVAL%(MID$(Rec$, 31, 5))
        IF Fuel% > 4000 OR Org% > 4000 OR Equip% > 4000 THEN
          PRINT #5, Rec$
        END IF
      LOOP UNTIL Done%
      CLOSE #5
    ELSE
      Message Cfg$ + " not found!", 1
    END IF
  CASE 67
    DO
      Ask "Enter GAMENAME:", Spec$, 11, 14, 0, 9, SoundOn%
    LOOP WHILE Spec$ = ""
    IF LEFT$(Spec$, 1) = "/" OR LEFT$(Spec$, 1) = "\" THEN
      Spec$ = MID$(Spec$, 2)
    END IF
    IF LEN(Spec$) > 8 THEN
      Spec$ = LEFT$(Spec$, 8)
    END IF
    IF Exists%(Spec$ + ".CFG") THEN
      R% = Rows%
      ClearBusts Game$
      SaveGame 0, Port%, Flow%
      IF Logging$ = "ON" THEN
        Cfg$ = ""
        CLOSE #6
        Count% = -1
      ELSE
        Count% = 5
      END IF
      Game$ = UCASE$(Spec$)
      OpenGame Port%, Flow%
      ' allow for a different scrollback setting
      REDIM Hist(1 TO Depth%) AS STRING * 76
      QUITMSG
      Rows% = R%
      ResetData Game$
      Opt$(15) = STRING$(11, 176)
    ELSE
      Message Spec$ + ".CFG does not exist. Restart TWTERM to create it.", 1
    END IF
  CASE 77
    IF Count% <> 1 THEN
      Panel 0, 0, 640, 200, 15, 8, 7
      Box 7, 6, 627, 189, 8, 15, 7, 0
      Directory
      Count% = 1
    END IF
    Ask "Enter the name of an .SCT/.WRP/.PRT file to merge: ", Cfg$, 12, 14, _
        0, 9, SoundOn%
    IF Cfg$ <> "" THEN
      IF Exists%(Cfg$) THEN
        MergeData Cfg$, Game$
        R% = Rows%
        Rows% = 40
        ResetData Game$
        Rows% = R%
      ELSE
        Message Cfg$ + " - does not exist in current directory.", 1
      END IF
    END IF
  CASE 83
    Cfg$ = Game$ + ".LOG"
    IF Exists%(Cfg$) THEN
      IF Logging$ = "ON" THEN
        Count% = -1
      END IF
      ScanLog Game$, Logging$
    ELSE
      Message Cfg$ + " not found!", 1
    END IF
  CASE 78
    NearPorts Game$
  CASE 80
    PortPairs Game$
  CASE 71
    PortChanges Game$
  CASE 82
    RobPorts Game$
  CASE 68
    Ask _
    "Enter a sector to remove from Bust-List or hit <ENTER> to remove all.", _
      Spec$, 4, 14, 0, 9, SoundOn%
    R% = VAL(Spec$)
    IF R% = 0 THEN
      Cfg$ = Game$ + ".DAT"
      IF Exists%(Cfg$) THEN
        R% = FREEFILE
        OPEN "I", #R%, Cfg$
        F% = FREEFILE
        ' copy the settings before replacing the game file
        OPEN "O", #F%, "Temp.Fil"
        DO
          LINE INPUT #R%, Rec$
          IF RIGHT$(Rec$, 8) = "e Ports:" THEN EXIT DO
          PRINT #F%, Rec$
        LOOP UNTIL EOF(R%)
        CLOSE #R%
        CLOSE #F%
        KILL Cfg$
        NAME "Temp.fil" AS Cfg$
        Message "All Done!", 0
      ELSE
        Message Cfg$ + " - Was not found. Only those in memory erased.", 1
      END IF
      REDIM Bust%(1 TO Sectors%)
    ELSE
      Bust%(R%) = 0
    END IF
  CASE 85
    Explore
  CASE 69
    DeadEnds Game$
  CASE 72
    Route Game$, Fed%
  CASE 87
    OneWays Game$
  CASE 70
    Cfg$ = Game$ + ".LOG"
    IF Exists%(Cfg$) THEN
      ScanTraders Cfg$
    ELSE
      Message Cfg$ + " - cannot be found to scan.", 1
    END IF
  CASE 79
    TrimTraders Game$
  CASE 65
    Reminder Game$
  CASE 0
    Box 419, 176, 115, 14, 8, 15, 7, 0
    Px% = FPRINT%(0, "Nearby Ships", 431, 180, 6, 7, 8)
    Px% = FPRINT%(0, "N", 430, 180, 0, 7, 8)
    Ink% = 137
    DO
      Ask "Please enter a sector number:", SectorNo$, 4, 14, 0, 9, 1
      IF CHR$(13) = SectorNo$ OR CHR$(27) = SectorNo$ THEN
        LINE (4, 336)-(634, 344), 9, BF
        EXIT SUB
      END IF
    LOOP UNTIL SVAL%(SectorNo$) > 0 AND SVAL%(SectorNo$) <= Sectors%
    Px% = FPRINT%(0, "Please wait while tracking device locks on ships...", _
        116, 337, 14, 9, 8)
    DO WHILE LEN(SectorNo$) <> 4
      SectorNo$ = " " + SectorNo$
    LOOP
    R% = 46
    FOR I% = 1 TO Count%
      Beg$ = SectorNo$
      Code$ = LTRIM$(MID$(PageBuf(I%), 6, 4))
      DO WHILE LEN(Code$) <> 4
        Code$ = " " + Code$
      LOOP
      IF SVAL%(Beg$) = SVAL%(Code$) THEN
        Buf$ = " 0"
        Spec$ = ""
      ELSEIF Spec$ <> Code$ THEN
        Spec$ = Code$
        Limit% = 100
        FindPath Beg$, Code$, Limit%
        IF MID$(Beg$, 18, 3) = "exp" THEN
          Buf$ = " ?"
        ELSE
          Buf$ = STR$(Limit%)
        END IF
      END IF
      Px% = FPRINT%(0, Buf$, 518, R%, 1, 7, 8)
      R% = R% + 8
    NEXT I%
    IF Buf$ = " ?" THEN
      Message "Records indicate the starting sector is unexplored.", 1
    END IF
    Box 419, 176, 115, 14, 15, 8, 7, 0
    Px% = FPRINT%(0, " earby Ships", 431, 180, 6, 7, 8)
    Px% = FPRINT%(0, "N", 430, 180, 0, 7, 8)
  END SELECT
  LINE (4, 336)-(634, 344), 9, BF
END SUB

' Save the terminal while the map is up.
SUB ViewMap (Pic%(), Game$)
  IF Exists%(Game$ + ".SCT") THEN
    Row% = CSRLIN
    Col% = POS(0)
    Effect 7
    IF Row% > 24 THEN
      Y% = Row% * 8
      Y% = Y% - 192
    END IF
    Picture "S", "temp", 0, Y%, Pic%()
    StarMap Game$
    RestoreScreen Pic%(), Y%
    LOCATE Row%, Col%
    IF CarrierLost% <> 1 AND MenuNo% = 1 THEN
      MenuNo% = 0
      Transmit "D"
      IF Version% = 0 THEN
        Transmit CHR$(13)
      END IF
    END IF
  ELSE
    Message "Unable to map. No sector data found.", 1
  END IF
END SUB

' Find a course using ordinary warps or transwarp.
SUB Route (Game$, Kind%)
  GOSUB AskEnds
  Box 0, 150, 639, 50, 15, 8, 7, 0
  Box 3, 153, 633, 44, 8, 15, 9, 0
  IF Trip$ = "S" THEN
    GOSUB FindFigs
  ELSE
    GameFile$ = Game$ + ".DAT"
    Size% = Sectors% / 5
    REDIM FigsHere$(1 TO Size%)
    GOSUB ShowPath
    IF NOT Exists%(GameFile$) OR Count% = 0 THEN
      GOSUB FindFigs
      Message "No Deployed Fighters Found", 1
    ELSE
      Answer$ = ""
      Hops% = 100
      FindPath AFrom$, Dest$, Hops%
      IF LEFT$(AFrom$, 5) = "    Y" THEN
        Answer$ = "???"
        Hops% = 100
      END IF
      IF Hops% = 0 THEN
        Msg$ = ABORT$
      ELSEIF LEFT$(AFrom$, 5) = "  Not" THEN
        Msg$ = AFrom$
        AFrom$ = ""
      ELSE
        Path$ = AFrom$
        Distance% = Hops%
        LINE (4, 336)-(634, 344), 9, BF
        Px% = FPRINT%(0, "Number of standard warps: ", 390, 337, 14, 9, 8)
        IF Answer$ = "" THEN
          Answer$ = STR$(Hops%)
        END IF
        Px% = FPRINT%(0, Answer$, 598, 337, 0, 9, 8)
        Px% = FPRINT%(0, "Calculating Transwarp Route, please wait..", 10, _
            337, 15, 9, 8)
        FOR I% = 1 TO Count%
          IF FigsHere$(I%) = Dest$ THEN
            Hops% = 1
            I% = Count%
            StartNo% = 1
            Distance% = Hops%
            Path$ = LTRIM$(PathSector$) + "> (Transwarp) > " + Dest$
          END IF
        NEXT I%
        IF StartNo% = 0 THEN
          FOR I% = 1 TO Count%
            AFrom$ = FigsHere$(I%)
            Hops% = Distance%
            FindPath AFrom$, Dest$, Hops%
            IF Hops% <> 0 THEN
              Hops% = Hops% + 1
              IF Hops% < Distance% THEN
                Distance% = Hops%
                Path$ = LTRIM$(PathSector$) + "> (Transwarp) > " + AFrom$
              END IF
            END IF
          NEXT I%
        END IF
        AFrom$ = Path$
        Hops% = Distance%
        GOSUB SplitRouteLine
      END IF
      Ink% = 134
      COLOR Ink%
      LOCATE 22, 7
      PRINT AFrom$
      LOCATE 23, 7
      PRINT Msg$
    END IF
  END IF
  Ink% = 135
  COLOR Ink%
  LOCATE 23, 60
  PRINT "Number of warps:";
  IF Hops% = 100 THEN
    Hops% = 0
  END IF
  Ink% = 137
  COLOR Ink%
  PRINT Hops%
  LINE (4, 336)-(634, 344), 9, BF
  REDIM FigsHere$(1)
  EXIT SUB
FindFigs:
  ' allow a long course when looking for fighters
  Hops% = 100
  FindPath AFrom$, Dest$, Hops%
  GOSUB SplitRouteLine
  IF Hops% = 0 THEN
    Msg$ = "No path found to sector " + Dest$
  END IF
  IF MID$(AFrom$, 16, 1) = "t" THEN
    Msg$ = AFrom$
    AFrom$ = ""
  END IF
  Ink% = 134
  COLOR Ink%
  LOCATE 22, 7
  PRINT AFrom$
  LOCATE 23, 7
  PRINT Msg$
  RETURN
SplitRouteLine:
  ' break a long course to fit the panel
  IF LEN(AFrom$) > 65 THEN
    Msg$ = MID$(AFrom$, 66)
    AFrom$ = LEFT$(AFrom$, 65)
    X% = 64
    IF MID$(AFrom$, 64, 2) <> "> " THEN
      DO WHILE MID$(AFrom$, X%, 2) <> "> "
        X% = X% - 1
      LOOP
      X% = 64 - X%
      Msg$ = RIGHT$(AFrom$, X%) + Msg$
      AFrom$ = LEFT$(AFrom$, 65 - X%)
    END IF
  END IF
  RETURN
AskEnds:
  Px% = FPRINT%(0, _
      "Hit `T' for Transwarp path.   Any other key for Standard path...", 57, _
      337, 14, 9, 8)
  K% = GetKey%(0, 0)
  IF K% = 84 THEN
    Trip$ = "T"
  ELSE
    Trip$ = "S"
  END IF
  DO
    Ask "Enter the starting sector: ", PathSector$, 4, 14, 0, 9, SoundOn%
  LOOP UNTIL SVAL%(PathSector$) > 0 AND SVAL%(PathSector$) <= Sectors%
  DO
    Ask "Enter the ending sector: ", Dest$, 4, 14, 0, 9, SoundOn%
  LOOP UNTIL SVAL%(Dest$) > 0 AND SVAL%(Dest$) <= Sectors%
  Px% = FPRINT%(0, "Please wait while path is calculated...", 150, 337, 14, _
      9, 8)
  DO WHILE LEN(PathSector$) <> 4
    PathSector$ = " " + PathSector$
  LOOP
  AFrom$ = PathSector$
  DO WHILE LEN(Dest$) <> 4
    Dest$ = " " + Dest$
  LOOP
  RETURN
ShowPath:
  IF Kind% = 1 THEN
    FOR Count% = 1 TO 10
      MsgText$ = STR$(Count%)
      DO WHILE LEN(MsgText$) <> 4
        MsgText$ = " " + MsgText$
      LOOP
      FigsHere$(Count%) = MsgText$
    NEXT Count%
    IF Opt$(16) <> "" THEN
      FigsHere$(Count%) = Opt$(16)
    END IF
  END IF
  IF Exists%(GameFile$) THEN
    DO
      MsgText$ = ReadLine$(GameFile$, Done%, Active%)
    LOOP WHILE RIGHT$(MsgText$, 4) <> "ers:"
    MsgText$ = ReadLine$(GameFile$, Done%, Active%)
    MsgText$ = ReadLine$(GameFile$, Done%, Active%)
    DO WHILE MID$(MsgText$, 13, 8) <> "rs Found"
      IF MID$(MsgText$, 18, 5) = "Total" THEN EXIT DO
      Count% = Count% + 1
      IF Count% > Size% THEN
        Count% = Size%
      END IF
      FigsHere$(Count%) = LEFT$(MsgText$, 4)
      MsgText$ = ReadLine$(GameFile$, Done%, Active%)
    LOOP
    DO UNTIL Done%
      Answer$ = ReadLine$(GameFile$, Done%, Active%)
    LOOP
  END IF
  RETURN
END SUB

' Trace the tunnels leading into dead ends.
SUB DeadEnds (Game$)
  CONST FirstS = 1
  REDIM ExitTo(FirstS TO Sectors%) AS STRING * 4
  CONST WarpStart = 6
  CONST WarpWidth = 4
  Px% = FPRINT%(0, "Now creating .END file." + VIEWI$, 76, 337, 15, 9, 8)
  SLEEP 1
  FOR Sector% = 1 TO Sectors%
    GET #9, Sector%, SectRec
    Warps$ = RTRIM$(MID$(SectRec, WarpStart, 29))
    IF LEFT$(Warps$, WarpWidth) <> "   0" THEN
      Size% = LEN(Warps$)
      IF Size% = 4 THEN
        ExitTo(Sector%) = Warps$
      END IF
    END IF
  NEXT Sector%
  Size% = FREEFILE
  ReadFigs Game$, HaveFigs%, Fighters%()
  ' keep the tunnel list on disk until the search is over
  OPEN "o", #Size%, "TWTERM" + ".TMP"
  FOR Sector% = 1 TO Sectors%
    IF SVAL%(ExitTo(Sector%)) <> 0 THEN
      DepthNo% = 1
      Prev% = Sector%
      Here% = SVAL%(ExitTo(Sector%))
      GET #9, Here%, SectRec
      Warps$ = RTRIM$(MID$(SectRec, 6, 29))
      IF LEN(Warps$) = 4 THEN
        Warps$ = Warps$ + STRING$(10, " ")
      END IF
      DO WHILE LEN(Warps$) <= 9
        NextA% = SVAL%(LEFT$(Warps$, 4))
        NextB% = SVAL%(MID$(Warps$, 6, 4))
        IF NextA% <> Prev% AND NextB% <> Prev% THEN
          ExitTo(Sector%) = ""
          EXIT DO
        END IF
        IF NextB% = 0 THEN
          ExitTo(Sector%) = ""
          EXIT DO
        END IF
        DepthNo% = DepthNo% + 1
        IF NextA% <> Prev% THEN
          Prev% = Here%
          Here% = NextA%
        ELSE
          Prev% = Here%
          Here% = NextB%
        END IF
        GET #9, Here%, SectRec
        Warps$ = RTRIM$(MID$(SectRec, 6, 29))
      LOOP
      IF VAL(ExitTo(Sector%)) <> 0 THEN
        Warps$ = LTRIM$(STR$(Sector%))
        DO WHILE LEN(Warps$) <> 4
          Warps$ = " " + Warps$
        LOOP
        GET #9, Sector%, SectRec
        TypeNo$ = RIGHT$(SectRec, 1)
        IF HaveFigs% = 1 THEN
          IF 1 = Fighters%(Sector%) THEN
            Mark$ = "F"
          ELSE
            Mark$ = " "
          END IF
        ELSE
          Mark$ = " "
        END IF
        PRINT #Size%, LTRIM$(STR$(DepthNo%)) + "-(" + TypeNo$ + ") " + _
            Warps$ + Mark$
        Count% = Count% + 1
      END IF
    END IF
  NEXT Sector%
  CLOSE #Size%
  IF Count% = 0 THEN
    Message "No Data Found!", 1
  ELSE
    FileName$ = Game$ + ".END"
    DepthNo% = 0
    Warps$ = ""
    LINE (4, 336)-(634, 344), 9, BF
    Px% = FPRINT%(0, "Number of Dead-Ends found: " + STR$(Count%), 199, 337, _
        14, 9, 8)
    Size% = FREEFILE
    OPEN "o", #Size%, FileName$
    F% = FREEFILE
    OPEN "I", #F%, "TWTERM" + ".TMP"
    I% = 1
    PRINT #Size%, DATE$; "   Total:"; Count%
    PRINT #Size%, _
  "# of Sectors in Tunnel - (Port Class)  Sector #      F = Fighter present"
    PRINT #Size%, " "
    FOR Sector% = 1 TO Count%
      LINE INPUT #F%, Text$
      Warps$ = Warps$ + "    " + Text$
      DepthNo% = DepthNo% + 1
      IF DepthNo% = 4 THEN
        PRINT #Size%, Warps$
        Warps$ = ""
        DepthNo% = 0
      END IF
    NEXT Sector%
    IF Warps$ <> "" THEN
      PRINT #Size%, Warps$
    END IF
    SLEEP 1
  END IF
  CLOSE #Size%, #F%
  IF Exists%("TWTERM" + ".TMP") THEN
    KILL "TWTERM" + ".TMP"
  END IF
  REDIM ExitTo(1) AS STRING * 4
END SUB

' Work outwards from the starting sector.
SUB FindPath (Src$, Dst$, Hops%)
  REDIM Map%(1 TO Sectors%)
  Sec% = SVAL%(Src$)
  ' mark the starting sector so we won't come back to it
  Map%(Sec%) = 1
  N% = 1
  Max% = Hops%
  Hops% = 0
  GET #9, Sec%, SectRec
  Warp$ = MID$(SectRec, 6, 4)
  IF Warp$ = "   0" THEN
    Src$ = "    You have not explored " + Src$
  ELSE
    ' keep only one hop in memory at a time
    ReadF$ = "twtester"
    Temp$ = "twtemp"
    F% = FREEFILE
    OPEN "o", #F%, ReadF$
    PRINT #F%, Src$
    CLOSE #F%
    Src$ = ""
    DO
      Sec% = 0
      ' stop at the caller's limit
      Hops% = Hops% + 1
      IF Max% <= Hops% THEN
        Sec% = 1
        EXIT DO
      END IF
      F% = FREEFILE
      OPEN "o", #F%, Temp$
      DO
        Rec$ = ReadLine$(ReadF$, Done%, Live%)
        IF Done% THEN EXIT DO
        IF Rec$ = "" THEN
          Src$ = "  Not enough data found to create path!"
          Hops% = 0
          EXIT DO
        END IF
        N% = 6
        ' the last number on the line is the next sector to try
        CurId% = SVAL%(RIGHT$(Rec$, 4))
        GET #9, CurId%, SectRec
        FOR I% = 1 TO 6
          Warp$ = MID$(SectRec, N%, 4)
          ToSec% = VAL(Warp$)
          IF ToSec% = 0 THEN
            I% = 6
            Rec$ = ""
          ELSE
            IF Map%(ToSec%) = 1 THEN GOTO StepUp
            Map%(ToSec%) = 1
            Tmp$ = Rec$ + ">" + Warp$
            IF Dst$ = Warp$ THEN
              Src$ = LTRIM$(Tmp$)
              DO
                Length% = LEN(Src$)
                ToSec% = INSTR(Src$, ">")
                Text$ = Text$ + LEFT$(Src$, ToSec%) + " "
                Src$ = LTRIM$(RIGHT$(Src$, Length% - ToSec%))
                IF ToSec% = 0 THEN
                  Src$ = Text$ + Src$
                ELSE
                  Sec% = 1
                END IF
              LOOP WHILE ToSec% <> 0
              DO
                Rec$ = ReadLine$(ReadF$, Done%, Live%)
              LOOP UNTIL Done%
              I% = 6
            ELSE
              Sec% = 1
              PRINT #F%, Tmp$
            END IF
          END IF
StepUp:
          ' step over the space between destinations
          N% = N% + 5
        NEXT I%
      LOOP WHILE Dst$ <> Warp$
      CLOSE #F%
      IF Hops% = 0 OR Sec% = 0 THEN EXIT DO
      ' read the new courses on the next pass
      SWAP ReadF$, Temp$
    LOOP WHILE Dst$ <> Warp$
    IF Sec% = 0 THEN
      Hops% = 0
    END IF
    IF Exists%(Temp$) THEN
      KILL Temp$
    END IF
    IF Exists%(ReadF$) THEN
      KILL ReadF$
    END IF
  END IF
END SUB

' Read the six warp levels for this sector.
SUB LoadLevels (Game$, Flag%)
  FOR Level% = 1 TO 6
    SELECT CASE Level%
    CASE 1
      File$ = Game$ + ".LV1"
    CASE 2
      File$ = Game$ + ".LV2"
    CASE 3
      File$ = Game$ + ".LV3"
    CASE 4
      File$ = Game$ + ".LV4"
    CASE 5
      File$ = Game$ + ".LV5"
    CASE 6
      File$ = Game$ + ".LV6"
    END SELECT
    IF Exists%(File$) THEN
      Choices "Now Loading: " + File$, 14, 9, 0, 0
      Done% = 0
      Active% = 0
      DO
        DataIn$ = ReadLine$(File$, Done%, Active%)
        Gap% = INSTR(DataIn$, ">")
      LOOP UNTIL Gap% > 0 AND Gap% < 9
      IF LEFT$(DataIn$, 1) <> "]" THEN
        DataIn$ = "]" + DataIn$
      END IF
      DO
        Rec$ = ReadLine$(File$, Done%, Active%)
        IF LEFT$(Rec$, 1) <> "]" THEN
          GOSUB PickType
        END IF
        DataIn$ = LTRIM$(MID$(DataIn$, 2))
        N% = 1
        DO
          GOSUB More
        LOOP WHILE N% <> 0
        IF Done% THEN EXIT DO
        N% = 1
        IF Rec$ <> "" THEN
          DataIn$ = Rec$
        ELSE
          DataIn$ = ReadLine$(File$, Done%, Active%)
        END IF
        IF LEFT$(DataIn$, 2) = "]*" THEN
          DO
            DataIn$ = ReadLine$(File$, Done%, Active%)
          LOOP WHILE ASC(DataIn$) <> 93
        END IF
      LOOP UNTIL Done%
    END IF
  NEXT Level%
  IF Flag% = 2 THEN
    File$ = Game$ + ".WRP"
    IF Exists%(File$) THEN
      KILL File$
    END IF
    CLOSE #5
    OPEN "o", #5, File$
    FOR Level% = 1 TO Sectors%
      GET #9, Level%, SectRec
      IF MID$(SectRec, 36, 1) <> "P" THEN
        SectRec = LEFT$(SectRec, 35)
        PUT #9, Level%, SectRec
      END IF
      PRINT #5, SectRec
    NEXT Level%
    CLOSE #5
  END IF
  LINE (4, 336)-(634, 344), 9, BF
  EXIT SUB
More:
  Gap% = INSTR(2, DataIn$, " ")
  IF Gap% = 0 THEN
    Gap% = LEN(DataIn$) + 1
  END IF
  IF ASC(DataIn$) = 40 THEN
    S% = SVAL%(MID$(DataIn$, 2, Gap% - 3))
  ELSE
    S% = SVAL%(LEFT$(DataIn$, Gap% - 1))
  END IF
  DataIn$ = LTRIM$(MID$(DataIn$, Gap% + 2))
  Gap% = INSTR(3, DataIn$, ">")
  IF Gap% <> 0 THEN
    IF ASC(DataIn$) <> 40 THEN
      ToId$ = LEFT$(DataIn$, Gap% - 1)
    ELSE
      ToId$ = MID$(DataIn$, 2, Gap% - 4) + " "
    END IF
  ELSE
    IF DataIn$ <> "" THEN
      IF ASC(DataIn$) <> 40 THEN
        ToId$ = DataIn$ + " "
      ELSE
        ToId$ = MID$(DataIn$, 2, LEN(DataIn$) - 2) + " "
      END IF
    ELSE
      S% = 0
    END IF
    N% = 0
  END IF
  Gap% = INSTR(ToId$, ")")
  IF Gap% <> 0 THEN
    ToId$ = LEFT$(ToId$, Gap% - 1) + " "
  END IF
  DO WHILE LEN(ToId$) <= 4
    ToId$ = " " + ToId$
  LOOP
  IF S% <> 0 THEN
    GET #9, S%, SectRec
    Gap% = INSTR(6, SectRec, ToId$)
    IF Gap% = 0 THEN
      IF MID$(SectRec, 6, 4) = "   0" THEN
        WriteRec$ = LEFT$(SectRec, 4) + " " + ToId$
      ELSE
        WriteRec$ = RTRIM$(LEFT$(SectRec, 35)) + " " + ToId$
      END IF
      SectRec = WriteRec$
      PUT #9, S%, SectRec
    END IF
  END IF
  RETURN
PickType:
  ' tell the survey sections apart by their headings
  SELECT CASE LEFT$(Rec$, 2)
  CASE "Le"
    DO WHILE Gap% = 0
      Rec$ = ReadLine$(File$, Done%, Active%)
      Gap% = INSTR(3, Rec$, ">")
    LOOP
    IF LEFT$(Rec$, 1) <> "]" THEN
      Rec$ = "]" + Rec$
    END IF
  CASE ELSE
    DataIn$ = DataIn$ + " " + Rec$
    Rec$ = ""
  END SELECT
  RETURN
END SUB

' Rebuild the sector file from the survey.
SUB ResetData (Game$)
  CLOSE #9
  Percent% = 0
  File$ = Game$ + ".SCT"
  LINE (4, 336)-(634, 344), 9, BF
  Px% = FPRINT%(0, "Database Now Being Reset - Please wait...", 159, 337, 14, _
      9, 8)
  ' allow for the return and line feed after each record
  OPEN Game$ + ".SCT" FOR RANDOM AS #9 LEN = 39
  FOR Px% = 1 TO 39
    Size& = Sectors% + Size&
  NEXT Px%
  Size& = Size&
  Used& = LOF(9)
  CLOSE #9
  IF Used& <> Size& THEN
    KILL Game$ + ".SCT"
    OPEN "O", #9, Game$ + ".SCT"
    FOR I% = 1 TO Sectors%
      Sect$ = LTRIM$(STR$(I%))
      DO WHILE LEN(Sect$) <> 4
        Sect$ = " " + Sect$
      LOOP
      SectRec = Sect$ + "    0" + STRING$(27, " ")
      PRINT #9, SectRec
    NEXT I%
    CLOSE #9
    Percent% = 0
  ELSE
    OPEN Game$ + ".SCT" FOR RANDOM AS #9 LEN = 39
    FOR I% = 1 TO Sectors%
      ' use the sector number as the record number
      GET #9, I%, SectRec
      Px% = SVAL%(MID$(SectRec, 6, 4))
      IF Px% <> 0 THEN
        Percent% = Percent% + 1
      END IF
    NEXT I%
    CLOSE #9
  END IF
  Percent% = Percent% / Sectors% * 100
  OPEN Game$ + ".SCT" FOR RANDOM AS #9 LEN = 39
  FOR I% = 1 TO 3
    HomeId% = Home%(I%)
    IF HomeId% > 0 THEN
      IF Sectors% < HomeId% THEN
        BadSize Game$
      END IF
      GET #9, HomeId%, SectRec
      SectRec = LEFT$(SectRec, 35) + "P0"
      PUT #9, HomeId%, SectRec
    END IF
  NEXT I%
  File$ = Game$ + ".PRT"
  IF Exists%(File$) THEN
    IF Version% > 0 THEN
      HomeId% = FREEFILE
      OPEN "I", #HomeId%, File$
      LINE INPUT #HomeId%, Rec$
      CLOSE #HomeId%
      IF LEFT$(Rec$, 1) <> "F" THEN
        FormatPorts Game$
      END IF
    END IF
    DO
      N% = N% + 1
      Rec$ = ReadLine$(File$, Done%, Live%)
      IF Done% THEN EXIT DO
      HomeId% = SVAL%(LEFT$(Rec$, 4))
      IF HomeId% > 0 THEN
        IF Sectors% < HomeId% THEN
          BadSize Game$
        END IF
        GOSUB Save
        GET #9, HomeId%, SectRec
        SectRec = LEFT$(SectRec, 35) + ClsNo$
        PUT #9, HomeId%, SectRec
      END IF
    LOOP
  END IF
  LINE (4, 336)-(634, 344), 9, BF
  IF Rows% = 24 THEN
    Row% = CSRLIN
    Col% = POS(0)
    LINE (127, 270)-(167, 280), 3, BF
    Ink% = 141
    COLOR Ink%
    LOCATE 35, 16
    PRINT USING "####%"; Percent%
    LOCATE Row%, Col%
  END IF
  CLOSE #9
  OPEN Game$ + ".SCT" FOR RANDOM AS #9 LEN = 39
  EXIT SUB
Save:
  IF MID$(Rec$, 6, 1) = "-" THEN
    IF MID$(Rec$, 18, 1) = "-" THEN
      IF MID$(Rec$, 30, 1) = "-" THEN
        ClsNo$ = "P8"
      ELSE
        ClsNo$ = "P1"
      END IF
    ELSEIF MID$(Rec$, 30, 1) = "-" THEN
      ClsNo$ = "P2"
    ELSE
      ClsNo$ = "P6"
    END IF
  ELSEIF MID$(Rec$, 6, 1) = " " THEN
    IF MID$(Rec$, 18, 1) = "-" THEN
      IF MID$(Rec$, 30, 1) = "-" THEN
        ClsNo$ = "P3"
      ELSE
        ClsNo$ = "P5"
      END IF
    ELSEIF MID$(Rec$, 30, 1) = "-" THEN
      ClsNo$ = "P4"
    ELSE
      ClsNo$ = "P7"
    END IF
  ELSE
    ClsNo$ = ""
  END IF
  RETURN
END SUB

' Find sectors with deployed fighters.
SUB ReadFigs (Game$, Have%, Map%())
  File$ = Game$ + ".DAT"
  Have% = 0
  IF Exists%(File$) THEN
    Tag$ = "ighters:"
    DO
      Rec$ = ReadLine$(File$, Done%, Active%)
    LOOP UNTIL RIGHT$(Rec$, 8) = Tag$ OR Done%
    IF RIGHT$(Rec$, 8) = Tag$ THEN
      ' keep a flag for each sector with fighters
      REDIM Map%(1 TO Sectors%)
      FoundFigs% = 1
      DO
        Rec$ = ReadLine$(File$, Done%, Active%)
        Sec% = VAL(LEFT$(Rec$, 4))
        IF Sec% <> 0 THEN
          Map%(Sec%) = 1
          Have% = 1
        END IF
      LOOP UNTIL RIGHT$(Rec$, 8) = "--------" OR Done%
      IF NOT Done% THEN
        DO
          Rec$ = ReadLine$(File$, Done%, Active%)
        LOOP UNTIL Done%
      END IF
    END IF
  END IF
END SUB

' Add a sector, warp or port file to this game.
SUB MergeData (Spec$, Game$)
  LINE (4, 336)-(634, 344), 9, BF
  Dot% = INSTR(Spec$, ".")
  IF Dot% = 0 THEN
    Message "Need to specify a .SCT, .PRT, or .WRP file extension", 1
  ELSE
    Xtyp$ = UCASE$(MID$(Spec$, Dot% + 1, 3))
    IF Xtyp$ = "WRP" OR Xtyp$ = "SCT" THEN
      IF Game$ + ".SCT" <> Spec$ THEN
        PxZ% = FPRINT%(0, "Data Now Being Merged - Please wait...", 171, 337, _
            15, 9, 8)
        DO
          FileRec$ = ReadLine$(Spec$, Done%, Active%)
          SectorText$ = LEFT$(FileRec$, 5)
          FileRec$ = RTRIM$(MID$(FileRec$, 6, 30))
          Sector% = SVAL%(SectorText$)
          IF Sector% = 0 THEN EXIT DO
          GET #9, Sector%, SectRec
          IF MID$(SectRec, 6, 4) = "   0" THEN
            SectRec = SectorText$ + FileRec$
            PUT #9, Sector%, SectRec
          ELSE
            Routes$ = RTRIM$(MID$(SectRec, 6, 30))
            Found% = 0
            DO
              Xtyp$ = LEFT$(FileRec$, 4)
              FileRec$ = MID$(FileRec$, 6)
              Dot% = INSTR(Routes$, Xtyp$)
              IF Dot% = 0 THEN
                Routes$ = Routes$ + " " + Xtyp$
                Found% = 1
              END IF
            LOOP WHILE FileRec$ <> ""
            IF Found% = 1 THEN
              SectRec = SectorText$ + Routes$
              PUT #9, Sector%, SectRec
            END IF
          END IF
        LOOP WHILE Sector% <> Sectors%
      END IF
      LINE (4, 336)-(634, 344), 9, BF
    ELSEIF Xtyp$ = "PRT" THEN
      File$ = Game$ + ".PRT"
      IF NOT Exists%(File$) THEN
        Dot% = FREEFILE
        OPEN "o", #Dot%, File$
        DO
          FileRec$ = ReadLine$(Spec$, Done%, Active%)
          PRINT #Dot%, FileRec$
        LOOP UNTIL Done%
      ELSE
        F% = FREEFILE
        OPEN "i", #F%, File$
        DO
          FileRec$ = ReadLine$(Spec$, Done%, Active%)
          OldSector% = SVAL%(LEFT$(FileRec$, 4))
        LOOP UNTIL OldSector% > 0 OR Done%
        DO
          LINE INPUT #F%, OldRecText$
          NewSector% = SVAL%(LEFT$(OldRecText$, 4))
        LOOP UNTIL NewSector% > 0 OR EOF(F%)
        IF EOF(F%) OR Done% THEN
          Message "Corrupted Data Files", 1
          CLOSE #F%
        ELSE
          Dot% = FREEFILE
          ' use a work file while combining the two lists
          OPEN "o", #Dot%, Game$ + ".TMP"
          DO
            IF NewSector% <= OldSector% THEN
              PRINT #Dot%, OldRecText$
              IF NewSector% = OldSector% THEN
                FileRec$ = ReadLine$(Spec$, Done%, Active%)
                OldSector% = SVAL%(LEFT$(FileRec$, 4))
              END IF
              LINE INPUT #F%, OldRecText$
              NewSector% = SVAL%(LEFT$(OldRecText$, 4))
            ELSEIF NewSector% > OldSector% THEN
              PRINT #Dot%, FileRec$
              FileRec$ = ReadLine$(Spec$, Done%, Active%)
              OldSector% = SVAL%(LEFT$(FileRec$, 4))
            END IF
          LOOP UNTIL EOF(F%) OR Done%
          IF Done% THEN
            IF NOT EOF(F%) THEN
              DO
                LINE INPUT #F%, OldRecText$
                PRINT #Dot%, OldRecText$
              LOOP UNTIL EOF(F%)
            END IF
          ELSE
            DO
              FileRec$ = ReadLine$(Spec$, Done%, Active%)
              PRINT #Dot%, FileRec$
            LOOP UNTIL Done%
          END IF
          CLOSE #Dot%
          CLOSE #F%
          KILL File$
          NAME Game$ + ".TMP" AS File$
        END IF
        LINE (4, 336)-(634, 344), 9, BF
      END IF
    END IF
  END IF
END SUB

' List ports up to six hops away.
SUB NearPorts (Game$)
  Limit% = 700
  REDIM Trips$(1 TO Limit%)
  DO
    Ask "Enter a starting sector:", UserSect$, 4, 14, 0, 9, SoundOn%
  LOOP UNTIL SVAL%(UserSect$) > 0 AND SVAL%(UserSect$) <= Sectors%
  DO WHILE LEN(UserSect$) <> 4
    UserSect$ = " " + UserSect$
  LOOP
  Px% = FPRINT%(0, "Enter distance (max 6) :", 157, 337, 14, 9, 8)
  Ink% = 137
  DO
    Within$ = InputText$(1, 43, 48, Ink%, 370)
    Max% = SVAL%(Within$)
  LOOP UNTIL Max% < 7 AND Max% > 0
  Box 0, 130, 639, 70, 15, 8, 7, 0
  GOSUB ShowList
  GOSUB StartList
  LINE (4, 336)-(634, 344), 9, BF
  REDIM Chart%(1 TO Sectors%)
  File$ = Game$ + ".BST"
  IF Exists%(File$) THEN
    Rec$ = ReadLine$(File$, Done%, Active%)
    Rec$ = ReadLine$(File$, Done%, Active%)
    IF LEFT$(Rec$, 4) <> "Best" THEN
      Rec$ = ReadLine$(File$, Done%, Active%)
      DO
        Rec$ = ReadLine$(File$, Done%, Active%)
        Sec% = SVAL%(MID$(Rec$, 14, 4))
        IF Sec% <> 0 THEN
          Chart%(Sec%) = 1
        END IF
        Sec% = SVAL%(MID$(Rec$, 21, 4))
        IF Sec% <> 0 THEN
          Chart%(Sec%) = 1
        END IF
        Sec% = SVAL%(MID$(Rec$, 52, 4))
        IF Sec% <> 0 THEN
          Chart%(Sec%) = 1
        END IF
        Sec% = SVAL%(MID$(Rec$, 59, 4))
        IF Sec% <> 0 THEN
          Chart%(Sec%) = 1
        END IF
      LOOP UNTIL Done%
    ELSE
      DO
        Rec$ = ReadLine$(File$, Done%, Active%)
      LOOP UNTIL Done%
    END IF
  END IF
  ReadFigs Game$, HaveFigs%, Fighters%()
  Count% = 0
  Text$ = ""
  DO
    Count% = Count% + 1
    IF RIGHT$(Trips$(Count%), 1) <> ":" THEN
      Trips$(Count%) = Trips$(Count%) + ":"
    END IF
    Sec% = LEN(Trips$(Count%))
    IF Sec% < 10 THEN
      Trips$(Count%) = ""
    ELSE
      Here% = SVAL%(LEFT$(Trips$(Count%), 4))
      Text$ = "  "
      IF 1 = Chart%(Here%) THEN
        Text$ = " P"
      END IF
      IF HaveFigs% = 1 THEN
        IF 1 = Fighters%(Here%) THEN
          Text$ = Text$ + "F"
        ELSE
          Text$ = Text$ + " "
        END IF
      ELSE
        Text$ = Text$ + " "
      END IF
      IF 1 = Bust%(Here%) THEN
        Text$ = Text$ + "B"
      ELSE
        Text$ = Text$ + " "
      END IF
      Trips$(Count%) = Trips$(Count%) + Text$
    END IF
    IF Trips$(Count% + 1) = "" THEN EXIT DO
  LOOP
  X% = 5
  Y% = 20
  N% = 0
  Ink% = 134
  COLOR Ink%
  FOR Here% = 1 TO Count%
    IF Trips$(Here%) <> "" THEN
      LOCATE Y%, X%
      PRINT Trips$(Here%)
      N% = N% + 1
      IF X% > 60 THEN
        Y% = Y% + 1
        X% = -14
      END IF
      X% = X% + 19
      IF N% = 19 THEN
        N% = 0
        COLOR 11, 0
        LOCATE 24, 67
        PRINT "<MORE>"
        DO
        LOOP WHILE INKEY$ = ""
        GOSUB ShowList
        Y% = 20
        COLOR Ink%
        X% = 5
      END IF
    END IF
  NEXT Here%
  ERASE Trips$
  REDIM Chart%(1)
  REDIM Fighters%(1)
  UserKey$ = INKEY$
  Message "All Done!", 0
  EXIT SUB
ShowList:
  Box 3, 133, 633, 64, 8, 15, 9, 0
  Px% = FPRINT%(0, "Sector-Class-HowFarAway", 11, 138, 0, 9, 8)
  Px% = FPRINT%(0, "P = Paired-Port   B = Busted Port   F = Fighter", 250, _
      138, 14, 9, 8)
  RETURN
StartList:
  REDIM Chart%(1 TO Sectors%)
  ' leave the starting point out of the next search
  Chart%(SVAL%(UserSect$)) = 1
  Trips$(1) = UserSect$
  Start% = 1
  FOR Hop% = 1 TO Max%
    FOR Sec% = 1 TO Start%
      IF RIGHT$(Trips$(Sec%), 1) <> ":" THEN
        AtPort$ = LEFT$(Trips$(Sec%), 4)
        Gap% = 6
        GET #9, SVAL%(AtPort$), SectRec
        AtSector$ = SectRec
        FOR Here% = 1 TO 6
          Within$ = MID$(AtSector$, Gap%, 4)
          Miles% = VAL(Within$)
          IF Miles% = 0 THEN
            Here% = 6
          ELSE
            IF 1 <> Chart%(Miles%) THEN
              Chart%(Miles%) = 1
              Start% = Start% + 1
              GET #9, Miles%, SectRec
              Tag$ = RIGHT$(SectRec, 1)
              SELECT CASE Tag$
              CASE "1"
                Tag$ = "BBS"
              CASE "2"
                Tag$ = "BSB"
              CASE "3"
                Tag$ = "SBB"
              CASE "4"
                Tag$ = "SSB"
              CASE "5"
                Tag$ = "SBS"
              CASE "6"
                Tag$ = "BSS"
              CASE "7"
                Tag$ = "SSS"
              CASE "8"
                Tag$ = "BBB"
              END SELECT
              Trips$(Start%) = Within$ + "-" + Tag$ + "-" + LTRIM$(STR$(Hop%))
            END IF
            Gap% = Gap% + 5
          END IF
        NEXT Here%
        Trips$(Sec%) = Trips$(Sec%) + ":"
      END IF
    NEXT Sec%
  NEXT Hop%
  RETURN
END SUB

' Look for warps with no way back.
SUB OneWays (Game$)
  Px% = FPRINT%(0, "Now creating .ONE file." + VIEWI$, 76, 337, 15, 9, 8)
  SLEEP 1
  File$ = Game$ + ".TMP"
  F% = FREEFILE
  OPEN "O", #F%, File$
  FOR Sec% = 1 TO Sectors%
    GET #9, Sec%, SectRec
    IF SVAL%(MID$(SectRec, 6, 4)) <> 0 THEN
      Paths$ = MID$(SectRec, 6, 30)
      Num$ = LTRIM$(STR$(Sec%)) + " "
      DO WHILE LEN(Num$) <> 5
        Num$ = " " + Num$
      LOOP
      FOR I% = 1 TO 6
        ToID$ = LEFT$(Paths$, 4)
        IF ToID$ <> "    " THEN
          Paths$ = MID$(Paths$, 6)
          ToSec% = SVAL%(ToID$)
          GET #9, ToSec%, SectRec
          IF MID$(SectRec, 6, 4) <> "   0" THEN
            Hit% = INSTR(6, SectRec, Num$)
            IF Hit% = 0 THEN
              N% = N% + 1
              PRINT #F%, Num$ + "-> " + ToID$
            END IF
          END IF
        ELSE
          I% = 6
        END IF
      NEXT I%
    END IF
  NEXT Sec%
  CLOSE #F%
  LINE (4, 336)-(634, 344), 9, BF
  Cap$ = "Number of One-Ways found: "
  Px% = FPRINT%(0, Cap$ + STR$(N%), 199, 337, 14, 9, 8)
  File$ = Game$ + ".TMP"
  OPEN "I", #F%, File$
  Dest$ = Game$ + ".ONE"
  OutF% = FREEFILE
  OPEN "O", #OutF%, Dest$
  Col% = 0
  PRINT #OutF%, Cap$ + STR$(N%)
  FOR Sec% = 1 TO N%
    LINE INPUT #F%, Paths$
    Word$ = Word$ + Paths$ + "     "
    Col% = Col% + 1
    IF Col% = 4 THEN
      PRINT #OutF%, Word$
      Col% = 0
      Word$ = ""
    END IF
  NEXT Sec%
  IF Col% > 0 AND Col% < 4 THEN
    PRINT #OutF%, Word$
  END IF
  CLOSE #F%
  CLOSE #OutF%
  KILL File$
  SLEEP 1
END SUB

' Compare this survey with the last port list.
SUB PortChanges (Game$)
  Cur$ = Game$ + ".PRT"
  Bak$ = Game$ + ".OLD"
  IF Exists%(Bak$) AND Exists%(Cur$) THEN
    LINE (4, 336)-(634, 344), 9, BF
    Px% = FPRINT%(0, "Now creating .CHG file." + VIEWI$, 120, 337, 15, 9, 8)
    SLEEP 1
    REDIM Prev%(1 TO Sectors%)
    REDIM Used%(1 TO Sectors%)
    F% = FREEFILE
    OPEN "I", #F%, Bak$
    DO
      Entry$ = ReadLine$(Cur$, Done%, Active%)
    LOOP WHILE VAL(LEFT$(Entry$, 4)) <= 0
    DO
      LINE INPUT #F%, DataIn$
    LOOP WHILE VAL(LEFT$(DataIn$, 4)) <= 0
    DO
      GOSUB Check
      IF LEFT$(Entry$, 4) <> LEFT$(DataIn$, 4) THEN
        IF LEFT$(Entry$, 4) > LEFT$(DataIn$, 4) THEN
          Prev%(SVAL%(LEFT$(DataIn$, 4))) = 20
          LINE INPUT #F%, DataIn$
        ELSE
          Prev%(SVAL%(LEFT$(Entry$, 4))) = 10
          Entry$ = ReadLine$(Cur$, Done%, Active%)
        END IF
      ELSE
        Entry$ = ReadLine$(Cur$, Done%, Active%)
        LINE INPUT #F%, DataIn$
      END IF
    LOOP UNTIL EOF(F%) OR Done%
    IF Entry$ = "" AND Done% = 0 THEN
      Entry$ = ReadLine$(Cur$, Done%, Active%)
    END IF
    DO UNTIL EOF(F%) AND Done%
      IF Done% = 0 THEN
        Px% = SVAL%(LEFT$(Entry$, 4))
        IF Px% <> 0 THEN
          Prev%(Px%) = 10
        END IF
        Entry$ = ReadLine$(Cur$, Done%, Active%)
      ELSE
        Px% = SVAL%(LEFT$(DataIn$, 4))
        IF Px% <> 0 THEN
          Prev%(Px%) = 20
        END IF
        LINE INPUT #F%, DataIn$
      END IF
    LOOP
    CLOSE #F%
    F% = FREEFILE
    OPEN "o", #F%, Game$ + ".CHG"
    PRINT #F%, DATE$
    PRINT #F%, "   New Ports   Ports Gone   Upgraded Ports"
    PRINT #F%, STRING$(43, CHR$(205))
    PRINT #F%,
    FOR I% = 1 TO Sectors%
      IF Prev%(I%) = 10 THEN
        PRINT #F%, STRING$(5, CHR$(32)); I%
      ELSEIF Prev%(I%) = 20 THEN
        PRINT #F%, STRING$(17, CHR$(32)); I%
      END IF
      IF 1 = Used%(I%) THEN
        PRINT #F%, STRING$(32, CHR$(32)); I%
      END IF
    NEXT I%
    CLOSE #F%
    LINE (4, 336)-(634, 344), 9, BF
  ELSE
    Message "No Files To Compare!", 1
  END IF
  ERASE Used%
  ERASE Prev%
  EXIT SUB
Check:
  ' check the product columns before taking the port number
  IF MID$(Entry$, 7, 1) <> " " OR MID$(Entry$, 19, 1) <> " " OR MID$(Entry$, _
      31, 1) <> " " THEN
    I% = SVAL%(LEFT$(Entry$, 4))
    IF I% <> 0 THEN
      Used%(I%) = 1
    END IF
  END IF
  RETURN
END SUB

' Locate trading pairs and show goods on hand.
SUB PortPairs (Game$)
  Max% = Sectors% / 10
  Half% = Max% / 2
  REDIM Style(1 TO 9) AS STRING * 7
  REDIM OrigB(1 TO Max%) AS STRING * 5
  REDIM OrigA(1 TO Max%) AS STRING * 5
  REDIM DestB(1 TO Half%) AS STRING * 5
  REDIM DestA(1 TO Half%) AS STRING * 5
  REDIM Types$(1 TO Half%)
  REDIM Rules(1 TO 5) AS STRING * 2
  Style(1) = " [BBS] "
  Style(2) = " [BSB] "
  Style(3) = " [SBB] "
  Style(4) = " [SSB] "
  Style(5) = " [SBS] "
  Style(6) = " [BSS] "
  Style(7) = " [SSS] "
  Style(8) = " [BBB] "
  Style(9) = Style(8)
  PxZ% = FPRINT%(0, "Choose type:", 12, 337, 14, 9, 8)
  PxZ% = FPRINT%(0, _
      "  > -SB-BS    > S-BB-S    > SB-BS-    > --B--B    > --S--S", 114, _
      337, 0, 9, 8)
  FOR I% = 169 TO 600 STEP 104
    PxZ% = FPRINT%(0, "", I%, 337, 7, 9, 8)
  NEXT I%
  PxZ% = FPRINT%(0, "1", 120, 337, 15, 9, 8)
  PxZ% = FPRINT%(0, "2", 224, 337, 15, 9, 8)
  PxZ% = FPRINT%(0, "3", 328, 337, 15, 9, 8)
  PxZ% = FPRINT%(0, "4", 432, 337, 15, 9, 8)
  PxZ% = FPRINT%(0, "5", 536, 337, 15, 9, 8)
  DO
    PairType% = SVAL%(INKEY$)
  LOOP UNTIL PairType% > 0 AND PairType% < 6
  LINE (4, 336)-(634, 344), 9, BF
  IF PairType% = 1 THEN
    Types$(1) = "1245"
  END IF
  IF PairType% = 2 THEN
    Types$(1) = "1346"
  END IF
  IF PairType% = 3 THEN
    Types$(1) = "3265"
  END IF
  IF PairType% = 4 THEN
    Types$(1) = "3284"
  END IF
  IF PairType% = 5 THEN
    Types$(1) = "1675"
  END IF
  FOR I% = 1 TO 5
    Rules(I%) = MID$(Types$(1), I%, 1)
  NEXT I%
  Types$(1) = ""
  IF Sectors% > 2999 THEN
    PxZ% = FPRINT%(0, _
    "Due to size of universe, this could take some time. Please be patient!", _
      40, 337, 15, 9, 8)
  ELSE
    PxZ% = FPRINT%(0, "Please wait while data is processed!", 176, 337, 15, _
        9, 8)
  END IF
  FOR I% = 1 TO Sectors%
    GET #9, I%, SectRec
    ClassNo$ = RIGHT$(SectRec, 1)
    IF ClassNo$ <> " " THEN
      IF ClassNo$ <> "0" THEN
        Text$ = LEFT$(SectRec, 5)
        ClassNo$ = ClassNo$ + CHR$(32)
        IF Rules(1) = ClassNo$ THEN
          CountA% = CountA% + 1
          IF CountA% > Max% THEN
            CountA% = Max%
          END IF
          OrigB(CountA%) = Text$
        ELSEIF Rules(2) = ClassNo$ THEN
          CountB% = CountB% + 1
          IF CountB% > Max% THEN
            CountB% = Max%
          END IF
          OrigA(CountB%) = Text$
        ELSEIF Rules(3) = ClassNo$ THEN
          CountC% = CountC% + 1
          IF CountC% > Half% THEN
            CountC% = Half%
          END IF
          DestB(CountC%) = Text$
        ELSEIF Rules(4) = ClassNo$ THEN
          CountD% = CountD% + 1
          IF CountD% > Half% THEN
            CountD% = Half%
          END IF
          DestA(CountD%) = Text$
        END IF
      END IF
    END IF
  NEXT I%
  Found% = 0
  ClassNo$ = ""
  ERASE Rules
  IF CountB% <> 0 THEN
    FOR J% = 1 TO CountB%
      GET #9, SVAL%(OrigA(J%)), SectRec
      ClassNo$ = MID$(SectRec, 6, 30)
      FOR I% = 1 TO CountA%
        IF INSTR(ClassNo$, OrigB(I%)) THEN
          WarpRec$ = SectRec
          GET #9, SVAL%(OrigB(I%)), SectRec
          Adj$ = MID$(SectRec, 6, 30)
          IF INSTR(Adj$, OrigA(J%)) THEN
            Found% = Found% + 1
            IF Found% > Half% THEN
              Found% = Half%
            END IF
            HereA% = SVAL%(RIGHT$(SectRec, 1))
            There% = SVAL%(RIGHT$(WarpRec$, 1))
            Types$(Found%) = Style(There%) + OrigA(J%) + "- " + OrigB(I%) + _
                Style(HereA%)
          END IF
          SectRec = WarpRec$
        END IF
      NEXT I%
      FOR I% = 1 TO CountD%
        IF INSTR(ClassNo$, DestA(I%)) THEN
          WarpRec$ = SectRec
          GET #9, SVAL%(DestA(I%)), SectRec
          Adj$ = MID$(SectRec, 6, 30)
          IF INSTR(Adj$, OrigA(J%)) THEN
            Found% = Found% + 1
            IF Found% > Half% THEN
              Found% = Half%
            END IF
            HereA% = SVAL%(RIGHT$(SectRec, 1))
            There% = SVAL%(RIGHT$(WarpRec$, 1))
            Types$(Found%) = Style(There%) + OrigA(J%) + "- " + DestA(I%) + _
                Style(HereA%)
          END IF
          SectRec = WarpRec$
        END IF
      NEXT I%
      IF PairType% = 4 THEN
        FOR I% = 1 TO CountC%
          IF INSTR(ClassNo$, DestB(I%)) THEN
            WarpRec$ = SectRec
            GET #9, SVAL%(DestB(I%)), SectRec
            Adj$ = MID$(SectRec, 6, 30)
            IF INSTR(Adj$, OrigA(J%)) THEN
              Found% = Found% + 1
              IF Found% > Half% THEN
                Found% = Half%
              END IF
              HereA% = SVAL%(RIGHT$(SectRec, 1))
              There% = SVAL%(RIGHT$(WarpRec$, 1))
              Types$(Found%) = Style(There%) + OrigA(J%) + "- " + DestB(I%) + _
                  Style(HereA%)
            END IF
          END IF
        NEXT I%
      END IF
    NEXT J%
  END IF
  IF Sectors% > 2499 THEN
    LINE (4, 336)-(634, 344), 9, BF
    PxZ% = FPRINT%(0, "You have reached over 50% completion.", 172, 337, 15, _
        9, 8)
  END IF
  IF CountC% <> 0 THEN
    FOR J% = 1 TO CountC%
      GET #9, SVAL%(DestB(J%)), SectRec
      ClassNo$ = MID$(SectRec, 6, 30)
      FOR I% = 1 TO CountA%
        IF INSTR(ClassNo$, OrigB(I%)) THEN
          WarpRec$ = SectRec
          GET #9, SVAL%(OrigB(I%)), SectRec
          Adj$ = MID$(SectRec, 6, 30)
          IF INSTR(Adj$, DestB(J%)) THEN
            Found% = Found% + 1
            IF Found% > Half% THEN
              Found% = Half%
            END IF
            HereA% = SVAL%(RIGHT$(SectRec, 1))
            There% = SVAL%(RIGHT$(WarpRec$, 1))
            Types$(Found%) = Style(There%) + DestB(J%) + "- " + OrigB(I%) + _
                Style(HereA%)
          END IF
        END IF
      NEXT I%
      FOR I% = 1 TO CountD%
        IF INSTR(ClassNo$, DestA(I%)) THEN
          WarpRec$ = SectRec
          GET #9, SVAL%(DestA(I%)), SectRec
          Adj$ = MID$(SectRec, 6, 30)
          IF INSTR(Adj$, DestB(J%)) THEN
            Found% = Found% + 1
            IF Found% > Half% THEN
              Found% = Half%
            END IF
            HereA% = SVAL%(RIGHT$(SectRec, 1))
            There% = SVAL%(RIGHT$(WarpRec$, 1))
            Types$(Found%) = Style(There%) + DestB(J%) + "- " + DestA(I%) + _
                Style(HereA%)
          END IF
        END IF
      NEXT I%
    NEXT J%
  END IF
  ERASE OrigB
  ERASE OrigA
  ERASE DestB
  ERASE DestA
  Ports$ = Game$ + ".PRT"
  IF Exists%(Ports$) AND Found% > 0 THEN
    LINE (4, 336)-(634, 344), 9, BF
    PxZ% = FPRINT%(0, VIEWI$, 180, 337, 15, 9, 8)
    DEF SEG = 64
    TickLimit% = PEEK(108) + 36 AND 255
    DO
      Rec$ = ReadLine$(Ports$, Done%, Active%)
    LOOP WHILE VAL(LEFT$(Rec$, 4)) <= 0
    F% = FREEFILE
    OPEN "O", #F%, Game$ + ".TMP"
    N% = 0
    DO
      Sec% = SVAL%(LEFT$(Rec$, 4))
      IF Sec% <> 0 THEN
        DO WHILE Sec% - 1 <> N%
          N% = N% + 1
          SectRec = STRING$(37, " ")
          PRINT #F%, SectRec
        LOOP
        SectRec = RIGHT$(RTRIM$(Rec$), 28)
        PRINT #F%, SectRec
        N% = N% + 1
      END IF
      Rec$ = ReadLine$(Ports$, Done%, Active%)
    LOOP UNTIL Done%
    DO WHILE N% <> Sectors%
      N% = N% + 1
      SectRec = STRING$(37, " ")
      PRINT #F%, SectRec
    LOOP
    CLOSE #F%
    F% = FREEFILE
    OPEN Game$ + ".TMP" FOR RANDOM AS #F% LEN = 39
    FOR I% = 1 TO Found%
      Sec% = SVAL%(MID$(Types$(I%), 8, 4))
      GOSUB FindPair
      IF J% = 1 THEN
        Types$(I%) = "* " + Types$(I%)
      ELSE
        Types$(I%) = "  " + Types$(I%)
      END IF
      Sec% = SVAL%(MID$(Types$(I%), 17, 4))
      GOSUB FindPair
      IF J% = 1 THEN
        Types$(I%) = Types$(I%) + " *"
      ELSE
        Types$(I%) = Types$(I%) + "  "
      END IF
    NEXT I%
    CLOSE #F%
  ELSE
    EXIT SUB
  END IF
  KILL Game$ + ".TMP"
  ReadFigs Game$, HaveFigs%, Fighters%()
  IF HaveFigs% = 1 THEN
    FOR I% = 1 TO Found%
      IF 1 = Fighters%(SVAL%(MID$(Types$(I%), 10, 4))) THEN
        WarpRec$ = "F"
      ELSE
        WarpRec$ = " "
      END IF
      Types$(I%) = WarpRec$ + Types$(I%)
      IF 1 = Fighters%(SVAL%(MID$(Types$(I%), 18, 4))) THEN
        WarpRec$ = "F"
      ELSE
        WarpRec$ = " "
      END IF
      Types$(I%) = Types$(I%) + WarpRec$
    NEXT I%
  ELSE
    WarpRec$ = " "
    FOR I% = 1 TO Found%
      Types$(I%) = WarpRec$ + Types$(I%)
      Types$(I%) = Types$(I%) + WarpRec$
    NEXT I%
  END IF
  FOR I% = 1 TO Found%
    IF 1 = Bust%(SVAL%(MID$(Types$(I%), 11, 4))) THEN
      WarpRec$ = "B"
    ELSE
      WarpRec$ = " "
    END IF
    Types$(I%) = WarpRec$ + Types$(I%)
    IF 1 = Bust%(SVAL%(MID$(Types$(I%), 19, 4))) THEN
      WarpRec$ = "B"
    ELSE
      WarpRec$ = " "
    END IF
    Types$(I%) = Types$(I%) + WarpRec$
  NEXT I%
  WarpRec$ = "Paired-Ports Listing  (* = those at or near max quantity)"
  SELECT CASE PairType%
  CASE 1
    ClassNo$ = "    Organics-Equipment"
  CASE 2
    ClassNo$ = "         Ore-Equipment"
  CASE 3
    ClassNo$ = "          Ore-Organics"
  CASE 4
    ClassNo$ = "Both Ports BUY Equipment"
    WarpRec$ = "Paired-Ports Listing  (* = those with more than 98% on hand)"
  CASE 5
    ClassNo$ = "Both Ports SELL Equipment"
    WarpRec$ = "Paired-Ports Listing  (* = those with 20% or less on hand)"
  END SELECT
  CountA% = 0
  J% = FREEFILE
  Ports$ = Game$ + ".BST"
  OPEN "o", #J%, Ports$
  PRINT #J%, DATE$, ClassNo$
  PRINT #J%, WarpRec$
  PRINT #J%, STRING$(22, " ") + "(B = Busted Port.     F = Deployed Fighter.)"
  PRINT #J%, " "
  FOR I% = 1 TO Found%
    IF CountA% = 0 THEN
      WarpRec$ = "  " + Types$(I%)
      CountA% = 1
    ELSE
      WarpRec$ = WarpRec$ + "    " + Types$(I%)
      PRINT #J%, WarpRec$
      WarpRec$ = ""
      CountA% = 0
    END IF
  NEXT I%
  IF WarpRec$ <> "" THEN
    PRINT #J%, WarpRec$
  END IF
  CLOSE #J%
  ERASE Types$
  REDIM Fighters%(1)
  DO WHILE PEEK(108) < TickLimit%
  LOOP
  LINE (4, 336)-(634, 344), 9, BF
  EXIT SUB
FindPair:
  J% = 0
  ' get the neighboring sectors for this port
  GET #F%, Sec%, SectRec
  SELECT CASE PairType%
  CASE 1
    IF MID$(SectRec, 25, 3) > Opt$(33) AND MID$(SectRec, 13, 3) > Opt$(33) THEN
      J% = 1
    END IF
  CASE 2
    IF MID$(SectRec, 25, 3) > Opt$(33) AND LEFT$(SectRec, 3) > Opt$(33) THEN
      J% = 1
    END IF
  CASE 3
    IF MID$(SectRec, 13, 3) > Opt$(33) AND LEFT$(SectRec, 3) > Opt$(33) THEN
      J% = 1
    END IF
  CASE 4
    IF MID$(SectRec, 25, 3) > " 98" THEN
      J% = 1
    END IF
  CASE 5
    IF MID$(SectRec, 25, 3) < " 21" THEN
      J% = 1
    END IF
  END SELECT
  RETURN
END SUB

' List ports with credits worth stealing.
SUB RobPorts (Game$)
  File$ = Game$ + ".PRT"
  IF NOT Exists%(File$) THEN
    Message ".PRT file not found. Now aborting.", 1
  ELSE
    Max% = 300
    REDIM Sects$(1 TO Max%)
    Px% = FPRINT%(0, "Now creating .BST file." + VIEWI$, 76, 337, 15, 9, 8)
    DEF SEG = 64
    Tick% = PEEK(108) + 36 AND 255
    ReadFigs Game$, HaveFigs%, Fighters%()
    DO
      Rec$ = ReadLine$(File$, Done%, Active%)
    LOOP WHILE VAL(LEFT$(Rec$, 4)) <= 0
    DO
      IF MID$(Rec$, 30, 1) = " " AND MID$(Rec$, 37, 3) < " 86" THEN
        Sep$ = "  "
        N% = N% + 1
        Sects$(N%) = LEFT$(Rec$, 4)
        IF MID$(Rec$, 37, 3) < " 50" THEN
          Sep$ = " *"
        END IF
        Sector% = SVAL%(LEFT$(Rec$, 4))
        IF HaveFigs% = 1 THEN
          IF 1 = Fighters%(Sector%) THEN
            Sep$ = Sep$ + "F"
          ELSE
            Sep$ = Sep$ + " "
          END IF
        ELSE
          Sep$ = Sep$ + " "
        END IF
        IF 1 = Bust%(Sector%) THEN
          Sep$ = Sep$ + "B"
        ELSE
          Sep$ = Sep$ + " "
        END IF
        Sects$(N%) = Sects$(N%) + Sep$
      END IF
      Rec$ = ReadLine$(File$, Done%, Active%)
    LOOP UNTIL Done%
    F% = FREEFILE
    File$ = Game$ + ".BST"
    OPEN "o", #F%, File$
    PRINT #F%, DATE$;
    PRINT #F%, _
        "      Best Ports For Robbing Credits  (* denotes a first choice)"
    PRINT #F%, " "
    IF N% = 0 THEN
      PRINT #F%, "   No ports qualified."
    END IF
    FOR Sector% = 1 TO N%
      Text$ = "       "
      FOR Y% = 1 TO 3
        IF LEN(Sects$(Sector%)) = 4 THEN
          Sects$(Sector%) = Sects$(Sector%) + "     "
        ELSE
          Sects$(Sector%) = Sects$(Sector%) + "    "
        END IF
        Text$ = Text$ + Sects$(Sector%)
        Sector% = Sector% + 1
        IF Sector% = N% THEN
          Y% = 3
        END IF
      NEXT Y%
      PRINT #F%, Text$
    NEXT Sector%
    CLOSE #F%
    REDIM Fighters%(1)
    ERASE Sects$
    DO WHILE PEEK(108) < Tick%
    LOOP
  END IF
END SUB

' Check for an empty first warp slot.
FUNCTION Uncharted%
  Sect% = SVAL%(Opt$(18))
  Uncharted% = 0
  IF Sect% <> SVAL%(LEFT$(SectRec, 4)) THEN
    GET #9, Sect%, SectRec
  END IF
  IF MID$(SectRec, 6, 4) = "   0" THEN
    Uncharted% = 1
  END IF
END FUNCTION

' Find the closest unexplored sectors.
SUB Explore
  Limit% = 900
  Max% = 5
  REDIM Chart%(1 TO Sectors%)
  REDIM List$(1 TO Limit%)
  DO
    Ask "Enter a sector:", SectText$, 4, 14, 0, 9, SoundOn%
    Sect% = VAL(SectText$)
  LOOP UNTIL Sect% > 0 AND Sectors% >= Sect%
  DO WHILE LEN(SectText$) <> 4
    SectText$ = " " + SectText$
  LOOP
  GET #9, Sect%, SectRec
  IF MID$(SectRec, 6, 4) = "   0" THEN
    Message "Unexplored Sector!", 1
  ELSE
    Box 0, 130, 639, 70, 15, 8, 7, 0
    Box 3, 133, 633, 64, 8, 15, 9, 0
    Px% = FPRINT%(0, "Sector (How far away)", 220, 138, 0, 9, 8)
    F% = FREEFILE
    OPEN "O", #F%, "TWT" + ".TMP"
    GOSUB SearchFar
    CLOSE #F%
    IF Count% <> 0 THEN
      REDIM List$(1 TO Count%)
      OPEN "I", #F%, "TWT" + ".TMP"
      FOR I% = 1 TO Count%
        LINE INPUT #F%, Item$
        List$(I%) = Item$
      NEXT I%
      CLOSE #F%
      LINE (4, 336)-(634, 344), 9, BF
      N% = 0
      X% = 3
      Y% = 20
      Col% = 0
      Ink% = 134
      COLOR Ink%
      DO
        N% = N% + 1
        LOCATE Y%, X%
        PRINT List$(N%)
        Col% = Col% + 1
        IF X% > 62 THEN
          Y% = Y% + 1
          X% = -17
        END IF
        X% = X% + 20
      LOOP WHILE N% <> Count%
    ELSE
      Px% = FPRINT%(0, _
          "Scanners report no unexplored sectors found within range.", 76, _
          162, 15, 9, 8)
    END IF
    KILL "twt" + ".TMP"
    Message "All Done!", 0
    ERASE List$
    EXIT SUB
SearchFar:
    ' mark off the starting sector before going farther
    Chart%(Sect%) = 1
    List$(1) = SectText$
    First% = 1
    Last% = 1
    FOR Hop% = 1 TO Max% + 1
      FOR J% = 1 TO First%
        IF LEFT$(List$(J%), 1) <> "*" THEN
          Branch$ = List$(J%)
          List$(J%) = ""
          NextSect% = SVAL%(RIGHT$(Branch$, 4))
          GET #9, NextSect%, SectRec
          Warps$ = RTRIM$(MID$(SectRec, 6, 30))
          IF Warps$ = "   0" THEN
            List$(J%) = "*" + RIGHT$(Branch$, 4) + " (" + _
                LTRIM$(STR$(Hop% - 1)) + ")"
          ELSE
            DO
              IF Chart%(SVAL%(LEFT$(Warps$, 4))) = 0 THEN
                Last% = Last% + 1
                IF Last% <= Limit% THEN
                  Chart%(SVAL%(LEFT$(Warps$, 4))) = 1
                  List$(Last%) = Branch$ + LEFT$(Warps$, 4)
                ELSE
                  Warps$ = ""
                  J% = First%
                  Hop% = Max% + 1
                  Last% = Last% - 1
                END IF
              END IF
              Warps$ = MID$(Warps$, 6)
            LOOP WHILE Warps$ <> ""
          END IF
        ELSE
          PRINT #F%, List$(J%)
          List$(J%) = ""
          Count% = Count% + 1
          IF Count% = 20 THEN
            J% = First%
          END IF
        END IF
      NEXT J%
      IF Count% < 20 THEN
        First% = 0
        FOR I% = 1 TO Last%
          IF List$(I%) <> "" THEN
            First% = First% + 1
            List$(First%) = List$(I%)
            IF First% <> I% THEN
              List$(I%) = ""
            END IF
          END IF
        NEXT I%
        Last% = First%
      ELSE
        Hop% = Max% + 1
      END IF
    NEXT Hop%
    ERASE Chart%
    RETURN
  END IF
END SUB
