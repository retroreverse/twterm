' Draw the local sector map and port information.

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
DECLARE SUB Effect (SoundEffectNumber%)
DECLARE FUNCTION ReadLine$ (Spec$, Done%, Active%)
DECLARE SUB Delay (Ticks%)
DECLARE SUB ReadFigs (Game$, Have%, Figs%())
DECLARE SUB MapSector (Center$)
DECLARE SUB NoMap ()
DECLARE SUB PlotSector (Center$, Sect%)
DECLARE SUB MapKey ()
DECLARE FUNCTION Exists% (Mask$)
DECLARE SUB SmallText (X%, Y%, Text$, Ink%)
DECLARE FUNCTION SVAL% (Text$)
DECLARE FUNCTION FPRINT% (Mode%, Text$, X%, Y%, Fg%, Bg%, Pitch%)
COMMON SHARED Sectors%, Slot1%, Slot2%, Opt$(), Slot3%, Slot4%, Slot5%, Slot6%
COMMON SHARED Common7%, Common8%, Common9%, Common10%, Common11%, Common12%
COMMON SHARED Common13%, Common14%, Common15%, Common16%, Common17%, Common18%
COMMON SHARED Common19%, Common20%, Common21%, Common22%, Common23%, Common24%
COMMON SHARED Common25%, Common26%, Common27%, Common28%, Common29%, Common30%
COMMON SHARED Common31%, Common32%, Common33%, Common34%, Common35%, Common36%
COMMON SHARED Common37%, Common38%, Common39%, Common40%, Common41%, Common42%
COMMON SHARED Common43%, Common44%, Common45%, Common46%, Common47%, Common48%
COMMON SHARED Common49%, Common50%, Common51%, Common52%, Common53%, Common54%
COMMON SHARED Common55%, Common56%, Common57%, Common58%, Common59%, Common60%
COMMON SHARED Common61%, Common62%, Common63%, Common64%, Common65%, Common66%
COMMON SHARED Common67%, Common68%, Common69%, Common70%, Common71%, Common72%
COMMON SHARED Common73%, Common74%, Common75%, Common76%, Common77%, Common78%
COMMON SHARED Common79%, Common80%, Common81%, Home%(), SectRec AS STRING * 37
  REDIM SHARED Under%(1)
  REDIM SHARED Links$(1, 1)
  REDIM SHARED Figs%(1)
DIM SHARED HaveFigs%, Side%

