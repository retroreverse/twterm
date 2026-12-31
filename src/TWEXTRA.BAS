' Terminal windows, file utilities and log book reports.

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
CONST LIMITS$ = _
    "WARNING! TWTerm limits exceeded. Hold on and hope we don't crash."
CONST MAXYEAR = 1
DECLARE SUB Status (Mode%)
DECLARE SUB StarField (W%, H%, Top%, Count%)
DECLARE SUB Effect (SoundEffectNumber%)
DECLARE SUB SortList (ListText$(), Low%, High%)
DECLARE FUNCTION ReadLine$ (Spec$, Done%, Active%)
DECLARE SUB Delay (Ticks%)
DECLARE FUNCTION FindFile$ (Mask$)
DECLARE SUB Picture (Op$, Pic$, X%, Y%, ScreenBuf%())
DECLARE SUB EditRun (Item%, K%)
DECLARE SUB Button (Num%, Hi%, Lo%)
DECLARE SUB EditText (R%, C%, Text$, Lo%, Hi%)
DECLARE SUB Message (Text$, Ink%)
DECLARE SUB Choices (Text$, Normal%, Bg%, Hot%, Keys%)
DECLARE FUNCTION InputText$ (MaxLength%, Row%, Col%, Fore%, Back%)
DECLARE SUB Ask (Prompt$, Reply$, MaxLen%, Ink%, Fore%, Back%, Snd%)
DECLARE FUNCTION GetKey% (Poll%, Wipe%)
DECLARE SUB WriteText (Txt$, Fg%, Bg%)
DECLARE SUB Clock ()
DECLARE SUB Directory ()
DECLARE SUB RestoreScreen (Pic%(), Y%)
DECLARE SUB ClearBusts (Game$)
DECLARE SUB Scroll (Top%, LeftCol%, Bottom%, RightCol%, Lines%, Fill%)
DECLARE SUB Assets (Game$)
DECLARE SUB ResetData (Game$)
DECLARE SUB Panel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
DECLARE FUNCTION CurPath$ ()
DECLARE FUNCTION Exists% (Mask$)
DECLARE SUB Box (X%, Y%, W%, H%, Light%, Shadow%, Interior%, Border%)
DECLARE SUB SmallText (X%, Y%, Text$, Ink%)
DECLARE FUNCTION DaysAgo$ (CalendarDate$, DaysToSubtract%)
DECLARE SUB INTERRUPTX (N%, I AS RegTypeX, O AS RegTypeX)
DECLARE FUNCTION SVAL% (Text$)
DECLARE FUNCTION FPRINT% (Mode%, Text$, X%, Y%, Fg%, Bg%, Pitch%)
DECLARE FUNCTION DataWaiting% CDECL ALIAS "_data_waiting" ()
DECLARE FUNCTION ReadChar% CDECL ALIAS "_readchar" ()
COMMON SHARED Sectors%, Reserve1%, Reserve2%, Opt$(), Bust%(), SoundOn%
COMMON SHARED Reserve3%, Reserve4%, Effects%, Reserve5%, Rows%, InLine$
COMMON SHARED Version%, Spare6%, Spare7%, Spare8%, Spare9%, Spare10%, Spare11%
COMMON SHARED Spare12%, Spare13%, Spare14%, Spare15%, Spare16%, Spare17%
COMMON SHARED Spare18%, Spare19%, Spare20%, Spare21%, Spare22%, Spare23%
COMMON SHARED Spare24%, Spare25%, Spare26%, Spare27%, Spare28%
COMMON SHARED PageBuf() AS STRING * 76, Spare29%, Spare30%, Spare31%, Spare32%
COMMON SHARED Spare33%, Spare34%, Spare35%, Spare36%, Spare37%, Spare38%
COMMON SHARED Spare39%, Spare40%, Spare41%, Spare42%, Spare43%, Spare44%
COMMON SHARED Spare45%, Spare46%, Spare47%, Spare48%, Spare49%, Spare50%
COMMON SHARED Spare51%, Spare52%, Spare53%, Spare54%, Spare55%, Spare56%
COMMON SHARED Spare57%, Spare58%, Spare59%, Spare60%, Spare61%, Spare62%
COMMON SHARED Spare63%, Spare64%, Spare65%, Spare66%, Spare67%, Spare68%
COMMON SHARED Spare69%, Spare70%, Spare71%, Pak() AS STRING * 25
DIM SHARED Reg AS RegTypeX, OutReg AS RegTypeX
DATA Main Menu Help,!,Quit,Q,Game Stats,V,TradeWars Docs,Z
DATA Corporate Menu,T,Engage Computer,C,Jettison Cargo,J,Release Beacon,R
DATA Use EtherProbe,E,Use Genesis,U,Re-Display Sector,D,Tow Spacecraft,W,Attack Enemy,A
DATA Land On Planet,L,Ship Info,I,Handle Fighters,F,Show Fighters,G,Handle Mines,H
DATA Show Mines,K,Build Starport,O, Interdict Cntrl,B,Transporter Pad,X
DATA Port,P,Move,M,Scan,S
' menu entries for the different game prompts
Computer: DATA Evil Ranks,E,Good Ranks,G,Read Mail,M,Send Mail,S
DATA Ship Scan,Z,Ship Time,T,Ship Catalog,C,Ship Settings,O
DATA Daily Log,D,Toggle Ansi,N,T-Warp Preference,U
DATA Plot Course,F,Inter Warps,I,Known Universe,K,Port Report,R
DATA Avoid Sectors,V,List Avoids,X,Use Disruptor,W,Fire Photon,P
DATA Self Destruct,B,Announcement,A,Personal Planets,Y
DATA Help,!,Exit,Q,Aliens,H,Traders,L
Planet: DATA Take All Products,A,Take Or Leave A Product,T,Display Planet,D
DATA Military Reaction Levels,M,Claim Planet,O,Change Population Levels,P
DATA Load/Unload Colonists,S,Try to Destroy Planet,Z,Enter Citadel,C
DATA "","",Leave Planet,Q,"","","","","","","","","","","","","","","","","","","","","",""
Dock: DATA The Starbase Alpha Library,+,Kal Durak's Underground,U,The Singles Bar,B
DATA "","",The Cineplex Videon Theatres,C,The 2nd National Galactic Bank,G
DATA The Stellar Hardware Emporium,H,The Federal Space Police HQ,P
DATA The Federation Shipyards,S,The Lost Traders Tavern,T,Return To Your Ship,Q
DATA "","","","","","","","","","","","","","","","","","","","","",""
Shop: DATA "","","","",Atomic Detonaters,A,Marker Beacons,B,Carbomite Devices,C
DATA Cloaking Devices,D,Ether Probes,E,Planet Scanners,F,Space Mines,M,Limpet Mines,L,"",""
DATA "","","","",Photon Missles,P,LR Scanners,R,Mine Disruptors,S
DATA Genesis Torp.,T,Transwarp Drives,W,Psychic Probes,Y,Leave,Q,"","","",""
Corp: DATA "","",Display Corps,D,Join A Corp,J,Make A Corp,M,Quit Menu,Q,"",""
DATA Credit Transfer,C,Fighter Transfer,F,Mine Transfer,H,Shields Transfer,S,"",""
DATA "","",Leave Your Corp,X,Corp Planets,L,Show Corp Assets,A,Member Locations,A,"",""
DATA "","",Send Corp Memo,T,Corp Security,P,Drop Corp Member,R,"",""
Citadel: DATA "","",Help,!,Remain Here,R,Leave Citadel,Q,"","",Interdictor Control,N
DATA Shield Control,G,Transporter Control,B,Militiary Reaction,M
DATA Quasar Cannon Reaction,L,Planetary TransWarp,P,Corp Menu,X,Engage Computer,C
DATA Personal Info,I,"","",Who's Here,D,Exchange Ships,E,Evict Others,V,"",""
DATA Scan Sector,S,Treasury Access,T,Upgrade Citadel,U
Tavern: DATA "","",Tavern Help,!,Leave Tavern,Q,"",""
DATA Make An Announcement,A,Buy Something From The Bar,B,Eavesdrop on Conversations,C
DATA Order Some Food,E,Play Tri-Con,G,Talk to Grimy Trader,T,Use Restroom,U
DATA "","","","","","","","","","","","","","","","","","","","","",""
Yard: DATA "","",Shipyard Help,!,Leave Shipyards,Q,"",""
DATA Buy New Ship,B,Sell Extra Ship,S,Examine Ship Specs,E
DATA Buy Class 0,P,Change Registration,R,"","","",""
DATA "","","","","","","","","","","","","","","","","","","","","","",

' Sort the selected part of the file list.
SUB SortList (ListText$(), Low%, High%)
  Low% = Low% + 1
  Changed% = 1
  DO WHILE Changed%
    Changed% = 0
    FOR I% = Low% TO High%
      IF ListText$(I% - 1) > ListText$(I%) THEN
        Changed% = 1
        SWAP ListText$(I% - 1), ListText$(I%)
      END IF
    NEXT I%
  LOOP
END SUB

' Read a line without losing the rest of the disk block.
FUNCTION ReadLine$ (Spec$, Done%, Active%) STATIC
  IF NOT Active% THEN
    Active% = -1
    Done% = 0
    Eol% = 0
    Cr$ = CHR$(13)
    F% = FREEFILE
    OPEN Spec$ FOR BINARY AS #F%
    Remain& = LOF(F%)
    Size% = 4096
    ' read the file in 4k pieces
    Buf$ = SPACE$(Size%)
  END IF
  DO WHILE Remain&
    IF Eol% = 0 THEN
      IF Size% > Remain& THEN
        Size% = Remain&
        IF Size% < 1 THEN EXIT DO
        Buf$ = SPACE$(Size%)
      END IF
      GET #F%,, Buf$
      First% = 1
    END IF
    DO
      Eol% = INSTR(First%, Buf$, Cr$)
      IF Eol% THEN
        LastCr% = Eol%
        ReadLine$ = MID$(Buf$, First%, Eol% - First%)
        ' skip both the return and the line feed
        First% = Eol% + 2
        EXIT FUNCTION
      ELSE
        IF SEEK(F%) >= LOF(F%) THEN
          Tail$ = MID$(Buf$, LastCr% + 2)
          ' leave off the dos end mark
          IF RIGHT$(Tail$, 1) = CHR$(26) THEN
            Tail$ = LEFT$(Tail$, LEN(Tail$) - 1)
          END IF
          ReadLine$ = Tail$
          Remain& = Size%
          EXIT DO
        END IF
        ' back up for the line that runs into the next block
        Overlap% = Size% - LastCr% - 1
        Remain& = Overlap% + Remain&
        SEEK #F%, SEEK(F%) - Overlap%
      END IF
    LOOP WHILE Eol%
    Remain& = -(Size% - Remain&)
  LOOP
  Done% = 1
  Active% = 0
  CLOSE #F%
  Buf$ = ""
END FUNCTION

' Unpack the text in the PowerPak.
SUB DecodePak (Text$)
  FOR I% = 1 TO 175
    Ch% = ASC(MID$(Text$, I%, 1))
    Ch% = Ch% / 2
    IF Ch% = 23 THEN
      Ch% = 32
    END IF
    MID$(Text$, I%, 1) = CHR$(Ch%)
  NEXT I%
  FOR I% = 176 TO 225
    Ch% = ASC(MID$(Text$, I%, 1))
    Ch% = Ch% - 66
    IF Ch% = -20 THEN
      Ch% = 32
    END IF
    MID$(Text$, I%, 1) = CHR$(Ch%)
  NEXT I%
  Ch% = 1
  ' split the text into nine fields
  FOR I% = 0 TO 8
    Pak(I%) = MID$(Text$, Ch%, 25)
    Ch% = Ch% + 25
  NEXT I%
END SUB

' Wait for the BIOS clock to tick.
SUB Delay (Ticks%)
  CONST ZEROPAD$ = "0"
  DEF SEG = 64
  ' use the low part of the bios clock
  UntilTick% = PEEK(108) + Ticks% AND 255
  DO WHILE PEEK(108) < UntilTick%
  LOOP
END SUB

' Drop old entries from the trader file.
SUB TrimTraders (Game$)
  FileName$ = Game$ + ".TRD"
  IF Exists%(FileName$) THEN
    Ask _
    "How many days back do you wish to save (days before will be erased):", _
        SaveDays$, 2, 14, 0, 9, SoundOn%
    IF SaveDays$ <> "" THEN
      Days% = SVAL%(SaveDays$)
      IF Days% > -1 AND Days% < 100 THEN
        SaveDays$ = DaysAgo$(DATE$, Days%)
      END IF
      Year% = SVAL%(RIGHT$(DATE$, 2)) + 12
      YearString$ = STR$(Year%)
      YearString$ = "/" + RIGHT$(YearString$, 2)
      LastDate$ = LEFT$(SaveDays$, 2) + "/" + MID$(SaveDays$, 4, 2) + _
          YearString$
      OldDate$ = LEFT$(DATE$, 2) + "/" + MID$(DATE$, 4, 2) + YearString$
      IF LastDate$ = OldDate$ THEN
        KILL FileName$
      ELSE
        GOSUB TrimFile
      END IF
    END IF
  ELSE
    Message FileName$ + " - Not found in current directory.", 1
  END IF
  EXIT SUB
