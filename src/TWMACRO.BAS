' Keyboard macros, MacMaker and automatic trading.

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
CONST HAGGLE$ = "{haggle -}{%0}"
CONST TAKEALL$ = "{s t}{et?}{s n}{[T]}{s l}{%27}"
CONST BUSTED$ = "YOU HAVE ALREADY BEEN BUSTED HERE!"
CONST NONE$ = "{s 0;}{%0}"
CONST OTHERBUST$ = "WARNING! YOU HAVE ALREADY BEEN BUSTED AT THE OTHER PORT!"
CONST SKIP$ = "{s 0;}{]?}"
CONST DEFAULT$ = "{s ;}{] ?}"
CONST LEAVE$ = "{ve?}{s y}{age?}{s y}{%0}"
CONST VOYAGES$ = "{age?}{s y}{%0}"
CONST LANDS$ = "{rd) ?}{s ;}{[D]}"
CONST BUYS$ = "{s p}{%24}{s t}{]?}"
CONST QUITBUY$ = "{s q}{%0}"
CONST DEPOT$ = "{s d}{%0}"
CONST ASKHOP$ = "Enter number of other sector you want to work with:"
CONST NOTBUY$ = "This port not selling what you want. Macro aborted!"
CONST UNDOCK$ = "{s x}{it)}{s %10;}{it)}{s q;}{}"
CONST LANDON$ = "{ds) ?}{s ;}{[D]}"
CONST FAIL$ = "Wrong Choices. Abort."
CONST DATAPORT$ = "TWTFILES\"
CONST LASTV = 1
CONST ASKSECT$ = "What adjacent sector do you wish to work with?"
DECLARE SUB Terminal (Text$, Chat%, Msg$, Echo%)
DECLARE SUB Effect (SoundEffectNumber%)
DECLARE SUB SortList (ListText$(), Low%, High%)
DECLARE FUNCTION ReadLine$ (Spec$, Done%, Active%)
DECLARE FUNCTION FindFile$ (Mask$)
DECLARE SUB Picture (Op$, Pic$, X%, Y%, ScreenBuf%())
DECLARE SUB Button (Num%, Hi%, Lo%)
DECLARE SUB EditText (R%, C%, Text$, Lo%, Hi%)
DECLARE SUB Message (Text$, Ink%)
DECLARE SUB Choices (Text$, Normal%, Bg%, Hot%, Keys%)
DECLARE SUB Ask (Prompt$, Reply$, MaxLen%, Ink%, Fore%, Back%, Snd%)
DECLARE FUNCTION GetKey% (Poll%, Wipe%)
DECLARE SUB Offline ()
DECLARE SUB WriteText (Txt$, Fg%, Bg%)
DECLARE SUB Clock ()
DECLARE SUB CheckWarp (Found%, Source$, Target$)
DECLARE SUB RecordKey (Msg$, Active%, Ch$)
DECLARE SUB Product (Code%, Lines%, Amount$, Column%)
DECLARE SUB BuildTrip (Cmd$(), OutWay%, BackWay%, Kind%)
DECLARE SUB Travel (T%, L%)
DECLARE SUB AskSector (Msg$)
DECLARE SUB FindLine (Text$, Row%, Col%, Whole%, Lines%)
DECLARE SUB LandCmd (Cmd$, N%)
DECLARE SUB ReadMacro (Cmd$, List$(), Pick%, Max%)
DECLARE SUB LoadMacros (ListText$(), Keys$(), Reload%)
DECLARE SUB MacMaker (Id%)
DECLARE SUB DoCommand (Cmd$, Source$, Arg$, Tag$, Bid$)
DECLARE SUB MakeBid (Bid$, Rate!, Text$)
DECLARE SUB TradeCmds (Steps$(), OutWay%, BackWay%, PlanetA%, PlanetB%, _
    ProductA%, ProductB%, Adjacent%, Second%)
DECLARE SUB CargoCmds (Steps$(), OutWay%, BackWay%, PlanetA%, PlanetB%, _
    ProductA%, ProductB%)
DECLARE SUB Planets (OutWay%, BackWay%, PlanetA%, PlanetB%, ProductA%, _
    ProductB%, Cmd%)
DECLARE SUB LastCmd (Cmd$, Size%)
DECLARE FUNCTION Exists% (Mask$)
DECLARE SUB Box (X%, Y%, W%, H%, Light%, Shadow%, Interior%, Border%)
DECLARE FUNCTION SVAL% (Text$)
DECLARE FUNCTION FPRINT% (Mode%, Text$, X%, Y%, Fg%, Bg%, Pitch%)
DECLARE FUNCTION DataWaiting% CDECL ALIAS "_data_waiting" ()
DECLARE FUNCTION ReadChar% CDECL ALIAS "_readchar" ()
DECLARE FUNCTION CarrierLost% CDECL ALIAS "_carrier_state" ()
DECLARE SUB DTRcontrol CDECL ALIAS "_dtr" (BYVAL OnOff%)
DECLARE SUB Transmit CDECL ALIAS "_transmit_string" (addr$)
COMMON SHARED Sectors%, Reserve1%, Mode%, Opt$(), Bust%(), SoundOn%, Reserve2%
COMMON SHARED Reserve3%, Reserve4%, Depth%, Rows%, InLine$, Version%
COMMON SHARED Hist() AS STRING * 76, PageStore5%, PageStore6%, PageStore7%
COMMON SHARED PageStore8%, PageStore9%, PageStore10%, PageStore11%
COMMON SHARED PageStore12%, PageStore13%, PageStore14%, PageStore15%
COMMON SHARED PageStore16%, PageStore17%, PageStore18%, PageStore19%
COMMON SHARED PageStore20%, PageStore21%, PageStore22%, PageStore23%
COMMON SHARED PageStore24%, PageStore25%, PageStore26%, PageStore27%, ShortHop%
DIM SHARED Script$, MacroCount%, Recording%, Flag%

' Add a keystroke to the recording.
SUB RecordKey (Msg$, Active%, Ch$)
  IF Recording% <> 0 THEN
    ' watch the editing keys while making a macro
    SELECT CASE ASC(Ch$)
    CASE 39, 96, 45
      IF Active% <> 1 THEN
        Active% = 1
        Msg$ = Ch$
        Px% = FPRINT%(0, Msg$, 6, 337, 14, 9, 8)
      ELSE
        GOSUB SendLine
      END IF
    CASE 13
      IF Active% = 1 THEN
        Active% = 5
        Ch$ = INKEY$
        Ch$ = ""
      END IF
    CASE 8
      IF Active% = 1 THEN
        IF Msg$ <> "" THEN
          Msg$ = LEFT$(Msg$, LEN(Msg$) - 1)
        END IF
        LINE (4, 336)-(634, 344), 9, BF
        Px% = FPRINT%(0, Msg$, 6, 337, 14, 9, 8)
      END IF
    CASE ELSE
      IF Active% = 1 AND Ch$ <> "" THEN
        GOSUB SendLine
      END IF
    END SELECT
    EXIT SUB
SendLine:
    ' allow room to finish the line
    IF LEN(Msg$) < 77 THEN
      Msg$ = Msg$ + Ch$
      LINE (4, 336)-(634, 344), 9, BF
      Px% = FPRINT%(0, Msg$, 6, 337, 14, 9, 8)
    ELSE
      BEEP
    END IF
    RETURN
  END IF
END SUB

' Select fuel ore, organics or equipment.
SUB Product (Code%, Lines%, Amount$, Column%)
  IF Code% = 67 THEN
    Item% = ASC(Opt$(5))
  ELSEIF Opt$(4) <> "" THEN
    Item% = ASC(Opt$(4))
  ELSE
    Item% = ASC(Opt$(3))
  END IF
GetItem:
  SELECT CASE Item%
  CASE 49
    Goods$ = "Fuel Ore"
  CASE 50
    Goods$ = "Organics"
  CASE 51
    Goods$ = "Equipment"
  END SELECT
ReadQty:
  FindLine Goods$, Row%, Col%, 2, Lines%
  IF Row% <> 0 THEN
    Count$ = LTRIM$(MID$(Hist(Row%), Column%, 8))
    Item% = INSTR(Count$, ",")
    IF Item% <> 0 THEN
      Count$ = LEFT$(Count$, Item% - 1) + MID$(Count$, Item% + 1)
    END IF
    Qty! = VAL(Count$)
  END IF
  Item% = INSTR(InLine$, "([")
  IF Item% <> 0 THEN
    Item% = Item% + 2
    Count$ = MID$(InLine$, Item%)
  END IF
  ' take the quantity up to the closing bracket
  Item% = INSTR(Count$, "]")
  IF Item% <> 0 THEN
    Count$ = LEFT$(Count$, Item% - 1)
  END IF
TestQty:
  IF VAL(Count$) > Qty! THEN
    Amount$ = "{s 0;}{[D]}"
    Column% = 1
  END IF
END SUB

' Set up the travel and landing commands.
SUB BuildTrip (Cmd$(), OutWay%, BackWay%, Kind%)
  SendTo$ = "{s 1;}"
  SELECT CASE OutWay%
  CASE 49
    ' a direct warp needs no course confirmation
    CheckWarp Adjacent%, Opt$(13), "1"
    IF Adjacent% = 1 THEN
      Cmd$(1) = SendTo$ + "{%0}"
    ELSEIF Opt$(21) = "YES" THEN
      Cmd$(1) = SendTo$ + "{ve?}{s n}{[Y]}{s e}{%0}"
    ELSE
      Cmd$(1) = SendTo$ + "{[Y]}{s e}{%0}"
    END IF
  CASE 50
    Cmd$(1) = SendTo$ + LEAVE$
    Cmd$(9) = "{s t}{et?}{s n}{[T]}{s t}{%27}{s 1}{ds) ?}" + "{s %8;}{[D]}"
  CASE 51
    Cmd$(1) = "{s c}{lp}{s B}{uit)}" + SendTo$ + VOYAGES$
  CASE 52
    ' allow a second warp from the transporter destination
    AskSector "Planetary Transport to which sector?"
    Cmd$(1) = "{s c}{lp}{s B}{uit)}" + "{s %12;}" + VOYAGES$
    CheckWarp Adjacent%, Opt$(12), "1"
    IF Adjacent% = 0 THEN
      IF Opt$(21) = "YES" THEN
        Cmd$(1) = Cmd$(1) + "{s 1;}" + "{ve?}{s n}{[Y]}{s e}{%0}"
      ELSE
        Cmd$(1) = Cmd$(1) + "{s 1;}" + "{[Y]}{s e}{%0}"
      END IF
    ELSE
      Cmd$(1) = Cmd$(1) + "{s 1;}{%0}"
    END IF
  CASE 53
    AskSector "Transwarp to which sector?"
    Cmd$(1) = "{s %12}" + LEAVE$
    CheckWarp Adjacent%, Opt$(12), "1"
    IF Adjacent% = 0 THEN
      Cmd$(1) = Cmd$(1) + "{s 1;}" + "{ve?}{s n}{[Y]}{s e}{%0}"
    ELSE
      Cmd$(1) = Cmd$(1) + "{s 1;}{%0}"
    END IF
    Cmd$(9) = "{s t}{et?}{s n}{[T]}{s t}{%27}{s 1}{ds) ?}" + "{s %8;}{[D]}"
  END SELECT
  ' ask for a planet number only if the scanner is on
  IF Opt$(22) = "YES" THEN
    Cmd$(2) = "{s l}{rt> ?}{s 1;}{ave)}"
  ELSE
    Cmd$(2) = "{s l}{ave)}"
  END IF
  Cmd$(5) = "{s t}{ds) ?}{s ;}{%0}"
  ' set up the trip home separately
  SELECT CASE BackWay%
  CASE 49
    IF Opt$(21) = "YES" THEN
      Cmd$(6) = "{s %13}" + "{ve?}{s n}{[Y]}{s e}{%0}"
    ELSE
      Cmd$(6) = "{s %13}" + "{[Y]}{s e}{%0}"
    END IF
  CASE 50
    Cmd$(6) = "{s %13}" + LEAVE$
    Cmd$(9) = "{s t}{et?}{s n}{[T]}{s t}{%27}{s 1}{ds) ?}" + "{s %8;}{[D]}"
  END SELECT
  Opt$(13) = LTRIM$(Opt$(18))
  ' send a return if the game will wait for more figures
  IF SVAL%(Opt$(13)) < ShortHop% THEN
    Opt$(13) = Opt$(13) + CHR$(13)
  END IF
  LandCmd Cmd$(7), 10
  Cmd$(8) = "{s s}{et?}{s n}{[L]}{s l}{%25}" + "{s %6}" + LANDS$
  Opt$(8) = LTRIM$(STR$(Kind%))
END SUB

