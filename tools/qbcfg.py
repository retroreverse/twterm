"""Per program facts the decompiler cannot see: external routines, names, hand decisions."""
END={'INSTALL':0x10bd,'SETUP':0x6d5b,'TWTERM':0x360ec}
# external routine: name, argument kinds (c = CDECL; n near ref, s string, i BYVAL integer, p far pointer), result
REGX=[(n,2*i,'%') for i,n in enumerate('ax bx cx dx bp si di flags ds es'.split())]
IX={'INTERRUPTX':['N%','I AS RegTypeX','O AS RegTypeX']}
CFG={'INSTALL':dict(anyargs=IX,fixed={('g',0xb8):64},recs={'RegTypeX':REGX},udt={('g',0x4e):'RegTypeX',('g',0x62):'RegTypeX'},ext={0x9ebd:('INTERRUPTX','nnn',None)}),
'SETUP':dict(head0={'SETUP':['CONST SCROLLBACK = 120']},edit={'SETUP':[('CA8% = 120','CA8% = SCROLLBACK')]},anyargs=IX,bseg=0x2d9f,syms={0xa2e6:'B$CSCN'},ext={0x140ed:('INTERRUPTX','nnn',None),0x141e8:('FPRINT','nsnnnnn','%'),0x143db:('ISEGA','','%'),0x14437:('SVAL','s','%')}),
'TWTERM':dict(procs={a-0x5820+0x34bb0:'P%05X'%a for a in (0x5853,0x5890,0x5a3f,0x5b2d,0x5bf5,0x5cf7,0x5e3d,0x6028,0x60e7,0x66a8,0x6710)},keep={0x5744:[('g',0x4a6)]},edit={'TWTERM50':[('COMMON SHARED C30%,','''CONST CFA$ = "TWTFILES\\"
CONST CFB$ = "ERROR! Need to reconfigure universe size (F8). Info Bypassed."
COMMON SHARED C30%,'''),('P0CDD6 "ERROR! Need to reconfigure universe size (F8). Info Bypassed."','P0CDD6 CFB$'),('"TWTFILES\\" + ','CFA$ + ')],'PLAYVOC':[('''DECLARE SUB P0B0EC (P6%)
''','''DECLARE SUB P0B0EC (P6%)
  CONST CADF = .1
'''),('''        SOUND LE%, .1
        L10% = L10% + 10
        SOUND L10%, .1
      NEXT LE%
    CASE 5
''','''        SOUND LE%, CADF
        L10% = L10% + 10
        SOUND L10%, CADF
      NEXT LE%
    CASE 5
'''),('''    CASE 5
''','''      CONST CADE = 4
    CASE 10 / 2
'''),('''      L10% = 14
      FOR L14% = 1 TO 4
        FOR LE% = 0 TO 20
          L12% = INT(RND * L10% + 1)
          PLAY "N" + STR$(L12%)
        NEXT LE%
        L10% = L10% * 1.2
''','''      L10% = 14
      FOR L14% = 1 TO CADE
        FOR LE% = 0 TO 20
          L12% = INT(RND * L10% + 1)
          PLAY "N" + STR$(L12%)
        NEXT LE%
        L10% = L10% * 1.2
''')],'MAPER':[('''    DO
      DO
        LINE (285, 108)-(354, 126), 9, BF''','''X30A38:
        LINE (285, 108)-(354, 126), 9, BF'''),('''        IF NOT?(CHR$(13) <> CL1B2$ AND LEN(CL18E$) < 4) THEN EXIT DO
        CL18E$ = CL18E$ + CL1B2$
      LOOP
    LOOP WHILE CL18E$ = ""
''','''        IF CHR$(13) <> CL1B2$ AND LEN(CL18E$) < 4 THEN
          CL18E$ = CL18E$ + CL1B2$
          GOTO X30A38
        END IF
        IF CL18E$ = "" THEN GOTO X30A38
''')],
'TWFEATS':[('IF SVAL%(LEFT$(C130, 4)) <> L18% THEN','IF L18% <> SVAL%(LEFT$(C130, 4)) THEN'),('LTRIM$(STR$(L18%))','LTRIM$(STR$(P6%))'),('''          ELSEIF 1 <> BL1C%(L48%) THEN
            BL1C%(L48%) = 1
''','''          ELSE
            IF BL1C%(L48%) = 1 THEN GOTO X1C46F
            BL1C%(L48%) = 1
'''),('''              PRINT #L32%, DL4E$
            END IF
          END IF
          L22% = L22% + 5
''','''              PRINT #L32%, DL4E$
            END IF
          END IF
X1C46F:
          L22% = L22% + 5
''')],
'TWEXTRA':[('''      IF L112% + 1 < L110% THEN
        L120% = L120% + 1
        HL46%(L120%, 1) = L112% + 1
        HL46%(L120%, 2) = L110%
      END IF
      L110% = L112% - 1
''','''      IF L112% + 1 >= L110% THEN GOTO X13878
      L120% = L120% + 1
      HL46%(L120%, 1) = L112% + 1
      HL46%(L120%, 2) = L110%
X13878:
      L110% = L112% - 1
X13881:
''')]},anyargs=IX,bseg=0x95a7,syms={0x3a914:'B$CSCN'},ext={0x44e2d:('INTERRUPTX','nnn',None),0x44f29:('SVAL','s','%'),0x4a2b9:('RUCKUS','p','%'),0x4a674:('GPOINT','nnnn',None),
 0x4a6ce:('FPRINT','nsnnnnn','%'),0x4a8c1:('ISEGA','','%'),0x4a91c:('OpenComm','ciniilii',None),0x4ad34:('CloseComm','',None),0x4adc2:('ClearInputBuffer','',None),
 0x4aec0:('DataWaiting','','%'),0x4af20:('ReadChar','','%'),0x4b082:('CarrierDetect','ci',None),0x4b08e:('CarrierLost','','%'),0x4b0d4:('DTRcontrol','ci',None),0x4b168:('Transmit','cs',None)}),
}
for c in CFG.values(): c.setdefault('recs',{})['RegTypeX']=REGX

