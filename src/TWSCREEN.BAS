' Trade Wars menus, legends and help screens.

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
DECLARE SUB Picture (Op$, Pic$, X%, Y%, Buf%())
DECLARE FUNCTION GetKey% (Poll%, Clr%)
DECLARE SUB Panel (X%, Y%, W%, H%, Lite%, Dark%, Fill%)
DECLARE FUNCTION Exists% (Mask$)
DECLARE SUB Box (X%, Y%, W%, H%, Hi%, Lo%, Fill%, Rim%)
DECLARE SUB SmallText (X%, Y%, Text$, Ink%)
DECLARE SUB DrawText (X%, Y%, Text$, Ink%)
DECLARE FUNCTION FPRINT% (Op%, Text$, X%, Y%, Fg%, Bg%, Dx%)
DIM SHARED Reg AS RegTypeX, Reply AS RegTypeX
DATA Change Game Files, Merge Database,Reload Database, Scan .LOG File,""
DATA Display Nearest Ports,Locate Port Changes,Locate Paired Ports
DATA Locate Ports To Rob,Locate Upgraded Ports,Delete Busted Ports
DATA Locate Dead Ends,Locate One-Way Warps
DATA Nearest Unexplored Sectors,Display Path Between Sectors
DATA "",Locate Trader Locations,Delete Old Trader Findings,""
DATA Add Reminder To .NOT File

' Stop before using a sector file of the wrong size.
SUB BadSize (Game$)
  SCREEN 0
  WIDTH 80, 25
  PRINT "Program aborted! You have specified an incorrect number"
  PRINT "of sectors for this universe. Erase .SCT, .PRT, .DAT"
  PRINT "files if TWTERM won't restart."
  KILL Game$ + ".cfg"
  END
END SUB

' Display the credits screen.
SUB CREDITS
  COLOR 11, 0
  PRINT CHR$(201) + STRING$(78, CHR$(196)) + CHR$(187)
  LOCATE 23, 1
  PRINT CHR$(200) + STRING$(78, CHR$(196)) + CHR$(188);
  LOCATE 2, 28
  COLOR 4
  PRINT "-";
  COLOR 12
  PRINT "=";
  COLOR 6
  PRINT "≡";
  COLOR 14
  PRINT "[ ";
  COLOR 15
  PRINT "TWTERM CREDITS";
  COLOR 14
  PRINT " ]";
  COLOR 6
  PRINT "≡";
  COLOR 12
  PRINT "=";
  COLOR 4
  PRINT "-"
  COLOR 14, 0
  LOCATE 4, 8
  PRINT "Program Language Used:"
  LOCATE 5, 18
  PRINT "Programmers:"
  LOCATE 8, 4
  PRINT "Sounds Effects & Graphics:"
  LOCATE 9, 17
  PRINT "Beta Testers:"
  LOCATE 12, 30
  PRINT "Distribution/Support"
  COLOR 11, 0
  LOCATE 14, 48
  PRINT "Finger Terms@bbs.annex.com"
  LOCATE 19, 5
  PRINT "E-Mail Addresses:"
  COLOR 15, 0
  LOCATE 4, 32
  PRINT "Assembler and QuickBasic 4.5"
  LOCATE 5, 32
  PRINT "Will Boyett"
  LOCATE 6, 32
  PRINT "Jeff Sumberg (Communications)"
  LOCATE 7, 32
  PRINT "Cornel Huth  (Sounds)"
  LOCATE 8, 32
  PRINT "Will Boyett   Mariebelle Boyett"
  LOCATE 9, 32
  PRINT "Uwe Mossner   Tin Man (Spencer Voice)"
  LOCATE 14, 5
  PRINT "For Info on Latest Versions via Internet:"
  LOCATE 16, 7
  PRINT "Download Latest:   818-779-5600    Log on as: SUPPORT"
  LOCATE 17, 7
  PRINT "Download Latest:   213-227-7127    Log on as: *WILLY BOY SOFTWARE"
  LOCATE 20, 10
  PRINT "Internet:   wboyett@bbs.annex.com    Majornet:  will boyett@ANX"
  LOCATE 21, 9
  PRINT "TW Forums:   Majornet, RIME, and Metrolink"
  LOCATE 22, 13
  PRINT "Voice:   310-924-4184"