' Choose a warp drive or planetary transporter.
SUB Travel (T%, L%)
  C% = 11
  IF L% = 1 THEN
    Box 55, 0, 529, 142, 15, 8, 9, 0
    Box 57, 2, 525, 138, 8, 15, 9, 0
    IF T% = 1 OR T% = 2 THEN
      Y% = 46
      Y2% = 76
      P% = FPRINT%(0, "HOW WILL YOU TRAVEL TO OTHER SECTOR?", 148, 12, 15, 9, _
          10)
    ELSE
      Y% = 31
      Y2% = 91
      P% = FPRINT%(0, "HOW WILL YOU TRAVEL TO SECTOR 1?", 165, 12, 15, 9, 10)
      P% = FPRINT%(0, "»── PTrans ──» fig »── Std Warp ─»", 208, 76, C%, 12, 7)
      P% = FPRINT%(0, "»── Twarp ───» fig »── Std Warp ─»", 208, 91, C%, 4, 7)
    END IF
    GOSUB Ways
    X% = 66
    Y% = 118
    P% = FPRINT%(0, _
 "If using Ptrans, be on planet else be in sector over planet. If Twarping,", _
      X%, Y%, 15, 9, 7)
    P% = FPRINT%(0, _
 "have Ore on ship before running macro.  <ENTER> if you want to abort now.", _
      X%, Y% + 10, 15, 9, 7)
  ELSE
    Box 55, 0, 529, 142, 15, 8, 9, 0
    Box 57, 2, 525, 138, 8, 15, 9, 0
    P% = FPRINT%(0, "HOW WILL YOU GET BACK?", 210, 12, 15, 9, 10)
    IF T% = 3 THEN
      Y% = 60
      Y2% = 76
      P% = FPRINT%(0, "»─────────── Std Warp ───────────»", 208, Y%, C%, 1, 7)
      P% = FPRINT%(0, "»───────────── Twarp ────────────»", 208, Y% + 15, C%, _
          6, 7)
      GOSUB Nums
    ELSE
      Y% = 46
      Y2% = 76
      GOSUB Ways
    END IF
  END IF
  EXIT SUB
Ways:
  P% = FPRINT%(0, "»─────────── Std Warp ───────────»", 208, Y%, C%, 1, 7)
  P% = FPRINT%(0, "»───────────── Twarp ────────────»", 208, Y% + 15, C%, 6, 7)
  P% = FPRINT%(0, "»─────── Planet Transport ───────»", 208, Y% + 30, C%, 8, 7)
Nums:
  ' number the choices from the top down
  N% = 49
  FOR L% = Y% TO Y2% STEP 15
    P% = FPRINT%(0, CHR$(N%) + "-", 185, L%, 15, 9, 8)
    N% = N% + 1
  NEXT L%
  RETURN
END SUB

' Set up and run the selected macro.
SUB RunMacro (K$, Mac$(), Id%, No%, Text$, M%, D%)
  IF CarrierLost% THEN EXIT SUB
  Recording% = 1
  IF Rows% <> 24 THEN
    PALETTE 9, 21
  END IF
  Sell! = VAL(Opt$(30)) / 100
  Buy! = VAL(Opt$(31)) / 100
  Inc! = VAL(Opt$(32)) / 100
  IF Rows% = 24 THEN
    IF CHR$(11) <> K$ THEN
      Button 7, 8, 15
    ELSE
      Effect 7
    END IF
  ELSE
    Effect 7
  END IF
  Pick% = INSTR("üxyz{|}~Çéâ$/ hijklmnop", RIGHT$(K$, 1))
  Ix% = 13
  IF Pick% > 0 THEN
    ReadMacro ProgramText$, Mac$(), Pick%, Ix%
    IF LEFT$(Mac$(Pick%), 7) = "TWSTATS" THEN
      MacroCount% = 8
    END IF
    IF ProgramText$ <> "" THEN
      GOSUB RunCode
    END IF
  ELSE
    Pick% = INSTR(" .,%2" + CHR$(34) + "&!13#", RIGHT$(K$, 1))
    IF Pick% <> 0 THEN
      FOR I% = 10 TO 13
        Opt$(I%) = ""
      NEXT I%
      SELECT CASE Pick%
      CASE IS < 10, 19
        ProgramText$ = "Need to be orbiting a port you want to access."
      CASE 10, 11, 12, 13
        ProgramText$ = _
  "Need to orbit the planet you want to use, or be on planet if using PTrans."
      CASE 14, 15, 16, 22
        ProgramText$ = "Need to be at TW's Main command line."
      CASE 17, 18
        ProgramText$ = "Need to be at Stardock's Main prompt."
      END SELECT
      SELECT CASE Pick%
      CASE 1
        IF M% = 1 THEN
          GOSUB Trade
        ELSE
          Message ProgramText$, 1
        END IF
      CASE 2
        IF M% = 1 THEN
          GOSUB SellBuy
        ELSE
          Message ProgramText$, 1
        END IF
      CASE 3
        IF M% = 1 THEN
          GOSUB Pair
        ELSE
          Message ProgramText$, 1
        END IF
      CASE 6, 5
        IF M% = 1 THEN
          GOSUB Rob
        ELSE
          Message ProgramText$, 1
        END IF
      CASE 7, 8
        IF M% = 1 THEN
          GOSUB Steal
        ELSE
          Message ProgramText$, 1
        END IF
      CASE 9
        IF M% = 1 THEN
          GOSUB Bust
        ELSE
          Message ProgramText$, 1
        END IF
      CASE 12
        GOSUB TradeRun
      CASE 10, 11, 13
        GOSUB Cargo
      CASE 14
        GOSUB Warp
      CASE 15
        GOSUB Mines
      CASE 16
        GOSUB Fire
      CASE 17
        GOSUB Bar
      CASE 18
        IF Version% = 0 THEN
          GOSUB Align
        ELSE
          Message "This macro only works with the door version of TW.", 1
        END IF
      CASE 19
        GOSUB Deal
      CASE 20
        GOSUB Ship
      CASE 21
        IF Id% = 3 THEN
          ProgramText$ = _
              "This User Has A Pirated Copy Of TWTERM. Please Inform Sysop!"
        ELSE
          ProgramText$ = "Using TWTERM55.ZIP, the TW Enhancer!"
        END IF
        MacroCount% = 10
        ProgramText$ = "{s c}{%9}{s a}{]}{s " + ProgramText$ + _
            ";}{y?}{send y}{%9}{send q}{%0}"
        GOSUB RunCode
      CASE 22
        MacMaker Id%
      END SELECT
    END IF
  END IF
  IF MacroCount% = 23 THEN
    Message "You need TWTERM's PowerPak module to access this macro!", 1
  END IF
  MacroCount% = 0
  IF Rows% <> 24 THEN
    PALETTE 9, 57
  ELSE
    I% = SoundOn%
    SoundOn% = 0
    Button 7, 15, 8
    SoundOn% = I%
  END IF
  LINE (4, 336)-(634, 344), 9, BF
  Recording% = 0
  EXIT SUB
Deal:
  ' start the deal from the main prompt
  IF M% <> 1 THEN
    Message ProgramText$, 1
    RETURN
  END IF
  Choices _
    "This macro buys 27 Ore, 16 Org, and 10 Equip. Use these figures?  Y/n", _
      14, 9, 0, 0
  OutKey% = GetKey%(0, 0)
  Opt$(7) = "27"
  Opt$(8) = "16"
  Opt$(13) = "10"
  IF OutKey% = 78 THEN
    Ask "Enter 3 numbers as the amount of holds you want from each:", _
        ProgramText$, 11, 14, 0, 9, 0
    ProgramText$ = LTRIM$(ProgramText$) + " "
    IF ProgramText$ <> "" THEN
      Pick% = INSTR(ProgramText$, " ")
      Opt$(7) = LEFT$(ProgramText$, Pick% - 1)
      ProgramText$ = LTRIM$(MID$(ProgramText$, Pick%))
    END IF
    IF ProgramText$ <> "" THEN
      Pick% = INSTR(ProgramText$, " ")
      Opt$(8) = LEFT$(ProgramText$, Pick% - 1)
      ProgramText$ = LTRIM$(MID$(ProgramText$, Pick%))
    END IF
    IF ProgramText$ <> "" THEN
      Opt$(13) = RTRIM$(ProgramText$)
    END IF
  END IF
  Choices _
   "After trading, would you like to &Jettison or &Leave product on planet?", _
      14, 9, 0, 2
  OutKey% = GetKey%(0, 1)
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  IF OutKey% = 74 OR OutKey% = 76 THEN
    Choices _
    "How many times to loop before Jettison/Deposit of product?  (&1&-&4)", _
      14, 9, 0, 3
    Back% = GetKey%(0, 1)
    IF Back% < 49 OR Back% > 52 THEN
      Back% = 49
    END IF
    IF OutKey% = 76 THEN
      LandCmd Opt$(12), 11
    END IF
    Opt$(10) = BUYS$ + "{s %7;}{] ?}" + "{haggle -}{]?}" + "{s %8;}{] ?}" + _
        "{haggle -}{]?}" + "{s %13;}{] ?}" + HAGGLE$
    IF OutKey% = 76 THEN
      Opt$(12) = Opt$(12) + TAKEALL$ + "{s 1}" + LANDS$
      Opt$(12) = Opt$(12) + TAKEALL$ + "{s 2}" + LANDS$
      Opt$(12) = Opt$(12) + TAKEALL$ + "{s 3}" + LANDS$ + QUITBUY$
    ELSE
      Opt$(12) = "{s j}{}{s y}{}"
    END IF
    DO
      FOR I% = 1 TO Back% - 48
        ProgramText$ = Opt$(10)
        GOSUB RunCode
      NEXT I%
      IF CHR$(27) = K$ THEN EXIT DO
      ProgramText$ = Opt$(12)
      GOSUB RunCode
    LOOP WHILE CHR$(27) <> K$
  END IF
  RETURN
SellBuy:
  ' take care of a stop on the way
  IF LEFT$(Text$, 7) = "Stop in" THEN
    Ct% = 1
  ELSE
    Ct% = 0
  END IF
  ProgramText$ = BUYS$
  GOSUB RunCode
  IF CHR$(27) = K$ THEN
    RETURN
  END IF
  GOSUB LandA
  IF CHR$(27) = K$ THEN
    RETURN
  END IF
  ProgramText$ = ""
  I% = INSTR(Text$, "buy")
  IF I% <> 0 THEN
    ProgramText$ = ""
    SELECT CASE RIGHT$(Opt$(19), 1)
    CASE "4", "5", "6"
      ProgramText$ = SKIP$
    CASE "7"
      ProgramText$ = SKIP$ + SKIP$
    END SELECT
    ProgramText$ = ProgramText$ + DEFAULT$
    GOSUB RunCode
    IF CHR$(27) = K$ THEN
      RETURN
    END IF
    MakeBid Bid$, Buy!, Text$
    MacroCount% = 3
    IF Ct% = 1 THEN
      ProgramText$ = "{s %17;}{N]}"
    ELSE
      ProgramText$ = "{s %17;}{%0}"
    END IF
    GOSUB RunCode
  END IF
  RETURN
Trade:
  Effect 6
  ProgramText$ = DEPOT$
  GOSUB RunCode
  AskSector ASKSECT$
  IF Opt$(12) = "" OR SVAL%(Opt$(12)) = 0 THEN
    RETURN
  END IF
  Choices _
      "Please specify type of trade:  (&1) Equip/Org  (&2) Equip/Fuel  (&3) Org/Fuel", 14, 9, 0, 3
  OutKey% = GetKey%(0, 1)
  IF OutKey% < 50 OR OutKey% > 51 THEN
    OutKey% = 49
  END IF
  N% = 0
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  DO
    N% = N% + 1
    IF N% < 3 THEN
      PortOp$ = "{s %17;}{]?}"
      IF OutKey% = 50 THEN
        IF Opt$(19) = "Class 6" THEN
          PortOp$ = PortOp$ + SKIP$
        END IF
      ELSEIF OutKey% = 49 THEN
        IF Opt$(19) = "Class 4" OR Opt$(19) = "Class 5" THEN
          PortOp$ = PortOp$ + SKIP$
        END IF
      END IF
      PortOp$ = PortOp$ + DEFAULT$
      IF N% = 1 THEN
        Pth$ = PortOp$
      END IF
    ELSE
      SWAP PortOp$, Pth$
    END IF
    ProgramText$ = BUYS$ + DEFAULT$
    GOSUB RunCode
    IF CHR$(27) = K$ THEN EXIT DO
    MakeBid Bid$, Sell!, Text$
    MacroCount% = 3
    ProgramText$ = PortOp$
    GOSUB RunCode
    IF CHR$(27) = K$ THEN EXIT DO
    MakeBid Bid$, Buy!, Text$
    ProgramText$ = "{s %17;}{%0}"
    MacroCount% = 3
    GOSUB RunCode
    IF CHR$(27) = K$ THEN EXIT DO
    ' turn the trip around for the next pass
    SWAP Opt$(13), Opt$(12)
    ProgramText$ = "{s %13}{%0}"
    GOSUB RunCode
  LOOP WHILE CHR$(27) <> K$
  RETURN
