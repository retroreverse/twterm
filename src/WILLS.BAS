' Graphics, DOS services and calendar routines.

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
DECLARE SUB SetDrive (Drv$)
DECLARE SUB Panel (X%, Y%, W%, H%, Hi%, Lo%, Bg%)
DECLARE FUNCTION CurPath$ ()
DECLARE FUNCTION Exists% (F$)
DECLARE SUB Box (X%, Y%, W%, H%, Hi%, Lo%, Fill%, Rim%)
DECLARE FUNCTION DayNumber! (D$)
DECLARE FUNCTION DayText$ (J!)
DECLARE FUNCTION PrnReady! ()
DECLARE SUB SmallText (X%, Y%, S$, C%)
DECLARE FUNCTION DaysAgo$ (D$, N%)
DECLARE SUB DrawText (X%, Y%, S$, C%)
DECLARE SUB INTERRUPTX (N%, I AS RegTypeX, O AS RegTypeX)
DECLARE FUNCTION SVAL% (S$)
DIM SHARED Reg AS RegTypeX, Ans AS RegTypeX

' Select a DOS drive by letter.
SUB SetDrive (Drv$)
  Reg.ax = 3584
  Reg.dx = ASC(Drv$) - 65
  INTERRUPTX 33, Reg, Ans
END SUB

' Draw a raised panel with a three pixel rim.
SUB Panel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
  LINE (X%, Y%)-STEP(W%, H%), Lite%, BF
  LINE (X% + 3, Y% + 3)-STEP(W% - 3, H% - 3), Fill%, BF
  LINE (X%, Y% + H%)-(X% + W%, Y% + H%), Dark%
  LINE (X% + 1, Y% + H% - 1)-(X% + W%, Y% + H% - 1), Dark%
  LINE (X% + 2, Y% + H% - 2)-(X% + W%, Y% + H% - 2), Dark%
  LINE (X% + W%, Y%)-(X% + W%, Y% + H%), Dark%
  LINE (X% + W% - 1, Y% + 1)-(X% + W% - 1, Y% + H%), Dark%
  LINE (X% + W% - 2, Y% + 2)-(X% + W% - 2, Y% + H%), Dark%
END SUB

' Return the drive and directory together.
FUNCTION CurPath$
  DIM Path AS STRING * 64
  DIM Dr%
  Reg.ax = 6400
  INTERRUPTX 33, Reg, Reg
  Dr% = Reg.ax AND 255
  LSET Path = ""
  Reg.ax = 18176
  Reg.dx = 0
  Reg.ds = VARSEG(Path)
  Reg.si = VARPTR(Path)
  Dos% = 33
  INTERRUPTX Dos%, Reg, Reg
  Root$ = CHR$(Dr% + 65) + ":\"
  CurPath$ = Root$ + MID$(Path, 1, INSTR(Path, CHR$(0)) - 1)
END FUNCTION

' Check for a normal file using a private DTA.
FUNCTION Exists% (Mask$)
  Dta$ = STRING$(80, " ")
  Reg.ax = 6656
  Reg.dx = SADD(Dta$)
  Reg.ds = VARSEG(Dta$)
  INTERRUPTX 33, Reg, Ans
  FileZ$ = Mask$ + CHR$(0)
  Reg.ax = 19968
  Reg.cx = 0
  Reg.dx = SADD(FileZ$)
  Reg.ds = VARSEG(FileZ$)
  INTERRUPTX 33, Reg, Ans
  Exists% = Ans.ax = 0
END FUNCTION

' Draw a narrow bevel with an optional outside border.
SUB Box (X%, Y%, W%, H%, Light%, Shadow%, Interior%, Border%)
  LINE (X%, Y%)-(W% + X%, H% + Y%), Interior%, BF
  LINE (X%, Y%)-(W% + X%, H% + Y%), Light%, B
  LINE (X%, H% + Y%)-(W% + X%, H% + Y%), Shadow%
  LINE (W% + X%, H% + Y%)-(W% + X%, Y%), Shadow%
  IF Border% = 1 THEN
    LINE (X% - 1, Y% - 1)-(W% + X% + 1, H% + Y% + 1), 8, B
  END IF
END SUB