END SUB

' Show what each class of port buys and sells.
SUB PortKey
  Px% = FPRINT%(0, "Fuel Ore   Organics   Equipment", 206, 28, 4, 7, 7)
  Px% = FPRINT%(0, STRING$(40, CHR$(205)), 170, 38, 8, 7, 7)
  X% = 120
  Y% = 50
  FOR Id% = 1 TO 9
    Px% = FPRINT%(0, "Class" + STR$(Id%), X%, Y%, 8, 7, 7)
    Y% = Y% + 13
  NEXT Id%
  Px% = FPRINT%(0, "Buy        Buy        Sell", 220, 50, 0, 7, 7)
  Px% = FPRINT%(0, "Buy        Sell       Buy", 220, 63, 0, 7, 7)
  Px% = FPRINT%(0, "Sell       Buy        Buy", 220, 76, 0, 7, 7)
  Px% = FPRINT%(0, "Sell       Sell       Buy", 220, 89, 0, 7, 7)
  Px% = FPRINT%(0, "Sell       Buy        Sell", 220, 102, 0, 7, 7)
  Px% = FPRINT%(0, "Buy        Sell       Sell", 220, 115, 0, 7, 7)
  Px% = FPRINT%(0, "Sell       Sell       Sell", 220, 128, 0, 7, 7)
  Px% = FPRINT%(0, "Buy        Buy        Buy", 220, 141, 0, 7, 7)
  Px% = FPRINT%(0, "Buy        Buy        Buy", 220, 154, 0, 7, 7)
  LINE (4, 336)-(634, 344), 9, BF
  Px% = FPRINT%(0, "PRESS ANY KEY TO RETURN TO MENU", 162, 337, 15, 9, 10)
  K% = GetKey%(0, 1)
END SUB

' Explain the ether probe settings.
SUB ProbeHelp
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  Panel 0, 0, 640, 77, 15, 8, 7
  Box 7, 6, 627, 66, 8, 15, 7, 0
  Px% = FPRINT%(0, _
      "Here you can find the best routes for sending Ether Probes. Simply enter the", 15, 15, 0, 7, 8)
  Px% = FPRINT%(0, _
 "sector where they will be launched from, then enter the sector number you", _
      15, 25, 0, 7, 8)
  Px% = FPRINT%(0, _
   "want to start a search at. TWTERM will start plotting routes to all the", _
      15, 35, 0, 7, 8)
  Px% = FPRINT%(0, _
"unexplored sectors in your database. If you see a route you like, hit Y to", _
      15, 45, 0, 7, 8)
  Px% = FPRINT%(0, _
      "save that location for later launching, any other key for NO, and Q to quit.", 15, 55, 0, 7, 8)
  SCREEN 9, , 0, 0
END SUB

