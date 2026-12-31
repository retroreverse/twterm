' Sound Blaster, speaker tunes and screen effects.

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
DECLARE SUB EndDAC ()
DECLARE SUB Shake (VisualEffectsOn%, TerminalRows%, FlashColor%, _
    SavedScreenImage%())
DECLARE SUB Burst (VisualEffectsOn%, SavedScreenImage%())
DECLARE SUB Flash (TerminalRows%, VisualEffectsOn%)
DECLARE SUB InitSB ()
DECLARE SUB Beam (VisualEffectsOn%, SavedPicture%(), BeamColor%)
DECLARE SUB PlaySnd (SoundFileName$)
DECLARE SUB FreeSnd ()
DECLARE SUB Effect (SoundEffectCode%)
CONST BuzzTime = .1
DECLARE SUB Delay (Ticks%)
DECLARE FUNCTION Exists% (Mask$)
DECLARE FUNCTION RUCKUS% (SEG Pack AS ANY)
COMMON SHARED Res1%, Res2%, Res3%, Res4%, Res5%, Res6%, Res7%, Res8%, Res9%
COMMON SHARED Res10%, Res11%, Res12%, Res13%, Res14%, Res15%, Res16%, Res17%
COMMON SHARED Res18%, Res19%, Res20%, Res21%, Res22%, Res23%, Res24%, Res25%
COMMON SHARED Res26%, Res27%, Res28%, Res29%, Res30%, Slot31%, Slot32%, Slot33%
COMMON SHARED Slot34%, Slot35%, Slot36%, Slot37%, Slot38%, Slot39%, Slot40%
COMMON SHARED Slot41%, Slot42%, Slot43%, Slot44%, Slot45%, Slot46%, Slot47%
COMMON SHARED Slot48%, Slot49%, SoundOn%, Board%, Xms%
DIM SHARED Work50%, Work51%, Work52%, Work53%, Work54%, Work55%, Work56%
DIM SHARED Work57%, Work58%, Work59%, Work60%, Work61%, Work62%, Work63%
DIM SHARED Work64%, Work65%, Work66%, Work67%, Work68%, Work69%, Work70%
DIM SHARED Work71%, Work72%, Work73%, Work74%, Work75%, Work76%, Work77%
DIM SHARED Work78%, Work79%, Work80%, Work81%, Work82%, Work83%, Work84%
DIM SHARED InitFn%, Work85%, Card%, BasePort%, Irq%, Dma%, Gain%, InfoOfs%
DIM SHARED InfoSeg%, Work86%, Work87%, Work88%, Work89%, LoadFn%, Work90%
DIM SHARED FileOfs%, FileSeg%, StartLo%, StartHi%, SizeLo%, SizeHi%, LoadXms%
DIM SHARED SampleId%, BufOfs%, BufSeg%, RateFn%, Work91%, Work92%, Rate%
DIM SHARED Work93%, PlayFn%, Work94%, PlayMode%, Handle%, DataOfs%, DataSeg%
DIM SHARED Work95%, FreeFn%, Work96%, FreeId%, InXms%, DacFn%, Work97%

' Shut down the sound driver.
SUB EndDAC
  DacFn% = 2
  Rc% = RUCKUS%(DacFn%)
END SUB

' Rock the lower panel between the two display pages.
SUB Shake (Effects%, Rows%, Ink%, Pic%())
  IF Effects% = 0 OR Effects% = 2 THEN EXIT SUB
  REDIM Pic%(32767)
  PCOPY 0, 1
  IF Rows% = 24 THEN
    Y% = 201
  ELSE
    Y% = 331
  END IF
  GET (2, Y%)-(637, 349), Pic%
  SCREEN 9, , 1, 0
  PUT (4, Y%), Pic%, PSET
  SCREEN 9, , 0, 1
  PUT (0, Y%), Pic%, PSET
  SCREEN 9, , 1, 1
  PAINT (100, 100), Ink%, 15
  FOR N% = 1 TO 20
    SCREEN 9, , 1, 1
    FOR DelayCount% = 1 TO 5000
    NEXT DelayCount%
    SCREEN 9, , 0, 0
    FOR DelayCount% = 1 TO 6050
    NEXT DelayCount%
  NEXT N%
  SCREEN 9, , 0, 0
  PUT (2, Y%), Pic%, PSET
  IF Rows% = 24 THEN
    LINE (0, 202)-(0, 348), 15
  ELSE
    LINE (0, 332)-(0, 348), 15
  END IF
  REDIM Pic%(1)
END SUB

' Draw the flash over the ship and put the picture back.
SUB Burst (Effects%, Pic%())
  IF Effects% = 0 OR Effects% = 2 THEN EXIT SUB
  REDIM Pic%(1 TO 32767)
  GET (400, 0)-(600, 150), Pic%
  Y% = 106
  X% = 500
  Ink% = 4
  GOSUB Rings
  Ink% = 12
  GOSUB Rings
  PUT (400, 0), Pic%, PSET
  REDIM Pic%(1)
  EXIT SUB