TrimFile:
  F% = FREEFILE
  SaveDays$ = ""
  SkipCount% = 0
  OPEN "I", #F%, FileName$
  DO
    LINE INPUT #F%, HistoryRec$
    Count% = Count% + 1
    IF LEFT$(HistoryRec$, 4) = "Trad" AND LEN(HistoryRec$) > 48 THEN
      IF SkipCount% = 0 AND MID$(HistoryRec$, 48, 8) > LastDate$ THEN
        SkipCount% = Count%
      END IF
    END IF
  LOOP UNTIL EOF(F%)
  CLOSE #F%
  IF SkipCount% <> 0 THEN
    Keep% = Count% - SkipCount% + 1
    ' make room for just the entries still current
    REDIM Entries$(Keep%)
    OPEN "I", #F%, FileName$
    FOR Days% = 1 TO SkipCount% - 1
      LINE INPUT #F%, HistoryRec$
    NEXT Days%
    FOR Days% = 1 TO Keep%
      LINE INPUT #F%, HistoryRec$
      Entries$(Days%) = HistoryRec$
    NEXT Days%
    CLOSE #F%
    OPEN "O", #F%, FileName$
    FOR Days% = 1 TO Keep%
      PRINT #F%, Entries$(Days%)
    NEXT Days%
    CLOSE #F%
    REDIM Entries$(1)
  ELSE
    CLOSE #F%
    KILL FileName$
  END IF
  RETURN
END SUB

' A blank mask asks DOS for the next directory entry.
FUNCTION FindFile$ (Mask$) STATIC
  ' give dos a private search area
  CONST SetDta = 6656
  CONST FindFirst = 19968
  CONST FindNext = 20224
  DIM DirEntry AS STRING * 44
  NullChar$ = CHR$(0)
  Reg.ax = SetDta
  Reg.dx = VARPTR(DirEntry)
  Reg.ds = -1
  INTERRUPTX 33, Reg, Reg
  IF LEN(Mask$) THEN
    PathNameZ$ = Mask$ + NullChar$
    Reg.ax = FindFirst
    Reg.cx = 0
    Reg.dx = SADD(PathNameZ$)
    Reg.ds = -1
  ELSE
    Reg.ax = FindNext
  END IF
  INTERRUPTX 33, Reg, Reg
  IF Reg.flags AND 1 THEN
    FindFile$ = ""
  ELSE
    NullPos% = INSTR(31, DirEntry, NullChar$)
    FindFile$ = MID$(DirEntry, 31, NullPos% - 30)
  END IF
END FUNCTION

' Save or load a section of the graphics screen.
SUB Picture (Op$, Pic$, X%, Y%, ScreenBuf%())
  Pic$ = "TWTFILES\" + Pic$ + ".GFX"
  ' allow for a full graphics page
  REDIM ScreenBuf%(1 TO 32767)
  IF Op$ = "S" THEN
    GET (0, Y%)-(639, Y% + 200), ScreenBuf%
    DEF SEG = VARSEG(ScreenBuf%(1))
    BSAVE Pic$, VARPTR(ScreenBuf%(1)), 65534
    DEF SEG
  ELSE
    DEF SEG = VARSEG(ScreenBuf%(1))
    BLOAD Pic$, VARPTR(ScreenBuf%(1))
    DEF SEG
    PUT (X%, Y%), ScreenBuf%, PSET
  END IF
  REDIM ScreenBuf%(1)
END SUB

' Highlight the macro editor or run button.
SUB EditRun (Item%, K%)
  Ink% = 131
  COLOR Ink%
  LINE (10, 10)-(25, 164), 7, BF
  Item% = 3
  FOR I% = 65 TO 82
    LOCATE Item%, 3
    PRINT CHR$(I%)
    Item% = Item% + 1
  NEXT I%
  DO
    K% = GetKey%(1, 0)
    IF K% = 13 OR K% = 27 THEN EXIT DO
  LOOP UNTIL K% > 64 AND K% < 83
  IF K% = 13 OR K% = 27 THEN EXIT SUB
  Item% = K% - 62
  I% = FPRINT%(0, "Edit    Run", 276, 337, 14, 9, 8)
  I% = FPRINT%(0, "E", 276, 337, 0, 9, 8)
  I% = FPRINT%(0, "R", 339, 337, 0, 9, 8)
  Effect 6
  K% = GetKey%(0, 1)
END SUB

' Handle backspace and keep the line buffer up to date.
SUB PutChar (Ch$, Buf$, Fg%, Bg%, Mode%, R%, C%)
  CONST CellSize = 8
  IF CHR$(CellSize) = Ch$ THEN
    R% = CSRLIN
    C% = POS(0)
    IF C% <> 1 THEN
      C% = C% - 1
      Ch$ = " "
    END IF
    IF Buf$ <> "" THEN
      Buf$ = LEFT$(Buf$, LEN(Buf$) - 1)
    END IF
    X% = C% * CellSize - CellSize
    Y% = R% * CellSize - CellSize
    Px% = FPRINT%(0, Ch$, X%, Y%, Fg%, Bg%, CellSize)
  ELSE
    Buf$ = Buf$ + Ch$
    IF Mode% = 0 THEN
      R% = CSRLIN
      C% = POS(0)
      IF Rows% < R% THEN
        R% = Rows%
      END IF
      Y% = R% * CellSize - CellSize
      X% = C% * CellSize - CellSize
      Px% = FPRINT%(0, Ch$, X%, Y%, Fg%, Bg%, CellSize)
      C% = C% + 1
    END IF
  END IF
  IF C% = 81 THEN
    C% = 1
    R% = R% + 1
  END IF
END SUB

' Draw a bevel around the selected button.
SUB Button (Num%, Hi%, Lo%)
  REDIM Pic%(512)
  SELECT CASE Num%
  CASE IS < 11
    X% = Num% * 55 - 51
    Y% = 302
  CASE 11, 12, 13, 14
    X% = 4
    Y% = 241
    IF Num% = 12 THEN
      X% = 59
    END IF
    IF Num% = 13 THEN
      Y% = 268
    END IF
    IF Num% = 14 THEN
      Y% = 268
      X% = 59
    END IF
  END SELECT
  Effect 7
  GET (X% + 3, Y% + 2)-(X% + 50, Y% + 23), Pic%
  Box X%, Y%, 52, 25, Hi%, Lo%, 7, 1
  IF Hi% = 8 THEN
    Y% = Y% + 3
  ELSE
    Y% = Y% + 1
  END IF
  PUT (X% + 3, Y%), Pic%, PSET
END SUB

' Edit a line with the cursor keys.
SUB EditText (R%, C%, Text$, Lo%, Hi%)
  CONST BackSpaceKey = 8
  CONST ReturnKey = 13
  Edge% = Hi% * BackSpaceKey
  DO
    Clock
    K$ = INKEY$
    SELECT CASE K$
    CASE CHR$(8)
      Y% = R% * 8 - 8
      LINE (35, Y%)-(Edge%, Y% + 7), 1, BF
      IF C% = Lo% THEN
        BEEP
        C% = C% + 1
      ELSE
        Text$ = LEFT$(Text$, C% - 7) + RIGHT$(Text$, LEN(Text$) - C% + 6)
      END IF
      C% = C% - 1
      LOCATE R%, Lo%
      WriteText Text$, 14, 1
      LOCATE R%, C%
      WriteText "█", 2, 1
    CASE CHR$(0) + "M"
      Sz% = LEN(Text$) + 6
      IF Sz% > C% THEN
        LOCATE R%, C%
        WriteText "█", 2, 1
        C% = C% + 1
        IF Hi% < C% THEN
          C% = Hi%
          BEEP
        END IF
        LOCATE R%, C%
        WriteText "█", 2, 1
      END IF
    CASE CHR$(0) + "K"
      LOCATE R%, C%
      WriteText "█", 2, 1
      C% = C% - 1
      IF Lo% > C% THEN
        C% = Lo%
        BEEP
      END IF
      LOCATE R%, C%
      WriteText "█", 2, 1
    CASE CHR$(0) + "G"
      LOCATE R%, C%
      WriteText "█", 2, 1
      C% = 6
      LOCATE R%, C%
      WriteText "█", 2, 1
    CASE CHR$(0) + "O"
      LOCATE R%, C%
      WriteText "█", 2, 1
      C% = LEN(Text$) + 6
      LOCATE R%, C%
      WriteText "█", 2, 1
    CASE ELSE
      IF CHR$(31) < K$ AND CHR$(126) > K$ THEN
        IF LEN(Text$) + 6 > Hi% THEN
          BEEP
        ELSE
          Y% = R% * 8 - 8
          LINE (35, Y%)-(Edge%, Y% + 7), 1, BF
          Sz% = LEN(Text$) - C% + 6
          IF Sz% < 1 THEN
            Tmp$ = ""
          ELSE
            Tmp$ = RIGHT$(Text$, Sz%)
          END IF
          Text$ = LEFT$(Text$, C% - 6) + K$ + Tmp$
          LOCATE R%, Lo%
          WriteText Text$, 14, 1
          C% = C% + 1
          IF Hi% < C% THEN
            C% = Hi%
            BEEP
          END IF
          LOCATE R%, C%
          WriteText "█", 2, 1
        END IF
      END IF
      IF CHR$(0) + "S" = K$ AND LEN(Text$) - C% + 5 > -1 THEN
        Y% = R% * 8 - 8
        LINE (35, Y%)-(Edge%, Y% + 7), 1, BF
        Text$ = LEFT$(Text$, C% - 6) + RIGHT$(Text$, LEN(Text$) - C% + 5)
        LOCATE R%, Lo%
        WriteText Text$, 14, 1
        LOCATE R%, C%
        WriteText "█", 2, 1
      END IF
    END SELECT
  LOOP WHILE CHR$(ReturnKey) <> K$
  LOCATE R%, C%
  WriteText "█", 2, 1
END SUB

' Center a message on the bottom line.
SUB Message (Text$, Ink%)
  LINE (4, 336)-(634, 344), 9, BF
  X% = (640 - LEN(Text$) * 8) \ 2
  Px% = FPRINT%(0, Text$, X%, 337, 14, 9, 8)
  IF Ink% <> 0 THEN
    Effect 8
  END IF
  SLEEP 2
  LINE (4, 336)-(634, 344), 9, BF
END SUB

' List distant sectors for the ether probe.
SUB ProbeList (Game$)
  F% = FREEFILE
  OPEN "o", #F%, Game$ + ".EP"
  FOR Ix% = 1 TO 4
    SELECT CASE Ix%
    CASE 1
      FileBuf$ = Game$ + ".LV1"
    CASE 2
      FileBuf$ = Game$ + ".LV2"
    CASE 3
      FileBuf$ = Game$ + ".LV3"
    CASE 4
      FileBuf$ = Game$ + ".LV4"
    END SELECT
    IF Exists%(FileBuf$) THEN
      Choices "Now Loading: " + FileBuf$, 14, 9, 0, 0
      DO
        DiskLine$ = ReadLine$(FileBuf$, Eoi%, Live%)
      LOOP UNTIL SVAL%(LEFT$(DiskLine$, 1)) <> 0 OR SVAL%(MID$(DiskLine$, 2, _
          1)) <> 0
      IF Ix% = 1 OR Ix% = 3 THEN
        REDIM Hops%(1 TO Sectors%)
        REDIM Via%(1 TO Sectors%)
      END IF
      DO
        GSec$ = DiskLine$
        DiskLine$ = ReadLine$(FileBuf$, Eoi%, Live%)
        IF LEFT$(DiskLine$, 1) <> "]" AND Eoi% <> 1 THEN
          GSec$ = GSec$ + DiskLine$
          DiskLine$ = ReadLine$(FileBuf$, Eoi%, Live%)
          IF LEFT$(DiskLine$, 1) <> "]" THEN
            GSec$ = GSec$ + DiskLine$
            IF Eoi% <> 1 THEN
              DiskLine$ = ReadLine$(FileBuf$, Eoi%, Live%)
            END IF
          END IF
        END IF
        GOSUB FarList
        GOSUB LoadMore
      LOOP UNTIL Eoi%
      IF LEFT$(DiskLine$, 1) = "]" THEN
        GSec$ = DiskLine$
        GOSUB FarList
        GOSUB LoadMore
      END IF
      IF Ix% = 2 OR Ix% = 4 THEN
        I% = I% - 1
        IF I% < 1 THEN
          I% = 1
        END IF
        J% = J% - 1
        IF J% < 1 THEN
          J% = 1
        END IF
        IF J% > 5 THEN
          J% = 5
        END IF
        GOSUB ShowList
      END IF
    END IF
  NEXT Ix%
  LINE (4, 336)-(634, 344), 9, BF
  CLOSE #F%
  ERASE Hops%
  ERASE Via%
  EXIT SUB
LoadMore:
  ' count the unexplored sectors in parentheses
  IF LevelNo% = 0 THEN
    RETURN
  END IF
  LevelNo% = 2
  DO
    LevelNo% = INSTR(LevelNo% + 1, GSec$, "(")
    IF LevelNo% <> 0 THEN
      Count% = Count% + 1
      HopNo% = LevelNo%
    END IF
  LOOP WHILE LevelNo% <> 0
  IF Count% <> 0 THEN
    Via%(SVAL%(SectorNo$)) = Count%
    IF J% < Count% THEN
      J% = Count%
    END IF
    Count% = 0
  END IF
  RETURN