' Follow the warps out from the selected sector.
SUB MapSector (Center$)
  Sect% = SVAL%(Center$)
  GET #9, Sect%, SectRec
  ' a zero in the first slot means we have no course yet
  IF SVAL%(MID$(SectRec, 6, 4)) = 0 THEN
    NoMap
  ELSE
    PlotSector Center$, Sect%
    ' leave room for the key between the two charts
    IF Side% = 0 THEN
      Arm% = 0
    ELSE
      Arm% = 358
    END IF
    LINE (Arm% + 10, 10)-(Arm% + 270, 386), 0, BF
    ' one arm for each warp out of the center
    FOR Arm% = 1 TO 6
      Sect% = SVAL%(Links$(Arm%, 1))
      IF Sect% = 0 THEN
        Arm% = 6
      ELSE
        GOSUB Neighbor
        IF Side% = 0 THEN
          Found% = 0
        ELSE
          Found% = 359
        END IF
        ' look for a return warp before drawing a solid line
        BackLink% = INSTR(SectRec, Center$)
        IF BackLink% <> 0 THEN
          BackLink% = -1
        ELSE
          BackLink% = -3856
        END IF
        IF Arm% = 1 THEN
          Fore% = 11
          Rear% = 12
          X% = 81
          Y% = 158
          LINE (Found% + 120, 175)-(Found% + 142, 188), 11, , BackLink%
        END IF
        IF Arm% = 2 THEN
          Fore% = 8
          Rear% = 17
          X% = 120
          Y% = 110
          LINE (Found% + 142, 129)-(Found% + 142, 188), 11, , BackLink%
        END IF
        IF Arm% = 3 THEN
          Fore% = 11
          Rear% = 22
          X% = 160
          Y% = 158
          LINE (Found% + 166, 175)-(Found% + 142, 188), 11, , BackLink%
        END IF
        IF Arm% = 4 THEN
          Fore% = 15
          Rear% = 22
          X% = 160
          Y% = 222
          LINE (Found% + 166, 220)-(Found% + 142, 208), 11, , BackLink%
        END IF
        IF Arm% = 5 THEN
          Fore% = 18
          Rear% = 17
          X% = 120
          Y% = 270
          LINE (Found% + 142, 268)-(Found% + 142, 208), 11, , BackLink%
        END IF
        IF Arm% = 6 THEN
          Fore% = 15
          Rear% = 12
          X% = 81
          Y% = 222
          LINE (Found% + 120, 220)-(Found% + 142, 208), 11, , BackLink%
        END IF
        IF Side% = 1 THEN
          Rear% = Rear% + 45
          X% = X% + 359
        END IF
        IF Links$(Arm%, 2) = "" THEN
          IF SVAL%(MID$(SectRec, 6, 4)) = 0 THEN
            Ink% = 4
            LINE (X%, Y%)-(X% + 45, Y% + 17), 4, BF
          ELSE
            LINE (X%, Y%)-(X% + 45, Y% + 17), Ink%, BF
          END IF
          IF Ink% = 1 THEN
            Attr% = Ink% XOR 143
          ELSE
            Attr% = Ink% XOR 128
          END IF
          COLOR Attr%
        ELSE
          LINE (X%, Y%)-(X% + 45, Y% + 17), Ink%, B
          Attr% = 143
          COLOR Attr%
        END IF
        LOCATE Fore%, Rear%
        PRINT Links$(Arm%, 1)
        IF Arm% <> 6 THEN
          IF Links$(Arm% + 1, 1) <> "" THEN
            FOR Slot% = 2 TO 7
              IF Links$(Arm%, 1) = Links$(Arm% + 1, Slot%) THEN
                IF Side% = 0 THEN
                  Found% = 0
                ELSE
                  Found% = 359
                END IF
                IF Arm% = 1 THEN
                  LINE (Found% + 120, 156)-(Found% + 142, 129), 11
                END IF
                IF Arm% = 2 THEN
                  LINE (Found% + 142, 129)-(Found% + 166, 156), 11
                END IF
                IF Arm% = 3 THEN
                  LINE (Found% + 186, 176)-(Found% + 186, 220), 11
                END IF
                IF Arm% = 4 THEN
                  LINE (Found% + 166, 240)-(Found% + 142, 268), 11
                END IF
                IF Arm% = 5 THEN
                  LINE (Found% + 142, 268)-(Found% + 120, 240), 11
                END IF
              END IF
            NEXT Slot%
          END IF
        ELSE
          FOR Slot% = 2 TO 7
            IF Links$(Arm%, 1) = Links$(1, Slot%) THEN
              LINE (Found% + 100, 220)-(Found% + 100, 176), 11
            END IF
          NEXT Slot%
        END IF
      END IF
    NEXT Arm%
    Sect% = SVAL%(Center$)
    GOSUB Neighbor
    IF Side% = 0 THEN
      Arm% = 120
    ELSE
      Arm% = 480
    END IF
    LINE (Arm%, 190)-(Arm% + 45, 207), Ink%, B
    Attr% = 143
    COLOR Attr%
    IF Links$(2, 1) = "" THEN
      LINE (Arm%, 190)-(Arm% + 45, 207), Ink%, BF
      IF Ink% = 1 THEN
        Attr% = Ink% XOR 143
      ELSE
        Attr% = Ink% XOR 128
      END IF
      COLOR Attr%
    END IF
    IF Side% = 0 THEN
      Slot% = 17
    ELSE
      Slot% = 62
    END IF
    LOCATE 13, Slot%
    IF HaveFigs% = 1 AND Sect% <> 0 THEN
      IF 1 = Figs%(Sect%) THEN
        PRINT Center$ + "α"
      ELSE
        PRINT Center$
      END IF
    ELSE
      PRINT Center$
    END IF
    FOR Arm% = 1 TO 6
      FOR Slot% = 2 TO 6
        IF Arm% <> 6 THEN
          IF Links$(Arm%, Slot%) = Links$(Arm% + 1, 1) THEN
            Links$(Arm%, Slot%) = ""
          END IF
        ELSEIF Links$(Arm%, Slot%) = Links$(1, 1) THEN
          Links$(Arm%, Slot%) = ""
        END IF
        IF Arm% <> 1 THEN
          IF Links$(Arm%, Slot%) = Links$(Arm% - 1, 1) THEN
            Links$(Arm%, Slot%) = ""
          END IF
        ELSEIF Links$(Arm%, Slot%) = Links$(6, 1) THEN
          Links$(Arm%, Slot%) = ""
        END IF
      NEXT Slot%
    NEXT Arm%
    FOR Arm% = 1 TO 6
      IF Links$(Arm%, 1) = "" THEN
        Arm% = 6
      ELSE
        Center$ = Links$(Arm%, 1)
        IF RIGHT$(Center$, 1) = "α" THEN
          Center$ = LEFT$(Center$, LEN(Center$) - 1)
        END IF
        DO WHILE LEN(Center$) < 4
          Center$ = " " + Center$
        LOOP
        ' turn the drawing to suit this arm
        SELECT CASE Arm%
        CASE 1, 3, 4, 6
          IF Arm% = 1 THEN
            Rear% = 4
            StepX% = 2
            Y% = 46
            X% = 18
            Col% = 81
            Row% = 157
          END IF
          IF Arm% = 3 THEN
            Rear% = 29
            StepX% = 2
            Y% = 46
            X% = 216
            Col% = 205
            Row% = 157
          END IF
          IF Arm% = 4 THEN
            Rear% = 29
            StepX% = 12
            Y% = 206
            X% = 216
            Col% = 206
            Row% = 228
          END IF
          IF Arm% = 6 THEN
            Rear% = 4
            StepX% = 12
            Y% = 206
            X% = 18
            Col% = 80
            Row% = 228
          END IF
          IF Side% = 1 THEN
            Rear% = Rear% + 45
            X% = X% + 359
            Col% = Col% + 359
          END IF
          FOR Slot% = 2 TO 6
            Sect% = SVAL%(Links$(Arm%, Slot%))
            IF Sect% <> 0 THEN
              GOSUB Neighbor
              List$ = LTRIM$(MID$(SectRec, 6, 30))
              IF LEFT$(List$, 1) = "0" THEN
                List$ = ""
              END IF
              Gap% = INSTR(List$, " ")
              StopAt% = Gap%
              DO UNTIL StopAt% = 0 OR Count% = 2
                Size% = LEN(List$)
                Size% = Size% - Gap%
                List$ = LTRIM$(RIGHT$(List$, Size%))
                StopAt% = INSTR(List$, " ")
                Count% = Count% + 1
              LOOP
              Attr% = 143
              COLOR Attr%
              LINE (X%, Y%)-(X% + 45, Y% + 17), Ink%, B
              IF Count% = 0 THEN
                LINE (X%, Y%)-(X% + 45, Y% + 17), 4, BF
                Attr% = 139
                COLOR Attr%
              ELSEIF Count% = 1 THEN
                LINE (X%, Y%)-(X% + 45, Y% + 17), Ink%, BF
                IF Ink% = 1 THEN
                  Attr% = Ink% XOR 143
                ELSE
                  Attr% = Ink% XOR 128
                END IF
                COLOR Attr%
              END IF
              BackLink% = INSTR(SectRec, Center$)
              IF BackLink% <> 0 THEN
                BackLink% = -1
              ELSE
                BackLink% = -3856
              END IF
              IF Arm% = 1 OR Arm% = 6 THEN
                LINE (Col%, Row%)-(X% + 46, Y% + 8), 11, , BackLink%
              END IF
              IF Arm% = 3 OR Arm% = 4 THEN
                LINE (Col%, Row%)-(X% - 1, Y% + 8), 11, , BackLink%
              END IF
            END IF
            StepX% = StepX% + 2
            Y% = Y% + 32
            Count% = 0
            LOCATE StepX%, Rear%
            PRINT Links$(Arm%, Slot%);
          NEXT Slot%
        CASE 2, 5
          IF Arm% = 2 THEN
            Rear% = 6
            StepX% = 4
            Y% = 46
            X% = 89
            Col% = 142
            Row% = 108
          END IF
          IF Arm% = 5 THEN
            Rear% = 6
            StepX% = 22
            Y% = 334
            X% = 89
            Col% = 142
            Row% = 288
          END IF
          IF Side% = 1 THEN
            Rear% = Rear% + 45
            X% = X% + 359
            Col% = Col% + 359
          END IF
          FOR Slot% = 2 TO 6
            IF Slot% = 4 THEN
              Rear% = Rear% - 26
              StepX% = StepX% - 2
              X% = X% - 177
              Y% = 14
            END IF
            IF Arm% = 5 AND Slot% = 4 THEN
              Y% = 366
              StepX% = StepX% + 4
            END IF
            Sect% = SVAL%(Links$(Arm%, Slot%))
            IF Sect% <> 0 THEN
              GOSUB Neighbor
              List$ = LTRIM$(MID$(SectRec, 6, 30))
              IF LEFT$(List$, 1) = "0" THEN
                List$ = ""
              END IF
              Gap% = INSTR(List$, " ")
              StopAt% = Gap%
              DO UNTIL StopAt% = 0 OR Count% = 2
                Size% = LEN(List$)
                Size% = Size% - Gap%
                List$ = LTRIM$(RIGHT$(List$, Size%))
                StopAt% = INSTR(List$, " ")
                Count% = Count% + 1
              LOOP
              Attr% = 143
              COLOR Attr%
              LINE (X%, Y%)-(X% + 45, Y% + 17), Ink%, B
              IF Count% = 0 THEN
                LINE (X%, Y%)-(X% + 45, Y% + 17), 4, BF
                Attr% = 139
                COLOR Attr%
              ELSEIF Count% = 1 THEN
                LINE (X%, Y%)-(X% + 45, Y% + 17), Ink%, BF
                IF Ink% = 1 THEN
                  Attr% = Ink% XOR 143
                ELSE
                  Attr% = Ink% XOR 128
                END IF
                COLOR Attr%
              END IF
              IF Slot% = 5 THEN
                Col% = Col% - 1
              END IF
              IF Slot% = 6 THEN
                Col% = Col% + 1
              END IF
              BackLink% = INSTR(SectRec, Center$)
              IF BackLink% <> 0 THEN
                BackLink% = -1
              ELSE
                BackLink% = -3856
              END IF
              IF Arm% = 2 THEN
                LINE (Col%, Row%)-(X% + 28, Y% + 19), 11, , BackLink%
              END IF
              IF Arm% = 5 THEN
                LINE (Col%, Row%)-(X% + 28, Y% - 1), 11, , BackLink%
              END IF
            END IF
            Count% = 0
            IF Slot% < 4 THEN
              Rear% = Rear% + 7
              X% = X% + 57
            END IF
            IF Slot% > 3 THEN
              Rear% = Rear% + 11
              X% = X% + 87
            END IF
            LOCATE StepX%, Rear%
            PRINT Links$(Arm%, Slot%);
          NEXT Slot%
        END SELECT
      END IF
    NEXT Arm%
    IF Side% = 0 THEN
      Side% = 1
    ELSE
      Side% = 0
    END IF
  END IF
  EXIT SUB