Pair:
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  ProgramText$ = DEPOT$
  GOSUB RunCode
  AskSector ASKSECT$
  IF Opt$(12) = "" OR SVAL%(Opt$(12)) = 0 THEN
    RETURN
  END IF
  DO
    ProgramText$ = ""
    Pth$ = ""
    I% = 0
    SELECT CASE SVAL%(RIGHT$(Opt$(19), 1))
    CASE 2, 3
      ProgramText$ = DEFAULT$
      PortOp$ = "{s %17;}{]?}"
      Pth$ = NONE$
      I% = 1
    CASE 4
      ProgramText$ = DEFAULT$
      PortOp$ = "{s %17;}{]?}"
      Pth$ = SKIP$ + NONE$
      I% = 1
    CASE 8
      ProgramText$ = DEFAULT$
      PortOp$ = "{s %17;}{%0}"
      I% = 1
    CASE 7
      ProgramText$ = SKIP$ + SKIP$ + DEFAULT$
      PortOp$ = "{s %17;}{%0}"
    CASE 5, 6
      ProgramText$ = SKIP$ + DEFAULT$
      PortOp$ = "{s %17;}{%0}"
    CASE 1
      ProgramText$ = DEFAULT$
      PortOp$ = "{s %17;}{%0}"
    END SELECT
    ProgramText$ = BUYS$ + ProgramText$
    GOSUB RunCode
    IF CHR$(27) = K$ THEN EXIT DO
    IF I% = 1 THEN
      MakeBid Bid$, Sell!, Text$
      MacroCount% = 3
      ProgramText$ = PortOp$
      GOSUB RunCode
    ELSE
      MakeBid Bid$, Sell!, Text$
      MacroCount% = 3
      ProgramText$ = PortOp$
      GOSUB RunCode
    END IF
    IF CHR$(27) = K$ THEN EXIT DO
    IF Pth$ <> "" THEN
      ProgramText$ = Pth$
      GOSUB RunCode
    END IF
    IF CHR$(27) = K$ THEN EXIT DO
    ' exchange the two sector numbers for the return trip
    SWAP Opt$(13), Opt$(12)
    ProgramText$ = "{s %13}{%0}"
    GOSUB RunCode
  LOOP WHILE CHR$(27) <> K$
  RETURN
Rob:
  ' answer the stop question before trying the port
  IF LEFT$(Text$, 7) = "Stop in" THEN
    Opt$(11) = "N]"
  ELSE
    Opt$(11) = Opt$(0)
    ProgramText$ = DEPOT$
    GOSUB RunCode
  END IF
  IF 1 = Bust%(SVAL%(Opt$(18))) THEN
    Message BUSTED$, 1
    RETURN
  END IF
  IF Opt$(18) = Opt$(29) THEN
    Message "YOU ROBBED/STOLE HERE LAST!", 1
    RETURN
  END IF
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  ProgramText$ = "{s p}{%24}{s r}{use]}{s ;}{lp)}"
  IF Pick% = 5 THEN
    ProgramText$ = ProgramText$ + "{s r}{uit)}{s %10;}{%11}"
  ELSE
    ProgramText$ = ProgramText$ + "{s s}{%26}{s 3}{]}{s %12;}{%11}"
  END IF
  GOSUB RunCode
  RETURN
Steal:
  ' get to the port before sending the steal command
  ProgramText$ = DEPOT$
  GOSUB RunCode
  IF 1 = Bust%(SVAL%(Opt$(18))) THEN
    Message BUSTED$, 1
    RETURN
  END IF
  IF Opt$(18) = Opt$(29) THEN
    Message "YOU ROBBED/STOLE HERE LAST!", 1
    RETURN
  END IF
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  AskSector ASKHOP$
  IF Opt$(12) = "" OR SVAL%(Opt$(12)) = 0 THEN
    RETURN
  END IF
  IF 1 = Bust%(SVAL%(Opt$(12))) THEN
    Message OTHERBUST$, 1
    RETURN
  END IF
  CheckWarp Adj%, Opt$(13), Opt$(12)
  IF Pick% = 8 THEN
    Opt$(12) = ""
    Opt$(13) = ""
  END IF
  N% = 0
  IF Pick% = 7 THEN
    IF Adj% = 1 THEN
      BackOp$ = "{s %13}{%0}"
    ELSEIF Opt$(21) = "YES" THEN
      BackOp$ = "{s %13}" + "{ve?}{s n}{[Y]}{s e}{%0}"
    ELSE
      BackOp$ = "{s %13}" + "{[Y]}{s e}{%0}"
    END IF
  ELSE
    BackOp$ = "{s x}{it)}{s %13;}{it)}{s q;}{%0}" + DEPOT$
  END IF
  DO
    N% = N% + 1
    IF N% < 3 THEN
      IF Opt$(19) = "Class 8" THEN
        PortOp$ = "{s %17;}{%0}"
      END IF
      IF Opt$(19) = "Class 4" THEN
        PortOp$ = "{s %17;}{]?}" + SKIP$ + NONE$
      END IF
      IF Opt$(19) = "Class 2" OR Opt$(19) = "Class 3" THEN
        PortOp$ = "{s %17;}{]?}" + NONE$
      END IF
      IF N% = 1 THEN
        Pth$ = PortOp$
      END IF
    ELSE
      SWAP PortOp$, Pth$
    END IF
    ProgramText$ = BUYS$ + DEFAULT$
    GOSUB RunCode
    IF CHR$(27) = K$ THEN EXIT DO
    MakeBid Bid$, Sell!, Text$
    MacroCount% = 3
    ProgramText$ = PortOp$
    GOSUB RunCode
    IF CHR$(27) = K$ THEN EXIT DO
    ProgramText$ = _
        "{s p}{%24}{s r}{ause]}{s ;}{lp)}{s s}{%26}{s 3}{]}{s %11;}{%0}"
    GOSUB RunCode
    IF CHR$(27) = K$ THEN EXIT DO
    IF 1 = Bust%(SVAL%(Opt$(18))) THEN
      K$ = CHR$(27)
      EXIT DO
    END IF
    ' keep the next destination in the same slot
    SWAP Opt$(13), Opt$(12)
    IF Pick% = 8 THEN
      SWAP Opt$(11), Opt$(10)
      MacroCount% = 5
    END IF
    ProgramText$ = BackOp$
    GOSUB RunCode
  LOOP WHILE CHR$(27) <> K$
  RETURN
Bust:
  ProgramText$ = DEPOT$
  GOSUB RunCode
  IF 1 = Bust%(SVAL%(Opt$(18))) THEN
    Message BUSTED$, 1
    RETURN
  END IF
  IF Opt$(18) = Opt$(29) THEN
    Message "YOU ROBBED/STOLE HERE LAST!", 1
    RETURN
  END IF
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  AskSector ASKHOP$
  IF Opt$(12) = "" OR SVAL%(Opt$(12)) = 0 THEN
    RETURN
  END IF
  IF 1 = Bust%(SVAL%(Opt$(12))) THEN
    Message OTHERBUST$, 1
    RETURN
  END IF
  CheckWarp Adj%, Opt$(13), Opt$(12)
  IF Adj% = 0 THEN
    IF Opt$(21) = "YES" THEN
      BackOp$ = "{s %13}" + LEAVE$
    ELSE
      BackOp$ = "{s %13}" + "{[Y]}{s e}{%0}"
    END IF
  ELSE
    BackOp$ = "{s %13}{%0}"
  END IF
  DO
    ProgramText$ = "{s p}{%24}{s r}{use]}{s ;}{lp)}{s r}{uit)}"
    GOSUB RunCode
    GOSUB Journals
    MacroCount% = 6
    ProgramText$ = "{s %10;}{%0}"
    GOSUB RunCode
    IF 1 = Bust%(SVAL%(Opt$(18))) THEN
      K$ = CHR$(27)
    END IF
    IF CHR$(27) = K$ THEN EXIT DO
    ' swap the ship numbers along with the sectors
    SWAP Opt$(13), Opt$(12)
    SWAP Opt$(10), Opt$(11)
    ProgramText$ = BackOp$
    GOSUB RunCode
  LOOP WHILE CHR$(27) <> K$
  RETURN
Cargo:
  CONST MainMenu = 1
  CONST PlanetMenu = 3
  CONST ReturnKey = 13
  CONST EscapeKey = 27
  ' the cargo run may start at a planet
  IF M% = MainMenu OR M% = PlanetMenu THEN
    ProgramText$ = ""
  ELSE
    Message ProgramText$, MainMenu
    RETURN
  END IF
  IF M% = 1 THEN
    ProgramText$ = "{set}" + DEPOT$
  ELSE
    ProgramText$ = "{set}"
  END IF
  GOSUB RunCode
LoadJob:
  ' get both ends of the run before building the commands
  Planets OutKey%, Back%, PlanetA%, PlanetB%, ProductA%, ProductB%, Pick%
  Task% = Pick%
  CONST TrialLimit = 23
  IF Id% = 0 THEN
    MacroCount% = TrialLimit
    RETURN
  END IF
  IF Pick% = 0 OR OutKey% = ReturnKey OR OutKey% = EscapeKey THEN
    RETURN
  END IF
  CONST MaxSteps = 11
  REDIM Nxt$(1 TO MaxSteps)