FarList:
  ' count the arrows to get the distance
  LevelNo% = 1
  DO
    LevelNo% = INSTR(LevelNo% + 1, GSec$, ">")
    IF LevelNo% <> 0 THEN
      PortCount% = PortCount% + 1
      HopNo% = LevelNo%
    END IF
  LOOP WHILE LevelNo% <> 0
  SectorNo$ = MID$(GSec$, HopNo% + 2)
  ' strip the parentheses from an unexplored destination
  IF ASC(SectorNo$) = 40 THEN
    SectorNo$ = MID$(SectorNo$, 2, LEN(SectorNo$) - 2)
  END IF
  LevelNo% = SVAL%(SectorNo$)
  IF LevelNo% = 0 THEN
    RETURN
  END IF
  Hops%(LevelNo%) = PortCount%
  IF I% < PortCount% THEN
    I% = PortCount%
  END IF
  PortCount% = 0
  RETURN
ShowList:
  ' keep the longest courses for the probe list
  IF Ix% = 2 THEN
    PRINT #F%, "These sectors are the furthest from Sector 1"
  ELSE
    PRINT #F%, "These sectors are the furthest from StarDock"
  END IF
  HopNo% = 0
  REDIM RouteList%(1 TO 5)
  Eoi% = 0
  FOR LevelNo% = 1 TO Sectors%
    IF Hops%(LevelNo%) >= I% THEN
      HopNo% = HopNo% + 1
      RouteList%(HopNo%) = LevelNo%
      IF HopNo% = 5 THEN
        PRINT #F%, RouteList%(1), RouteList%(2), RouteList%(3), _
            RouteList%(4), RouteList%(5)
        REDIM RouteList%(1 TO 5)
        HopNo% = 0
      END IF
    END IF
  NEXT LevelNo%
  FOR LevelNo% = 1 TO 5
    IF RouteList%(LevelNo%) <> 0 THEN
      PRINT #F%, RouteList%(LevelNo%),
    END IF
  NEXT LevelNo%
  PRINT #F%,
  PRINT #F%,
  IF Ix% = 2 THEN
    PRINT #F%, _
        "Routes to these sectors have the most unexplored sectors from " + _
        "Sector 1"
  ELSE
    PRINT #F%, _
        "Routes to these sectors have the most unexplored sectors from " + _
        "Stardock"
  END IF
  HopNo% = 0
  REDIM RouteList%(1 TO 5)
  FOR LevelNo% = 1 TO Sectors%
    IF Via%(LevelNo%) >= J% THEN
      HopNo% = HopNo% + 1
      RouteList%(HopNo%) = LevelNo%
      IF HopNo% = 5 THEN
        PRINT #F%, RouteList%(1), RouteList%(2), RouteList%(3), _
            RouteList%(4), RouteList%(5)
        REDIM RouteList%(1 TO 5)
        HopNo% = 0
      END IF
    END IF
  NEXT LevelNo%
  FOR LevelNo% = 1 TO 5
    IF RouteList%(LevelNo%) <> 0 THEN
      PRINT #F%, RouteList%(LevelNo%),
    END IF
  NEXT LevelNo%
  PRINT #F%,
  PRINT #F%,
  RETURN
END SUB

' Put a downloaded port list in sector order.
SUB FormatPorts (Game$)
  PortFile$ = Game$ + ".PRT"
  IF NOT Exists%(PortFile$) THEN EXIT SUB
  LINE (4, 336)-(634, 344), 9, BF
  Px% = FPRINT%(0, ".PRT Now Being Formatted - Please wait...", 159, 337, 14, _
      9, 8)
  Record$ = ReadLine$(PortFile$, Done%, Active%)
  FileNo% = FREEFILE
  ' write the sorted list under a temporary name
  OPEN "O", #FileNo%, "TWTERM.TMP"
  PRINT #FileNo%, "F"
  IF Version% = 6 THEN
    DO
      Count% = Count% + 1
      Record$ = ReadLine$(PortFile$, Done%, Active%)
      IF LEN(Record$) > 40 THEN
        FOR Column% = 8 TO 32 STEP 12
          ValueStr$ = MID$(Record$, Column%)
          Gap% = INSTR(ValueStr$, " ")
          IF Gap% = 6 THEN
            Record$ = LEFT$(Record$, Column% - 2) + MID$(Record$, Column%)
          END IF
        NEXT Column%
      END IF
      PRINT #FileNo%, Record$
    LOOP UNTIL Done%
  ELSE
    DO
      Count% = Count% + 1
      Record$ = ReadLine$(PortFile$, Done%, Active%)
      IF SVAL%(LEFT$(Record$, 4)) <> 0 THEN
        FOR FieldPos% = 6 TO 40 STEP 12
          ValueStr$ = RTRIM$(LTRIM$(MID$(Record$, FieldPos%, 12)))
          IF RIGHT$(ValueStr$, 1) <> "%" THEN
            ValueStr$ = MID$(Record$, FieldPos%, 13)
            IF Version% < 5 THEN
              IF LEFT$(ValueStr$, 1) = "%" THEN
                ValueStr$ = MID$(ValueStr$, 2) + "%"
              END IF
              ValueStr$ = LTRIM$(ValueStr$)
            ELSE
              Record$ = LEFT$(Record$, FieldPos% + 7) + MID$(Record$, _
                  FieldPos% + 9)
            END IF
          END IF
          IF LEFT$(ValueStr$, 1) = "-" THEN
            ValueStr$ = LTRIM$(MID$(ValueStr$, 2))
            Gap% = INSTR(ValueStr$, " ")
            ValueStr$ = LEFT$(ValueStr$, Gap% - 1) + " " + RIGHT$(ValueStr$, _
                4) + " "
            DO WHILE LEN(ValueStr$) <> 11
              ValueStr$ = " " + ValueStr$
            LOOP
            ValueStr$ = "-" + ValueStr$
          ELSE
            Gap% = INSTR(ValueStr$, " ")
            IF Gap% = 6 AND Column% = 78 THEN
              OutputRec$ = ""
              StartAt% = 11
            ELSE
              OutputRec$ = " "
              StartAt% = 12
            END IF
            ValueStr$ = " " + LEFT$(ValueStr$, Gap% - 1) + " " + _
                RIGHT$(ValueStr$, 4) + OutputRec$
            DO WHILE LEN(ValueStr$) <> StartAt%
              ValueStr$ = " " + ValueStr$
            LOOP
          END IF
          Record$ = LEFT$(Record$, FieldPos% - 1) + ValueStr$ + MID$(Record$, _
              FieldPos% + 12)
        NEXT FieldPos%
        PRINT #FileNo%, Record$
      END IF
    LOOP UNTIL Done%
  END IF
  CLOSE #FileNo%
  KILL PortFile$
  NAME "twterm.tmp" AS PortFile$
  LINE (4, 336)-(634, 344), 9, BF
END SUB

' Pick out the hot letters marked with an ampersand.
SUB Choices (Text$, Normal%, Bg%, Hot%, Keys%)
  LINE (4, 336)-(634, 344), 9, BF
  X% = (640 - (LEN(Text$) - Keys%) * 8) / 2
  FOR I% = 1 TO Keys%
    Amp% = INSTR(Text$, "&")
    PxZ% = FPRINT%(0, LEFT$(Text$, Amp% - 1), X%, 337, Normal%, Bg%, 8)
    X% = X% + LEN(LEFT$(Text$, Amp% - 1)) * 8
    PxZ% = FPRINT%(0, MID$(Text$, Amp% + 1, 1), X%, 337, Hot%, Bg%, 8)
    X% = X% + 8
    Text$ = MID$(Text$, Amp% + 2)
  NEXT I%
  PxZ% = FPRINT%(0, Text$, X%, 337, Normal%, Bg%, 8)
END SUB

' Read a field at the given row and column.
FUNCTION InputText$ (MaxLength%, Row%, Col%, Fore%, Back%)
  CONST ReturnKey = 13
  CONST DeleteKey = 8
  CONST MaxChar = 127
  LOCATE Row%, Col%
  COLOR Fore%
  DO
    DO
      KeyIn$ = INKEY$
      Clock
    LOOP WHILE KeyIn$ = ""
    IF LEN(KeyIn$) = 2 THEN
      Extended% = 1
      KeyCode% = ASC(RIGHT$(KeyIn$, 1))
    ELSE
      Extended% = 0
      KeyCode% = ASC(KeyIn$)
    END IF
    IF Extended% = 0 AND KeyCode% = ReturnKey THEN
      InputText$ = AnswerText$
      EXIT FUNCTION
    ELSEIF Extended% = 0 AND KeyCode% = _
        DeleteKey AND Used% > 0 AND CurPos% > 0 THEN
      TextLeft$ = LEFT$(AnswerText$, CurPos% - 1)
      RightPart$ = RIGHT$(AnswerText$, Used% - CurPos%)
      AnswerText$ = TextLeft$ + RightPart$
      CurPos% = CurPos% - 1
      Used% = Used% - 1
      LOCATE Row%, Col%
      IF Back% = 456 THEN
        LINE (Back%, 302)-(480, 312), 3, BF
      ELSE
        LINE (Back%, 335)-(634, 345), 9, BF
      END IF
      PRINT AnswerText$ + SPACE$(1);
      LOCATE Row%, Col% + CurPos%
    ELSEIF Extended% = 0 AND KeyCode% > 31 AND KeyCode% < MaxChar AND _
        MaxLength% > Used% THEN
      TextLeft$ = LEFT$(AnswerText$, CurPos%)
      RightPart$ = RIGHT$(AnswerText$, Used% - CurPos%)
      AnswerText$ = TextLeft$ + CHR$(KeyCode%) + RightPart$
      Used% = Used% + 1
      CurPos% = CurPos% + 1
      LOCATE Row%, Col%
      IF Back% = 456 THEN
        LINE (Back%, 302)-(480, 312), 3, BF
      ELSE
        LINE (Back%, 335)-(634, 345), 9, BF
      END IF
      PRINT AnswerText$;
      LOCATE Row%, Col% + Used%
    ELSE
      BEEP
    END IF
  LOOP
END FUNCTION

' Leave room for the answer when centering the prompt.
SUB Ask (Prompt$, Reply$, MaxLen%, Ink%, Fore%, Back%, Snd%)
  CONST WindowWidth = 639
  CONST BottomLine = 337
  IF Snd% = 1 THEN
    Effect 6
  END IF
  Row% = CSRLIN
  Col% = POS(0)
  X% = LEN(Prompt$) * 8 + MaxLen% * 8 + 16
  X% = (WindowWidth - X%) / 2
  FieldX% = LEN(Prompt$) * 8 + X%
  Attr% = Fore% + 128 XOR Back%
  LINE (4, 336)-(634, 344), 9, BF
  Px% = FPRINT%(0, Prompt$, X%, BottomLine, Ink%, 9, 8)
  Px% = (FieldX% + 24) / 8
  Reply$ = InputText$(MaxLen%, 43, Px%, Attr%, FieldX%)
  LINE (4, 336)-(634, 344), 9, BF
  CONST MsgWidth = 98
  LOCATE Row%, Col%
END SUB

' Set the prompt endings for this game.
SUB QUITMSG
  Opt$(9) = "p)?"
  IF Version% > 0 THEN
    Opt$(0) = "p)? :"
    Opt$(23) = "one?"
    Opt$(24) = "T]?"
    Opt$(25) = "duct?"
    Opt$(26) = "uit)?"
    Opt$(27) = "nt?"
    Opt$(28) = "pet?"
  ELSE
    Opt$(0) = "lp) :"
    Opt$(23) = "one ?"
    Opt$(24) = "T] ?"
    Opt$(25) = "tion?"
    Opt$(26) = "uit) ?"
    Opt$(27) = "nt ?"
    Opt$(28) = "t ? :"
  END IF
END SUB

' Keep the clock running while waiting for a key.
FUNCTION GetKey% (Poll%, Wipe%)
  DO
    K$ = UCASE$(INKEY$)
    Clock
  LOOP UNTIL Poll% OR LEN(K$)
  SELECT CASE LEN(K$)
  CASE 1
    GetKey% = ASC(K$)
  CASE 2
    GetKey% = -ASC(RIGHT$(K$, 1))
  END SELECT
  IF Wipe% = 1 THEN
    LINE (4, 336)-(634, 344), 9, BF
  END IF
END FUNCTION