' Convert a calendar date to a Julian day.
FUNCTION DayNumber! (Stamp$)
  MonthNo! = SVAL%(LEFT$(Stamp$, 2))
  Day! = SVAL%(MID$(Stamp$, 4, 2))
  YearNo! = SVAL%(RIGHT$(Stamp$, 4))
  YearPart! = (MonthNo! - 2.85) / 12! + YearNo!
  TotalDays! = INT(YearPart! * 367!) - INT(YearPart!) - INT(YearPart!) * _
      .75 + Day!
  Count! = INT(TotalDays!) - 1.5
  DayNumber! = INT(Count!) + 1721115#
END FUNCTION

' Put a Julian day in month-day-year form.
FUNCTION DayText$ (Julian!)
  Days! = Julian! - 1721117#
  CONST YearLength = 365.25
  CONST MonthLength = 30.6
  CONST MonthsInYear = 12
  FullYears! = INT((Days! - .2) / YearLength)
  DaysInYear! = Days! - INT(FullYears! * YearLength)
  MarchMonth! = INT((DaysInYear! - .5) / MonthLength)
  MonthDay! = INT(DaysInYear! - MarchMonth! * MonthLength + .5)
  CalendarYear! = INT(ABS(MarchMonth! > 9!) + FullYears!)
  CalendarMonth! = INT(3 - ABS(MarchMonth! > 9!) * MonthsInYear + MarchMonth!)
  DayPart$ = RIGHT$("00" + LTRIM$(STR$(MonthDay!)), 2)
  MonthPart$ = RIGHT$("00" + LTRIM$(STR$(CalendarMonth!)), 2)
  YearPart$ = RIGHT$("0000" + LTRIM$(STR$(CalendarYear!)), 4)
  DayText$ = MonthPart$ + "-" + DayPart$ + "-" + YearPart$
END FUNCTION

' Check the printer status through the BIOS.
FUNCTION PrnReady!
  CONST PrinterInt = 23
  CONST GetStatus = 512
  CONST ResetPort = 256
  CONST IsSelected = 4096
  CONST ReadyStatusMask = 16777216
  Checked% = 0
  DO
    Reg.ax = GetStatus
    Reg.dx = 0
    INTERRUPTX PrinterInt, Reg, Ans
    IF (Ans.ax AND IsSelected) = 0 OR (Ans.ax AND ReadyStatusMask) = 0 THEN
      PrnReady! = 0
      Checked% = -1
    ELSE
      PrnReady! = 1
      Checked% = 1
      Reg.ax = ResetPort
      INTERRUPTX PrinterInt, Reg, Ans
    END IF
  LOOP UNTIL Checked%
END FUNCTION