' Draw the data menu from the list of choices.
SUB DataPanel (Online%)
  Panel 0, 201, 640, 128, 15, 8, 7
  Box 7, 207, 627, 116, 8, 15, 3, 0
  Box 35, 210, 200, 43, 8, 15, 7, 0
  Box 35, 256, 230, 64, 8, 15, 7, 0
  Box 303, 222, 280, 46, 8, 15, 7, 0
  Box 303, 271, 262, 27, 8, 15, 7, 0
  Box 303, 301, 254, 17, 8, 15, 7, 0
  RESTORE
  X% = 82
  Y% = 203
  FOR I% = 1 TO 20
    IF Online% = 0 THEN
      Ink% = 8
    ELSE
      Ink% = 4
    END IF
    IF I% <= 4 OR I% = 11 OR I% = 20 THEN
      Ink% = 4
    END IF
    HotKey$ = "(" + MID$("CMTS NGPRZDEWUH FO A", I%, 1) + ") "
    SELECT CASE I%
    CASE 5, 16, 19
    CASE ELSE
      Px% = FPRINT%(0, HotKey$, X% - 32, 10 * I% + Y%, Ink%, 7, 8)
    END SELECT
    IF Online% = 0 THEN
      Ink% = 8
    ELSE
      Ink% = 0
    END IF
    IF I% <= 4 OR I% = 11 OR I% = 20 THEN
      Ink% = 0
    END IF
    READ Choice$
    Px% = FPRINT%(0, Choice$, X%, 10 * I% + Y%, Ink%, 7, 8)
    SELECT CASE I%
    CASE 11
      X% = 350
      Y% = 106
    CASE 4
      Y% = 200
    END SELECT
  NEXT I%
  Box 520, 212, 97, 13, 15, 8, 7, 0
  SmallText 529, 222, "DATA MENU", 0
  SmallText 528, 221, "DATA MENU", 14
END SUB

' Mark the warp levels already on disk.
SUB LevelPanel (Game$, Have%(), Pic%())
  PCOPY 0, 1
  SCREEN 9, , 0, 1
  IF Exists%(Game$ + ".WRP") THEN
    Have%(7) = 1
  END IF
  IF Exists%(Game$ + ".EP") THEN
    Have%(8) = 1
  END IF
  IF Exists%(Game$ + ".LV1") THEN
    Have%(1) = 1
  END IF
  IF Exists%(Game$ + ".LV2") THEN
    Have%(2) = 1
  END IF
  IF Exists%(Game$ + ".LV3") THEN
    Have%(3) = 1
  END IF
  IF Exists%(Game$ + ".LV4") THEN
    Have%(4) = 1
  END IF
  IF Exists%(Game$ + ".LV5") THEN
    Have%(5) = 1
  END IF
  IF Exists%(Game$ + ".LV6") THEN
    Have%(6) = 1
  END IF
  Picture "L", "twscrn2", 0, 0, Pic%()
  X% = 50
  Y% = 67
  Tag$ = "LEVEL"
  FOR Ix% = 1 TO 6
    IF 1 = Have%(Ix%) THEN
      Box X% - 4, Y% - 3, 78, 21, 8, 15, 4, 0
      Box X%, Y%, 70, 15, 15, 8, 7, 1
      DrawText X% + 10, Y% + 11, Tag$, 4
      DrawText X% + 9, Y% + 10, Tag$, 14
      DrawText X% + 50, Y% + 11, STR$(Ix%), 4
      DrawText X% + 49, Y% + 10, STR$(Ix%), 14
    END IF
    Y% = Y% + 30
    IF Ix% = 3 THEN
      X% = 160
      Y% = 67
    END IF
  NEXT Ix%
  SCREEN 9, , 0, 0
END SUB