' Show the commands for the current Trade Wars prompt.
SUB GameMenu (Id%)
  IF Rows% = 24 THEN
    Row% = CSRLIN
    Col% = POS(0)
    LINE (285, 205)-(636, 293), 7, BF
    Y% = 206
    X% = 290
    ' use the table for this prompt
    SELECT CASE Id%
    CASE 1
      RESTORE
    CASE 2
      RESTORE Computer
    CASE 3
      RESTORE Planet
      X% = 338
    CASE 4
      RESTORE Dock
      X% = 338
    CASE 5
      RESTORE Corp
    CASE 6
      RESTORE Citadel
    CASE 7
      RESTORE Shop
    CASE 8
      RESTORE Tavern
      X% = 338
    CASE 9
      RESTORE Yard
      X% = 348
    CASE ELSE
      RESTORE
    END SELECT
    FOR I% = 1 TO 22
      READ Caption$
      IF Caption$ <> "" THEN
        Px% = FPRINT%(0, "( ) " + Caption$, X%, Y%, 0, 7, 7)
      END IF
      READ Caption$
      Px% = FPRINT%(0, Caption$, X% + 7, Y%, 4, 7, 7)
      Y% = Y% + 8
      IF I% = 11 THEN
        X% = 496
        Y% = 206
      END IF
    NEXT I%
    IF Id% = 1 OR Id% = 2 THEN
      X% = 432
      Y% = 214
      IF Id% = 1 THEN
        Max% = 3
      ELSE
        Max% = 4
        X% = 412
      END IF
      FOR J% = 1 TO Max%
        READ Caption$
        Px% = FPRINT%(0, "( ) " + Caption$, X%, Y%, 0, 7, 7)
        READ Caption$
        Px% = FPRINT%(0, Caption$, X% + 7, Y%, 4, 7, 7)
        Y% = Y% + 8
      NEXT J%
    END IF
    LOCATE Row%, Col%
  END IF
END SUB

' Display the carrier warning once.
SUB Offline STATIC
  IF Attr% <> 99 THEN
    Row% = CSRLIN
    Attr% = 131
    COLOR Attr%
    LOCATE 1 + Row%, 1
    PRINT "NO CARRIER      Free Memory: "; FRE(-1); "   Free String Space: "; _
        FRE("")
    Attr% = 99
  END IF
END SUB

' Send a disk file to the printer.
SUB PrintFile (Pic%(), Lpt$)
  Row% = CSRLIN
  Col% = POS(0)
  IF Rows% = 24 THEN
    Button 11, 8, 15
  ELSE
    Effect 7
  END IF
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  Panel 0, 0, 640, 200, 15, 8, 7
  Box 7, 6, 627, 189, 8, 15, 7, 0
  Directory
  SCREEN 9, , 0, 0
  Px% = FPRINT%(0, "List of files in current directory.", 176, 182, 4, 7, 8)
  DO
    Ask "Enter name of file to print:", FileSpec$, 12, 14, 0, 9, SoundOn%
    IF FileSpec$ = "" THEN EXIT DO
    IF Exists%(FileSpec$) THEN
      IF K% THEN
Retry:
        ' start the file again on a retry
        F% = FREEFILE
        OPEN "I", #F%, FileSpec$
        OutF% = FREEFILE
        OPEN Lpt$ FOR OUTPUT AS #OutF%
        DO
          LINE INPUT #F%, InLine$
          PRINT #OutF%, InLine$
          IF EOF(F%) THEN EXIT DO
        LOOP
        PRINT #OutF%,
        CLOSE #F%, #OutF%
      ELSE
        Ask "Printer Not Ready.  Retry?  y/N", ReplyText$, 1, 14, 0, 9, _
            SoundOn%
        IF UCASE$(ReplyText$) = "Y" THEN GOTO Retry
      END IF
    ELSE
      Message "File Not Found!", 1
    END IF
  LOOP
  PCOPY 1, 0
  IF Rows% = 24 THEN
    Button 11, 15, 8
  ELSE
    Effect 7
  END IF
  LOCATE Row%, Col%
END SUB

' Use the BIOS to write coloured text at the cursor.
SUB WriteText (Txt$, Fg%, Bg%)
  Col% = POS(0) - 1
  Reg.bx = Fg% XOR Bg% XOR 128
  Reg.cx = 1
  FOR I% = 1 TO LEN(Txt$)
    Reg.ax = ASC(MID$(Txt$, I%, 1)) + 2304
    LOCATE , Col% + I%
    INTERRUPTX 16, Reg, OutReg
  NEXT I%
END SUB

' Check the PowerPak text.
SUB CheckPak (Id%, Mode%)
  IF RTRIM$(Pak(1)) = "Why don't you" THEN
    Ix% = Ix% + 1
  END IF
  IF RTRIM$(Pak(3)) = STRING$(3, " ") + "get a real job" THEN
    Ix% = Ix% + 1
  END IF
  IF RTRIM$(Pak(5)) = "and pay fo  th is" THEN
    Ix% = Ix% + 1
  END IF
  IF RTRIM$(Pak(7)) = "legitimately, $scumbag!" THEN
    Ix% = Ix% + 1
  END IF
  IF Ix% = 4 THEN
    Id% = 1
  END IF
  Code$ = Pak(2) + Pak(4) + Pak(6) + Pak(8)
  J% = 0
  FOR Ix% = 1 TO LEN(Code$)
    J% = J% + ASC(MID$(Code$, Ix%, 1))
  NEXT Ix%
  SELECT CASE Mode%
  CASE 0
    Mode% = J%
  CASE J%
    Mode% = 2
  CASE IS <> J%
    Mode% = 3
  END SELECT
END SUB

' Update the time on the control panel.
SUB Clock STATIC
  IF Rows% = 24 THEN
    Px% = FPRINT%(0, TIME$, 196, 211, 4, 3, 9)
    IF Effects% = 0 OR Effects% = 3 THEN EXIT SUB
    Tick% = Tick% + 1
    IF Tick% = 11 THEN
      Tick% = 1
    END IF
    IF Tick% = 6 THEN
      X% = 220
      Y% = 110
    ELSEIF Tick% = 1 THEN
      X% = 209
      Y% = 110
    END IF
    Y% = Y% + 11
    DO
      Ink% = INT(RND * 16 + 1)
    LOOP WHILE Ink% = 7
    Box Y%, X%, 10, 10, 15, 8, Ink%, 0
  END IF
END SUB

' Collect and display the names in the current directory.
SUB Directory
  REDIM Items$(88)
  Ink% = 143
  COLOR Ink%
  Spec$ = FindFile$("*.*")
  IF LEN(Spec$) THEN
    Items$(1) = Spec$
    N% = 2
    DO WHILE LEN(Spec$)
      Spec$ = FindFile$("")
      Items$(N%) = Spec$
      N% = N% + 1
      IF N% = 89 THEN EXIT DO
    LOOP
  END IF
  SortList Items$(), 1, N% - 1
  R% = 2
  C% = 34
  IF N% > 20 THEN
    C% = 24
  END IF
  IF N% > 39 THEN
    C% = 16
  END IF
  IF N% > 58 THEN
    C% = 6
  END IF
  FOR N% = C% TO 61 STEP 18
    FOR I% = 3 TO 21
      LOCATE I%, N%
      PRINT LEFT$(Items$(R%), 12)
      R% = R% + 1
    NEXT I%
  NEXT N%
END SUB

' Pull sector reports out of the capture file.
SUB ScanLog (Game$, Log$)
  Max% = 150
  Px% = FPRINT%(0, "Please wait while the .LOG file is being scanned.", 138, _
      337, 14, 9, 8)
  REDIM PageBuf(1 TO 50) AS STRING * 76
  REDIM Planets$(1 TO Max%)
  REDIM Cities$(1 TO Max%)
  REDIM YardList$(1 TO 35)
  REDIM Totals$(1 TO 5)
  FOR I% = 1 TO 5
    Totals$(I%) = "Not Found"
  NEXT I%
  ReadOn% = 0
  ' finish writing the capture before reading it back
  CLOSE #6
  Log$ = "OFF"
  MyLogFil$ = Game$ + ".LOG"
  MainFile$ = Game$ + ".DAT"
  DO
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF MID$(GetRec$, 37, 11) = "Planet Scan" THEN
      GOSUB PlanetList
    ELSEIF MID$(GetRec$, 38, 11) = "Planet Scan" THEN
      GOSUB ScanP
    ELSEIF LEFT$(GetRec$, 9) = "Sector  :" THEN
      GOSUB Sectors
    ELSEIF LEFT$(GetRec$, 10) = "The port G" THEN
      Bust%(SVAL%(Src$)) = 1
    ELSEIF MID$(GetRec$, 10, 13) = "Current Stats" THEN
      GOSUB GetStats
    END IF
  LOOP UNTIL Done%
  F% = FREEFILE
  IF Exists%(MainFile$) THEN
    OPEN "I", #F%, MainFile$
    DO UNTIL EOF(F%)
      LINE INPUT #F%, GetRec$
      IF EOF(F%) THEN EXIT DO
      IF RIGHT$(GetRec$, 8) = "d Ports:" THEN
        LINE INPUT #F%, GetRec$
        DO
          LINE INPUT #F%, GetRec$
          IF LEN(GetRec$) = 0 OR MID$(GetRec$, 4, 4) = "None" THEN EXIT DO
          N% = 0
          DO
            N% = N% + 1
            IF N% > 50 THEN
              N% = 50
            END IF
            IF LEFT$(PageBuf(N%), 36) = LEFT$(GetRec$, 36) THEN
              J% = 0
              EXIT DO
            END IF
            IF MID$(PageBuf(N%), 6, 1) <> ":" THEN
              PageBuf(N%) = GetRec$
              Row% = Row% + 1
              EXIT DO
            END IF
          LOOP
        LOOP
      END IF
      IF RIGHT$(GetRec$, 8) = "e Ports:" THEN
        Lo% = 0
        LINE INPUT #F%, GetRec$
        DO
          LINE INPUT #F%, GetRec$
          IF LEN(GetRec$) = 0 OR EOF(F%) THEN EXIT DO
          FOR I% = 7 TO 27 STEP 10
            Lo% = SVAL%(MID$(GetRec$, I%, 4))
            IF Lo% > 0 THEN
              Bust%(Lo%) = 1
            END IF
          NEXT I%
        LOOP
      END IF
    LOOP
  END IF
  CLOSE #F%
  I% = 1
  Hit% = 0
  DO WHILE MID$(PageBuf(I%), 6, 1) = ":"
    IF LEFT$(PageBuf(I%), 4) > LEFT$(PageBuf(I% + 1), 4) THEN
      SWAP PageBuf(I%), PageBuf(I% + 1)
      Hit% = 1
    END IF
    I% = I% + 1
    IF MID$(PageBuf(I% + 1), 6, 1) <> ":" AND Hit% = 1 THEN
      I% = 1
      Hit% = 0
    END IF
    IF MID$(PageBuf(I% + 1), 6, 1) <> ":" THEN EXIT DO
  LOOP
  IF MID$(PageBuf(2), 6, 1) = ":" AND MID$(PageBuf(1), 6, 1) <> ":" THEN
    PageBuf(1) = PageBuf(2)
    PageBuf(2) = ""
  END IF
  F% = FREEFILE
  OPEN "o", #F%, MainFile$
  IF RIGHT$(Totals$(3), 1) = "%" THEN
    I% = SVAL%(LEFT$(Totals$(3), 3))
    Rate! = SVAL%(Totals$(2)) / 100
    Lo% = I% * Rate!
  ELSE
    Lo% = SVAL%(Totals$(3))
  END IF
  PRINT #F%, "        " + ShipText$
  PRINT #F%, " "
  PRINT #F%, STRING$(78, "-")
  PRINT #F%, " "
  PRINT #F%, "     Planets in the game: "; Totals$(2)
  PRINT #F%, "  How many with Citadels: "; Lo%
  PRINT #F%, "    Fighters in the game: "; Totals$(4)
  PRINT #F%, "       Mines in the game: "; Totals$(5)
  PRINT #F%, "  Credits on hand to rob: "; Totals$(1)
  PRINT #F%, " "
  PRINT #F%, STRING$(78, "-")
  PRINT #F%, "** You Found These Planets And Ports:"
  PRINT #F%, " "
  IF MID$(PageBuf(1), 6, 1) = ":" THEN
    FOR I% = 1 TO 50
      Lo% = INSTR(PageBuf(I%), ":")
      IF Lo% <> 0 THEN
        Lo% = INSTR(PageBuf(I%), "Class 0")
        IF Lo% <> 0 THEN
          PRINT #F%, PageBuf(I%)
        ELSE
          Lo% = INSTR(PageBuf(I%), "Class 9")
          IF Lo% <> 0 THEN
            PRINT #F%, PageBuf(I%)
          ELSE
            Ok% = 0
            FOR Lo% = 1 TO Max%
              IF LEFT$(PageBuf(I%), 4) = MID$(Planets$(Lo%), 2, 4) THEN
                Ok% = 1
                Lo% = Max%
              END IF
            NEXT Lo%
            IF Ok% = 0 THEN
              FOR Lo% = 1 TO Max%
                IF LEFT$(PageBuf(I%), 4) = MID$(Cities$(Lo%), 2, 4) THEN
                  Ok% = 1
                  Lo% = Max%
                END IF
              NEXT Lo%
            END IF
            IF Ok% = 0 THEN
              PRINT #F%, PageBuf(I%)
            END IF
          END IF
        END IF
      ELSE
        I% = 50
        PRINT #F%,
      END IF
    NEXT I%
  ELSE
    PRINT #F%, "   None Found In .LOG File"
    PRINT #F%, " "
  END IF
  PRINT #F%, STRING$(78, "-")
  PRINT #F%, "** You Have These Planets:"
  PRINT #F%, " "
  IF Planets$(1) <> "" THEN
    Lo% = 1
    FOR I% = 2 TO Max%
      IF MID$(Planets$(I%), 27, 20) = "Personal Planet Scan" THEN
        Lo% = I%
      END IF
    NEXT I%
    FOR I% = Lo% TO Hi%
      PRINT #F%, Planets$(I%)
    NEXT I%
  ELSE
    PRINT #F%, "   No Personal Planets Found In .LOG File"
    PRINT #F%,
  END IF
  IF Cities$(1) <> "" THEN
    Lo% = 1
    FOR I% = 2 TO Max%
      IF MID$(Cities$(I%), 27, 21) = "Corporate Planet Scan" THEN
        Lo% = I%
      END IF
    NEXT I%
    FOR I% = Lo% TO Last%
      PRINT #F%, Cities$(I%)
    NEXT I%
  ELSE
    PRINT #F%, "   No Corporate Planets Found In .LOG File"
    PRINT #F%,
  END IF
  PRINT #F%, STRING$(78, "-")
  CLOSE #F%
  REDIM PageBuf(1) AS STRING * 76
  ERASE Planets$
  ERASE Cities$
  ERASE YardList$
  ERASE Totals$
  ' free up the report space
  REDIM Defend(1) AS STRING * 64
  REDIM Mines$(1)
  REDIM LMines$(1)
  REDIM Fleet$(1)
  REDIM ShipList$(1)
  DO
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF MID$(GetRec$, 18, 10) = "Mine  Scan" THEN
      I% = 1
      GOSUB MineScan
    ELSEIF MID$(GetRec$, 17, 12) = "Limpet  Scan" THEN
      I% = 2
      GOSUB MineScan
    ELSEIF LEFT$(GetRec$, 6) = "<Info>" THEN
      GOSUB GetInfo
    ELSEIF LEFT$(GetRec$, 19) = "<Transport to Ship>" OR LEFT$(GetRec$, 18) = _
        "<Active Ship Scan>" THEN
      GOSUB FleetQ
    ELSEIF MID$(GetRec$, 10, 12) = "  Fighters  " THEN
      GOSUB Defs
    END IF
  LOOP UNTIL Done%
  F% = FREEFILE
  OPEN "A", #F%, MainFile$
  PRINT #F%, "** Fleet Location:"
  PRINT #F%,
  I% = 1
  IF ShipList$(1) <> "" THEN
    FOR I% = 1 TO 100
      IF ShipList$(I%) <> "" THEN
        PRINT #F%, LEFT$(ShipList$(I%), 74)
      ELSE
        EXIT FOR
      END IF
    NEXT I%
    PRINT #F%,
  ELSE
    PRINT #F%, "   No Ships Found In .LOG File"
    PRINT #F%,
  END IF
  PRINT #F%, STRING$(78, "-")
  PRINT #F%, "** Ship Inventory:"
  PRINT #F%,
  I% = 1
  IF Fleet$(1) <> "" THEN
    DO
      IF Fleet$(I%) <> "" THEN
        PRINT #F%, Fleet$(I%)
      ELSE
        EXIT DO
      END IF
      I% = I% + 1
      IF I% = 26 THEN EXIT DO
    LOOP
    PRINT #F%,
  ELSE
    PRINT #F%, "   Ship Inventory Not Found In .LOG File"
    PRINT #F%,
  END IF
  PRINT #F%, STRING$(78, "-")
  PRINT #F%, "** You Have These Deployed Fighters:"
  PRINT #F%,
  IF VAL(LEFT$(Defend(1), 4)) <> 0 THEN
    FOR I% = 1 TO 300
      IF VAL(LEFT$(Defend(I%), 4)) = 0 THEN
        PRINT #F%, Defend(I%)
        I% = 300
      END IF
      PRINT #F%, Defend(I%)
    NEXT I%
  ELSE
    PRINT #F%, "   No Fighters Found In .LOG File"
    PRINT #F%,
  END IF
  PRINT #F%, STRING$(78, "-")
  PRINT #F%, "** You Have These Deployed Armid Mines:"
  PRINT #F%,
  IF Mines$(1) <> "" THEN
    FOR I% = 1 TO 250
      IF Mines$(I%) = "" THEN
        I% = 250
      END IF
      PRINT #F%, Mines$(I%)
    NEXT I%
  ELSE
    PRINT #F%, "   No Mines Found In .LOG File"
    PRINT #F%,
  END IF
  PRINT #F%, "** You Have These Deployed Limpet Mines:"
  PRINT #F%,
  IF LMines$(1) <> "" THEN
    FOR I% = 1 TO 300
      IF LMines$(I%) = "" THEN
        I% = 300
      END IF
      PRINT #F%, LMines$(I%)
    NEXT I%
  ELSE
    PRINT #F%, "   No Mines Found In .LOG File"
    PRINT #F%,
  END IF
  PRINT #F%, STRING$(78, "-")
  FOR I% = 1 TO Sectors%
    IF 1 = Bust%(I%) THEN
      GotAny% = 1
      I% = Sectors%
    END IF
  NEXT I%
  IF GotAny% = 1 THEN
    N% = 0
    GetRec$ = ""
    PRINT #F%, "** You Have Been Busted At These Ports:"
    PRINT #F%,
    FOR I% = 1 TO Sectors%
      IF Bust%(I%) <> 0 THEN
        N% = N% + 1
        IF N% = 4 THEN
          PRINT #F%, GetRec$
          GetRec$ = ""
          N% = 0
          I% = I% - 1
        ELSE
          Src$ = LTRIM$(STR$(I%))
          DO WHILE LEN(Src$) <> 4
            Src$ = " " + Src$
          LOOP
          GetRec$ = GetRec$ + "      " + Src$
        END IF
      END IF
    NEXT I%
    PRINT #F%, GetRec$
  END IF
  PRINT #F%,
  PRINT #F%,
  CLOSE #F%
  ERASE Defend
  ERASE Mines$
  ERASE LMines$
  ERASE Fleet$
  ERASE ShipList$
  Assets Game$
  LINE (4, 336)-(634, 344), 9, BF
  EXIT SUB