Neighbor:
  GET #9, Sect%, SectRec
  ' the port flag follows the six warp numbers
  IF MID$(SectRec, 36, 1) = "P" THEN
    Ink% = SVAL%(RIGHT$(SectRec, 1)) + 8
    IF Ink% > 15 THEN
      Ink% = 7
    END IF
    IF Ink% = 12 THEN
      Ink% = 6
    END IF
  ELSE
    Ink% = 8
  END IF
  RETURN
END SUB

' Blank the chart when no routes are known.
SUB NoMap
  LINE (283, 146)-(357, 344), 7, BF
  Px% = FPRINT%(0, "NOT", 308, 217, 4, 7, 9)
  Px% = FPRINT%(0, "ENOUGH", 296, 231, 4, 7, 9)
  Px% = FPRINT%(0, "DATA", 304, 245, 4, 7, 8)
  Effect 8
  Delay 18
  PUT (282, 146), Under%, PSET
END SUB

' Fill in the first and second warps for each arm.
SUB PlotSector (Center$, Sect%)
  REDIM Links$(7, 7)
  ' pad to the same width as the numbers in the sector file
  DO WHILE LEN(Center$) <> 4
    Center$ = " " + Center$
  LOOP
  ' take just the warp columns
  WarpList$ = LTRIM$(MID$(SectRec, 6, 30))
  WarpList$ = RTRIM$(WarpList$)
  DO
    Gap% = INSTR(WarpList$, " ")
    IF Gap% <> 0 THEN
      Dest$ = LEFT$(WarpList$, Gap% - 1)
    END IF
    IF Gap% = 0 THEN
      Dest$ = WarpList$
    END IF
    Size% = LEN(WarpList$)
    Size% = Size% - Gap%
    WarpList$ = LTRIM$(RIGHT$(WarpList$, Size%))
    Arm% = Arm% + 1
    ' column one holds the immediate neighbors
    Links$(Arm%, 1) = Dest$
    ' mark sectors where we have a fighter
    IF HaveFigs% = 1 THEN
      IF 1 = Figs%(SVAL%(Links$(Arm%, 1))) THEN
        Links$(Arm%, 1) = Links$(Arm%, 1) + "α"
      END IF
    END IF
  LOOP WHILE Gap% <> 0
  ' now follow each arm out one more hop
  Arm% = 1
  DO
    Slot% = 1
    Sect% = SVAL%(Links$(Arm%, 1))
    GET #9, Sect%, SectRec
    WarpList$ = LTRIM$(MID$(SectRec, 6, 30))
    WarpList$ = RTRIM$(WarpList$)
    Gap% = INSTR(WarpList$, " ")
    IF Gap% <> 0 THEN
      DO
        Gap% = INSTR(WarpList$, " ")
        IF Gap% <> 0 THEN
          Dest$ = LEFT$(WarpList$, Gap% - 1)
        END IF
        IF Gap% = 0 THEN
          Dest$ = WarpList$
        END IF
        Size% = LEN(WarpList$)
        Size% = Size% - Gap%
        WarpList$ = LTRIM$(RIGHT$(WarpList$, Size%))
        Slot% = Slot% + 1
        IF SVAL%(Dest$) = SVAL%(Center$) THEN
          Slot% = Slot% - 1
        ELSE
          Links$(Arm%, Slot%) = Dest$
          IF HaveFigs% = 1 THEN
            IF 1 = Figs%(SVAL%(Links$(Arm%, Slot%))) THEN
              Links$(Arm%, Slot%) = Links$(Arm%, Slot%) + "α"
            END IF
          END IF
        END IF
      LOOP WHILE Gap% <> 0
    END IF
    Arm% = Arm% + 1
  LOOP UNTIL Links$(Arm%, 1) = "" OR Arm% = 7