Rings:
  MaxRad% = 50
  FOR Radius% = 1 TO MaxRad%
    CIRCLE (X%, Y%), Radius%, Ink%
  NEXT Radius%
  FOR Radius% = 1 TO MaxRad%
    CIRCLE (X%, Y%), Radius%, 0
  NEXT Radius%
  RETURN
END SUB

' Switch briefly to a white background.
SUB Flash (Rows%, Effects%)
  IF Effects% = 0 OR Effects% = 2 THEN EXIT SUB
  PCOPY 0, 1
  SCREEN 9, , 1, 0
  PAINT (320, 100), 15, 7
  SCREEN 9, , 0, 1
  Delay 3
  SCREEN 9, , 0, 0
END SUB

' Get the board settings from the BLASTER string.
SUB InitSB
  EnvNo% = 1
  DO WHILE UCASE$(LEFT$(ENVIRON$(EnvNo%), 8)) <> "BLASTER="
    EnvNo% = EnvNo% + 1
    IF ENVIRON$(EnvNo%) = "" THEN EXIT DO
  LOOP
  Blaster$ = UCASE$(ENVIRON$(EnvNo%))
  IF Blaster$ = "" THEN
    Board% = 0
  ELSE
    BlasterPort% = VAL("&H" + MID$(Blaster$, INSTR(8, Blaster$, "A") + 1, 3))
    SoundIRQ% = VAL(MID$(Blaster$, INSTR(8, Blaster$, "I") + 1, 2))
    SoundDMA% = VAL(MID$(Blaster$, INSTR(8, Blaster$, "D") + 1, 1))
    BoardType% = VAL(MID$(Blaster$, INSTR(8, Blaster$, "T") + 1, 1))
    IF BoardType% = 4 THEN
      Board% = 5
    ELSE
      Board% = 4
    END IF
    IF SoundIRQ% = 10 THEN
      Board% = 5
    END IF
  END IF
  IF Board% <> 0 THEN
    InitFn% = 1
    Card% = Board%
    BasePort% = BlasterPort%
    Irq% = SoundIRQ%
    Dma% = SoundDMA%
    Gain% = 64
    InitStatus% = RUCKUS%(InitFn%)
    IF InitStatus% = 0 THEN
      DacFn% = 3
      SpeakerStatus% = RUCKUS%(DacFn%)
      IF SpeakerStatus% THEN
        Board% = 0
      END IF
    END IF
  END IF
END SUB

' Save the top of the screen while the beam is on.
SUB Beam (Effects%, Picture%(), BeamColor%)
  CONST MaxScan = 95
  CONST MaxX = 639
  CONST LastRow = 150
  CONST SpanX = 240
  IF Effects% = 0 OR Effects% = 2 THEN EXIT SUB
  REDIM Picture%(1 TO 32767)
  GET (0, 0)-(MaxX, LastRow), Picture%
  BeamWidth% = SpanX
  BeamLeft% = 200
  FOR BeamRow% = 0 TO MaxScan
    LINE (BeamLeft%, BeamRow%)-(BeamLeft% + BeamWidth%, BeamRow%), BeamColor%
    BeamLeft% = BeamLeft% + 1
    BeamWidth% = BeamWidth% - 2
  NEXT BeamRow%
  PUT (0, 0), Picture%, PSET
  REDIM Picture%(1)
  Delay 1
END SUB

' Load a sound into DOS memory or XMS and start it.
SUB PlaySnd (SoundFile$)
  CONST SbCard = 4
  CONST PlaySound = 5
  IF SoundOn% = 0 OR Board% = 0 THEN EXIT SUB
  SoundFile$ = "twtfiles\" + SoundFile$ + ".snd"
  IF NOT Exists%(SoundFile$) THEN EXIT SUB
  FreeSnd
  IF Xms% = 1 THEN
    MemoryRequested& = 17000&
  ELSE
    SoundFileNo% = FREEFILE
    OPEN "I", #SoundFileNo%, SoundFile$
    MemoryRequested& = LOF(SoundFileNo%) + 100&
    CLOSE #SoundFileNo%
  END IF
  MemoryReturned& = SETMEM(-MemoryRequested&)
  IF FRE("") < 2000 THEN
    MemoryReturned& = SETMEM(MemoryRequested&)
  ELSE
    SoundFile$ = SoundFile$ + CHR$(0)
    LoadFn% = SbCard
    FileOfs% = SADD(SoundFile$)
    FileSeg% = VARSEG(SoundFile$)
    StartLo% = 0
    StartHi% = 0
    SizeLo% = 0
    SizeHi% = 0
    LoadXms% = Xms%
    SoundError% = RUCKUS%(LoadFn%)
    IF SoundError% <> 0 THEN
      FreeSnd
    ELSE
      DEF SEG = InfoSeg%
      InfoOffset% = InfoOfs%
      SampleRate& = PEEK(InfoOffset% + 25) * 256 + PEEK(InfoOffset% + 24)
      IF SampleRate& < 0 THEN
        SampleRate& = SampleRate& + 65536
      END IF
      DEF SEG
      PlayFn% = PlaySound
      IF Board% >= SbCard THEN
        PlayMode% = 2
      ELSE
        RateFn% = 22
        IF SampleRate& < 11025 THEN
          Rate% = SampleRate&
        ELSE
          Rate% = 8000
        END IF
        SoundError% = RUCKUS%(RateFn%)
        IF SoundError% THEN
          Board% = 0
          FreeSnd
          EXIT SUB
        END IF
        PlayMode% = 1
      END IF
      IF LoadXms% = 0 THEN
        Handle% = 0
        DataOfs% = BufOfs%
        DataSeg% = BufSeg%
      ELSE
        Handle% = SampleId%
        DataOfs% = 0
        DataSeg% = 0
        IF PlayMode% < 2 THEN
          PRINT "error loading into XMS."
          EXIT SUB
        END IF
      END IF
      SoundError% = RUCKUS%(PlayFn%)
      IF Xms% = 1 THEN
        MemoryReturned& = SETMEM(70000)
      END IF
    END IF
  END IF