GetInfo:
  GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
  REDIM Fleet$(1 TO 25)
  I% = 0
  DO
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF Done% THEN EXIT DO
    I% = I% + 1
    IF I% = 26 THEN
      I% = 25
    END IF
    Fleet$(I%) = GetRec$
  LOOP WHILE GetRec$ <> ""
  RETURN
FleetQ:
  ' the dashed line ends the fleet list
  DO WHILE LEFT$(GetRec$, 4) <> "----"
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF Done% THEN EXIT DO
  LOOP
  IF Done% THEN
    RETURN
  END IF
  REDIM ShipList$(1 TO 100)
  I% = 0
  F% = 0
  DO
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF Done% THEN EXIT DO
    I% = I% + 1
    IF I% = 101 THEN
      IF F% = 0 THEN
        Message LIMITS$, 1
      END IF
      I% = 100
      F% = 1
    END IF
    IF Version% = 0 THEN
      ShipList$(I%) = GetRec$
    ELSE
      FOR Lo% = LEN(GetRec$) TO 40 STEP -1
        IF MID$(GetRec$, Lo%, 1) > CHR$(47) AND MID$(GetRec$, Lo%, _
            1) < CHR$(58) THEN
          ReadPort$ = MID$(GetRec$, Lo% + 3)
          Lo% = 40
          DO WHILE LEN(ReadPort$) < 20
            ReadPort$ = ReadPort$ + " "
          LOOP
        END IF
      NEXT Lo%
      IF ReadPort$ <> "" THEN
        ShipList$(I%) = LEFT$(GetRec$, 9) + " " + MID$(GetRec$, 12, 25) + " "
        ShipList$(I%) = ShipList$(I%) + ReadPort$ + "   " + MID$(GetRec$, 36, _
            4) + "    " + MID$(GetRec$, 44, 4)
      END IF
      ReadPort$ = ""
    END IF
  LOOP WHILE GetRec$ <> ""
  RETURN
ScanP:
  REDIM Cities$(1 TO Max%)
  Last% = 0
  I% = 0
  DO
    IF GetRec$ <> "" THEN
      Last% = Last% + 1
      IF Last% > Max% THEN
        Last% = Max%
        IF I% = 0 THEN
          Message LIMITS$, 1
          I% = 1
        END IF
      END IF
      Cities$(Last%) = MID$(GetRec$, 2)
    END IF
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF Done% THEN EXIT DO
    F% = INSTR(52, GetRec$, "Total")
  LOOP UNTIL F% <> 0 OR LEFT$(GetRec$, 4) = "No P"
  IF Last% < Max% THEN
    Last% = Last% + 1
  END IF
  Cities$(Last%) = MID$(GetRec$, 2)
  IF LEFT$(GetRec$, 4) = "No P" THEN
    Cities$(Last%) = GetRec$
  END IF
  RETURN
PlanetList:
  REDIM Planets$(1 TO Max%)
  Hi% = 0
  I% = 0
  DO
    IF GetRec$ <> "" THEN
      Hi% = Hi% + 1
      IF Hi% > Max% THEN
        Hi% = Max%
        IF I% = 0 THEN
          Message LIMITS$, 1
          I% = 1
        END IF
      END IF
      Planets$(Hi%) = MID$(GetRec$, 2)
    END IF
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF Done% THEN EXIT DO
    F% = INSTR(52, GetRec$, "Total")
  LOOP UNTIL F% <> 0 OR LEFT$(GetRec$, 4) = "No P"
  IF Hi% < Max% THEN
    Hi% = Hi% + 1
  END IF
  Planets$(Hi%) = MID$(GetRec$, 2)
  IF LEFT$(GetRec$, 4) = "No P" THEN
    Planets$(Hi%) = GetRec$
  END IF
  RETURN
Sectors:
  REDIM YardList$(1 TO 35)
  ' pick out the port before sorting the other entries
  GOSUB GetPortInfo
  YardList$(1) = GetRec$
  I% = 1
  F% = 0
  DO
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF GetRec$ = "" THEN EXIT DO
    I% = I% + 1
    IF I% = 36 THEN
      I% = 35
      IF F% = 0 THEN
        Message LIMITS$, 1
        F% = 1
      END IF
    END IF
    YardList$(I%) = GetRec$
  LOOP
  OreAmt$ = ""
  OrgAmt$ = ""
  WareNo$ = ""
  FOR Lo% = 2 TO I%
    SELECT CASE MID$(YardList$(Lo%), 11, 3)
    CASE "<<<", "(M)", "(K)", "(L)", "(O)", "(C)", "(H)", "(U)"
      Ok% = 1
    CASE ELSE
      Ok% = 0
    END SELECT
    IF Ok% = 1 THEN
      OrgAmt$ = MID$(YardList$(Lo%), 10, 28)
      DO WHILE LEN(OrgAmt$) <> 29
        OrgAmt$ = OrgAmt$ + " "
      LOOP
      IF LEFT$(YardList$(I%), 7) <> "Warps t" THEN
        War$ = " No warps found "
      ELSE
        F% = INSTR(YardList$(I%), ":")
        War$ = RIGHT$(YardList$(I%), LEN(YardList$(I%)) - F%)
        War$ = LTRIM$(War$)
      END IF
      War$ = Src$ + " :" + OrgAmt$ + ": " + War$
      IF Row% <> 0 THEN
        F% = 0
        FOR I2% = 1 TO Row%
          IF LEFT$(PageBuf(I2%), 36) = LEFT$(War$, 36) THEN
            IF MID$(War$, 39, 1) <> "N" THEN
              PageBuf(I2%) = War$
            END IF
            F% = 1
            I2% = Row%
          END IF
        NEXT I2%
        IF F% = 0 THEN
          Row% = Row% + 1
          PageBuf(Row%) = War$
        END IF
      ELSE
        Row% = Row% + 1
        PageBuf(Row%) = War$
      END IF
    END IF
    IF LEFT$(YardList$(Lo%), 9) = "Ports   :" THEN
      IF RIGHT$(YardList$(Lo%), 9) = "(Special)" OR RIGHT$(YardList$(Lo%), _
          10) = "(StarDock)" THEN
        IF RIGHT$(YardList$(Lo%), 9) = "(Special)" THEN
          OreAmt$ = MID$(YardList$(Lo%), 10, 28)
          DO WHILE LEN(OreAmt$) <> 29
            OreAmt$ = OreAmt$ + " "
          LOOP
          OreAmt$ = OreAmt$ + ":"
        ELSE
          OreAmt$ = " Stardock, Class 9           :"
          Opt$(16) = Src$
        END IF
        IF LEFT$(YardList$(I%), 7) <> "Warps t" THEN
          War$ = " No warps found "
        ELSE
          F% = INSTR(YardList$(I%), ":")
          War$ = RIGHT$(YardList$(I%), LEN(YardList$(I%)) - F%)
          War$ = " " + LTRIM$(War$)
        END IF
        War$ = Src$ + " :" + OreAmt$ + War$
        IF Row% <> 0 THEN
          F% = 0
          FOR I2% = 1 TO Row%
            IF LEFT$(PageBuf(I2%), 36) = LEFT$(War$, 36) THEN
              IF MID$(War$, 38, 1) <> "N" THEN
                PageBuf(I2%) = War$
              END IF
              F% = 1
              I2% = Row%
            END IF
          NEXT I2%
          IF F% = 0 THEN
            Row% = Row% + 1
            PageBuf(Row%) = War$
          END IF
        ELSE
          Row% = Row% + 1
          PageBuf(Row%) = War$
        END IF
      END IF
    END IF
  NEXT Lo%
  RETURN