JobType:
  ' load the steps for the job selected
  SELECT CASE Task%
  CASE 1
    CargoCmds Nxt$(), OutKey%, Back%, PlanetA%, PlanetB%, ProductA%, ProductB%
  CASE 2
    TradeCmds Nxt$(), OutKey%, Back%, PlanetA%, PlanetB%, ProductA%, _
        ProductB%, Adjacent%, 0
  CASE PlanetMenu
    BuildTrip Nxt$(), OutKey%, Back%, PlanetB%
  END SELECT
  IF OutKey% = 0 THEN
    N% = 0
  ELSE
    N% = 1
  END IF
  CONST TwarpKey = 51
  CONST TransportKey = 52
  SELECT CASE M%
  CASE MainMenu
    N% = 0
    ' start with a landing for a planetary trip
    IF OutKey% = TwarpKey OR OutKey% = TransportKey THEN
      ProgramText$ = Nxt$(7)
      GOSUB RunCode
    END IF
  CASE 3
    IF OutKey% = 51 OR OutKey% = 52 THEN
      N% = 0
    END IF
  END SELECT
  IF N% = 1 THEN
    Message "Macro set wrong, or you are starting in wrong spot!", 1
    RETURN
  END IF
  IF CHR$(EscapeKey) = K$ THEN
    RETURN
  END IF
  DO
    IF OutKey% <> 0 THEN
      MacroCount% = 2
      ProgramText$ = Nxt$(1)
      GOSUB RunCode
    END IF
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    IF N% = 0 THEN
      N% = 1
      SELECT CASE Task%
      CASE 1
        LandCmd Nxt$(2), MaxSteps
      CASE 2
        TradeCmds Nxt$(), OutKey%, Back%, PlanetA%, PlanetB%, ProductA%, _
            ProductB%, Adjacent%, 1
        IF Adjacent% = 1 THEN
          K$ = CHR$(EscapeKey)
          Message NOTBUY$, 1
        END IF
      END SELECT
    END IF
    ProgramText$ = Nxt$(2)
    GOSUB RunCode
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    IF ProductA% <> 0 THEN
      ProgramText$ = Nxt$(3)
      GOSUB RunCode
      IF CHR$(EscapeKey) = K$ THEN EXIT DO
    END IF
    IF PlanetA% <> 0 THEN
      LastCmd Nxt$(4), PosCmd%
      ProgramText$ = LEFT$(Nxt$(4), LEN(Nxt$(4)) - PosCmd%)
      GOSUB RunCode
      FindLine "Fuel Ore", TextRow%, TextCol%, 2, D%
      IF TextRow% <> 0 THEN
        IF Task% = 2 THEN
          Nxt$(11) = LTRIM$(MID$(Hist(TextRow%), 21, 6))
        ELSE
          Nxt$(11) = LTRIM$(MID$(Hist(TextRow%), 45, 8))
        END IF
        Gap% = INSTR(Nxt$(11), ",")
        IF Gap% <> 0 THEN
          Nxt$(11) = LEFT$(Nxt$(11), Gap% - 1) + MID$(Nxt$(11), 1 + Gap%)
        END IF
        Amount! = VAL(Nxt$(11))
      END IF
      IF VAL(Opt$(7)) > Amount! THEN
        Message "Sorry, this commodity has run low. Aborting macro.", 1
        K$ = CHR$(EscapeKey)
      ELSE
        ProgramText$ = RIGHT$(Nxt$(4), PosCmd%)
        GOSUB RunCode
      END IF
    END IF
    IF ProductB% <> 0 AND Task% = 1 THEN
      LastCmd Nxt$(5), PosCmd%
      ProgramText$ = LEFT$(Nxt$(5), LEN(Nxt$(5)) - PosCmd%)
      GOSUB RunCode
      ProgramText$ = RIGHT$(Nxt$(5), PosCmd%)
      IF ProductB% = 67 THEN
        Item% = 12
      ELSE
        Item% = 45
      END IF
      Product ProductB%, D%, ProgramText$, Item%
      GOSUB RunCode
      IF Item% = 1 THEN
        Message "Sorry, this commodity has run low. Aborting macro.", 1
        K$ = CHR$(EscapeKey)
      END IF
    ELSEIF Nxt$(5) <> "" THEN
      ProgramText$ = Nxt$(5)
      GOSUB RunCode
    END IF
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    SELECT CASE Task%
    CASE 1
      IF Back% <> 51 THEN
        ProgramText$ = QUITBUY$
        GOSUB RunCode
      END IF
    CASE 3
      FindLine "There aren't", TextRow%, TextCol%, 0, D%
      IF TextRow% <> 0 THEN
        K$ = CHR$(EscapeKey)
      END IF
    END SELECT
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    IF Back% <> 0 THEN
      MacroCount% = 2
      ProgramText$ = Nxt$(6)
      GOSUB RunCode
    END IF
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    ProgramText$ = Nxt$(7)
    GOSUB RunCode
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    IF ProductB% <> 0 THEN
      ProgramText$ = Nxt$(8)
      GOSUB RunCode
      IF CHR$(EscapeKey) = K$ THEN EXIT DO
    END IF
    IF PlanetB% <> 0 THEN
      LastCmd Nxt$(9), PosCmd%
      ProgramText$ = LEFT$(Nxt$(9), LEN(Nxt$(9)) - PosCmd%)
      GOSUB RunCode
      FindLine "Fuel Ore", TextRow%, TextCol%, 2, D%
      IF TextRow% <> 0 THEN
        Nxt$(11) = LTRIM$(MID$(Hist(TextRow%), 45, 8))
        Gap% = INSTR(Nxt$(11), ",")
        IF Gap% <> 0 THEN
          Nxt$(11) = LEFT$(Nxt$(11), Gap% - 1) + MID$(Nxt$(11), 1 + Gap%)
        END IF
        Amount! = VAL(Nxt$(11))
      END IF
      IF VAL(Opt$(8)) > Amount! THEN
        Message "Sorry, this commodity has run low. Aborting macro.", 1
        K$ = CHR$(EscapeKey)
      ELSE
        ProgramText$ = RIGHT$(Nxt$(9), PosCmd%)
        GOSUB RunCode
      END IF
    END IF
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    IF ProductA% <> 0 THEN
      LastCmd Nxt$(10), PosCmd%
      ProgramText$ = LEFT$(Nxt$(10), LEN(Nxt$(10)) - PosCmd%)
      GOSUB RunCode
      IF ProductA% = 67 THEN
        Item% = 12
      ELSE
        Item% = 45
      END IF
      ProgramText$ = RIGHT$(Nxt$(10), PosCmd%)
      Product ProductA%, D%, ProgramText$, Item%
      GOSUB RunCode
      IF Item% = 1 THEN
        Message "Sorry, this commodity has run low. Aborting macro.", 1
        K$ = CHR$(EscapeKey)
      END IF
    END IF
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
    IF OutKey% <> 51 AND OutKey% <> 52 THEN
      ProgramText$ = QUITBUY$
      GOSUB RunCode
    END IF
  LOOP WHILE CHR$(EscapeKey) <> K$
  RETURN
TradeRun:
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  IF M% = 1 OR M% = 3 THEN
    I% = 23
  END IF
  IF I% <> 23 THEN
    Message ProgramText$, 1
    RETURN
  END IF
  Part$ = ""
  IF M% = 1 THEN
    LandCmd LandCmds$, 10
    ProgramText$ = LandCmds$
    GOSUB RunCode
    Part$ = QUITBUY$
  END IF
  IF CHR$(EscapeKey) = K$ THEN
    RETURN
  END IF
  IF M% = 3 THEN
    IF Version% = 0 THEN
      ProgramText$ = "t;"
    ELSE
      ProgramText$ = "t"
    END IF
    ProgramText$ = "{s m}{net?}{s n}{Exit)}{s " + ProgramText$ + _
        "}{] ?}{s ;}{[D]}" + Part$
    GOSUB RunCode
  END IF
  RETURN
Mines:
  ' make sure we're out of the submenus
  IF M% <> 1 THEN
    Message ProgramText$, 1
    RETURN
  END IF
  SaveCol% = POS(0)
  SaveRow% = CSRLIN
  Ask "Mine Disruptors ready, Captain. How many to launch?", Answer$, 2, 14, _
      0, 9, 1
  LOCATE SaveRow%, SaveCol%
  IF CHR$(ReturnKey) = Answer$ OR CHR$(EscapeKey) = Answer$ THEN
    RETURN
  END IF
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  Gap% = SVAL%(Answer$)
  FOR I% = 1 TO Gap%
    IF I% = 1 THEN
      ProgramText$ = "{s c}{%9}"
      GOSUB RunCode
    END IF
    ProgramText$ = "{s w}{%23}{s Y}{uit)}{s %10;}{%9}"
    GOSUB RunCode
    IF CHR$(EscapeKey) = K$ THEN
      I% = Gap%
    END IF
  NEXT I%
  ProgramText$ = QUITBUY$
  GOSUB RunCode
  RETURN
Warp:
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  IF M% <> 1 THEN
    Message ProgramText$, 1
    RETURN
  END IF
  MacroCount% = 5
  ProgramText$ = UNDOCK$
  GOSUB RunCode
  RETURN
Align:
  IF M% <> 4 THEN
    ' check the prompt before changing alignment
    Message ProgramText$, 1
    RETURN
  END IF
  Done% = 0
  SaveCol% = POS(0)
  SaveRow% = CSRLIN
  Ask "Lower alignment how many points?", Answer$, 3, 14, 0, 9, 1
  LOCATE SaveRow%, SaveCol%
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  I% = SVAL%(Answer$)
  IF I% <> 0 THEN
    Mode% = 5
    Last% = No%
    No% = 0
    ProgramText$ = "{s t}{?) ?}"
    GOSUB RunCode
    COLOR 12, 0
    FOR Pick% = 1 TO I%
      ProgramText$ = "{s t}{>}{s shit;}{>}{s ;}{) ?}"
      GOSUB RunCode
      Done% = Done% - 1
      IF Pick% <> I% THEN
        PRINT Done%
      END IF
      IF CHR$(EscapeKey) = K$ THEN
        Pick% = I%
      END IF
    NEXT Pick%
    ProgramText$ = "{s q}{p)}"
    GOSUB RunCode
    Mode% = 0
    No% = Last%
    PRINT "    "
    LOCATE SaveRow%, SaveCol%
    Message "All done", 0
  END IF
  RETURN
Bar:
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  IF M% <> 4 THEN
    Message ProgramText$, 1
    RETURN
  END IF
  ProgramText$ = "{s T}{?) ?}{s t}{>}{s Underground;}{it?" + CHR$(34) + "}"
  ProgramText$ = ProgramText$ + "{s n}{in?" + CHR$(34) + "}{s Y}{ay?}{s Y}{>}"
  GOSUB RunCode
  IF CHR$(EscapeKey) = K$ THEN
    RETURN
  END IF
  FindLine "today", TextRow%, TextCol%, 1, D%
  IF TextRow% <> 0 THEN
    MQ$ = MID$(Hist(TextRow%), TextCol% + 10)
    FOR I% = LEN(MQ$) TO 1 STEP -1
      IF MID$(MQ$, I%, 1) = CHR$(34) THEN
        MQ$ = LEFT$(MQ$, I% - 1)
      END IF
    NEXT I%
  END IF
  Opt$(14) = MQ$
  ProgramText$ = "{s ;}{?) ?}{s q}{lp)}{s u}{eply :}{s %14;}{ord?}"
  ProgramText$ = ProgramText$ + "{s y}{?" + CHR$(34) + " >}"
  GOSUB RunCode
  IF CHR$(EscapeKey) = K$ THEN
    RETURN
  END IF
  MQ$ = ""
  FOR I% = 1 TO 30
    MQ$ = MQ$ + CHR$(INT(RND * 30 + 35))
  NEXT I%
  MQ$ = MQ$ + "    '"
  Opt$(14) = MQ$
  ProgramText$ = "{s %14;}{(?)}{s ?}{(?)}"
  GOSUB RunCode
  RETURN
Fire:
  IF M% <> 1 THEN
    Message ProgramText$, 1
    RETURN
  END IF
  SaveCol% = POS(0)
  SaveRow% = CSRLIN
  Ask "Photon ready to launch Captain. Fire into which sector?", Opt$(10), 4, _
      14, 0, 9, 1
  LOCATE SaveRow%, SaveCol%
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  IF Opt$(10) <> CHR$(ReturnKey) AND Opt$(10) <> CHR$(EscapeKey) THEN
    ProgramText$ = "{s c}{%9}{s p}{%23}{s y}{t)}{s %10;}{%9}"
    GOSUB RunCode
    IF VAL(Opt$(10)) < ShortHop% THEN
      Opt$(10) = Opt$(10) + CHR$(ReturnKey)
    END IF
    ProgramText$ = "{s q}{%0}{s %10}{%0}"
    GOSUB RunCode
  END IF
  RETURN
Ship:
  ' these ship commands need the mbbs game
  IF Version% < 1 THEN
    Message "This feature is designed for MBBS TW", 1
    RETURN
  END IF
  IF M% <> 2 THEN
    Message "Need to be at TW's Computer prompt.", 1
    RETURN
  END IF
  SaveCol% = POS(0)
  SaveRow% = CSRLIN
  Ask "What channel number do you want your search to START with?", Opt$(10), _
      5, 14, 0, 9, 0
  Ask "What channel number do you want your search to END with?", Opt$(11), _
      5, 14, 0, 9, 0
  Ask "How many seconds to monitor before switching to next channel?", _
      Opt$(12), 3, 14, 0, 9, 0
  Sec% = SVAL%(Opt$(12))
  LOCATE SaveRow%, SaveCol%
  IF Id% = 0 THEN
    MacroCount% = 23
    RETURN
  END IF
  Value! = Sec%
  DO
    K$ = INKEY$
    IF TIMER > Sec% + Value! THEN
      Value! = TIMER
      ProgramText$ = "{s N}{Q]}{s 4}{0]}{s %10;}{Q]}{s Q}{%9}{%10 + 1}"
      GOSUB RunCode
    END IF
    IF TIMER < 2 THEN
      Value! = TIMER
    END IF
    DO WHILE DataWaiting%
      Modem$ = CHR$(ReadChar%)
      Terminal Modem$, Chat%, Pm$, Recording%
    LOOP
    IF SVAL%(Opt$(10)) > SVAL%(Opt$(11)) THEN EXIT DO
    IF CHR$(EscapeKey) = K$ THEN EXIT DO
  LOOP
  RETURN
LandA:
  IF INSTR(Text$, "sell") THEN
    MacroCount% = 35
    DO
      ProgramText$ = DEFAULT$
      GOSUB RunCode
      MakeBid Bid$, Sell!, Text$
      MacroCount% = 35
      ProgramText$ = "{s %17;}{]?}"
      GOSUB RunCode
    LOOP UNTIL CHR$(EscapeKey) = K$ OR INSTR(Text$, "buy")
  END IF
  RETURN
  I% = 0
  ProgramText$ = DEPOT$
  GOSUB RunCode
  FindLine "Planet", TextRow%, TextCol%, 2, D%
  IF LEFT$(Hist(TextRow% + 1), 6) = "      " THEN
    I% = 1
  END IF
  RETURN
Journals:
  ' look back for the trade journals heading
  FindLine "Trade Journals", TextRow%, TextCol%, 1, D%
  IF TextRow% <> 0 THEN
    Pick% = INSTR(Hist(TextRow%), "creds")
    Pick% = Pick% - 57
    ProgramText$ = MID$(Hist(TextRow%), 56, Pick%)
  END IF
  DO
    Pick% = INSTR(ProgramText$, ",")
    IF Pick% <> 0 THEN
      ProgramText$ = LEFT$(ProgramText$, Pick% - 1) + MID$(ProgramText$, _
          Pick% + 1)
    END IF
  LOOP WHILE Pick% <> 0
  Seconds! = VAL(ProgramText$) + VAL(ProgramText$) * .1
  RETURN