' Display the librarian's file menu.
SUB Library
  LINE (9, 8)-(631, 193), 7, BF
  LINE (4, 336)-(634, 344), 9, BF
  Box 30, 20, 153, 18, 8, 15, 7, 0
  Px% = FPRINT%(0, "Here is where you can look through the files", 238, 22, _
      8, 7, 8)
  Px% = FPRINT%(0, "and info you have collected on the game.", 256, 32, 8, 7, _
      8)
  Px% = FPRINT%(0, "The Librarian on duty is waiting to serve you...", 120, _
      337, 14, 9, 8)
  X% = 48
  Y% = 70
  Px% = FPRINT%(0, "Help With TWTERM", X%, Y%, 0, 7, 7)
  Px% = FPRINT%(0, "Help With Icons", X%, Y% + 13, 0, 7, 7)
  Px% = FPRINT%(0, "Scrollback Buffer", X%, Y% + 39, 0, 7, 7)
  Px% = FPRINT%(0, "Planet Catalog", X%, Y% + 52, 0, 7, 7)
  Px% = FPRINT%(0, "Ship Catalog", X%, Y% + 65, 0, 7, 7)
  Px% = FPRINT%(0, "Port Class Types", X%, Y% + 78, 0, 7, 7)
  Px% = FPRINT%(0, "View Other Files", X%, Y% + 91, 0, 7, 7)
  X% = 227
  N% = 0
  Px% = FPRINT%(0, "Assets by Sector(.AST)", X%, Y%, 0, 7, 7)
  Px% = FPRINT%(0, "One-Way Warps   (.ONE)", X%, Y% + 13, N%, 7, 7)
  Px% = FPRINT%(0, "Dead-Ends List  (.END)", X%, Y% + 26, N%, 7, 7)
  Px% = FPRINT%(0, "Best Ports List (.BST)", X%, Y% + 39, N%, 7, 7)
  Px% = FPRINT%(0, "Port Changes    (.CHG)", X%, Y% + 52, N%, 7, 7)
  Px% = FPRINT%(0, "Upgraded Ports  (.UPG)", X%, Y% + 65, 0, 7, 7)
  Px% = FPRINT%(0, "Best Probe Paths (.EP)", X%, Y% + 78, 0, 7, 7)
  Px% = FPRINT%(0, "Trader Locations(.TRD)", X%, Y% + 91, N%, 7, 7)
  X% = 450
  Px% = FPRINT%(0, "Game Stats      (.DAT)", X%, Y%, 0, 7, 7)
  Px% = FPRINT%(0, "Notes           (.NOT)", X%, Y% + 13, 0, 7, 7)
  Px% = FPRINT%(0, "Your Ships Inventory", X%, Y% + 26, 0, 7, 7)
  Px% = FPRINT%(0, "Your Planet Stats", X%, Y% + 39, 0, 7, 7)
  Px% = FPRINT%(0, "Your Fleet Location", X%, Y% + 52, 0, 7, 7)
  Px% = FPRINT%(0, "Your Deployed Fighters", X%, Y% + 65, 0, 7, 7)
  Px% = FPRINT%(0, "Your Deployed Mines", X%, Y% + 78, 0, 7, 7)
  Px% = FPRINT%(0, "Your Busted Ports", X%, Y% + 91, 0, 7, 7)
  X% = 28
  Y% = 70
  Keys$ = "UH SWVCZAODBRJETGNIPLFMX"
  FOR I% = 1 TO 24
    IF I% = 3 THEN
      N% = 7
    ELSE
      N% = 4
    END IF
    Tag$ = MID$(Keys$, I%, 1) + ">"
    Px% = FPRINT%(0, Tag$, X%, Y%, N%, 7, 7)
    IF I% = 8 THEN
      X% = 208
      Y% = 57
    ELSEIF I% = 16 THEN
      X% = 430
      Y% = 57
    END IF
    Y% = Y% + 13
  NEXT I%
  SmallText 50, 33, "SHIP'S LIBRARY", 0
  SmallText 49, 32, "SHIP'S LIBRARY", 14
END SUB