Defs:
  REDIM Defend(1 TO 300) AS STRING * 64
  I% = 0
  F% = 0
  DO
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF Done% THEN EXIT DO
    IF INSTR(GetRec$, "Corp") OR INSTR(GetRec$, " Pers") THEN
      I% = I% + 1
      IF I% > 299 THEN
        I% = 299
        IF F% = 0 THEN
          Message LIMITS$, 1
          F% = 1
        END IF
      END IF
      Defend(I%) = MID$(GetRec$, 3)
    END IF
    IF LEFT$(GetRec$, 4) = "No f" THEN
      I% = 1
      EXIT DO
    END IF
  LOOP WHILE MID$(GetRec$, 20, 5) <> "Total"
  I% = I% + 1
  Defend(I%) = MID$(GetRec$, 3, 22)
  RETURN
MineScan:
  IF I% = 1 THEN
    REDIM Mines$(1 TO 250)
    I% = 0
    F% = 0
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    DO
      GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
      IF Done% THEN EXIT DO
      IF INSTR(GetRec$, " Corp") OR INSTR(GetRec$, "Personal") THEN
        I% = I% + 1
        IF I% > 249 THEN
          I% = 249
          IF F% = 0 THEN
            Message LIMITS$, 1
            F% = 1
          END IF
        END IF
        Mines$(I%) = MID$(GetRec$, 3)
      END IF
      IF LEFT$(GetRec$, 4) = "No m" THEN
        I% = 1
        EXIT DO
      END IF
    LOOP WHILE MID$(GetRec$, 20, 5) <> "Total"
    I% = I% + 1
    Mines$(I%) = MID$(GetRec$, 3)
  ELSEIF I% = 2 THEN
    REDIM LMines$(1 TO 300)
    I% = 0
    F% = 0
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    DO
      GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
      IF Done% THEN EXIT DO
      IF INSTR(GetRec$, " Corp") OR INSTR(GetRec$, "Personal") THEN
        I% = I% + 1
        IF I% > 299 THEN
          I% = 299
          IF F% = 0 THEN
            Message LIMITS$, 1
            F% = 1
          END IF
        END IF
        LMines$(I%) = MID$(GetRec$, 3)
      END IF
      IF LEFT$(GetRec$, 4) = "No L" OR LEFT$(GetRec$, 8) = "No mines" THEN
        I% = 1
        EXIT DO
      END IF
    LOOP WHILE MID$(GetRec$, 20, 5) <> "Total"
    I% = I% + 1
    LMines$(I%) = MID$(GetRec$, 3)
  END IF
  RETURN
GetStats:
  ' keep the ship line while reading its figures
  ShipText$ = GetRec$
  GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
  DO
    GetRec$ = ReadLine$(MyLogFil$, Done%, ReadOn%)
    IF GetRec$ = "" OR Done% THEN EXIT DO
    IF MID$(GetRec$, 16, 4) = "open" OR MID$(GetRec$, 18, 4) = "open" THEN
      Lo% = INSTR(GetRec$, "h of") + 3
      Totals$(1) = RIGHT$(GetRec$, LEN(GetRec$) - Lo%)
      Totals$(1) = LEFT$(Totals$(1), LEN(Totals$(1)) - 1)
    ELSEIF RIGHT$(GetRec$, 9) = "Citadels." THEN
      Lo% = INSTR(GetRec$, "planets") - 1
      Totals$(2) = LEFT$(GetRec$, Lo%)
      Lo% = INSTR(GetRec$, "%") - 3
      Totals$(3) = MID$(GetRec$, Lo%, 4)
      IF LEFT$(Totals$(3), 1) = "," THEN
        Totals$(3) = MID$(Totals$(3), 3)
      END IF
    ELSEIF INSTR(GetRec$, "Fighters") THEN
      Lo% = INSTR(GetRec$, "Fighters") - 1
      Totals$(4) = LEFT$(GetRec$, Lo%)
      Lo% = INSTR(GetRec$, "Mines")
      F% = INSTR(GetRec$, "and ") + 3
      Totals$(5) = MID$(GetRec$, F%, Lo% - F%)
    END IF
  LOOP
  RETURN
GetPortInfo:
  ' take the name up to the sector information
  I% = INSTR(GetRec$, " in ")
  Lo% = INSTR(GetRec$, ":")
  Lo% = Lo% + 2
  I% = I% - Lo%
  Src$ = MID$(GetRec$, Lo%, I%)
  DO WHILE LEN(Src$) <> 4
    Src$ = " " + Src$
  LOOP
  RETURN
END SUB

' Collect trader sightings from the log.
SUB ScanTraders (Spec$)
  First% = 1
  REDIM LogRows$(100)
  REDIM HitList$(20)
  REDIM Seen%(20, 2)
  REDIM Visitors$(1 TO 20)
  Px% = FPRINT%(0, "Now scanning .LOG file for info on other Traders.", 20, _
      337, 0, 9, 8)
  Px% = FPRINT%(0, "Use F1 to view .TRD file.", 428, 337, 15, 9, 8)
  DO
    Msg$ = ReadLine$(Spec$, Done%, Active%)
    IF Done% THEN EXIT DO
    IF LEFT$(Msg$, 9) = "Sector  :" THEN
      GOSUB GetDate
    ELSEIF LEFT$(Msg$, 9) = "Traders :" THEN
      DO
        N% = N% + 1
        IF N% = 21 THEN
          N% = 20
        END IF
        Trade$ = Region$ + "  " + MID$(Msg$, 11)
        Same% = 0
        FOR I% = 1 TO N%
          IF Visitors$(I%) = Trade$ THEN
            Same% = 1
          END IF
        NEXT I%
        IF Same% = 0 THEN
          Visitors$(N%) = Trade$
          IF Trader$ = "" THEN
            Trader$ = " **/**/**"
          END IF
        ELSE
          N% = N% - 1
        END IF
        Msg$ = ReadLine$(Spec$, Done%, Active%)
        Msg$ = ReadLine$(Spec$, Done%, Active%)
      LOOP WHILE LEFT$(Msg$, 1) = " "
    ELSEIF LEFT$(Msg$, 22) = "Received from Deployed" THEN
      TimeText$ = MID$(Msg$, 36, 11)
      Trader$ = MID$(Msg$, 52, 8) + "  " + TimeText$
      Msg$ = ReadLine$(Spec$, Done%, Active%)
      Same% = INSTR(Msg$, "'s")
      IF Same% <> 0 THEN
        Count% = Count% + 1
        I% = INSTR(Msg$, ":")
        Region$ = MID$(Msg$, 15, I% - 15)
        DO WHILE LEN(Region$) <> 4
          Region$ = " " + Region$
        LOOP
        Text$ = MID$(Msg$, I% + 2, Same% - I% - 2)
        DO WHILE LEN(Text$) <= 14
          Text$ = Text$ + " "
        LOOP
        IF LEN(Text$) > 15 THEN
          Text$ = LEFT$(Text$, 15)
        END IF
        LogRows$(Count%) = Region$ + " " + Text$ + "  " + TimeText$
      END IF
    ELSEIF LEFT$(Msg$, 8) = "Commerce" THEN
      I% = INSTR(28, Msg$, "AM")
      IF I% = 0 THEN
        I% = INSTR(28, Msg$, "PM")
      END IF
      IF I% <> 0 THEN
        IF Version% = 0 THEN
          QTime$ = MID$(Msg$, I% - 9, 11)
          IF AtDay$ = "" THEN
            I% = INSTR(19, Msg$, ":")
            AtDay$ = MID$(Msg$, I% + 1, 9)
          END IF
          Trader$ = AtDay$ + "  " + QTime$
        ELSE
          I% = INSTR(18, Msg$, ":")
          QTime$ = MID$(Msg$, I% + 2, 11)
          IF AtDay$ = "" THEN
            AtDate$ = MID$(Msg$, I% + 18)
            I% = INSTR("  JanFebMarAprMayJunJulAugSepOctNovDec", _
                LEFT$(AtDate$, 3))
            I% = I% / 3
            AtDay$ = LTRIM$(STR$(I%))
            IF LEN(AtDay$) = 1 THEN
              AtDay$ = "0" + AtDay$
            END IF
            AtDay$ = AtDay$ + "/"
            I% = INSTR(AtDate$, ",")
            I% = I% - 5
            IF I% < 1 THEN
              Message _
                  "Corrupt data in Commerce Report. Hope we don't crash!", 1
              Delay 36
              I% = 1
            END IF
            AtDate$ = MID$(AtDate$, 5, I%)
            IF I% = 1 THEN
              AtDate$ = "0" + AtDate$
            END IF
            AtDay$ = AtDay$ + AtDate$ + "/" + RIGHT$(Msg$, 2)
          END IF
          Trader$ = " " + AtDay$ + "  " + QTime$
        END IF
        Mode% = 1
      END IF
      TextRec$ = Msg$
      FOR I% = 1 TO 3
        Msg$ = ReadLine$(Spec$, Done%, Active%)
      NEXT I%
      Sz% = LEN(Msg$)
      IF LEFT$(Msg$, 10) = "No current" THEN
        Mode% = 0
      ELSEIF LEFT$(Msg$, 9) = "C  Shield" THEN
        Mode% = 0
      ELSEIF RIGHT$(Msg$, 5) = "left." THEN
        Mode% = 0
      ELSEIF LEFT$(Msg$, 8) = " -----  " THEN
        Mode% = 0
      ELSE
        Gap% = INSTR(Msg$, "day(s)")
        IF Gap% <> 0 THEN
          Mode% = 0
          IF MID$(Msg$, Gap% - 2, 1) = "1" THEN
            DataArea% = DataArea% + 1
            IF DataArea% > 20 THEN
              DataArea% = 20
            END IF
            HitList$(DataArea%) = Region$ + " " + Msg$
          END IF
        END IF
      END IF
    END IF
    IF Mode% = 1 THEN
      Count% = Count% + 1
      IF Version% > 0 THEN
        I% = INSTR(TextRec$, ":")
        TextRec$ = MID$(TextRec$, I% + 2, 11)
      ELSE
        TextRec$ = RIGHT$(TextRec$, 11)
      END IF
      I% = INSTR(Msg$, " docked")
      IF I% > 14 THEN
        I% = 15
      END IF
      Text$ = LEFT$(Msg$, I%)
      GOSUB GetTime
      DO WHILE LEN(Text$) <> 15
        Text$ = Text$ + " "
      LOOP
      LogRows$(Count%) = Region$ + " " + Text$ + "  " + TimeText$
    END IF
    Mode% = 0
  LOOP
  GOSUB SortLog
  Done% = 0
  Active% = 0
  IF Trader$ = "" THEN
    Message "No Data Found", 1
  ELSE
    Trader$ = "Trader Log for past 24 hours. Ending Stardate:" + Trader$
    COLOR 1, 0
    Same% = INSTR(Spec$, ".")
    Spec$ = LEFT$(Spec$, Same% - 1) + ".TRD"
    Same% = FREEFILE
    OPEN "a", #Same%, Spec$
    PRINT #Same%, Trader$
    I% = 0
    DO
      I% = I% + 1
      IF HitList$(I%) = "" THEN EXIT DO
      PRINT #Same%, HitList$(I%)
    LOOP WHILE I% <> 20
    FOR I% = Gap% TO 1 STEP -1
      IF RIGHT$(LogRows$(I%), 2) <> "PM" THEN
        IF LogRows$(I%) <> Trade$ THEN
          PRINT #Same%, LogRows$(I%)
          Trade$ = LogRows$(I%)
          LogRows$(I%) = ""
        END IF
      END IF
    NEXT I%
    FOR I% = Gap% TO 1 STEP -1
      IF RIGHT$(LogRows$(I%), 2) <> "AM" AND LogRows$(I%) <> "" THEN
        IF LogRows$(I%) <> Trade$ THEN
          PRINT #Same%, LogRows$(I%)
          Trade$ = LogRows$(I%)
          LogRows$(I%) = ""
        END IF
      END IF
    NEXT I%
    FOR I% = 1 TO N%
      IF Visitors$(I%) <> "" THEN
        PRINT #Same%, Visitors$(I%)
      END IF
    NEXT I%
    CLOSE #Same%
  END IF
  ERASE LogRows$
  ERASE HitList$
  ERASE Seen%
  ERASE Visitors$
  EXIT SUB
GetDate:
  ' hold the last date across the change of day
  TheDate$ = Region$
  Region$ = MID$(Msg$, 11)
  Same% = INSTR(Region$, " ")
  Region$ = LEFT$(Region$, Same% - 1)
  DO WHILE LEN(Region$) <> 4
    Region$ = " " + Region$
  LOOP
  RETURN