RunCode:
  ' keep a copy in case the macro has to repeat
  LastCmds$ = ProgramText$
  DO
    TextCol% = 0
    I2% = 0
    K$ = INKEY$
    DO
      IF TextCol% = 0 THEN
        ' get the next send string and the prompt to wait for
        DoCommand ProgramText$, LastCmds$, Parts$, LabelText$, Bid$
        IF Parts$ <> "" THEN
          IF MacroCount% = 6 THEN
            Price! = VAL(Parts$)
            IF Seconds! < Price! THEN
              IF Price! * .6 < Seconds! THEN
                Parts$ = STR$(Seconds!)
              ELSE
                Parts$ = "0"
                K$ = CHR$(EscapeKey)
              END IF
              Gap% = INSTR(Parts$, ".")
              ' drop the fraction before sending the amount
              IF Gap% <> 0 THEN
                Parts$ = LTRIM$(LEFT$(Parts$, Gap% - 1))
              END IF
              Parts$ = Parts$ + CHR$(ReturnKey)
            END IF
            MacroCount% = 0
          END IF
          IF Chat% = 5 THEN
            ' finish the message before going back to the macro
            IF INSTR(Text$, Opt$(0)) OR INSTR(Text$, Opt$(9)) THEN
              ProgramText$ = "{s " + Parts$ + "}{" + LabelText$ + "}" + _
                  ProgramText$
              Transmit Pm$ + CHR$(ReturnKey)
              SLEEP 1
              IF LEFT$(Pm$, 1) = "-" THEN
                Transmit CHR$(ReturnKey)
              END IF
              Chat% = 0
              LabelText$ = ""
              Parts$ = ""
              LINE (4, 336)-(634, 344), 9, BF
            END IF
          END IF
          Transmit Parts$
          TextCol% = 1
        END IF
        ' no wait string means we can send again
        IF LabelText$ = "" THEN
          TextCol% = 0
        END IF
      END IF
      IF CarrierLost% THEN
        Offline
      END IF
      K$ = INKEY$
      ' let escape break a long wait
      IF CHR$(EscapeKey) = K$ THEN EXIT DO
      IF Version% > 0 THEN
        IF K$ <> "" THEN
          RecordKey Pm$, Chat%, K$
        END IF
      END IF
      SELECT CASE MacroCount%
      CASE 3, 35
        IF MacroCount% = 35 THEN
          IF RIGHT$(Text$, 6) = Opt$(0) + " " OR RIGHT$(Text$, 3) = "N] " THEN
            TextCol% = 0
            J$ = "X"
            K$ = CHR$(EscapeKey)
          END IF
        END IF
        IF RIGHT$(Text$, 3) = " ? " THEN
          ' change the bid only after the first reply
          IF I2% = 1 THEN
            IF Bid$ = "-" THEN
              Opt$(17) = STR$(VAL(Opt$(17)) + VAL(Opt$(17)) * Inc!)
            ELSE
              Opt$(17) = STR$(VAL(Opt$(17)) - VAL(Opt$(17)) * Inc!)
            END IF
            Gap% = INSTR(Opt$(17), ".")
            IF Gap% <> 0 THEN
              Opt$(17) = LEFT$(Opt$(17), Gap% - 1)
            END IF
            Opt$(17) = LTRIM$(Opt$(17)) + CHR$(ReturnKey)
            Transmit Opt$(17)
          END IF
          Text$ = Text$ + " "
          I2% = 1
        END IF
      CASE 2
        IF LEFT$(Text$, 7) = "Stop in" THEN
          Transmit CHR$(ReturnKey)
          Text$ = " " + Text$
        END IF
      CASE 4
        IF LEFT$(Text$, 7) = "Mined S" THEN
          Transmit "N"
          Text$ = " " + Text$
        END IF
      CASE 5
        IF LEFT$(Text$, 4) = "Ente" THEN
          Transmit Opt$(20) + CHR$(ReturnKey)
          Text$ = " " + Text$
        END IF
      CASE 8
        IF LEFT$(Text$, 4) = "[Pau" THEN
          Transmit CHR$(ReturnKey)
          Text$ = " " + Text$
        END IF
      CASE 11
        Transmit "Y"
        MacroCount% = 12
      END SELECT
      DO WHILE DataWaiting%
        Modem$ = CHR$(ReadChar%)
        Terminal Modem$, Chat%, Pm$, Recording%
        IF No% = 2 THEN
          IF LEFT$(Modem$, 1) = CHR$(10) THEN
            IF Result$ <> "" THEN
              PRINT #7, Result$
            END IF
            PRINT #7, Modem$
            Result$ = ""
          ELSE
            Result$ = Result$ + Modem$
          END IF
        END IF
        IF RIGHT$(Text$, LEN(LabelText$)) = LabelText$ THEN
          TextCol% = 0
        END IF
        SELECT CASE MacroCount%
        CASE 3
          IF LEFT$(Text$, 12) = "We're not in" OR LEFT$(Text$, 12) = _
              "  You only h" THEN
            K$ = CHR$(EscapeKey)
            ProgramText$ = ""
            TextCol% = 0
            Text$ = " " + Text$
          END IF
        CASE 10
          IF LEFT$(Text$, 5) = "Sysop" THEN
            MacroCount% = 11
          END IF
        END SELECT
      LOOP
    LOOP UNTIL TextCol% = 0 OR CHR$(EscapeKey) = K$
  LOOP WHILE CHR$(EscapeKey) <> K$ AND ProgramText$ <> ""
  MacroCount% = 0
  RETURN
END SUB

' Get the other sector and allow for short sector numbers.
SUB AskSector (Msg$)
  Col% = POS(0)
  Row% = CSRLIN
  DO
    Ask Msg$, Opt$(12), 4, 14, 0, 9, 1
  LOOP UNTIL SVAL%(Opt$(12)) >= 0 AND SVAL%(Opt$(12)) <= Sectors%
  LOCATE Row%, Col%
  IF SVAL%(Opt$(12)) <> 0 THEN
    IF SVAL%(Opt$(12)) < ShortHop% THEN
      Opt$(12) = Opt$(12) + CHR$(13)
    END IF
    Opt$(13) = LTRIM$(Opt$(18))
    IF SVAL%(Opt$(13)) < ShortHop% THEN
      Opt$(13) = Opt$(13) + CHR$(13)
    END IF
  END IF
END SUB

' Look back through the terminal lines for a prompt.
SUB FindLine (Text$, Row%, Col%, Whole%, Lines%)
  Row% = 0
  FOR I% = Lines% TO 1 STEP -1
    IF Whole% = 1 THEN
      Col% = INSTR(Hist(I%), Text$)
      IF Col% <> 0 THEN
        Row% = I%
        I% = 1
      END IF
    ELSEIF LEFT$(Hist(I%), LEN(Text$)) = Text$ THEN
      Row% = I%
      I% = 1
    END IF
  NEXT I%
END SUB

' Choose the landing sequence for this scanner.
SUB LandCmd (Cmd$, N%)
  ' allow for the scanner when landing
  AskNo% = 1
  DO
    IF Opt$(22) = "YES" THEN
      Cmd$ = "{s l}{rt> ?}{s %" + LTRIM$(STR$(N%)) + ";}{D]}"
      AskNo% = 0
    ELSEIF Opt$(22) = "NO " THEN
      AskNo% = 0
      FindLine "Planets", Row%, Col%, 2, Depth%
      IF LEFT$(Hist(Row% + 1), 6) = "      " THEN
        Cmd$ = "{s l}{rt> ?}{s %" + LTRIM$(STR$(N%)) + ";}{D]}"
      ELSE
        Cmd$ = "{s l}{D]}"
      END IF
    ELSE
      Px% = FPRINT%(0, "Does your ship have a Planet Scanner?  Y/N", 152, _
          337, 14, 9, 8)
      DO
        Px% = GetKey%(1, 0)
      LOOP UNTIL Px% = 89 OR Px% = 78
      LINE (4, 336)-(634, 344), 9, BF
      IF Px% = 89 THEN
        Opt$(22) = "YES"
      ELSE
        Opt$(22) = "NO "
      END IF
    END IF
  LOOP WHILE AskNo% <> 0
END SUB

' Skip the comment lines in a macro file.
SUB ReadMacro (Cmd$, List$(), Pick%, Max%)
  IF Pick% < Max% THEN
    DotAt% = INSTR(List$(Pick%), ".")
    IF DotAt% <> 0 THEN
      File$ = DATAPORT$ + LEFT$(List$(Pick%), DotAt% + 3)
      F% = FREEFILE
      N% = 0
      OPEN "I", #F%, File$
      DO
        LINE INPUT #F%, Record$
        IF LEFT$(Record$, 1) <> "!" THEN
          Cmd$ = Cmd$ + Record$
          N% = N% + 1
          IF N% = 10 THEN EXIT DO
        END IF
      LOOP UNTIL EOF(F%)
      CLOSE #F%
    END IF
  ELSE
    Cmd$ = List$(Pick%)
  END IF
END SUB

' Read the macro directory and key assignments.
SUB LoadMacros (ListText$(), Keys$(), Reload%)
  IF Reload% <> 0 THEN
    Flag% = Flag% + 1
  END IF
  IF Flag% > 7 THEN
    Flag% = 0
  END IF
  Max% = 84
  N% = 13
  REDIM ListText$(1 TO Max%)
  Active% = 0
  CHDIR "twtfiles"
  MacroFile$ = FindFile$("*.mac")
  IF LEN(MacroFile$) THEN
    REDIM DirList$(1 TO Max%)
    DirList$(1) = MacroFile$
    Count% = 1
    DO WHILE LEN(MacroFile$)
      MacroFile$ = FindFile$("")
      IF MacroFile$ = "" THEN EXIT DO
      Count% = Count% + 1
      DirList$(Count%) = MacroFile$
      IF LEFT$(MacroFile$, 8) = "TWSTATS." THEN
        ' keep the chosen file at the front
        SWAP DirList$(1), DirList$(Count%)
        Active% = 1
      END IF
      IF Max% + 1 = Count% THEN EXIT DO
    LOOP
    IF Active% = 0 AND LEFT$(DirList$(1), 8) = "TWSTATS." THEN
      Active% = 1
    END IF
    IF Count% > 1 THEN
      IF Active% = 1 THEN
        SortList DirList$(), 2, Count%
      ELSE
        SortList DirList$(), 1, Count%
      END IF
    END IF
    Found% = 0
    First% = 1
    Last% = Count%
    IF Flag% <> 0 THEN
      IF Active% = 0 THEN
        First% = 12 * Flag% + 1
        IF First% > Count% - 11 THEN
          First% = Count% - 11
        END IF
        IF First% < 1 THEN
          First% = 1
        END IF
      ELSE
        First% = 11 * Flag% + 2
        Found% = 1
        IF First% > Count% - 10 THEN
          First% = Count% - 10
        END IF
        IF First% < 2 THEN
          First% = 2
        END IF
        ListText$(1) = DirList$(1)
      END IF
    END IF
    FOR I% = First% TO Last%
      Found% = Found% + 1
      ListText$(Found%) = DirList$(I%)
      IF Found% = 12 THEN
        I% = Last%
      END IF
    NEXT I%
  END IF
  KeyFile$ = "twmacros.fil"
  IF Exists%(KeyFile$) THEN
    F% = FREEFILE
    OPEN "I", #F%, KeyFile$
    IF LOF(F%) <> 0 THEN
      DO
        LINE INPUT #F%, Rec$
        IF LEFT$(Rec$, 1) = "'" THEN
          IF LEN(Rec$) > 73 THEN
            Rec$ = LEFT$(Rec$, 73)
          END IF
          Keys$(N%) = MID$(Rec$, 2)
          N% = N% - 1
        ELSE
          ListText$(N%) = Rec$
          IF LEN(Rec$) > 72 THEN
            ListText$(N%) = LEFT$(ListText$(N%), 72)
          END IF
        END IF
        N% = N% + 1
        IF N% > Max% THEN EXIT DO
      LOOP UNTIL EOF(F%)
    END IF
    CLOSE #F%
  END IF
  CHDIR ".."
END SUB