' Draw the small lettering one stroke at a time.
SUB SmallText (X%, Y%, Text$, Ink%) STATIC
  CONST TextRadius = 1000!
  CIRCLE (X%, Y%), TextRadius
  DRAW "C" + LTRIM$(STR$(Ink%))
  FOR I% = 1 TO LEN(Text$)
    SELECT CASE MID$(Text$, I%, 1)
    CASE "A"
      DRAW "U3 E3 F3 D1 NL5 D2 BR3"
    CASE "B"
      DRAW "U6 R5 F1 D1 G1 NL4 F1 D1 G1 NL5 BR4"
    CASE "C"
      DRAW "BM+6,-5 H1 L3 G2 D2 F2 R3 E1 BD1 BR3"
    CASE "D"
      DRAW "U6 R4 F2 D2 G2 NL4 BR5"
    CASE "E"
      DRAW "BU6 NR6 D3 NR5 D3 R6 BR3"
    CASE "F"
      DRAW "BU6 NR6 D3 NR5 D3 BR9"
    CASE "G"
      DRAW "BM+6,-5 H1 L3 G2 D2 F2 R3 E1 U2 L1 BD3 BR4"
    CASE "H"
      DRAW "U6 BD3 R6 BU3 D6 BR3"
    CASE "I"
      DRAW "BR1 NU6 BR4"
    CASE "J"
      DRAW "BU2 F2 R2 E2 U4 BD6 BR3"
    CASE "K"
      DRAW "U6 BD3 R3 NE3 F3 BR3"
    CASE "L"
      DRAW "NU6 R6 BR3"
    CASE "M"
      DRAW "U6 F4 E4 D6 BR3"
    CASE "N"
      DRAW "U6 F6 U6 BD6 BR3"
    CASE "O"
      DRAW "BU2 U2 E2 R3 F2 D2 G2 L3 H2 BD2 BR10"
    CASE "P"
      DRAW "U6 R5 F1 D1 G1 L4 BD3 BR8"
    CASE "Q"
      DRAW "BU2 U2 E2 R3 F2 D2 G1 NH1 NF1 G1 L3 H2 BD2 BR10"
    CASE "R"
      DRAW "U6 R5 F1 D1 G1 L2 NF3 L2 BD3 BR8"
    CASE "S"
      DRAW "BU1 F1 R4 E1 U1 H1 L4 H1 U 1 E1 R4 F1 BD5 BR3"
    CASE "T"
      DRAW "BU6 R6 BL3 D6 BR6"
    CASE "U"
      DRAW "BU1 NU5 F1 R4 E1 U5 BD6 BR3"
    CASE "V"
      DRAW "BU6 D3 F3 E3 U3 BD6 BR3"
    CASE "W"
      DRAW "NU6 E3 F3 U6 BD6 BR3"
    CASE "X"
      DRAW "NE6 BU6 F6 BR3"
    CASE "Y"
      DRAW "BE3 NH3 NE3 D3 BR6"
    CASE "Z"
      DRAW "BU6 R6 G6 R6 BR3"
    CASE "."
      DRAW "U1 R1 D1 BR3"
    CASE "'"
      DRAW "BU5 U1 BR1 U1 BD7 BR3"
    CASE " "
      DRAW "BR9"
    CASE "-"
      DRAW "BU3 R6 BD3 BR3"
    CASE "@"
      DRAW "BU6 NR2 BR1 D3 BR3 U3 BD1 R2 BU1 D3 BD3 BR3"
    CASE "/"
      DRAW "NE6 BR9"
    CASE ">"
      DRAW "BR6 BU3 NH3 NG3 BD3 BR5"
    CASE "<"
      DRAW "BR1 BU3 NE3 NF3 BD3 BR8"
    CASE "0"
      DRAW "BU2 U2 E2 R3 F1 NG4 F1 D2 G2 L3 H2 BD2 BR10"
    CASE "1"
      DRAW "BR2 BU6 NG1 D6 NL2 R2 BR3"
    CASE "2"
      DRAW "BU5 E1 R4 F1 D1 G1 L4 G1 D2 R6 BR3"
    CASE "3"
      DRAW "BU5 E1 R4 F1 D1 G1 NL3 F1 D1 G1 L4 H1 BD1 BR9"
    CASE "4"
      DRAW "BR4 U6 G4 R6 BD2 BR3"
    CASE "5"
      DRAW "BU6 NR6 D2 R5 F1 D2 G1 L4 NH1 BR8"
    CASE "6"
      DRAW "BE6 BL1 L3 G2 D3 F1 R4 E1 U1 H1 L4 G1 BD2 BR9"
    CASE "7"
      DRAW "BU5 U1 R6 D1 G3 D2 BR6"
    CASE "8"
      DRAW "BU1 NF1 U1 E1 H1 U1 E1 R4 F1 D1 G1 NL3 F1 D1 G1 NL3 BR4"
    CASE "9"
      DRAW "BR1 R3 E2 U3 H1 L4 G1 D1 F1 R4 BD3 BR4"
    CASE ELSE
      BEEP
    END SELECT
  NEXT I%
END SUB

' Count back from the supplied date.
FUNCTION DaysAgo$ (CalendarDate$, DaysToSubtract%)
  DaysAgo$ = DayText$(DayNumber!(CalendarDate$) - DaysToSubtract%)
END FUNCTION