GetTime:
  ' get the year from the date on the log
  YearNo% = SVAL%(MID$(TextRec$, 7, 2))
  RunYrs$ = STR$(YearNo%)
  YearNo% = 0
  RunYrs$ = LTRIM$(RunYrs$)
  IF LEN(RunYrs$) = 1 THEN
    RunYrs$ = "0" + RunYrs$
  END IF
  IF RIGHT$(TextRec$, 2) = "PM" THEN
    YearNo% = YearNo% + 720
  END IF
  Month% = SVAL%(LEFT$(TextRec$, 2))
  YearNo% = YearNo% + Month% * 60
  Month% = SVAL%(MID$(TextRec$, 4, 2))
  YearNo% = YearNo% + Month%
  I% = INSTR(Msg$, "hours")
  IF I% <> 0 THEN
    I% = INSTR(Msg$, "docked ")
    I% = I% + 7
    IF MID$(Msg$, I% + 1, 1) = " " THEN
      Trade$ = MID$(Msg$, I%, 1)
    ELSE
      Trade$ = MID$(Msg$, I%, 2)
    END IF
    Minutes% = SVAL%(Trade$) * 60
  END IF
  I% = INSTR(Msg$, "minutes")
  IF I% <> 0 THEN
    I% = I% - 3
    IF MID$(Msg$, I%, 1) = " " THEN
      Trade$ = MID$(Msg$, I% + 1, 1)
    ELSE
      Trade$ = MID$(Msg$, I%, 2)
    END IF
    Minutes% = Minutes% + SVAL%(Trade$)
  END IF
  Minutes% = YearNo% - Minutes%
  IF Minutes% < 0 THEN
    Minutes% = Minutes% + 1440
  END IF
  IF Minutes% > 719 THEN
    AmPm$ = "PM"
  ELSE
    AmPm$ = "AM"
  END IF
  Hour% = Minutes% \ 60
  Minutes% = Minutes% - Hour% * 60
  IF Hour% > 12 THEN
    Hour% = Hour% - 12
  END IF
  Trade$ = STR$(Minutes%)
  Trade$ = LTRIM$(Trade$)
  IF LEN(Trade$) = 1 THEN
    Trade$ = "0" + Trade$
  END IF
  TimeText$ = STR$(Hour%)
  TimeText$ = LTRIM$(TimeText$)
  IF LEN(TimeText$) = 1 THEN
    TimeText$ = "0" + TimeText$
  END IF
  TimeText$ = TimeText$ + ":" + Trade$ + ":" + RunYrs$ + " " + AmPm$
  RETURN
SortLog:
  Gap% = 0
  DO
    Gap% = Gap% + 1
    IF LogRows$(Gap%) = "" THEN EXIT DO
  LOOP
  Gap% = Gap% - 1
  Lo% = 1
  Hi% = Gap%
  DO
    DO
      J% = Lo%
      K% = Hi%
      SwapIt% = -1
      DO
        Pass% = Pass% + 1
        IF RIGHT$(LogRows$(J%), 11) > RIGHT$(LogRows$(K%), 11) THEN
          Comps% = Comps% + 1
          Tmp$ = LogRows$(J%)
          LogRows$(J%) = LogRows$(K%)
          LogRows$(K%) = Tmp$
          SwapIt% = SGN(-SwapIt%)
        END IF
        IF SwapIt% = 1 THEN
          J% = J% + 1
        ELSE
          K% = K% - 1
        END IF
      LOOP WHILE J% < K%
      IF J% + 1 >= Hi% THEN GOTO Narrow
      Total% = Total% + 1
      Seen%(Total%, 1) = J% + 1
      Seen%(Total%, 2) = Hi%
Narrow:
      ' try the lower half of the list
      Hi% = J% - 1
Again:
    LOOP WHILE Lo% < Hi%
    IF Total% = 0 THEN EXIT DO
    Lo% = Seen%(Total%, 1)
    Hi% = Seen%(Total%, 2)
    Total% = Total% - 1
  LOOP
  RETURN
END SUB

' Send the dial string and wait for the modem reply.
SUB Dial (Sec%, Expected$)
  IF Sec% = 0 THEN
    Ink% = 4
  ELSE
    Ink% = Sec%
  END IF
  Started! = TIMER
  LINE (4, 336)-(634, 344), 9, BF
  DO
    IF DataWaiting% THEN
      Ch$ = CHR$(ReadChar%)
      Answer$ = Answer$ + Ch$
      IF ASC(Ch$) = 10 OR ASC(Ch$) = 13 THEN
        IF ASC(Ch$) = 10 THEN
          PRINT
        END IF
        GOSUB Connect
        Answer$ = ""
      ELSE
        PRINT Ch$;
      END IF
    END IF
    Elapsed% = TIMER - Started!
    Px% = FPRINT%(0, "Now Dialing  " + STR$(Elapsed%), 260, 337, 14, 9, 8)
    IF Elapsed% > Ink% THEN
      GOSUB Connect
      LINE (4, 336)-(634, 344), 9, BF
      IF Ink% = 4 THEN
        PRINT "Problem Initializing Modem"
        Sec% = -2
        EXIT DO
      ELSE
        PRINT "Timeout!"
        Sec% = -1
        EXIT DO
      END IF
    END IF
    IF Sec% <> 0 THEN
      IF INSTR(Answer$, "NO CARRIER") THEN
        Sec% = -1
        EXIT DO
      END IF
      IF INSTR(Answer$, "BUSY") THEN
        Sec% = -1
        EXIT DO
      END IF
      IF INSTR(Answer$, "NO DIAL") THEN
        Sec% = -1
        EXIT DO
      END IF
    END IF
    IF INKEY$ = CHR$(27) THEN
      Sec% = -1
      EXIT DO
    END IF
  LOOP UNTIL INSTR(Answer$, Expected$)
  EXIT SUB
Connect:
  Col% = POS(0)
  Row% = CSRLIN
  IF Rows% < Row% THEN
    Scroll 1, 1, Rows%, 80, 1, 0
    IF Rows% = 24 THEN
      Y% = 184
    ELSE
      Y% = 312
    END IF
    LOCATE Rows%, 1
  END IF
  RETURN
END SUB

' Put back the terminal after a full screen display.
SUB RestoreScreen (Pic%(), Y%)
  SCREEN 9, , 0, 1
  WIDTH 80, 43
  IF Rows% = 24 THEN
    Picture "L", "TWSCRN1", 0, 201, Pic%()
    Picture "L", "temp", 0, 0, Pic%()
    Status 2
  ELSE
    Picture "L", "temp", 0, Y%, Pic%()
    IF Y% > 0 THEN
      Row% = Y% * 5! / 8
      IF Row% = 0 THEN
        Row% = 1
      END IF
      StarField 640, Y%, 0, Row%
      Row% = Y% + 200
      Y% = 331 - Row%
      IF Y% > 0 THEN
        StarField 640, Y%, Row%, Y% * 5! / 8
      END IF
    ELSE
      Row% = Y% * 5! / 8
      IF Row% = 0 THEN
        Row% = 1
      END IF
      StarField 640, 130, 200, 80
    END IF
  END IF
  SCREEN 9, , 0, 0
  IF Rows% <> 24 THEN
    Box 0, 331, 640, 18, 15, 8, 7, 0
    Box 2, 333, 636, 14, 8, 15, 7, 0
    LINE (4, 335)-(634, 345), 9, BF
  END IF
  Effect 7
END SUB

' Remove busted ports from the game file.
SUB ClearBusts (Game$)
  Count% = 0
  ' close the bust file before replacing it
  CLOSE #8
  CLOSE #5
  FOR I% = 1 TO Sectors%
    IF 1 = Bust%(I%) THEN
      I% = Sectors%
      Count% = 1
    END IF
  NEXT I%
  IF Count% = 1 THEN
    DataFile$ = Game$ + ".DAT"
    Skip% = 0
    IF Exists%(DataFile$) THEN
      OPEN "I", #5, DataFile$
      OPEN "o", #8, "temp.fil"
      DO
        LINE INPUT #5, Rec$
        PRINT #8, Rec$
      LOOP UNTIL RIGHT$(Rec$, 8) = "e Ports:" OR EOF(5)
      IF RIGHT$(Rec$, 8) <> "e Ports:" THEN
        PRINT #8, "** You Have Been Busted At These Ports:"
      ELSE
        Rec$ = ""
      END IF
      PRINT #8,
      GOSUB WriteList
      CLOSE #8
      CLOSE #5
      KILL DataFile$
      NAME "temp.fil" AS DataFile$
    ELSE
      OPEN "o", #8, DataFile$
      PRINT #8, "** You Have Been Busted At These Ports:"
      PRINT #8,
      GOSUB WriteList
      CLOSE #8
    END IF
  END IF
  EXIT SUB
WriteList:
  N% = 0
  Rec$ = ""
  FOR I% = 1 TO Sectors%
    IF Bust%(I%) <> 0 THEN
      N% = N% + 1
      IF N% = 4 THEN
        PRINT #8, Rec$
        Rec$ = ""
        N% = 0
        I% = I% - 1
      ELSE
        SectorText$ = LTRIM$(STR$(I%))
        DO WHILE LEN(SectorText$) <> 4
          SectorText$ = " " + SectorText$
        LOOP
        Rec$ = Rec$ + "      " + SectorText$
      END IF
    END IF
  NEXT I%
  PRINT #8, Rec$
  RETURN
END SUB

' Move the stars in the upper window.
SUB Stars STATIC
  IF Ready% = 0 THEN
    Ready% = 1
    Count% = 20
    REDIM StarX%(1 TO Count%, 1 TO 6)
    REDIM StarY%(1 TO Count%, 1 TO 6)
    Ink% = 14
    Xmin% = 0
    Ymin% = 14
    Xmax% = 639
    Ymax% = 200
    COLOR Ink%
    FOR I% = 1 TO 3
      StarX%(1, I%) = RND(1) * Xmax%
      StarY%(1, I%) = RND(1) * Ymax%
    NEXT I%
    FOR I% = 4 TO 6
      Dx% = RND(1) * 5 + 1
      IF RND(1) > .5 THEN
        Dx% = -Dx%
      END IF
      Dy% = RND(1) * 5 + 14
      IF RND(1) > .5 THEN
        Dy% = -Dy%
      END IF
      StarX%(1, I%) = Dx%
      StarY%(1, I%) = Dy%
    NEXT I%
    StarX%(1, 2) = 260
    StarY%(1, 2) = 200
    StarX%(1, 3) = 380
    StarY%(1, 3) = 200
    LINE (0, 0)-(639, 201), 7, B
  END IF
  StepNo% = StepNo% + 1
  IF StepNo% > 75 THEN
    StepNo% = 0
    Ymin% = RND(1) * 13 + 2
    StarField 639, 162, 30, 7
    LINE (0, 0)-(639, 201), 7, B
  END IF
  COLOR Ymin%
  LINE (StarX%(1, 1), StarY%(1, 1))-(StarX%(1, 2), StarY%(1, 2))
  LINE -(StarX%(1, 3), StarY%(1, 3))
  LINE -(StarX%(1, 1), StarY%(1, 1))
  FOR I% = Count% TO 2 STEP -1
    FOR J% = 1 TO 6
      StarX%(I%, J%) = StarX%(I% - 1, J%)
      StarY%(I%, J%) = StarY%(I% - 1, J%)
    NEXT J%
  NEXT I%
  FOR I% = 1 TO 1
    StarX%(1, I%) = StarX%(1, I%) + StarX%(1, I% + 3)
    StarY%(1, I%) = StarY%(1, I%) + StarY%(1, I% + 3)
    IF StarX%(1, I%) < 0 THEN
      StarX%(1, I%) = -StarX%(1, I%)
      Star% = RND(1) * 6 + 1
      IF StarX%(1, I% + 3) > 0 THEN
        StarX%(1, I% + 3) = -Star%
      ELSE
        StarX%(1, I% + 3) = Star%
      END IF
    END IF
    IF StarY%(1, I%) < 0 THEN
      StarY%(1, I%) = -StarY%(1, I%)
      Star% = RND(1) * 5 + 1
      IF StarY%(1, I% + 3) > 0 THEN
        StarY%(1, I% + 3) = -Star%
      ELSE
        StarY%(1, I% + 3) = Star%
      END IF
    END IF
    IF StarX%(1, I%) > Xmax% - 1 THEN
      StarX%(1, I%) = Xmax% - StarX%(1, I%) + Xmax%
      Star% = RND(1) * 6 + 1
      IF StarX%(1, I% + 3) > 0 THEN
        StarX%(1, I% + 3) = -Star%
      ELSE
        StarX%(1, I% + 3) = Star%
      END IF
    END IF
    IF StarY%(1, I%) > Ymax% - 1 THEN
      StarY%(1, I%) = Ymax% - StarY%(1, I%) + Ymax%
      Star% = RND(1) * 5 + 1
      IF StarY%(1, I% + 3) > 0 THEN
        StarY%(1, I% + 3) = -Star%
      ELSE
        StarY%(1, I% + 3) = Star%
      END IF
      Dy% = -Dy%
    END IF
  NEXT I%
  COLOR Xmin%
  LINE (StarX%(Count%, 1), StarY%(Count%, 1))-(StarX%(Count%, 2), _
      StarY%(Count%, 2))
  LINE -(StarX%(Count%, 3), StarY%(Count%, 3))
  LINE -(StarX%(Count%, 1), StarY%(Count%, 1))
END SUB

' Scroll a rectangle through the video BIOS.
SUB Scroll (Top%, LeftCol%, Bottom%, RightCol%, Lines%, Fill%)
  ' pack the corners as row and column for the bios
  DEF SEG = 0
  IF Fill% = 0 THEN
    Reg.bx = 0
  ELSE
    Reg.bx = 1792
  END IF
  DEF SEG