' Select, edit or run a macro.
SUB MacroMenu (Id%, Rows%, Pic%(), ListText$(), Keys$())
  Row% = CSRLIN
  Col% = POS(0)
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  Picture "L", "twscrn4", 0, 0, Pic%()
  IF Rows% = 24 THEN
    Button 7, 8, 15
  ELSE
    Effect 7
  END IF
  LoadMacros ListText$(), Keys$(), 0
  GOSUB DrawHotKeys
  SCREEN 9, , 0, 0
  DO
    DO
      Btn$ = UCASE$(INKEY$)
      Clock
    LOOP WHILE Btn$ = ""
    IF ASC(Btn$) = 13 OR ASC(Btn$) = 27 THEN EXIT DO
    PickNo% = INSTR("IJVD;<=>?@ABC", RIGHT$(Btn$, 1))
    IF PickNo% > 4 AND LEN(Btn$) = 1 THEN
      PickNo% = 0
    END IF
    IF PickNo% <> 0 THEN
      IF ModeNo% = 0 THEN
        First% = 13
        Last% = 25
        Recording% = First% + PickNo% - 1
        PickNo% = PickNo% + 2
        RowNum% = 6
        LOCATE PickNo%, RowNum%
        WriteText "█", 2, 1
        IF PageNo% = 0 THEN
          EditText PickNo%, RowNum%, Keys$(Recording%), 6, 78
        ELSE
          EditText PickNo%, RowNum%, ListText$(Recording%), 6, 78
        END IF
        File$ = DATAPORT$ + "twmacros.fil"
        F% = FREEFILE
        OPEN "O", #F%, File$
        FOR Ix% = First% TO Last%
          IF Keys$(Ix%) <> "" THEN
            PRINT #F%, "'" + Keys$(Ix%)
          END IF
          PRINT #F%, ListText$(Ix%)
        NEXT Ix%
        CLOSE #F%
      END IF
    ELSE
      SELECT CASE Btn$
      CASE "B"
        IF ModeNo% = 0 THEN
          LoadMacros ListText$(), Keys$(), 1
          GOSUB DrawHotKeys
        END IF
      CASE "A"
        IF ModeNo% = 0 THEN
          LINE (34, 13)-(627, 122), 1, BF
          Last% = 16
          FOR Ix% = 13 TO 25
            IF PageNo% = 0 THEN
              PickNo% = FPRINT%(0, ListText$(Ix%), 40, Last%, 14, 1, 8)
            ELSE
              PickNo% = FPRINT%(0, Keys$(Ix%), 40, Last%, 14, 1, 8)
            END IF
            Last% = Last% + 8
          NEXT Ix%
          IF PageNo% = 0 THEN
            PageNo% = 1
          ELSE
            PageNo% = 0
          END IF
        END IF
      CASE "M"
        IF ModeNo% = 0 THEN
          Picture "S", "temp", 0, 0, Pic%()
          Picture "L", "twscrn5", 7, 6, Pic%()
          IF Id% = 0 THEN
            PickNo% = FPRINT%(0, CHR$(34) + CHR$(80) + CHR$(34) + _
                " works unregistered. Others are demo only.", 27, 172, 5, 7, 7)
          ELSE
            PickNo% = FPRINT%(0, "All systems operational, Captain.", 69, _
                172, 5, 7, 7)
          END IF
          ModeNo% = 1
        ELSE
          Picture "L", "temp", 0, 0, Pic%()
          ModeNo% = 0
        END IF
      END SELECT
    END IF
  LOOP
  PCOPY 1, 0
  Effect 7
  LOCATE Row%, Col%
  EXIT SUB
DrawHotKeys:
  ' put the keys on the right page of the menu
  IF PageNo% = 0 THEN
    RowNum% = 16
    FOR Ix% = 13 TO 25
      PickNo% = FPRINT%(0, Keys$(Ix%), 40, RowNum%, 14, 1, 8)
      RowNum% = RowNum% + 8
    NEXT Ix%
  END IF
  LINE (20, 156)-(550, 188), 7, BF
  IF ListText$(1) <> "" THEN
    Ink% = 131
    Ix% = 25
    Attr% = 158
    FOR First% = 0 TO 11
      IF First% < 10 THEN
        Header$ = "(" + LTRIM$(STR$(First%)) + ")"
      ELSEIF First% = 10 THEN
        Header$ = "(-)"
      ELSE
        Header$ = "(=)"
      END IF
      PickNo% = FPRINT%(0, Header$, Ix%, Attr%, 8, 7, 8)
      PickNo% = FPRINT%(0, ListText$(First% + 1), Ix% + 26, Attr%, 0, 7, 8)
      IF First% = 3 THEN
        Ink% = 131
        Ix% = 25
        Attr% = 168
      ELSEIF First% = 7 THEN
        Ink% = 131
        Ix% = 25
        Attr% = 178
      ELSE
        Ix% = Ix% + Ink%
      END IF
    NEXT First%
  ELSE
    PickNo% = FPRINT%(0, "No .MAC files found.", 223, 165, 4, 7, 8)
  END IF
  RETURN
END SUB

' Start or finish recording a macro.
SUB MacMaker (Id%)
  DO
    Ask "Enter a name for your .MAC file: ", BaseNm$, 8, 14, 0, 9, SoundOn%
    Dot% = INSTR(BaseNm$, ".")
    IF Dot% <> 0 THEN
      BaseNm$ = LEFT$(BaseNm$, Dot% - 1)
    END IF
    IF BaseNm$ = "" THEN EXIT SUB
    BaseNm$ = DATAPORT$ + BaseNm$ + ".MAC"
    IF NOT Exists%(BaseNm$) THEN EXIT DO
    Ask "Macro by that name already exists. Overwrite?  y/N", Script$, 1, 14, _
        0, 9, SoundOn%
  LOOP WHILE UCASE$(Script$) <> "Y"
  Dot% = FREEFILE
  OPEN "O", #Dot%, BaseNm$
  Px% = FPRINT%(0, "MacMaker now ON (F7 to turn OFF)", 192, 337, 14, 9, 8)
  DO
    Script$ = INKEY$
    IF CarrierLost% THEN
      Offline
    END IF
    Clock
    IF LEN(Script$) > 1 THEN
      EXIT DO
    ELSEIF Script$ <> "" THEN
      IF OnKey% = 0 THEN
        Last$ = RIGHT$(InLine$, 3)
        OnKey% = 1
        Last$ = LEFT$(Last$, 2)
      END IF
      Transmit Script$
      SELECT CASE Script$
      CASE CHR$(13)
        Script$ = ";"
      CASE CHR$(8)
        Mac$ = LEFT$(Mac$, LEN(Mac$) - 1)
        Script$ = ""
      END SELECT
      Mac$ = Mac$ + Script$
    END IF
    DO WHILE DataWaiting%
      KeyTxt$ = CHR$(ReadChar%)
      IF INSTR(KeyTxt$, CHR$(13)) AND Mac$ <> "" THEN
        PRINT #Dot%, "{" + Last$ + "}{s " + Mac$ + "}"
        OnKey% = 0
        Mac$ = ""
      END IF
      Terminal KeyTxt$, Active%, OutM$, Recording%
    LOOP
  LOOP
  Last$ = RIGHT$(InLine$, 3)
  PRINT #Dot%, "{" + LEFT$(Last$, 2) + "}"
  CLOSE #Dot%
  Ask "Do you want the macro to loop?  y/N", InR$, 1, 14, 0, 9, SoundOn%
  Script$ = DATAPORT$ + "temp.mac"
  ' put the finished recording in the macro directory
  OPEN "O", #Dot%, Script$
  IF UCASE$(InR$) = "Y" THEN
    PRINT #Dot%, "{:loop}"
  END IF
  OnKey% = 0
  DO
    DataIn$ = ReadLine$(BaseNm$, Eoi%, Live%)
    IF OnKey% = 0 THEN
      OnKey% = 1
      Gap% = INSTR(DataIn$, "}")
      IF Gap% <> 0 THEN
        DataIn$ = MID$(DataIn$, Gap% + 1)
      END IF
    END IF
    IF LEN(OutB$) + LEN(DataIn$) < 81 THEN
      OutB$ = OutB$ + DataIn$
      N% = 0
    ELSE
      PRINT #Dot%, OutB$
      N% = 1
      OutB$ = DataIn$
    END IF
  LOOP UNTIL Eoi%
  IF N% = 0 THEN
    PRINT #Dot%, OutB$
  END IF
  IF UCASE$(InR$) = "Y" THEN
    PRINT #Dot%, "{goto loop}"
  END IF
  CLOSE #Dot%
  KILL BaseNm$
  NAME Script$ AS BaseNm$
END SUB