END SUB

' Stop playback before returning the sample space.
SUB FreeSnd
  DacFn% = 8
  StopResult% = RUCKUS%(DacFn%)
  FreeFn% = 10
  IF LoadXms% = 0 THEN
    FreeId% = BufSeg%
    InXms% = 0
  ELSE
    FreeId% = SampleId%
    InXms% = 1
  END IF
  StopResult% = RUCKUS%(FreeFn%)
  IF Xms% <> 1 THEN
    MemoryLeft& = SETMEM(70000)
  END IF
END SUB

' Use the speaker when there's no sound board.
SUB Effect (SoundEffectNumber%)
  IF Board% = 0 THEN
    IF SoundOn% = 0 THEN EXIT SUB
    SELECT CASE SoundEffectNumber%
    CASE 3
      PLAY "MB T255 MS O3" + "L64"
      FOR ToneFrequency% = 1 TO 4
        PLAY "cdefgaggaagagfedc P40"
      NEXT ToneFrequency%
      PLAY "O2 ggfedc"
    CASE 4
      PLAY "MB T255 MS O3" + "L32"
      PLAY "cdefgagg L64 aagagfedc ML O2 L24 edccc"
    CASE 6
      PLAY "MB MS O4 L30 AGB"
    CASE 1, 8
      EchoFrequency% = 30
      FOR ToneFrequency% = 700 TO 40 STEP -10
        SOUND ToneFrequency%, BuzzTime
        EchoFrequency% = EchoFrequency% + 10
        SOUND EchoFrequency%, BuzzTime
      NEXT ToneFrequency%
      CONST EffectRepeatCycles = 4
    CASE 10 / 2
      PLAY "MB T255 MS O1 L64"
      EchoFrequency% = 14
      FOR N% = 1 TO EffectRepeatCycles
        FOR ToneFrequency% = 0 TO 20
          Pitch% = INT(RND * EchoFrequency% + 1)
          PLAY "N" + STR$(Pitch%)
        NEXT ToneFrequency%
        EchoFrequency% = EchoFrequency% * 1.2
      NEXT N%
      PLAY "ML dd O0 cc"
    CASE 7
      FOR ToneFrequency% = 1000 TO 1200 STEP 100
        SOUND ToneFrequency%, .15
      NEXT ToneFrequency%
    CASE 2
      PLAY "MB T255 MS O1 L64"
      EchoFrequency% = 14
      FOR N% = 1 TO 4
        FOR ToneFrequency% = 0 TO 20
          Pitch% = INT(RND * EchoFrequency% + 1)
          PLAY "N" + STR$(Pitch%)
        NEXT ToneFrequency%
        EchoFrequency% = EchoFrequency% * 1.3
      NEXT N%
      PLAY "MB O6 L22 ML CDEFGA"
    CASE 9
      PLAY "MB T75 ML O6 L64 abdcgaedbfgface"
    END SELECT
  ELSE
    SELECT CASE SoundEffectNumber%
    CASE 1
      IF SoundOn% <> 0 THEN
        EchoFrequency% = 30
        FOR ToneFrequency% = 700 TO 40 STEP -10
          SOUND ToneFrequency%, .1
          EchoFrequency% = EchoFrequency% + 10
          SOUND EchoFrequency%, .1
        NEXT ToneFrequency%
      END IF
    CASE 2
      PlaySnd "twtwarp"
    CASE 8
      PlaySnd "twtbuz"
    CASE 7
      PlaySnd "twtbuton"
    CASE 6
      IF SoundOn% <> 0 THEN
        PLAY "MB MS O4 L30 AGB"
      END IF
    CASE 9
      PlaySnd "twttran"
    END SELECT
  END IF
END SUB