ScrollBox:
  Reg.cx = Top% * 256 - 256 OR LeftCol% - 1
  Reg.dx = Bottom% * 256 - 256 OR RightCol% - 1
  IF Lines% < 0 THEN
    Reg.ax = ABS(Lines%) OR 1792
  ELSE
ScrollUp:
    Reg.ax = Lines% OR 1536
  END IF
  INTERRUPTX 16, Reg, Reg
END SUB

' Move through the lines in the file window.
SUB PageKeys (First%, Count%, Last%, Mode%)
PageSize:
  IF Count% < 22 THEN
    Count% = 22
    Last% = 22
  END IF
  DO
ReadPageKey:
    K% = GetKey%(0, 0)
    IF K% >= 0 THEN EXIT DO
    SELECT CASE K%
    CASE -72
LineUp:
      IF First% = 1 THEN
        IF Mode% = 1 THEN
          BEEP
        END IF
        Count% = 22
      ELSE
        First% = First% - 1
        Count% = Count% - 1
        Scroll 3, 3, 24, 79, -1, 1
        Px% = FPRINT%(0, PageBuf(First%), 17, 16, 8, 7, 8)
      END IF
    CASE -80
LineDown:
      IF Count% >= Last% THEN
        IF Mode% = 1 THEN
          BEEP
        END IF
      ELSE
        First% = First% + 1
        Count% = Count% + 1
        Scroll 3, 3, 24, 79, 1, 1
        Px% = FPRINT%(0, PageBuf(Count%), 17, 184, 8, 7, 8)
      END IF
    CASE -81
PageDown:
      IF Count% >= Last% THEN
        IF Mode% = 1 THEN
          BEEP
        END IF
      ELSE
        First% = Count%
        Count% = First% + 22
        IF Last% < Count% THEN
          Count% = Last%
          First% = Last% - 21
        END IF
ShowNext:
        LINE (10, 7)-(632, 193), 7, BF
        FOR I% = 2 TO 23
          Px% = FPRINT%(0, PageBuf(I% + First% - 2), 17, I% * 8, 8, 7, 8)
        NEXT I%
      END IF
    CASE -73
PageUp:
      IF First% = 1 THEN
        IF Mode% = 1 THEN
          BEEP
        END IF
      ELSE
        Count% = First%
        First% = Count% - 22
        IF First% < 1 THEN
          First% = 1
          Count% = 22
        END IF
ShowPrev:
        LINE (10, 7)-(632, 193), 7, BF
        FOR I% = 2 TO 23
          Px% = FPRINT%(0, PageBuf(I% + First% - 2), 17, I% * 8, 8, 7, 8)
        NEXT I%
      END IF
    CASE ELSE
      X% = 1
    END SELECT
  LOOP WHILE X% <> 1
END SUB

' Gather the ship, planet and mine reports by sector.
SUB Assets (Game$)
  DataFile$ = Game$ + ".DAT"
  IF Exists%(DataFile$) THEN
    REDIM Entries$(1 TO 1000)
    N% = 1
    DO
      GameRec$ = ReadLine$(DataFile$, Done%, Active%)
      ' use the tail of the heading to tell the reports apart
      Report$ = RIGHT$(GameRec$, 8)
      SELECT CASE Report$
      CASE "d Ports:"
        GameRec$ = ReadLine$(DataFile$, Done%, Active%)
        DO
          GameRec$ = ReadLine$(DataFile$, Done%, Active%)
          IF LEFT$(GameRec$, 2) = "--" THEN EXIT DO
          Idx% = INSTR(GameRec$, "Class ")
          IF Idx% <> 0 THEN
            GOSUB GetEntry
            TypeNo$ = MID$(GameRec$, Idx% + 6, 1)
            GOSUB PutData
          END IF
        LOOP UNTIL Done%
      CASE "Planets:"
        DO
          F% = 2
          GOSUB ReadMore
          IF Work$ = "----" THEN EXIT DO
          IF F% <> 0 THEN
            GOSUB GetEntry
            ' allow more than one planet in a sector
            Idx% = VAL(SumText$) + 1
            SumText$ = LTRIM$(STR$(Idx%))
            IF LEN(SumText$) = 1 THEN
              SumText$ = "0" + SumText$
            END IF
            GOSUB PutData
          END IF
        LOOP UNTIL Done%
      CASE "ocation:"
ShipList:
        GameRec$ = ReadLine$(DataFile$, Done%, Active%)
        DO
          F% = 6
          GOSUB ReadMore
          IF Work$ = "----" THEN EXIT DO
          IF F% <> 0 THEN
            GOSUB GetEntry
            Value$ = MID$(GameRec$, 32, 8)
            GOSUB PutData
          END IF
        LOOP UNTIL Done%
      CASE "ighters:"
FigList:
        GameRec$ = ReadLine$(DataFile$, Done%, Active%)
        DO
          F% = 1
          GOSUB ReadMore
          IF Work$ = "----" THEN EXIT DO
          IF F% <> 0 THEN
            ArmyFigs$ = MID$(GameRec$, 11, 6)
            ' leave single fighters off the list
            IF ArmyFigs$ <> "     1" THEN
              GOSUB GetEntry
              ArmyFigs$ = MID$(GameRec$, 12, 5)
              GOSUB PutData
            END IF
          END IF
        LOOP UNTIL Done%
      CASE "d Mines:"
ArmidList:
        GameRec$ = ReadLine$(DataFile$, Done%, Active%)
        DO
          F% = 1
          GOSUB ReadMore
          IF Work$ = "** Y" THEN EXIT DO
          IF F% <> 0 THEN
            AMines$ = MID$(GameRec$, 14, 3)
            IF AMines$ <> "  1" THEN
              GOSUB GetEntry
              AMines$ = MID$(GameRec$, 14, 3)
              GOSUB PutData
            END IF
          END IF
        LOOP UNTIL Done%
LimpetList:
        ' limpet mines follow the armids
        DO
          F% = 1
          GOSUB ReadMore
          IF Work$ = "----" THEN EXIT DO
          IF F% <> 0 THEN
            LimpetQty$ = MID$(GameRec$, 14, 3)
            IF LimpetQty$ <> "  1" THEN
              GOSUB GetEntry
              LimpetQty$ = MID$(GameRec$, 14, 3)
              GOSUB PutData
            END IF
          END IF
        LOOP UNTIL Done%
      END SELECT
    LOOP UNTIL Done%
    GOSUB SaveList
  END IF
  EXIT SUB
ReadMore:
  GameRec$ = ReadLine$(DataFile$, Done%, Active%)
  GameRec$ = MID$(GameRec$, F%)
  Work$ = LTRIM$(LEFT$(GameRec$, 4))
  F% = SVAL%(Work$)
  RETURN
GetEntry:
  Found% = 0
  ' collect all the entries for this sector on one line
  FOR I% = 1 TO 1000
    IF LEFT$(GameRec$, 4) = LEFT$(Entries$(I%), 4) THEN
      Found% = I%
      I% = 1000
    END IF
  NEXT I%
  ' use the last slot for a new sector
  Entries$(1000) = ""
  IF Found% = 0 THEN
    Found% = 1000
  END IF
  LimpetQty$ = MID$(Entries$(Found%), 42, 3)
  AMines$ = MID$(Entries$(Found%), 36, 3)
  ArmyFigs$ = MID$(Entries$(Found%), 28, 5)
  Value$ = MID$(Entries$(Found%), 17, 8)
  TypeNo$ = MID$(Entries$(Found%), 8, 1)
  SumText$ = MID$(Entries$(Found%), 12, 2)
  ' fill out any fields we haven't seen yet
  IF LimpetQty$ = "" THEN
    LimpetQty$ = "   "
  END IF
  IF AMines$ = "" THEN
    AMines$ = "   "
  END IF
  IF ArmyFigs$ = "" THEN
    ArmyFigs$ = "     "
  END IF
  IF Value$ = "" THEN
    Value$ = "        "
  END IF
  IF TypeNo$ = "" THEN
    TypeNo$ = " "
  END IF
  IF SumText$ = "" THEN
    SumText$ = "  "
  END IF
  RETURN
PutData:
  Work$ = " : " + TypeNo$ + " : " + SumText$ + " : " + Value$ + " : " + _
      ArmyFigs$
  IF Found% = 1000 THEN
    Entries$(N%) = LEFT$(GameRec$, 4) + Work$ + " : " + AMines$ + " : " + _
        LimpetQty$ + " :"
    N% = N% + 1
  ELSE
    Entries$(Found%) = LEFT$(GameRec$, 4) + Work$ + " : " + AMines$ + " : " + _
        LimpetQty$ + " :"
  END IF
  RETURN
SaveList:
  F% = FREEFILE
  DataFile$ = Game$ + ".AST"
  OPEN "o", #F%, DataFile$
  PRINT #F%, "Sec  Port #Plnts  Ship    Fghtrs  AMine  LMine"
  PRINT #F%, "======================================="
  N% = N% - 1
  IF N% > 0 THEN
    DO
      Found% = 0
      ' pick the lowest number still on the list
      Work$ = "5000"
      FOR Idx% = 1 TO N%
        IF LEFT$(Entries$(Idx%), 4) < Work$ THEN
          Work$ = LEFT$(Entries$(Idx%), 4)
          Found% = Idx%
        END IF
      NEXT Idx%
      IF Found% <> 0 THEN
        PRINT #F%, Entries$(Found%)
        ' move this one past the end of the universe
        Entries$(Found%) = "6000"
      END IF
    LOOP WHILE Found% <> 0
  END IF
  PRINT #F%, "======================================="
  PRINT #F%, "Sec  Port #Plnts  Ship    Fghtrs  AMine  LMine"
  CLOSE #F%
  ERASE Entries$
  RETURN
END SUB

' Run a DOS command from the utility menu.
SUB Utilities (Cmd%, Mode%, Pic%(), Game$)
  Row% = CSRLIN
  Col% = POS(0)
  IF Rows% = 24 THEN
    Button 10, 8, 15
  ELSE
    Effect 7
  END IF
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  Y% = 200
  Panel 0, 0, 640, Y%, 15, 8, 7
  Box 7, 6, 627, Y% - 12, 8, 15, 7, 0
  Box 28, 12, 595, Y% - 45, 8, 15, 1, 0
  SmallText 31, Y% - 15, "UTILITY MENU", 0
  SmallText 30, Y% - 16, "UTILITY MENU", 14
  Px% = FPRINT%(0, _
      "Here is where you can run DOS commands or other programs.", 170, _
      Y% - 21, 8, 7, 8)
  Count% = 18
  ' keep the commands the same width as the file window
  REDIM PageBuf(Count%) AS STRING * 76
  FOR I% = 1 TO Count%
    PageBuf(I%) = " "
  NEXT I%
  COLOR 14, 0
  FileSpec$ = "twtfiles\twutil.fil"
  IF Exists%(FileSpec$) THEN
    F% = FREEFILE
    OPEN "I", #F%, FileSpec$
    Last% = Count%
    IF LOF(F%) < 80 THEN
      Last% = 1
    END IF
    Top% = 16
    FOR I% = 1 TO Last%
      LINE INPUT #F%, PageBuf(I%)
      Px% = FPRINT%(0, LEFT$(PageBuf(I%), 72), 40, Top%, 14, 1, 8)
      IF EOF(F%) THEN
        I% = Last%
      END IF
      Top% = Top% + 8
    NEXT I%
    CLOSE #F%
  END IF
  SCREEN 9, , 0, 0
  Choice% = 0
  DO
    EditRun Px%, K%
    IF K% = 82 THEN
      ClearBusts Game$
      Choice% = 1
      Text$ = RTRIM$(PageBuf(Px% - 2))
      Path$ = CurPath$
      IF Row% > 24 THEN
        Top% = Row% * 8 - 192
      ELSE
        Top% = 0
      END IF
      SCREEN 9, , 1, 0
      Picture "S", "temp", 0, Top%, Pic%()
      WIDTH 80, 25
      SCREEN 0
      SHELL Text$
      IF CurPath$ <> Path$ THEN
        CHDIR Path$
      END IF
      K% = SoundOn%
      SoundOn% = 0
      RestoreScreen Pic%(), Top%
      SoundOn% = K%
      IF Rc% <> 1 THEN
        Cmd% = 1
      END IF
      K% = 13
    ELSEIF K% = 69 THEN
      I% = 6
      LOCATE Px%, I%
      WriteText "█", 2, 1
      Text$ = RTRIM$(PageBuf(Px% - 2))
      EditText Px%, I%, Text$, 6, 72
      PageBuf(Px% - 2) = Text$
    END IF
  LOOP UNTIL K% = 13 OR K% = 27
  IF Choice% = 0 THEN
    PCOPY 1, 0
  END IF
  F% = FREEFILE
  OPEN "o", #F%, FileSpec$
  FOR I% = 1 TO Count%
    PRINT #F%, PageBuf(I%)
  NEXT I%
  CLOSE #F%
  REDIM PageBuf(1) AS STRING * 76
  IF Rows% = 24 THEN
    Button 10, 15, 8
  ELSE
    Effect 7
  END IF
  IF NOT Exists%(Game$ + ".sct") THEN
    ResetData Game$
  END IF
  LOCATE Row%, Col%
END SUB