' Interpret one command between braces.
SUB DoCommand (Cmd$, Source$, Arg$, Tag$, Bid$)
  Cmd$ = LTRIM$(Cmd$)
  IF Cmd$ <> "" THEN
    Arg$ = ""
    Tag$ = ""
    Gap% = INSTR(Cmd$, " ")
    EndAt% = INSTR(Cmd$, "}")
    ' a command with no argument ends at the brace
    IF Gap% > EndAt% OR Gap% = 0 THEN
      Gap% = EndAt%
    END IF
    IF Gap% = 0 THEN
      Message "Macro Coded Incorrectly", 1
      Cmd$ = ""
    ELSE
      Code$ = UCASE$(LEFT$(Cmd$, Gap% - 1))
      Cmd$ = MID$(Cmd$, LEN(Code$) + 2)
      SELECT CASE Code$
      CASE "{SEND", "{S"
        Gap% = INSTR(Cmd$, "}")
        ' expand a numbered option before sending
        Arg$ = LEFT$(Cmd$, Gap% - 1)
        IF LEFT$(Arg$, 1) = "%" THEN
          ' the semicolon adds a carriage return
          EndAt% = SVAL%(MID$(Arg$, 2))
          IF RIGHT$(Arg$, 1) = ";" THEN
            Arg$ = CHR$(13)
          ELSE
            Arg$ = ""
          END IF
          IF Opt$(EndAt%) <> "" THEN
            Arg$ = Opt$(EndAt%) + Arg$
            ' leave leading blanks off the current sector
            IF EndAt% = 18 THEN
              Arg$ = LTRIM$(Arg$)
            END IF
          ELSE
            Col% = POS(0)
            Row% = CSRLIN
            Effect 6
            IF Col% < 2 THEN
              LOCATE Row%, 1
            ELSE
              LOCATE Row%, Col% - 1
            END IF
            COLOR 14, 0
            INPUT Opt$(EndAt%)
            Arg$ = Opt$(EndAt%) + Arg$
            LOCATE Row%, 1 + Col%
          END IF
        ELSEIF RIGHT$(Arg$, 1) = ";" THEN
          Arg$ = LEFT$(Arg$, Gap% - 2) + CHR$(13)
        END IF
        I% = INSTR(Cmd$, "{")
        Cmd$ = MID$(Cmd$, I% + 1)
        IF UCASE$(LEFT$(Cmd$, 6)) = "CHKSEC" THEN
          GOSUB Try
        END IF
        I% = INSTR(Cmd$, "}")
        Tag$ = LEFT$(Cmd$, I% - 1)
        IF LEFT$(Tag$, 1) = "%" THEN
          EndAt% = SVAL%(MID$(Tag$, 2))
          Tag$ = Opt$(EndAt%)
        END IF
        Cmd$ = MID$(Cmd$, I% + 1)
      CASE "{SET"
        I% = INSTR(Cmd$, "}")
        IF I% < 5 AND I% > 0 THEN
          Code$ = LEFT$(Cmd$, I% - 1)
          Cmd$ = MID$(Cmd$, I% + 1)
          IF LEFT$(Code$, 1) = "%" THEN
            Opt$(SVAL%(MID$(Code$, 2))) = ""
          END IF
        ELSE
          FOR EndAt% = 1 TO 13
            IF EndAt% <> 9 THEN
              Opt$(EndAt%) = ""
            END IF
          NEXT EndAt%
        END IF
      CASE "{CALL"
        I% = INSTR(Cmd$, "}")
        IF I% <> 0 THEN
          File$ = DATAPORT$ + LEFT$(Cmd$, I% - 1) + ".mac"
          I% = INSTR(Cmd$, "{")
          IF I% <> 0 THEN
            Txt$ = MID$(Cmd$, I%)
          END IF
          Cmd$ = ""
          F% = FREEFILE
          N% = 0
          IF Exists%(File$) THEN
            OPEN "I", #F%, File$
            DO
              LINE INPUT #F%, Rec$
              IF ASC(Rec$) <> 33 THEN
                Cmd$ = Cmd$ + Rec$
                N% = N% + 1
                IF N% = 10 THEN EXIT DO
              END IF
            LOOP UNTIL EOF(F%)
            CLOSE #F%
          END IF
          Cmd$ = Cmd$ + Txt$
        END IF
      CASE "{GOTO"
        I% = INSTR(Cmd$, "}")
        IF I% <> 0 THEN
          Code$ = ":" + UCASE$(LEFT$(Cmd$, I% - 1))
          I% = INSTR(UCASE$(Source$), Code$)
          IF I% <> 0 THEN
            I% = LEN(Code$) + I% + 1
            Cmd$ = MID$(Source$, I%)
          ELSE
            Message "Label Not Found!", 1
            Cmd$ = ""
          END IF
        ELSE
          Message "Wrong syntax for a label.", 1
          Cmd$ = ""
        END IF
      CASE "{HAGGLE"
        MacroCount% = 3
        Bid$ = LEFT$(Cmd$, 1)
        I% = INSTR(Cmd$, "{")
        Cmd$ = MID$(Cmd$, I% + 1)
        I% = INSTR(Cmd$, "}")
        IF LEFT$(Cmd$, 1) = "%" THEN
          EndAt% = VAL(MID$(Cmd$, 2, I% - 2))
          Tag$ = Opt$(EndAt%)
        ELSE
          Tag$ = LEFT$(Cmd$, I% - 1)
        END IF
        Cmd$ = MID$(Cmd$, I% + 1)
        IF Bid$ = "+" THEN
          Factor! = VAL(Opt$(30)) / 100
        ELSE
          Factor! = VAL(Opt$(31)) / 100
        END IF
        MakeBid Bid$, Factor!, InLine$
        Arg$ = Opt$(17) + CHR$(13)
      CASE "{CHKBUST"
        IF 1 = Bust%(SVAL%(Opt$(18))) THEN
          Message "You are BUSTED here!", 1
          Arg$ = ""
          Tag$ = Arg$
          Cmd$ = Arg$
        END IF
      CASE "{CHKTHEFT"
        IF SVAL%(Opt$(18)) = SVAL%(Opt$(29)) THEN
          Message "MACRO ABORTED! You robbed/stole here last.", 1
          Arg$ = ""
          Tag$ = Arg$
          Cmd$ = Arg$
        END IF
      CASE "{BEEP"
        BEEP
      CASE "{DROPC"
        Cmd$ = ""
        DTRcontrol 0
      CASE ELSE
        IF LEFT$(Code$, 2) = "{%" THEN
          No% = SVAL%(MID$(Code$, 3))
          EndAt% = INSTR("=*+-/\", LEFT$(Cmd$, 1))
          Cmd$ = LTRIM$(MID$(Cmd$, 2))
          I% = INSTR(Cmd$, "}")
          IF EndAt% <> 1 THEN
            Value! = VAL(LEFT$(Cmd$, I% - 1))
            IF Value! = 0 THEN
              EndAt% = 10
            END IF
          END IF
          SELECT CASE EndAt%
          CASE 1
            IF LEFT$(Cmd$, 1) = "%" THEN
              Value! = VAL(MID$(Cmd$, 2, I% - 2))
              Opt$(No%) = LTRIM$(Opt$(SVAL%(MID$(Cmd$, 2, I% - 2))))
            ELSE
              Opt$(No%) = LEFT$(Cmd$, I% - 1)
            END IF
          CASE 2
            Opt$(No%) = LTRIM$(STR$(VAL(Opt$(No%)) * Value!))
          CASE 3
            Opt$(No%) = LTRIM$(STR$(VAL(Opt$(No%)) + Value!))
          CASE 4
            Opt$(No%) = LTRIM$(STR$(VAL(Opt$(No%)) - Value!))
          CASE 5, 6
            Opt$(No%) = LTRIM$(STR$(CLNG(VAL(Opt$(No%))) \ CLNG(Value!)))
          CASE ELSE
            Cmd$ = "Incorrect Command: " + Code$ + " ? " + LEFT$(Cmd$, _
                I% - 1) + "}"
            Message Cmd$, 1
            Cmd$ = ""
          END SELECT
          Cmd$ = MID$(Cmd$, I% + 1)
        ELSEIF LEFT$(Code$, 2) = "{:" THEN
        ELSE
          Cmd$ = "Incorrect Command: " + Code$ + "}"
          Message Cmd$, 1
          Cmd$ = ""
        END IF
      END SELECT
      EXIT SUB
Try:
      Gap% = INSTR(Cmd$, "}")
      Code$ = MID$(Cmd$, 8, Gap% - 8)
      IF LEFT$(Code$, 1) = "%" THEN
        EndAt% = SVAL%(MID$(Code$, 2))
        I% = VAL(Opt$(EndAt%))
        IF ShortHop% > I% THEN
          Arg$ = Arg$ + CHR$(13)
        END IF
      END IF
      Cmd$ = MID$(Cmd$, Gap% + 2)
      RETURN
    END IF
  END IF
END SUB

' Take the asking price from the port prompt.
SUB MakeBid (Bid$, Rate!, Text$)
  Amt$ = Text$
  Gap% = INSTR(Amt$, "[")
  Amt$ = MID$(Amt$, Gap% + 1)
  Gap% = INSTR(Amt$, "]")
  Amt$ = LEFT$(Amt$, Gap% - 1)
  Gap% = INSTR(Amt$, ",")
  IF Gap% <> 0 THEN
    Amt$ = LEFT$(Amt$, Gap% - 1) + MID$(Amt$, Gap% + 1)
  END IF
  Price! = VAL(Amt$)
  Gap% = INSTR(Hist(Depth%), "buy")
  IF Gap% <> 0 THEN
    Bid$ = "+"
  ELSE
    Bid$ = "-"
  END IF
  IF Bid$ = "+" THEN
    Offer! = Rate! * Price! + Price!
  ELSE
    Offer! = Price! - Rate! * Price!
  END IF
  Opt$(17) = LTRIM$(STR$(Offer!))
  Gap% = INSTR(Opt$(17), ".")
  IF Gap% <> 0 THEN
    Opt$(17) = LEFT$(Opt$(17), Gap% - 1)
  END IF
END SUB

' Build the commands for both ends of the trade.
SUB TradeCmds (Steps$(), OutWay%, BackWay%, PlanetA%, PlanetB%, ProductA%, _
    ProductB%, Adjacent%, Second%)
  CONST FirstStep = 1
  CONST NextStepNo = 2
  IF Second% <> FirstStep THEN
    Adjacent% = 0
    Cmd$ = "{s %12}"
    SELECT CASE OutWay%
    CASE 0
      Steps$(1) = ""
    CASE 49
      IF Opt$(21) = "YES" THEN
        Steps$(1) = Cmd$ + "{ve?}{s n}{[Y]}{s e}{%0}"
      ELSE
        Steps$(1) = Cmd$ + "{[Y]}{s e}{%0}"
      END IF
      CheckWarp Near%, Opt$(13), Opt$(12)
      IF Near% = 1 THEN
        Steps$(1) = Cmd$ + "{%0}"
      END IF
    CASE 50
      Steps$(1) = Cmd$ + LEAVE$
    CASE 51
      IF SVAL%(Opt$(12)) > ShortHop% - 1 THEN
        Cmd$ = "{s %12;}"
      END IF
      Steps$(1) = "{s c}{lp}{s B}{uit)}" + Cmd$ + VOYAGES$
    END SELECT
    Steps$(NextStepNo) = BUYS$
    IF PlanetA% <> 0 THEN
      Opt$(7) = LTRIM$(STR$(PlanetA%))
    END IF
    IF ProductB% = 70 THEN
      PlanetA% = 0
    END IF
    Cmd$ = "{s %13}"
    SELECT CASE BackWay%
    CASE 0
      Steps$(6) = ""
    CASE 49
      IF Opt$(21) = "YES" THEN
        Steps$(6) = Cmd$ + "{ve?}{s n}{[Y]}{s e}{%0}"
      ELSE
        Steps$(6) = Cmd$ + "{[Y]}{s e}{%0}"
      END IF
      CheckWarp Near%, Opt$(12), Opt$(13)
      IF Near% = 1 THEN
        Steps$(6) = Cmd$ + "{%0}"
      END IF
    CASE 50
      Steps$(6) = Cmd$ + LEAVE$
    CASE 51
      IF SVAL%(Opt$(13)) > ShortHop% - 1 THEN
        Cmd$ = "{s %13;}"
      END IF
      Steps$(6) = "{s c}{lp}{s B}{uit)}" + Cmd$ + VOYAGES$
    END SELECT
    LandCmd Steps$(7), 10
    IF ProductB% <> 0 THEN
      Steps$(8) = TAKEALL$ + "{s %3}" + LANDS$
    END IF
    IF PlanetB% <> 0 THEN
      Steps$(9) = "{s t}{et?}{s n}{[T]}{s t}{%27}{s 1}{ds) ?}" + "{s %8;}{[D]}"
      Opt$(8) = LTRIM$(STR$(PlanetB%))
    END IF
    Steps$(10) = "{s t}{et?}{s n}{[T]}{s t}{%27}" + "{s %4}" + LANDON$
  ELSE
    SELECT CASE ProductB%
    CASE 69
      Opt$(3) = "3"
    CASE 70
      Opt$(3) = "1"
    CASE 79
      Opt$(3) = "2"
    END SELECT
    SELECT CASE ProductA%
    CASE 69
      Opt$(4) = "3"
    CASE 70
      Opt$(4) = "1"
    CASE 79
      Opt$(4) = "2"
    END SELECT
    ' the last digit of the class tells what the port buys
    SELECT CASE SVAL%(RIGHT$(Opt$(19), 1))
    CASE 1
      SELECT CASE ProductA%
      CASE 69
        Adjacent% = 1
      CASE 70
        Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
      CASE 79
        IF BackWay% = 50 THEN
          Steps$(3) = SKIP$ + DEFAULT$ + "{haggle +}{]?}"
        ELSE
          Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
        END IF
      CASE ELSE
        IF BackWay% = 50 THEN
          Steps$(3) = SKIP$
        END IF
      END SELECT
      SELECT CASE ProductB%
      CASE 70, 79
        Adjacent% = 1
      CASE 69
        Steps$(5) = DEFAULT$ + HAGGLE$
      CASE ELSE
        Steps$(5) = NONE$
      END SELECT
      IF ProductA% = 0 THEN
        Steps$(5) = Steps$(3) + Steps$(5)
      END IF
    CASE 2
      SELECT CASE ProductA%
      CASE 79
        Adjacent% = 1
      CASE 70
        Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
      CASE 69
        IF BackWay% = 50 THEN
          Steps$(3) = SKIP$ + DEFAULT$ + "{haggle +}{]?}"
        ELSE
          Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
        END IF
      CASE ELSE
        IF BackWay% = 50 THEN
          Steps$(3) = SKIP$
        END IF
      END SELECT
      SELECT CASE ProductB%
      CASE 70, 69
        Adjacent% = 1
      CASE 79
        Steps$(5) = DEFAULT$ + HAGGLE$
      CASE ELSE
        Steps$(5) = NONE$
      END SELECT
      IF ProductA% = 0 THEN
        Steps$(5) = Steps$(3) + Steps$(5)
      END IF
    CASE 3
      SELECT CASE ProductA%
      CASE 70
        Adjacent% = 1
      CASE 79, 69
        Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
      END SELECT
      SELECT CASE ProductB%
      CASE 79, 69
        Adjacent% = 1
      CASE 70
        Steps$(5) = DEFAULT$ + HAGGLE$
      CASE ELSE
        IF PlanetA% = 0 THEN
          Steps$(5) = NONE$
        ELSE
          Steps$(4) = "{s %7;}{] ?}" + HAGGLE$
        END IF
      END SELECT
    CASE 4
      IF PlanetA% <> 0 THEN
        Steps$(4) = "{s %7;}{] ?}" + "{haggle -}{]?}"
      END IF
      SELECT CASE ProductA%
      CASE 70, 79
        Adjacent% = 1
      CASE 69
        Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
      END SELECT
      SELECT CASE ProductB%
      CASE 69
        Adjacent% = 1
      CASE 70
        Steps$(5) = DEFAULT$ + HAGGLE$
      CASE 79
        IF PlanetA% = 0 THEN
          Steps$(5) = SKIP$ + DEFAULT$ + HAGGLE$
        ELSE
          Steps$(5) = DEFAULT$ + HAGGLE$
        END IF
      CASE ELSE
        Steps$(5) = SKIP$ + NONE$
      END SELECT
    CASE 5
      IF PlanetA% <> 0 THEN
        Steps$(4) = "{s %7;}{] ?}" + "{haggle -}{]?}"
      END IF
      SELECT CASE ProductA%
      CASE 70, 69
        Adjacent% = 1
      CASE 79
        Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
      END SELECT
      SELECT CASE ProductB%
      CASE 69
        IF PlanetA% = 0 THEN
          Steps$(5) = SKIP$ + DEFAULT$ + HAGGLE$
        ELSE
          Steps$(5) = DEFAULT$ + HAGGLE$
        END IF
      CASE 70
        Steps$(5) = DEFAULT$ + HAGGLE$
      CASE 79
        Adjacent% = 1
      CASE ELSE
        Steps$(5) = SKIP$ + NONE$
      END SELECT
    CASE 6
      SELECT CASE ProductA%
      CASE 70
        Steps$(3) = DEFAULT$ + "{haggle +}{]?}"
      CASE 69, 79
        Adjacent% = 1
      CASE ELSE
        IF BackWay% = 50 THEN
          Steps$(3) = SKIP$
        END IF
      END SELECT
      SELECT CASE ProductB%
      CASE 69
        Steps$(5) = SKIP$ + DEFAULT$ + HAGGLE$
      CASE 79
        Steps$(5) = DEFAULT$ + HAGGLE$
      CASE 70
        Adjacent% = 1
      CASE ELSE
        Steps$(5) = SKIP$ + NONE$
      END SELECT
      IF ProductA% = 0 THEN
        Steps$(5) = Steps$(3) + Steps$(5)
      END IF
    CASE 7
      IF PlanetA% <> 0 THEN
        Steps$(4) = "{s %7;}{] ?}" + "{haggle -}{]?}"
      END IF
      SELECT CASE ProductA%
      CASE 70, 69, 79
        Adjacent% = 1
      END SELECT
      SELECT CASE ProductB%
      CASE 69
        IF PlanetA% = 0 THEN
          Steps$(5) = SKIP$ + SKIP$ + DEFAULT$ + HAGGLE$
        ELSE
          Steps$(5) = SKIP$ + DEFAULT$ + HAGGLE$
        END IF
      CASE 79
        IF PlanetA% = 0 THEN
          Steps$(5) = SKIP$ + DEFAULT$ + HAGGLE$
        ELSE
          Steps$(5) = DEFAULT$ + HAGGLE$
        END IF
      CASE 70
        Steps$(5) = DEFAULT$ + HAGGLE$
      CASE ELSE
        Steps$(5) = SKIP$ + SKIP$ + NONE$
      END SELECT
    CASE 8, 9
      SELECT CASE ProductA%
      CASE 69, 79, 70
        IF BackWay% = 50 THEN
          Steps$(3) = SKIP$ + DEFAULT$ + "{haggle +}{%0}"
        ELSE
          Steps$(3) = DEFAULT$ + "{haggle +}{%0}"
        END IF
      END SELECT
      SELECT CASE ProductB%
      CASE 69, 70, 79
        Adjacent% = 1
      END SELECT
    END SELECT
    IF BackWay% = 51 THEN
      LandCmd LandText$, 11
      Steps$(5) = Steps$(5) + LandText$
    END IF
  END IF
END SUB

' Set up the cargo transfer at each stop.
SUB CargoCmds (Steps$(), OutWay%, BackWay%, PlanetA%, PlanetB%, ProductA%, _
    ProductB%)
  CONST FirstStepNo = 1
  TravelCmd$ = "{s %12}"
  SELECT CASE OutWay%
  CASE 0
    Steps$(FirstStepNo) = ""
  CASE 49
    IF Opt$(21) = "YES" THEN
      Steps$(1) = TravelCmd$ + "{ve?}{s n}{[Y]}{s e}{%0}"
    ELSE
      Steps$(1) = TravelCmd$ + "{[Y]}{s e}{%0}"
    END IF
    CheckWarp Near%, Opt$(13), Opt$(12)
    IF Near% = 1 THEN
      Steps$(1) = TravelCmd$ + "{%0}"
    END IF
  CASE 50
    Steps$(1) = TravelCmd$ + LEAVE$
  CASE 51
    IF SVAL%(Opt$(12)) > ShortHop% - 1 THEN
      TravelCmd$ = "{s %12;}"
    END IF
    Steps$(1) = "{s c}{lp}{s B}{uit)}" + TravelCmd$ + VOYAGES$
  END SELECT
  IF ProductA% = 67 THEN
    Steps$(3) = "{s s}{et?}{s n}{[L]}{s l}{%25}" + "{s %6}" + LANDS$
    Steps$(10) = "{s s}{et?}{s n}{[L]}{s t}{%25}" + "{s %5}" + LANDON$
  ELSEIF ProductA% = 80 THEN
    Steps$(3) = TAKEALL$ + "{s %4}" + LANDS$
    Steps$(10) = "{s t}{et?}{s n}{[T]}{s t}{%27}" + "{s %4}" + LANDON$
  END IF
  IF PlanetA% <> 0 THEN
    Steps$(4) = "{s t}{et?}{s n}{[T]}{s t}{%27}{s 1}{ds) ?}" + "{s %7;}{[D]}"
    Opt$(7) = LTRIM$(STR$(PlanetA%))
  END IF
  IF ProductB% = 67 THEN
    Steps$(5) = "{s s}{et?}{s n}{[L]}{s t}{%25}" + "{s %5}" + LANDON$
    Steps$(8) = "{s s}{et?}{s n}{[L]}{s l}{%25}" + "{s %6}" + LANDS$
  ELSEIF ProductB% = 80 THEN
    Steps$(5) = "{s t}{et?}{s n}{[T]}{s t}{%27}" + "{s %3}" + LANDON$
    Steps$(8) = TAKEALL$ + "{s %3}" + LANDS$
  END IF
  TravelCmd$ = "{s %13}"
  ' allow for a different drive on the way back
  SELECT CASE BackWay%
  CASE 0
    Steps$(6) = ""
  CASE 49
    IF Opt$(21) = "YES" THEN
      Steps$(6) = TravelCmd$ + "{ve?}{s n}{[Y]}{s e}{%0}"
    ELSE
      Steps$(6) = TravelCmd$ + "{[Y]}{s e}{%0}"
    END IF
    CheckWarp Near%, Opt$(12), Opt$(13)
    IF Near% = 1 THEN
      Steps$(6) = TravelCmd$ + "{%0}"
    END IF
  CASE 50
    Steps$(6) = TravelCmd$ + LEAVE$
  CASE 51
    IF SVAL%(Opt$(13)) > ShortHop% - 1 THEN
      TravelCmd$ = "{s %13;}"
    END IF
    Steps$(6) = "{s c}{lp}{s B}{uit)}" + TravelCmd$ + VOYAGES$
  END SELECT
  LandCmd Steps$(7), 10
  IF PlanetB% <> 0 THEN
    Steps$(9) = "{s t}{et?}{s n}{[T]}{s t}{%27}{s 1}{ds) ?}" + "{s %8;}{[D]}"
    Opt$(8) = LTRIM$(STR$(PlanetB%))
  END IF
END SUB

' Get the planets and products for the run.
SUB Planets (OutWay%, BackWay%, PlanetA%, PlanetB%, ProductA%, ProductB%, Cmd%)
  CONST CargoChoice = 10
  CONST TransferChoice = 13
  CONST TradeChoice = 11
  CONST TopMargin = 5
  SELECT CASE Cmd%
  CASE TradeChoice
    Cmd% = 2
  CASE CargoChoice
    Cmd% = 3
  CASE TransferChoice
    Cmd% = 1
  END SELECT
  IF Cmd% <> 3 THEN
    PCOPY 0, 1
    Box 55, 1, 529, 55, 15, 8, 9, 0
    Box 57, 3, 525, 51, 8, 15, 9, 0
    Max% = TopMargin
    IF Cmd% = 1 THEN
      Px% = FPRINT%(0, _
          "Planet A is the first planet to visit. It can be in this sector", _
          68, Max%, 15, 9, 8)
      Px% = FPRINT%(0, _
          "or a differnet sector. Planet B is always in the current sector", _
          68, Max% + 12, 15, 9, 8)
      Title$ = "Planet A"
    ELSE
      Px% = FPRINT%(0, _
          "The port will be visited first.   It can be in this sector or a", _
          68, Max%, 15, 9, 8)
      Px% = FPRINT%(0, _
          "different sector.   The Planet is always in the current sector.", _
          68, Max% + 12, 15, 9, 8)
      Title$ = "The Port"
    END IF
    Px% = FPRINT%(0, _
        "Configure your macro now with the above in mind. Make sure your", _
        68, Max% + 24, 15, 9, 8)
    Px% = FPRINT%(0, "ship is ready to visit " + Title$ + _
        ".    ENTER now will abort macro.", 68, Max% + 36, 15, 9, 8)
    Choices "Using &Same sector or &Different sectors?", 14, 9, 0, 2
    DO
      OutWay% = GetKey%(1, 0)
    LOOP UNTIL OutWay% = 83 OR OutWay% = 68 OR OutWay% = 13 OR OutWay% = 27
    PCOPY 1, 0
    LINE (4, 336)-(634, 344), 9, BF
  ELSE
    OutWay% = 0
  END IF
  IF OutWay% = 13 OR OutWay% = 27 THEN EXIT SUB
  IF OutWay% = 68 THEN
    AskSector ASKHOP$
    IF Opt$(12) = "" OR SVAL%(Opt$(12)) = 0 THEN
      Cmd% = 0
      EXIT SUB
    END IF
  ELSE
    Opt$(13) = LTRIM$(Opt$(18))
    IF SVAL%(Opt$(13)) < ShortHop% THEN
      Opt$(13) = Opt$(13) + CHR$(13)
    END IF
    OutWay% = 0
    BackWay% = 0
  END IF
  IF Cmd% = 3 THEN
    OutWay% = 68
  END IF
  IF OutWay% = 68 THEN
    PCOPY 0, 1
    Travel Cmd%, 1
    OutWay% = GetKey%(0, 0)
    IF OutWay% = 13 OR OutWay% = 27 THEN
      Cmd% = 0
      PCOPY 1, 0
      EXIT SUB
    END IF
    Travel Cmd%, 2
    BackWay% = GetKey%(0, 0)
    PCOPY 1, 0
    IF Cmd% = 3 THEN
      IF OutWay% < 49 OR OutWay% > 53 THEN
        OutWay% = 0
      END IF
      IF BackWay% < 49 OR BackWay% > 50 THEN
        OutWay% = 0
      END IF
    ELSE
      IF OutWay% < 49 OR OutWay% > 51 THEN
        OutWay% = 0
      END IF
      IF BackWay% < 49 OR BackWay% > 51 THEN
        OutWay% = 0
      END IF
    END IF
    IF OutWay% <> 0 THEN GOTO GetPlanet
    Message FAIL$, 1
    Cmd% = 0
  ELSE
GetPlanet:
    Done% = 0
    ' check both legs for a transwarp trip
    IF OutWay% = 50 OR BackWay% = 50 THEN
      Done% = 1
    END IF
    IF OutWay% = 52 OR OutWay% = 53 THEN
      Done% = 1
    END IF
    IF Cmd% = 3 THEN
      IF OutWay% = 52 AND BackWay% <> 50 THEN
        Done% = 0
      END IF
    END IF
    IF Done% = 1 THEN
      IF Opt$(21) <> "YES" THEN
        Message _
  "TWTERM detects no Transwarp available. Go to F2 and set to YES.", 1
        Cmd% = 0
        EXIT SUB
      END IF
      DO
        Col% = POS(0)
        Row% = CSRLIN
        IF Cmd% <> 3 THEN
          Ask _
    "Holds of Twarp Ore to replenish from OTHER sector?  ENTER = None", _
      Holds$, 3, 14, 0, 9, 0
          PlanetA% = SVAL%(Holds$)
        END IF
        Ask _
    "Holds of Twarp Ore to replenish from THIS sector?  ENTER = None", _
      Holds$, 3, 14, 0, 9, 0
        PlanetB% = SVAL%(Holds$)
        LOCATE Row%, Col%
        IF PlanetA% + PlanetB% <> 0 THEN EXIT DO
        Message "You must select a place for Ore if you intend to use Twarp", 1
      LOOP
    END IF
    IF Cmd% <> 3 THEN
      IF Cmd% = 1 THEN
        Choices "Leave on Planet A:  &Colonists   &Product  &Nothing", 14, 9, _
            0, 3
        ProductA% = GetKey%(0, 1)
        Choices _
 "Take from Planet A (besides Twarp Ore):  &Colonists   &Product   &Nothing", _
      14, 9, 0, 3
        ProductB% = GetKey%(0, 1)
      ELSE
        Choices _
            "Sell to the Port:   &Fuel Ore   &Organics   &Equipment   &E&N&T&E&R = Nothing", 14, 9, 0, 8
        ProductA% = GetKey%(0, 1)
        Choices _
            "Buy (other than Twarp Ore):  &Fuel Ore   &Organics   &Equipment   &E&N&T&E&R = Nothing", 14, 9, 0, 8
        ProductB% = GetKey%(0, 1)
      END IF
      SELECT CASE ProductA%
      CASE 67, 69, 70, 79, 80
      CASE ELSE
        ProductA% = 0
      END SELECT
      SELECT CASE ProductB%
      CASE 67, 69, 70, 79, 80
      CASE ELSE
        ProductB% = 0
      END SELECT
    ELSE
      ProductB% = 67
    END IF
  END IF
END SUB

' Count back to the previous opening brace.
SUB LastCmd (Cmd$, Size%)
  Last% = LEN(Cmd$) - 1
  Size% = 0
  FOR I% = Last% TO 1 STEP -1
    IF MID$(Cmd$, I%, 1) = "{" THEN
      IF Size% = 0 THEN
        Size% = 1
      ELSE
        Size% = Last% - I% + 2
      END IF
    END IF
    IF Size% > 1 THEN EXIT SUB
  NEXT I%
END SUB