END SUB

' Set up the legend and handle map commands.
SUB StarMap (Game$)
  SCREEN 12
  WIDTH 80, 30
  MapKey
  Y% = 152
  ' port letters are in fuel, organics and equipment order
  Px% = FPRINT%(0, " UNEXPL ", 288, Y%, 15, 4, 8)
  Y% = Y% - 16
  Px% = FPRINT%(0, "[ BBS ]", 288, Y% + 32, 9, 0, 9)
  Px% = FPRINT%(0, "[ BSB ]", 288, Y% + 48, 10, 0, 9)
  Px% = FPRINT%(0, "[ SBB ]", 288, Y% + 64, 11, 0, 9)
  Px% = FPRINT%(0, "[ SSB ]", 288, Y% + 80, 6, 0, 9)
  Px% = FPRINT%(0, "[ SBS ]", 288, Y% + 96, 13, 0, 9)
  Px% = FPRINT%(0, "[ BSS ]", 288, Y% + 112, 14, 0, 9)
  Px% = FPRINT%(0, "[ SSS ]", 288, Y% + 128, 15, 0, 9)
  Px% = FPRINT%(0, "[ BBB ]", 288, Y% + 144, 7, 0, 9)
  Px% = FPRINT%(0, "[EMPTY]", 288, Y% + 160, 8, 0, 9)
  Px% = FPRINT%(0, "Current:", 24, 400, 15, 3, 8)
  Px% = FPRINT%(0, "Class 0:", 360, 400, 15, 3, 8)
  Px% = FPRINT%(0, "Stardock:", 184, 400, 15, 3, 8)
  Px% = FPRINT%(0, "1", 452, 400, 0, 3, 8)
  Px% = FPRINT%(0, Opt$(18), 100, 400, 0, 3, 8)
  Px% = FPRINT%(0, Opt$(16), 268, 400, 0, 3, 8)
  X% = 85
  Px% = FPRINT%(0, "SYMBOLS:", X%, 422, 4, 3, 8)
  Px% = FPRINT%(0, "α", X% + 90, 422, 1, 3, 8)
  Px% = FPRINT%(0, "= Deployed Fighter", X% + 106, 422, 0, 3, 8)
  LINE (370, 429)-(390, 429), 1, , -3856
  LINE (370, 428)-(390, 428), 1, , -3856
  Px% = FPRINT%(0, "= One Way Warp", 402, 422, 0, 3, 8)
  ' sector one is already on the panel
  Y% = 476
  FOR I% = 2 TO 3
    IF Home%(I%) <> 0 THEN
      ZoneText$ = STR$(Home%(I%))
      IF ZoneText$ <> " 1" THEN
        DO WHILE LEN(ZoneText$) <> 5
          ZoneText$ = " " + ZoneText$
        LOOP
      END IF
      Px% = FPRINT%(0, ZoneText$, Y%, 400, 0, 3, 8)
      Y% = Y% + 48
    END IF
  NEXT I%
  REDIM Links$(1, 1)
  REDIM Under%(4024)
  Ports$ = Game$ + ".PRT"
  GET (282, 146)-(357, 344), Under%
  ReadFigs Game$, HaveFigs%, Figs%()
  DO
    ZoneText$ = ""
    SectorNo$ = ""
    I% = 0