' Draw the panel lettering with relative moves.
SUB DrawText (StartColumn%, StartRow%, Caption$, Foreground%)
  CONST GlyphWidth = 7
  DRAW "BM" + STR$(StartColumn%) + "," + STR$(StartRow%) + " C" + _
      STR$(Foreground%)
  FOR Idx% = 1 TO LEN(Caption$)
    SELECT CASE MID$(Caption$, Idx%, 1)
    CASE " "
      DRAW "BM+7,0"
    CASE "A"
      DRAW "U4E2F2D2NL4D2;BM+3,0"
    CASE "B"
      DRAW "U6R3F1D1G1NL3F1D1G1L3;BM+7,0"
    CASE "C"
      DRAW "BM+1,-0;H1U4E1R2F1;BM+0,+4;G1L2;BM+6,0"
    CASE "D"
      DRAW "U6R3F1D4G1L3;BM+7,0"
    CASE "E"
      DRAW "NR4U3NR2U3R4;BM+3,+6"
    CASE "F"
      DRAW "U3NR2U3R4;BM+3,+6"
    CASE "G"
      DRAW "BM+1,-0;H1U4E1R2F1;BM+0,+2;NL1D2G1L2;BM+6,0"
    CASE "H"
      DRAW "U3NU3R4NU3D3;BM+3,0"
    CASE "I"
      DRAW "BM+1,0;R1NR1U6NL1R1;BM+4,+6"
    CASE "J"
      DRAW "BM+0,-1;F1R1E1U5NL1R1;BM+3,6"
    CASE "K"
      DRAW "U3NU3R1NE3F3;BM+3,0"
    CASE "L"
      DRAW "NU6R4U1;BM+3,+1"
    CASE "M"
      DRAW "U6F2ND1E2D6;BM+3,0"
    CASE "N"
      DRAW "U6F1D1F2D1F1NU6;BM+3,0"
    CASE "O"
      DRAW "BM+1,0;H1U4E1R2F1D4G1L2;BM+6,0"
    CASE "P"
      DRAW "U6R3F1D1G1L3;BM+7,3"
    CASE "Q"
      DRAW "BM+1,0;H1U4E1R2F1D3G1NH1NF1G1L1;BM+6,0"
    CASE "R"
      DRAW "U6R3F1D1G1L2NL1F3;BM+3,0"
    CASE "S"
      DRAW "BM+0,-1;F1R2E1U1H1L2H1U1E1R2F1;BM+3,+5"
    CASE "T"
      DRAW "BM+2,+0;U6NL2R2;BM+3,+6"
    CASE "U"
      DRAW "BM+0,-1;NU5F1R2E1U5;BM+3,6"
    CASE "V"
      DRAW "BM+0,-6;D2F1D1F1ND1E1U1E1U2;BM+3,+6"
    CASE "W"
      DRAW "NU6E2NU1F2U6;BM+3,6"
    CASE "X"
      DRAW "U1E4U1;BM-4,0;D1F4D1;BM+3,0"
    CASE "Y"
      DRAW "BM+0,-6;D2F2ND2E2U2;BM+3,6"
    CASE "Z"
      DRAW "NR4U1E4U1L4;BM+7,6"
    CASE "1"
      DRAW "BM+1,0;R1NR1U6G1;BM+6,+5"
    CASE "2"
      DRAW "NR4U1E1R1E2U1H1L2G1;BM+7,+5"
    CASE "3"
      DRAW "BM+0,-1;F1R2E1H2E2H1L3;BM+7,6"
    CASE "4"
      DRAW "BM+3,0;U2NR1L3U1E3D3;BM+4,3"
    CASE "5"
      DRAW "BM+0,-1;F1R2E1U2H1L3U2R4;BM+3,+6"
    CASE "6"
      DRAW "BM+4,-5;H1L2G1D4F1R2E1U1H1L3;BM+7,+3"
    CASE "7"
      DRAW "U1E4U1L4;BM+7,+6"
    CASE "8"
      DRAW "BM+1,-0;H1U1E1H1U1E1R2F1D1G1NL2F1D1G1L2;BM+6,0"
    CASE "9"
      DRAW "BM+0,-1;F1R2E1U4H1L2G1D1F1R2;BM+4,+3"
    CASE "0"
      DRAW "BM+1,0;H1U4E1R2F1D4G1L2;BM+6,0"
    CASE "/"
      DRAW "U1E4U1;BM+3,6"
    CASE "?"
      DRAW "BM+0,-5;E1R2F1D1G2;BM+0,+1;D1;BM+5,+0"
    CASE "!"
      DRAW "BM+2,+1;U1;BM+0,-2;U5;BM+5,7"
    CASE "."
      DRAW "BM+2,0;U1;BM+5,+1"
    CASE ":"
      DRAW "BM+2,-1;U1;BM+0,-2;U1;BM+5,+5"
    CASE ";"
      DRAW "BM+1,0;E1U1;BM+0,-1;U1;BM+5,+4"
    CASE ","
      DRAW "BM+2,0;NU1G1;BM+6,-1"
    CASE "'"
      DRAW "BM+1,-5;E2;BM+4,+7"
    CASE "-"
      DRAW "BM+0,-3;R4;BM+3,+3"
    CASE "+"
      DRAW "BM+2,-1;U2NU2NL2R2;BM+3,+3"
    CASE "="
      DRAW "BM+1,-2;R3;BM-3,-2;R3;BM+4,+4"
    CASE ELSE
      BEEP
    END SELECT
  NEXT Idx%
END SUB