# the declarations of QBSERIAL.DEC (QBSER 3.10)
CFG['TWTERM']['decl']={
  'OpenComm': 'DECLARE SUB OpenComm CDECL ALIAS "_open_comm" (BYVAL Port%, IRQ%, BYVAL Wlen%, BYVAL Parity%, BYVAL Baud&, BYVAL HS%, BYVAL FOSSIL%)',
  'CloseComm': 'DECLARE SUB CloseComm CDECL ALIAS "_close_comm" ()',
  'ReadChar': 'DECLARE FUNCTION ReadChar% CDECL ALIAS "_readchar" ()',
  'Transmit': 'DECLARE SUB Transmit CDECL ALIAS "_transmit_string" (addr$)',
  'DataWaiting': 'DECLARE FUNCTION DataWaiting% CDECL ALIAS "_data_waiting" ()',
  'ClearInputBuffer': 'DECLARE SUB ClearInputBuffer CDECL ALIAS "_clear_input_buffer" ()',
  'CarrierDetect': 'DECLARE SUB CarrierDetect CDECL ALIAS "_carrier_detect_flag" (BYVAL OnOff%)',
  'CarrierLost': 'DECLARE FUNCTION CarrierLost% CDECL ALIAS "_carrier_state" ()',
  'DTRcontrol': 'DECLARE SUB DTRcontrol CDECL ALIAS "_dtr" (BYVAL OnOff%)',
}
# 40 bytes of module data that no code of the module uses: the register records the other modules declare too
CFG['TWTERM']['edit'].setdefault('TWSCREEN',[]).append(('DATA Change Game Files','DIM SHARED V740 AS RegTypeX, V754 AS RegTypeX\nDATA Change Game Files'))
# modules that do not declare the procedures only other modules call
CFG['TWTERM']['undecl']=('TWSCREEN','TWEXTRA','TWFEATS','TWMACRO','MAPER')
# the length of this name fixes one pad byte
CFG['TWTERM']['procs'][0x3170c]='CREDITS'
CFG['TWTERM']['edit']['MAPER'].append(('            CASE 14\n','              CONST ORGANICSCOLUMNNUMBER = 14, EQUIPMENTCOLUMNNO = 26\n            CASE ORGANICSCOLUMNNUMBER\n'))
# named string constants (the names are made up; their last letters are known, see qbout.final)
CFG['TWTERM']['cstr']={
'TWFEATS':[('ONLINE$','You need to be on-line to run this feature.'),('PROMPT$',"Need to be at TW's Computer or Main prompt first."),
  ('ABORT$','Search Aborted. No path found to destination.'),('VIEWI$','   Use F1 when done to view file.'),('TRUE','-1')],
'TWMACRO':[('HAGGLE$','{haggle -}{%0}'),('TAKEALL$','{s t}{et?}{s n}{[T]}{s l}{%27}'),('BUSTED$','YOU HAVE ALREADY BEEN BUSTED HERE!'),('NONE$','{s 0;}{%0}'),
  ('OTHERBUST$','WARNING! YOU HAVE ALREADY BEEN BUSTED AT THE OTHER PORT!'),('SKIP$','{s 0;}{]?}'),('DEFAULT$','{s ;}{] ?}'),('LEAVE$','{ve?}{s y}{age?}{s y}{%0}'),('VOYAGES$','{age?}{s y}{%0}'),('LANDS$','{rd) ?}{s ;}{[D]}'),('BUYS$','{s p}{%24}{s t}{]?}'),
  ('QUITBUY$','{s q}{%0}'),('DEPOT$','{s d}{%0}'),('ASKHOP$','Enter number of other sector you want to work with:'),('NOTBUY$','This port not selling what you want. Macro aborted!'),
  ('UNDOCK$','{s x}{it)}{s %10;}{it)}{s q;}{}'),('LANDON$','{ds) ?}{s ;}{[D]}'),('FAIL$','Wrong Choices. Abort.'),('DATAPORT$','TWTFILES\\'),('LASTV','1'),('ASKSECT$','What adjacent sector do you wish to work with?')],
'TWEXTRA':[('LIMITS$',"WARNING! TWTerm limits exceeded. Hold on and hope we don't crash."),('MAXYEAR','1')],
}
# Unused labels and local constants.  They generate no code: BC numbers its labels and writes out the pending string
# constants every 16 labels, and a constant first seen elsewhere gets its pad byte from there (see qbpad.py).
def _labels(stem,n): return ''.join('%s%d:\n'%(stem,i+1) for i in range(n))
E=CFG['TWTERM']['edit']
E.setdefault('TWMACRO',[]).append(('\nSUB P236ED (PC$(), PA%, P8%, P6%)\n','\nSUB P236ED (PC$(), PA%, P8%, P6%)\n'+_labels('PTRADE',3)))
E['TWMACRO'].extend([('\nX265A3:\n','\nX265A3:\nPTRADE4:\nPTRADE5:\n')])
E.setdefault('TWEXTRA',[]).extend([('\nSUB P15265 (P6$)\n','\nSUB P15265 (P6$)\n'+_labels('FIGREP',14)),('\nSUB P0B91B (P6%)\n','\nSUB P0B91B (P6%)\n  CONST ZEROPAD$ = "0"\n')])
E.setdefault('TWFEATS',[]).extend([('      PALETTE 9, 57\n','      CONST APPENDTO$ = "A"\n      PALETTE 9, 57\n'),
  ('    L34% = POS(0)\n    IF C9C% = 24 THEN\n      P0C45F 6, 8, 15\n','    L34% = POS(0)\n    IF C9C% = 24 THEN\n      CONST COUNTFMT$ = "####%"\n      P0C45F 6, 8, 15\n'),('      PRINT USING "####%"; C32%\n    END IF\n    LOCATE','      PRINT USING COUNTFMT$; C32%\n    END IF\n    LOCATE')])
CFG['TWTERM']['plain']=('TWEXTRA','TWFEATS','TWMACRO')
CFG['TWTERM']['procs'][0x0e495]='QUITMSG'
E['TWEXTRA'].append(('  LINE (4, 336)-(634, 344), 9, BF\n  LOCATE L1E%, L20%\nEND SUB\n','  LINE (4, 336)-(634, 344), 9, BF\n  CONST QQ = 98\n  LOCATE L1E%, L20%\nEND SUB\n'))
E.setdefault('PLAYVOC',[]).append(('V5C4%, V5C6%\n','V5C4%, V5C6%, U5C8%\n'))
CFG['TWTERM']['letters']={'TWMACRO':{'P24539':{'C':'K','D':'M','E':'N','F':'P','G':'Q','CL2FE$':'J'}}}