' Put the symbol key beside the sector map.
SUB MapKey
  Panel 0, 0, 640, 397, 15, 8, 7
  Panel 6, 6, 270, 386, 8, 15, 0
  Panel 364, 6, 270, 386, 8, 15, 0
  Box 281, 24, 78, 22, 8, 15, 7, 0
  Box 281, 48, 78, 22, 8, 15, 7, 0
  Box 280, 79, 80, 54, 8, 15, 3, 0
  Panel 283, 104, 74, 26, 8, 15, 9
  Box 282, 145, 76, 200, 8, 15, 0, 0
  LINE (0, 398)-(639, 440), 3, BF
  Panel 0, 439, 640, 8, 15, 8, 7
  SmallText 308, 368, "MAP", 0
  SmallText 294, 380, "SCREEN", 0
  SmallText 307, 367, "MAP", 14
  SmallText 293, 379, "SCREEN", 14
  X% = 292
  Y% = 38
  DrawText X% - 6, Y% - 20, "OTHER KEYS", 0
  SmallText X%, Y%, "P", 8
  SmallText X% + 2, Y%, "P", 15
  SmallText X% + 1, Y%, "P", 4
  DrawText X% + 26, Y% - 4, "PORT", 8
  DrawText X% + 25, Y% + 4, "INFO", 8
  X% = 292
  Y% = 62
  SmallText X%, Y%, "L", 8
  SmallText X% + 2, Y%, "L", 15
  SmallText X% + 1, Y%, "L", 4
  DrawText X% + 22, Y% - 4, "LEAVE", 8
  DrawText X% + 29, Y% + 4, "MAP", 8
  X% = 292
  Y% = 90
  SmallText X% + 1, Y%, "SECTOR", 4
  SmallText X%, Y% + 10, "TO MAP", 4
  DrawText 287, 327, "BOX FILLED", 14
  DrawText 287, 337, "A DEAD END", 14
END SUB

' Display the order form a page at a time.
SUB OrderForm (Rows%)
  Rows% = 40
  COLOR 14, 1
  CLS
  Form$ = "!ORDER.FRM"
  IF Exists%(Form$) THEN
    CLOSE
    OPEN "I", #1, Form$
    FOR PgZ% = 1 TO 2
      DO
        COLOR 14, 1
        LINE INPUT #1, Text$
        IF EOF(1) THEN EXIT DO
        PRINT Text$
      LOOP WHILE LEFT$(Text$, 4) <> "  ╚─"
      K% = GetKey%(0, 0)
    NEXT PgZ%
    CLOSE
  ELSE
    PRINT "hmmm.. seems you are missing !ORDER.FRM and you still haven't"
    PRINT "registered TWTERM. So now what are you going to do without the"
    PRINT "Order Form in that file?   Keep using TWTERM unregistered?"
    PRINT
    PRINT "For that, TWTERM is now infecting your disk with a deadly virus"
    PRINT "which can only be removed by reinstalling the TWTERM files."
    PRINT
    PRINT _
  "(Just kidding. Have fun but remember, for REAL power, please register.)"
    K% = GetKey%(0, 0)
  END IF
END SUB

' Lay out the ship control window.
SUB ShipPanel
  Panel 70, 0, 500, 201, 15, 8, 7
  Box 77, 6, 487, 189, 8, 15, 7, 0
  Box 300, 12, 257, 14, 8, 15, 7, 0
  Px% = FPRINT%(0, "Ship Password:", 310, 16, 6, 7, 8)
  Px% = FPRINT%(0, "P", 350, 16, 0, 7, 8)
  Box 84, 176, 130, 14, 8, 15, 7, 0
  Px% = FPRINT%(0, "Transwarp:", 94, 180, 6, 7, 8)
  Px% = FPRINT%(0, "T", 94, 180, 0, 7, 8)
  Box 220, 176, 150, 14, 8, 15, 7, 0
  Px% = FPRINT%(0, "Planet Scanner:", 230, 180, 6, 7, 7)
  Px% = FPRINT%(0, "S", 278, 180, 0, 7, 7)
  Box 419, 176, 115, 14, 15, 8, 7, 0
  Px% = FPRINT%(0, "Nearby Ships", 431, 180, 6, 7, 8)
  Px% = FPRINT%(0, "N", 430, 180, 0, 7, 8)
  Px% = FPRINT%(0, "#  SECT      SHIP CLASS        FIGHTERS  SHIELDS  DIST", _
      114, 33, 6, 7, 8)
  Box 84, 43, 473, 128, 8, 15, 7, 0
  Box 84, 10, 193, 18, 8, 15, 7, 0
  SmallText 98, 23, "SHIP CONTROL CENTER", 0
  SmallText 97, 22, "SHIP CONTROL CENTER", 14
END SUB