NewInput:
        LINE (285, 108)-(354, 126), 9, BF
        X% = FPRINT%(0, "?", 294, 110, 14, 9, 8)
        X% = FPRINT%(0, SectorNo$, 312, 110, 14, 9, 8)
        DO
          Reply$ = UCASE$(INKEY$)
          IF CHR$(13) = Reply$ OR CHR$(8) = Reply$ THEN EXIT DO
          IF Reply$ >= "0" AND Reply$ <= "9" THEN EXIT DO
        LOOP UNTIL Reply$ = "P" OR Reply$ = "L"
        IF Reply$ = "L" THEN GOTO LeaveMap
        IF Reply$ = "P" THEN
          I% = 1
          LINE (283, 92)-(353, 101), 3, BF
          SmallText 289, 100, "OF PORT", 4
          Reply$ = CHR$(13)
        ELSEIF CHR$(8) = Reply$ THEN
          IF LEN(SectorNo$) >= 1 THEN
            SectorNo$ = LEFT$(SectorNo$, LEN(SectorNo$) - 1)
          END IF
          Reply$ = ""
        END IF
        IF CHR$(13) <> Reply$ AND LEN(SectorNo$) < 4 THEN
          SectorNo$ = SectorNo$ + Reply$
          GOTO NewInput
        END IF
        IF SectorNo$ = "" THEN GOTO NewInput
    IF SVAL%(SectorNo$) > Sectors% THEN
      SectorNo$ = LTRIM$(STR$(Sectors%))
    END IF
    Y% = SVAL%(SectorNo$)
    IF Y% = 0 THEN
      Y% = 1
      SectorNo$ = "1"
    END IF
    IF I% = 1 THEN
      PUT (282, 146), Under%, PSET
      Y% = SVAL%(SectorNo$)
      GET #9, Y%, SectRec
      Kind$ = RIGHT$(SectRec, 1)
      IF Kind$ <> " " THEN
        F% = FREEFILE
        IF Exists%(Ports$) THEN
          DO WHILE LEN(SectorNo$) <> 4
            SectorNo$ = " " + SectorNo$
          LOOP
          DO
            Reply$ = ReadLine$(Ports$, Done%, Active%)
            IF Done% THEN EXIT DO
          LOOP WHILE LEFT$(Reply$, 4) <> SectorNo$
          Active% = 0
          CLOSE #F%
          Reply$ = MID$(Reply$, 6)
          LINE (283, 146)-(357, 344), 7, BF
          SectorNo$ = LTRIM$(SectorNo$)
          Px% = 40 - LEN(SectorNo$) \ 2
          X% = FPRINT%(0, SectorNo$, Px% * 8, 180, 5, 7, 8)
          ZoneText$ = "Class  " + Kind$
          X% = FPRINT%(0, ZoneText$, 289, 197, 5, 7, 8)
          X% = FPRINT%(0, "Buy", 287, 289, 1, 7, 8)
          X% = FPRINT%(0, "Sell", 323, 289, 6, 7, 8)
          LINE (290, 216)-(350, 216), 8
          LINE (290, 282)-(350, 282), 8
          Done% = 224
          FOR Px% = 2 TO 27 STEP 12
            Goods$ = MID$(Reply$, Px%, 2) + "K"
            IF Goods$ > " 9K" THEN
              Goods$ = " " + Goods$
            ELSE
              Goods$ = MID$(Reply$, Px% + 1, 1) + "." + MID$(Reply$, Px% + 2, _
                  1) + "K"
            END IF
            IF Goods$ = " . K" THEN
              Goods$ = "  0K"
            END IF
            Dx% = 6
            SELECT CASE Px%
            CASE 2
              IF Kind$ = "1" OR Kind$ = "2" OR Kind$ = "6" OR Kind$ = _
                  "8" OR Kind$ = "9" THEN
                Dx% = 1
              END IF
              CONST OrganicsColumnNumber = 14, EquipmentColumnNo = 26
            CASE OrganicsColumnNumber
              IF Kind$ = "1" OR Kind$ = "3" OR Kind$ = "5" OR Kind$ = _
                  "8" OR Kind$ = "9" THEN
                Dx% = 1
              END IF
            CASE ELSE
              IF Kind$ = "3" OR Kind$ = "2" OR Kind$ = "4" OR Kind$ = _
                  "8" OR Kind$ = "9" THEN
                Dx% = 1
              END IF
            END SELECT
            ZoneText$ = Goods$ + " " + MID$(Reply$, Px% + 6, 4)
            X% = FPRINT%(0, ZoneText$, 285, Done%, Dx%, 7, 8)
            Done% = Done% + 18
          NEXT Px%
          Done% = 0
        ELSE
          NoMap
        END IF
      END IF
      LINE (283, 92)-(353, 101), 3, BF
      SmallText 292, 100, "TO MAP", 4
    ELSE
      PUT (282, 146), Under%, PSET
      MapSector SectorNo$
    END IF
  LOOP
LeaveMap:
  ' give the chart space back to the terminal
  REDIM Links$(1, 1)
  REDIM Under%(1)
  REDIM Figs%(1)
  ERASE Under%
END SUB
