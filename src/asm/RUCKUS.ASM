; RUCKUS-DAC   Sample and Amiga module playback
; STAT% = RUCKUS%(SEG PACK AS ANY)
; Put the function number in the first word of PACK.

	.386P

; a far call within the segment, without the PUSH CS / near call shortcut
FCALL	MACRO	target
	DB	9AH			; CALL FAR
	DW	OFFSET target
	DW	SEG RUCKUS_TEXT
	ENDM

DGROUP	GROUP	_DATA

_DATA	SEGMENT WORD PUBLIC USE16 'DATA'
	PUBLIC	UMBFLG
	DB	13,10
	DB	'RUCKUS-DAC 19-Oct-94  Copyright (C)1993 Cornel Huth'
	DB	13,10,1AH,'START_DAC_INFO >'

; Driver settings and current voice
dacDevice	DW	0
dacPort	DW	0
dacIRQ	DW	0
dacDMA	DW	0
UMBFLG	LABEL	WORD
memFlags	DB	0
umbMode	DB	0
dacIdle	DW	1
dacPaused	DW	0
modIdle	DW	1
dosFreeK	DW	0
xmsFreeK	DW	0
fileKind	DW	0
sampleSpace	DW	0
fileRate	DW	5000		; samples per second
isStereo	DW	0
dataLenLo	DW	0
dataLenHi	DW	0
cursorOfs	DW	0
cursorSeg	DW	0
blockOfs	DW	0
blockSeg	DW	0
	DD	DGROUP:mixMaster
	DD	DGROUP:modLoaded
firstAddrLo	DW	0
firstAddrHi	DW	0
lastAddrLo	DW	0
lastAddrHi	DW	0
dacReady	DW	0
driverOn	DW	0
reInit	DW	0
readingHdr	DW	0
dmaPlay	DW	0

; Room for the file heading before taking a buffer
fileHeader	DB	128 DUP (0)
	DW	0FFFFH

; Move long samples a piece at a time
moveSizeLo	DW	0
moveSizeHi	DW	0
moveBaseLo	DW	0
moveBaseHi	DW	0
movedLo	DW	0
movedHi	DW	0
moveBufOfs	DW	0
moveBufSeg	DW	0
moveRecord	DB	16 DUP (0)
soundHandle	DW	0
soundSeg	DW	0

; XMS move block, function 0Bh
xmsLenLo	DW	0
xmsLenHi	DW	0
xmsSrc	DW	0
xmsSrcOfs	DW	0
xmsSrcSeg	DW	0
xmsDst	DW	0
xmsDstOfs	DW	0
xmsDstSeg	DW	0
xmsEntry	DW	0
xmsEntrySeg	DW	0
	DB	'<_END_DAC_INFO'

; Four calls per board, in order by device number
initVec	DW	OFFSET initSpeaker
exitVec	DW	OFFSET exitSpeaker
startVec	DW	OFFSET startSpeaker
stopVec	DW	OFFSET stopSpeaker
	DW	OFFSET initParallel
	DW	OFFSET exitParallel
	DW	OFFSET startParallel
	DW	OFFSET stopParallel
	DW	OFFSET initFM
	DW	OFFSET exitFM
	DW	OFFSET startFM
	DW	OFFSET stopFM
	DW	OFFSET initSynth
	DW	OFFSET exitSynth
	DW	OFFSET startSynth
	DW	OFFSET stopSynth
	DW	OFFSET initSB
	DW	OFFSET exitSB
	DW	OFFSET startSB
	DW	OFFSET stopSB
	DW	OFFSET initPro
	DW	OFFSET exitPro
	DW	OFFSET startPro
	DW	OFFSET stopPro

; Use the sample level as a table index
gainTable	DB	10 DUP (1)
	DB	10 DUP (2)
	DB	10 DUP (3)
	DB	10 DUP (4)
	DB	10 DUP (5)
	DB	10 DUP (6)
	DB	10 DUP (7)
	DB	10 DUP (8)
	DB	10 DUP (9)
	DB	10 DUP (0AH)
	DB	10 DUP (0BH)
	DB	10 DUP (0CH)
	DB	10 DUP (0DH)
	DB	10 DUP (0EH)
	DB	10 DUP (0FH)
	DB	10 DUP (10H)
	DB	10 DUP (11H)
	DB	10 DUP (12H)
	DB	10 DUP (13H)
	DB	10 DUP (14H)
	DB	10 DUP (15H)
	DB	10 DUP (16H)
	DB	10 DUP (17H)
	DB	10 DUP (18H)
	DB	10 DUP (19H)
	DB	6 DUP (26)

; Creative Voice file
vocHeader	DB	'Creative Voice File'
	DB	1AH
	DW	26,10AH,1129H		; data offset, version and check word

; RIFF wave file
wavHeader	DB	'RIFF'
riffSizeLo	DW	0
riffSizeHi	DW	0
	DB	'WAVEfmt '
	DW	10H,0,1
wavChannels	DW	0
wavRateLo	DW	0
wavRateHi	DW	0
wavBpsLo	DW	0
wavBpsHi	DW	0
wavAlign	DW	0
wavBits	DW	8
	DB	'data'
wavSizeLo	DW	0
wavSizeHi	DW	0

; Clock driven output
outputIRQ	DW	7
outputPort	DW	378H
speakerProc	DW	OFFSET speakerTick
dacProc	DW	OFFSET parallelTick
fmProc	DW	OFFSET synthTick
cardProc	DW	OFFSET cardTick
intRate	DW	2AEDH
tickRate	DW	0
nextBlock	DW	0
blockType	DW	0
tickVector	DW	0,0
oldMask	DW	0
loopCount	DW	0
inLoop	DW	0
outputMode	DB	0
atEnd	DB	0
samplePos	DW	0
streamLo	DW	0
streamHi	DW	0

; Keep the repeat point apart from the play pointer
repeatOfs	DW	0
repeatSeg	DW	0
voiceOfs	DW	0
voiceSeg	DW	0
remainLo	DW	0
remainHi	DW	0

; VOC block dispatch, types 0 through 8
blockTable	DW	OFFSET vocEnd
	DW	OFFSET vocData
	DW	OFFSET vocContinue
	DW	OFFSET vocSilence
	DW	OFFSET vocMarker
	DW	OFFSET vocText
	DW	OFFSET vocRepeat
	DW	OFFSET vocLoop
	DW	OFFSET vocData
monoProcs	DW	OFFSET speakerTick
	DW	OFFSET monoTick
	DW	OFFSET dualTick
stereoProcs	DW	OFFSET synthTick
	DW	OFFSET stereoTick
	DW	OFFSET stereoTick

; Rate and volume for clock driven output
divisor	DW	0
volume	DB	10H
scale	DB	10H
samplePhase	DB	0
phaseLimit	DB	1
rateShift	DB	0
levelShift	DB	0
silentTicks	DW	0
fmAddr	DW	0
fmSegment	DW	0
fmMode	DW	0
fmDelay	DW	0
fmPhase	DW	0
fmTicks	DW	0,0
fmValue	DW	0
fmProcPtr	DW	0
fmChannel	DW	1
fmData	DW	0
fmCount	DW	1F4H
fmStep	DW	0
fmIndex	DW	0
fmRegisters	DB	48 DUP (0)

; Sound Blaster port and interrupt settings
sbIRQ	DW	5
sbBase	DW	220H
sbDMA	DB	1
sbHook	DB	0
sbStatus	DW	0
sbActive	DW	0
dmaActive	DW	0
irqVector	DW	0
ackPort	DW	14H
sbVersion	DW	0
maskState	DB	0
maskBits	DB	0
transferSize	DW	0
dmaMode	DW	0
sampleClock	DW	0
sbSpeed	DW	0
mixerIn	DB	0
mixerOut	DB	0
	DD	DGROUP:fmRegisters
	DD	DGROUP:sbIRQ

; Keep the mixer settings here between calls
mixMaster	DW	0
mixVoice	DW	0
mixMusic	DW	0
mixCD	DW	0
mixLine	DW	0
mixMic	DW	0
mixSource	DW	0
mixInFilter	DW	0
mixOutFilter	DW	0
mixStereo	DW	0
mixGain	DW	0
savedLeft	DW	0
savedRight	DW	0
sbStereo	DB	0
highSpeed	DB	0
speakerOn	DW	0
dspVersion	DW	0FFFFH
cardType	DW	0
proMixer	DW	0
cdLevel	DW	0
lineLevel	DW	0
micLevel	DW	0
inputLevel	DW	0

; Sound Blaster block handlers
sbBlockTable	DW	OFFSET sbEnd
	DW	OFFSET sbData
	DW	OFFSET sbContinue
	DW	OFFSET sbSilence
	DW	OFFSET sbMarker
	DW	OFFSET sbText
	DW	OFFSET sbRepeat
	DW	OFFSET sbLoop
	DW	OFFSET decodeSB
	DW	0
sbBlockOfs	DW	0
sbBlockSeg	DW	0

; Put these back when the board is through
prevIrqOfs	DW	0
prevIrqSeg	DW	0
savedMask	DW	0
savedMode	DW	0
recOfs	DW	0
recSeg	DW	0
sbDataOfs	DW	0
sbDataSeg	DW	0
sbLoopOfs	DW	0
sbLoopSeg	DW	0

; Address, count and page ports for this DMA channel
dmaAddrReg	DW	2
dmaCountReg	DW	3
dmaPageReg	DW	83H
dmaPage	DB	0
pagesLeft	DB	0
dmaOffset	DW	0
dmaCount	DW	0
dmaLeftLo	DW	0
dmaLeftHi	DW	0

; Voice repeat count and packing method
sbRepeats	DW	0
sbFormat	DW	0
savedRate	DW	0
savedSize	DW	0
savedTime	DB	0
savedPack	DB	0
sbBusy	DB	0
sbCommand	DB	0
sbModes	DB	14H,75H,77H,17H	; DSP playback commands
	DB	'abcdefg'
	DB	0,'START_MOD_INFO >'
	DW	90A8H

; Module, pattern and instrument storage
modLoaded	DW	0
samplesRead	DW	0
headerSeg	DW	0
patternSeg	DW	0
sampleSegs	DW	31 DUP (0)	; one segment per instrument
stereoMix	DW	0
fastMix	DW	0

; Position in the order list and row within the pattern
songPos	DW	0
rowOffset	DW	0
patternSize	DW	0
songLength	DW	0
orderTable	DB	128 DUP (0)
	DB	'AMIGAz'
tickDelay	DW	0
ticksLo	DW	0
ticksHi	DB	14 DUP (0)

; Allow 64 per channel for sample pointers and effects
ch1Ptr	DW	0
ch1Seg	DW	0
ch1LoopPtr	DW	0
ch1LoopSeg	DW	0
ch1Step	DW	0
ch1StepHi	DW	0
ch1Phase	DW	0
ch1Gain	DB	18 DUP (0)
ch1Mask	DB	18 DUP (0)
ch1Volume	DB	12 DUP (0)
ch1Pan	DW	0
ch2Ptr	DW	0
ch2Seg	DW	0
ch2LoopPtr	DW	0
ch2LoopSeg	DW	0
ch2Step	DW	0
ch2StepHi	DW	0
ch2Phase	DW	0
ch2Gain	DB	18 DUP (0)
ch2Mask	DB	18 DUP (0)
ch2Volume	DB	12 DUP (0)
ch2Pan	DW	0
ch3Ptr	DW	0
ch3Seg	DW	0
ch3LoopPtr	DW	0
ch3LoopSeg	DW	0
ch3Step	DW	0
ch3StepHi	DW	0
ch3Phase	DW	0
ch3Gain	DB	18 DUP (0)
ch3Mask	DB	18 DUP (0)
ch3Volume	DB	12 DUP (0)
ch3Pan	DW	0
ch4Ptr	DW	0
ch4Seg	DW	0
ch4LoopPtr	DW	0
ch4LoopSeg	DW	0
ch4Step	DW	0
ch4StepHi	DW	0
ch4Phase	DW	0
ch4Gain	DB	18 DUP (0)
ch4Mask	DB	18 DUP (0)
ch4Volume	DB	12 DUP (0)
ch4Pan	DW	0
voiceWork	DB	16 DUP (0)

; Song speed and pattern control
ticksPerRow	DW	6
rowTick	DW	0
delayRows	DW	0
rowsLeft	DW	0
jumpRow	DW	0
nextRow	DW	0
breakPattern	DW	0
channelMask	DW	0
	DB	'<_END_MOD_INFO'
	DW	0

; Output buffer and mixing rate
mixStep	DW	0
mixBase	DW	0
mixOfs	DW	0
mixSeg	DW	0
mixSize	DW	0
mixPage	DW	0
mixPhase	DW	0
mixCount	DW	0
mixLimit	DW	0
modActive	DW	0
modFlags	DW	0
fastLimit	DW	1
modFreq	DW	0
modPeriod	DW	0
framesPerSec	DW	32H
clocksPerFrame	DW	300H
mixRate	DW	0
frameDelay	DW	0
mixBlock	DW	0
mixTotal	DW	0
mixFactor	DW	1
mixBias	DW	0

; First half of the vibrato wave
sineTable	DB	0,24,49,74,97,120,141,161
	DB	180,197,212,224,235,244,250,253
	DB	255,253,250,244,235,224,212,197
	DB	180,161,141,120,97,74,49,24

; Sample inversion rates
rampTable	DB	0,5,6,7,8,10,11,13,16,19,22,26,32,43,64,128
	DB	64,43,32,26,22,19,16,13,11,10,8,7,6,5,0,0
tuneFlags	DW	4D0FH
	DB	0
dosDate	DW	780FH
dosDay	DB	2
dosMonth	DB	2
tuneName	DB	'CuicA'
tuneTable	DW	784H,1200H,0B0AH,39DDH
	DB	'qQ+['
	DW	73D4H
	DB	'3+ ,'
	DW	370CH,130CH,36FH,0BF8FH,0C42H,0FCF1H,1110H,151BH
	DW	2149H,0B41H,7BBFH,2347H,7708H
rtcDate	DW	780FH,202H
tuneCount	DW	0
ioDelay	DW	0
_DATA	ENDS

	EXTRN	DOSMEMA:FAR,DOSMEMF:FAR,_atexit:FAR

RUCKUS_TEXT SEGMENT WORD PUBLIC USE16 'CODE'
	ASSUME	CS:RUCKUS_TEXT,DS:DGROUP
	PUBLIC	RUCKUS

	sub	edi,edi
	push	cs
	pop	es
	mov	di,OFFSET InitDac
	DB	0FH,7			; LOADALL (80386)
	nop
	nop
	nop

; Return processor speed and available sound devices
SysInfoDac:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	cmp	WORD PTR dacReady,0
	je	SHORT SysInfoDacSound
	mov	ax,0E0H
	stc
	jmp	NEAR PTR SysInfoDacDone

; test the speaker and time the processor first
SysInfoDacSound:
	call	speakerTest
	call	cpuClass
	les	bx,DWORD PTR [bp+6]
	mov	WORD PTR es:[bx+4],dx
	mov	WORD PTR es:[bx+8],ax
	sub	cx,cx
	cmp	dx,182H
	jb	SHORT SysInfoDacPort
	mov	eax,cr0
	test	eax,1
	je	SHORT SysInfoDacPort
	inc	cx
	test	eax,80000000H
	je	SHORT SysInfoDacPort
	inc	cx
	or	BYTE PTR umbMode,1

; report real, protected or paged operation
SysInfoDacPort:
	mov	WORD PTR es:[bx+6],cx
	test	WORD PTR es:[bx+44H],0FFFFH
	push	WORD PTR memFlags
	je	SHORT SysInfoDacClock
	or	WORD PTR memFlags,10H
SysInfoDacClock:
	call	detectSB
	pop	WORD PTR memFlags
	mov	WORD PTR es:[bx+3CH],ax
	mov	WORD PTR es:[bx+3EH],dx
	mov	WORD PTR es:[bx+40H],si
	mov	WORD PTR es:[bx+42H],di
	mov	WORD PTR es:[bx+44H],0FH
	call	detectCard
	mov	WORD PTR es:[bx+32H],ax
	mov	WORD PTR es:[bx+34H],dx
	mov	WORD PTR es:[bx+36H],si
	mov	WORD PTR es:[bx+38H],di
	mov	WORD PTR es:[bx+3AH],0FH
	call	checkAdapter
	mov	WORD PTR es:[bx+28H],ax
	mov	WORD PTR es:[bx+2AH],dx
	mov	WORD PTR es:[bx+2CH],si
	mov	WORD PTR es:[bx+2EH],di
	mov	WORD PTR es:[bx+30H],11H
	call	probePorts
	mov	WORD PTR es:[bx+1EH],ax
	mov	WORD PTR es:[bx+20H],dx
	mov	WORD PTR es:[bx+22H],si
	mov	WORD PTR es:[bx+24H],di
	mov	WORD PTR es:[bx+26H],1
	call	findLpt
	mov	WORD PTR es:[bx+14H],ax
	mov	WORD PTR es:[bx+16H],dx
	mov	WORD PTR es:[bx+18H],si
	mov	WORD PTR es:[bx+1AH],di
	mov	WORD PTR es:[bx+1CH],1
	call	speakerPort
	mov	WORD PTR es:[bx+0AH],ax
	mov	WORD PTR es:[bx+0CH],dx
	mov	WORD PTR es:[bx+0EH],si
	mov	WORD PTR es:[bx+10H],di
	mov	WORD PTR es:[bx+12H],1
	call	freeSpace
	sub	ax,ax
	mov	WORD PTR driverOn,ax
SysInfoDacDone:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	4

; Try the usual board settings first
probeResult	DW	0
dmaChoices	DW	3,1
sbPorts	DW	240H,220H
irqChoices	DW	2,0AH,7,5

; Try each DMA channel, base port and interrupt
detectSB:
	cmp	dx,11EH
	jae	SHORT detectSBSave
	mov	WORD PTR cs:probeResult,1
	mov	WORD PTR cs:dmaChoices,1
	mov	WORD PTR cs:irqChoices,2
detectSBSave:
	push	bx
	mov	di,4
detectSBDMA:
	mov	bx,2
detectSBBase:
	mov	si,6
detectSBIRQ:
	push	di
	push	bx
	push	si
	mov	dx,WORD PTR cs:sbPorts[bx]
	mov	bx,WORD PTR cs:irqChoices[si]
	mov	bh,BYTE PTR cs:probeResult[di]
	mov	si,28H
	call	WORD PTR initVec[si]
	pop	si
	pop	bx
	pop	di
	jae	SHORT detectSBFound
	sub	si,2
	jns	detectSBIRQ
	sub	bx,2
	jns	detectSBBase
	sub	di,2
	jns	detectSBDMA
	sub	di,di
	mov	dx,di
	mov	si,di
	mov	ax,di
	pop	bx
	ret
detectSBFound:
	mov	ax,1
	mov	dx,WORD PTR cs:sbPorts[bx]
	mov	si,WORD PTR cs:irqChoices[si]
	mov	di,WORD PTR cs:probeResult[di]
	pop	bx
	push	dx
	push	ax
	add	dx,4
	mov	ax,0FF26H
	out	dx,al
	jmp	SHORT detectSBSetIRQ
detectSBSetIRQ:
	jmp	SHORT detectSBSetDMA
detectSBSetDMA:
	jmp	SHORT detectSBVersion
detectSBVersion:
	mov	al,ah
	inc	dx
	out	dx,al
	pop	ax
	pop	dx
	ret
probeDMA	DW	1
altPorts	DW	250H,240H,230H,210H,260H,220H
altIRQs	DW	3,2,7,5

; Check the alternate set of sound board addresses
detectCard:
	push	bx
	mov	di,0
detectCardDMA:
	mov	bx,0AH
detectCardBase:
	mov	si,6
detectCardIRQ:
	push	di
	push	bx
	push	si
	mov	dx,WORD PTR cs:altPorts[bx]
	mov	bx,WORD PTR cs:altIRQs[si]
	mov	bh,BYTE PTR cs:probeDMA[di]
	mov	si,20H
	call	WORD PTR initVec[si]
	pop	si
	pop	bx
	pop	di
	jae	SHORT detectCardFound
	sub	si,2
	jns	detectCardIRQ
	sub	bx,2
	jns	detectCardBase
	sub	di,2
	jns	detectCardDMA
	sub	di,di
	mov	dx,di
	mov	si,di
	mov	ax,di
	pop	bx
	ret
detectCardFound:
	mov	ax,1
	mov	dx,WORD PTR cs:altPorts[bx]
	mov	si,WORD PTR cs:altIRQs[si]
	mov	di,WORD PTR cs:probeDMA[di]
	pop	bx
	ret

; Look for an Ad Lib at the usual address
checkAdapter:
	push	bx
	call	testFM
	mov	ax,0
	mov	dx,ax
	jb	SHORT checkAdapterStart
	mov	ax,1
	mov	dx,388H
checkAdapterStart:
	sub	si,si
	mov	di,si
	pop	bx
	ret

; Try the printer ports listed by the BIOS
probePorts:
	push	es
	push	bx
	sub	ax,ax
	mov	es,ax
	mov	si,408H
	mov	cx,4
probePortsRead:
	lods	WORD PTR es:[si]
	mov	dx,ax
	push	cx
	push	dx
	push	si
	mov	bx,0
	mov	si,10H
	call	WORD PTR initVec[si]
	pop	si
	pop	dx
	pop	cx
	jae	SHORT probePortsStore
	loop	probePortsRead
	sub	ax,ax
	mov	dx,ax
	jmp	SHORT probePortsDone
probePortsStore:
	push	dx
	mov	si,10H
	call	WORD PTR exitVec[si]
	pop	dx
	mov	ax,1
probePortsDone:
	sub	si,si
	mov	di,si
	pop	bx
	pop	es
	ret

; Find the first printer port in the equipment table
findLpt:	push	es
	push	bx
	sub	ax,ax
	mov	es,ax
	mov	si,408H
	mov	cx,4
findLptRead:
	lods	WORD PTR es:[si]
	or	ax,ax
	jne	SHORT findLptInstall
	loop	findLptRead
	sub	ax,ax
	mov	dx,ax
	jmp	SHORT findLptDone
findLptInstall:
	mov	dx,ax
	mov	ax,1
findLptDone:
	sub	di,di
	mov	si,di
	pop	bx
	pop	es
	ret

; Channel two drives the speaker
speakerPort:
	mov	dx,42H
	mov	ax,1
	sub	di,di
	mov	si,di
	ret

; Test the flags before trying the newer instructions
cpuClass:
	pushf
	pop	ax
	and	ah,0FH
	push	ax
	popf
	pushf
	pop	ax
	and	ah,0F0H
	cmp	ah,0F0H
	jne	SHORT cpuClassFlags
	call	shortDelay
	mov	bx,ax
	mov	ax,358EH
	call	timeLoop
	mov	dx,58H
	ret
cpuClassFlags:
	pushf
	pop	ax
	or	ah,0F0H
	push	ax
	popf
	pushf
	pop	ax
	and	ah,0F0H
	jne	SHORT cpuClassNew
	call	longDelay
	mov	bx,ax
	mov	ax,3190H
	call	timeLoop
	mov	dx,11EH
	ret
cpuClassNew:
	mov	dx,182H
	mov	ecx,esp
	and	esp,0FFFFFFFCH
	pushfd
	pop	eax
	mov	ebx,eax
	xor	eax,40000H
	push	eax
	popfd
	pushfd
	pop	eax
	xor	eax,ebx
	je	SHORT cpuClassTest386
	mov	dx,1E6H
cpuClassTest386:
	push	ebx
	popfd
	mov	esp,ecx
	push	dx
	call	longDelay
	mov	bx,ax
	mov	ax,30F2H
	call	timeLoop
	pop	dx
	ret

; Time the loop with channel zero
timeLoop:
	sub	bx,2
	or	bx,bx
	jle	SHORT timeLoopAgain
	sub	dx,dx
	div	bx
	ret
timeLoopAgain:
	sub	ax,ax
	ret

; Use division for the longer delay
longDelay:
	mov	cx,46H
	sub	ax,ax
	mov	dx,ax
	inc	ax
	call	startTimer
	xchg	bx,bx
	xchg	bx,bx
	xchg	bx,bx
	xchg	bx,bx
	xchg	bx,bx
	xchg	bx,bx
	nop
longDelayAgain:
	div	ax
	or	bx,bx
	div	ax
	or	bx,bx
	div	ax
	or	bx,bx
	div	ax
	or	bx,bx
	div	ax
	or	bx,bx
	div	ax
	or	bx,bx
	div	ax
	or	bx,bx
	dec	cx
	jne	longDelayAgain
	call	readTimer
	call	endTimer
	ret

; Use multiplication for the short test
shortDelay:
	mov	cx,0AH
	sub	ax,ax
	mov	dx,ax
	inc	ax
	call	startTimer
shortDelayAgain:
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	mul	ax
	or	bx,bx
	dec	cx
	jne	shortDelayAgain
	call	readTimer
	call	endTimer
	ret

; Select and set up the output device
InitDac:	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	cmp	WORD PTR dacReady,0
	je	SHORT InitDacReset
	mov	WORD PTR reInit,1
	FCALL	ExitDac
	mov	WORD PTR reInit,0
InitDacReset:
	mov	WORD PTR driverOn,0
	mov	WORD PTR dacIdle,1
	mov	WORD PTR modIdle,1
	jmp	SHORT InitDacBoard
InitDacNoBoard:
	mov	ax,0DCH
	stc
	jmp	SHORT InitDacDone

; use the device number to pick the driver
InitDacBoard:
	mov	ax,WORD PTR [bp+0EH]
	mov	bx,ax
	cmp	ax,5
	ja	InitDacNoBoard
	mov	WORD PTR dacDevice,ax
	mov	ax,WORD PTR [bp+0CH]
	mov	WORD PTR dacPort,ax
	or	ax,ax
	jne	SHORT InitDacPort
	or	bx,bx
	je	SHORT InitDacPort
	cmp	bx,3
	jne	InitDacNoBoard
InitDacPort:
	mov	ax,WORD PTR [bp+0AH]
	mov	WORD PTR dacIRQ,ax
	mov	ax,WORD PTR [bp+8]
	mov	WORD PTR dacDMA,ax
	mov	ax,WORD PTR [bp+6]
	mov	BYTE PTR memFlags,al
	mov	ax,WORD PTR dacDevice
	mov	dx,WORD PTR dacPort
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	si,ax
	mov	bl,BYTE PTR dacIRQ
	mov	bh,BYTE PTR dacDMA
	call	WORD PTR initVec[si]
	jb	SHORT InitDacDone
	call	readDates
	mov	ah,30H
	int	21H
	cmp	al,3
	jb	SHORT InitDacBusy
	call	checkDates
	call	speakerTest
	mov	WORD PTR dacReady,1
	sub	ax,ax
InitDacDone:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	0AH
InitDacBusy:
	mov	ax,0DDH
	stc
	jmp	SHORT InitDacDone

; Stop the sound and release the board
ExitDac:	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	pushf
	cld
	FCALL	EndDac
	mov	ax,WORD PTR dacDevice
	mov	dx,WORD PTR dacPort
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	si,ax
	call	WORD PTR exitVec[si]
	cmp	WORD PTR reInit,0
	jne	SHORT ExitDacDone
	call	releaseSlot

; keep loaded sounds when changing boards
ExitDacDone:
	popf
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	retf

; Arrange to shut down on return to DOS
AtExitDac:
	push	cs
	mov	ax,OFFSET ExitDac
	push	ax
	call	_atexit
	add	sp,4
	or	ax,ax
	je	SHORT AtExitDacDone
	stc
AtExitDacDone:
	retf

; Read a disk sample into DOS or extended memory
LoadDac:	push	bp
	mov	bp,sp
	sub	sp,20H
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	mov	ax,WORD PTR dacIdle
	and	ax,WORD PTR modIdle
	mov	ax,0E0H
	stc
	je	SHORT LoadDacDone
	sub	ax,ax
	cmp	WORD PTR [bp+6],0
	je	SHORT LoadDacOpen
	inc	ax
	cmp	WORD PTR xmsEntrySeg,0
	jne	SHORT LoadDacOpen
	mov	ax,0E3H
	stc
	jmp	SHORT LoadDacDone
LoadDacOpen:
	call	addSample
	jae	SHORT LoadDacSave
	jmp	SHORT LoadDacDone
LoadDacSave:
	mov	WORD PTR [bp-12H],bx
	sub	ax,ax
	mov	di,OFFSET DGROUP:fileKind
	mov	cx,0AH
	rep	stosw
	mov	WORD PTR [bp-20H],ax
	mov	WORD PTR [bp-1EH],ax
	mov	WORD PTR soundHandle,ax
	mov	WORD PTR [bp-8],ax
	mov	WORD PTR [bp-6],ax
	mov	WORD PTR [bp-0CH],ax
	mov	WORD PTR [bp-0EH],ax
	mov	BYTE PTR [bp-1],al
	mov	WORD PTR lastAddrLo,ax
	mov	WORD PTR lastAddrHi,ax
	mov	WORD PTR firstAddrLo,ax
	mov	WORD PTR firstAddrHi,ax
	push	ds
	lds	dx,DWORD PTR [bp+10H]
	mov	al,40H
	call	dosOpen
	pop	ds
	jb	SHORT LoadDacDone
	mov	WORD PTR [bp-10H],ax
	call	readHeader
	jb	SHORT LoadDacClose
	call	loadSample
	jb	SHORT LoadDacClose
	mov	bx,WORD PTR [bp-12H]
	mov	WORD PTR cs:[bx],dx
	call	freeSpace
LoadDacClose:
	pushf
	push	ax
	mov	bx,WORD PTR [bp-10H]
	call	dosClose
	pop	ax
	popf
LoadDacDone:
	pop	es
	pop	ds
	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	retf	0EH

; Pick out the format and size of the sound data
readHeader:
	mov	bx,WORD PTR [bp-10H]
	mov	cx,WORD PTR [bp+0EH]
	mov	dx,WORD PTR [bp+0CH]
	sub	al,al
	call	dosSeek
	jb	SHORT readHeaderDone
	mov	dx,OFFSET DGROUP:fileHeader
	mov	cx,30H
	call	dosRead
	jb	SHORT readHeaderDone
	mov	WORD PTR fileKind,0
	mov	cx,WORD PTR [bp+0EH]
	mov	dx,WORD PTR [bp+0CH]
	mov	bx,OFFSET DGROUP:fileHeader
	mov	ax,WORD PTR [bx+12H]
	and	al,0DFH
	cmp	ax,1A45H
	jne	SHORT readHeaderTestWave
	mov	WORD PTR fileKind,1
	mov	ax,WORD PTR [bx+14H]
	push	ax
	mov	WORD PTR [bp-0EH],ax
	add	dx,ax
	adc	cx,0
	mov	bx,WORD PTR [bp-10H]
	sub	al,al
	call	dosSeek
	pop	ax
	jb	SHORT readHeaderDone
	cmp	WORD PTR [bp+6],0
	je	SHORT readHeaderClear
	mov	WORD PTR readingHdr,1
	add	ax,OFFSET DGROUP:fileHeader
	mov	dx,ds
	call	openVoice
	mov	WORD PTR readingHdr,0
readHeaderClear:
	sub	ax,ax
readHeaderDone:
	ret
readHeaderTestWave:
	mov	ax,WORD PTR [bx+8]
	cmp	ax,4157H
	jne	SHORT readHeaderShort
	mov	ax,WORD PTR [bx+28H]
	mov	WORD PTR [bp+8],ax
	mov	WORD PTR dataLenLo,ax
	mov	ax,WORD PTR [bx+2AH]
	mov	WORD PTR [bp+0AH],ax
	mov	WORD PTR dataLenHi,ax
	mov	ax,WORD PTR [bx+16H]
	dec	ax
	mov	WORD PTR [bp-16H],ax
	mov	WORD PTR isStereo,ax
	mov	ax,WORD PTR [bx+18H]
	mov	WORD PTR [bp-1CH],ax
	cmp	ax,0B1BCH
	ja	SHORT readHeaderBadType
	mov	WORD PTR fileRate,ax
	mov	ax,WORD PTR [bx+1AH]
	mov	WORD PTR [bp-1AH],ax
	or	ax,ax
	jne	SHORT readHeaderBadType
	mov	ax,WORD PTR [bx+22H]
	mov	WORD PTR [bp-14H],ax
	cmp	ax,8
	ja	SHORT readHeaderBadType
	mov	WORD PTR fileKind,2
	mov	WORD PTR [bp-0EH],0
	add	dx,2CH
	adc	cx,0
	mov	bx,WORD PTR [bp-10H]
	sub	al,al
	call	dosSeek
	jb	SHORT readHeaderReturn
	sub	ax,ax
readHeaderReturn:
	ret
readHeaderBadType:
	mov	ax,0E5H
	jmp	SHORT readHeaderFail
readHeaderShort:
	mov	ax,0E1H
readHeaderFail:
	stc
	ret

; Make room for the sample and read it in sections
loadSample:
	mov	ax,WORD PTR [bp+8]
	mov	dx,WORD PTR [bp+0AH]
	mov	cx,dx
	or	cx,ax
	jne	SHORT loadSampleSize
	mov	bx,WORD PTR [bp-10H]
	call	fileSize
loadSampleSize:
	sub	ax,WORD PTR [bp-0EH]
	sbb	dx,0
	mov	WORD PTR [bp+8],ax
	mov	WORD PTR [bp+0AH],dx
	cmp	WORD PTR fileKind,1
	je	SHORT loadSampleMemory
	add	ax,20H
	adc	dx,0
loadSampleMemory:
	cmp	WORD PTR [bp+6],0
	je	SHORT loadSampleSmall
	cmp	dx,3FFH
	jb	SHORT loadSampleOdd
	jmp	NEAR PTR loadSampleNoRoom
loadSampleOdd:
	test	al,1
	je	SHORT loadSampleAlign
	add	ax,1
	adc	dx,0

; round up before asking for memory
loadSampleAlign:
	mov	cx,400H
	div	cx
	or	dx,dx
	je	SHORT loadSampleLimit
	inc	ax
loadSampleLimit:
	mov	WORD PTR [bp-4],ax
	mov	WORD PTR sampleSpace,ax
	mov	dx,ax
	mov	ah,9
	call	DWORD PTR xmsEntry
	or	ax,ax
	jne	SHORT loadSamplePages
	jmp	NEAR PTR loadSampleNoRoom
loadSamplePages:
	mov	WORD PTR [bp-6],dx
	mov	bx,401H
	call	DOSMEMA
	jae	SHORT loadSampleStart
	jmp	NEAR PTR LoadDacClose
loadSampleSmall:
	cmp	dx,10H
	jb	SHORT loadSampleRound
	jmp	NEAR PTR loadSampleNoRoom
loadSampleRound:
	mov	cx,10H
	div	cx
	or	dx,dx
	je	SHORT loadSampleAlloc
	inc	ax
loadSampleAlloc:
	mov	bx,ax
	sub	dx,dx
	mov	cx,40H
	div	cx
	or	dx,dx
	je	SHORT loadSampleSave
	inc	ax
loadSampleSave:
	mov	WORD PTR sampleSpace,ax
	call	DOSMEMA
	jae	SHORT loadSampleStart
	jmp	NEAR PTR LoadDacClose
loadSampleStart:
	mov	WORD PTR [bp-8],ax
	mov	WORD PTR [bp-0CH],ax
	mov	WORD PTR [bp-0AH],0
	stc
	call	setTickProc
	cmp	WORD PTR fileKind,1
	je	SHORT loadSampleHandle
	push	es
	mov	es,WORD PTR [bp-0CH]
	sub	bx,bx
	mov	cx,WORD PTR [bp-1CH]
	call	sampleTime
	inc	WORD PTR [bp-0CH]
	mov	BYTE PTR [bp-1],1
	pop	es
loadSampleHandle:
	mov	bx,WORD PTR [bp-10H]
	mov	cx,4000H
	cmp	WORD PTR [bp+0AH],0
	ja	SHORT loadSampleLast
	cmp	WORD PTR [bp+8],cx
	ja	SHORT loadSampleCopy
	mov	cx,WORD PTR [bp+8]
	mov	WORD PTR [bp+8],0
	jmp	SHORT loadSampleRead

; a DOS read has to fit in one segment
loadSampleCopy:
	sub	WORD PTR [bp+8],cx
	jmp	SHORT loadSampleRead
loadSampleLast:
	sub	WORD PTR [bp+8],cx
	sbb	WORD PTR [bp+0AH],0
loadSampleRead:
	jcxz	loadSampleFormat
	push	ds
	mov	dx,WORD PTR [bp-0AH]
	mov	ds,WORD PTR [bp-0CH]
	call	dosRead
	pop	ds
	jb	SHORT loadSampleClose
	cmp	cx,ax
	je	SHORT loadSampleXms
	jmp	NEAR PTR loadSampleTooBig
loadSampleXms:
	cmp	WORD PTR [bp+6],0
	je	SHORT loadSampleOffset
	call	makeBuffer
	jae	SHORT loadSampleLength
	jmp	NEAR PTR loadSampleNoRoom
loadSampleOffset:
	mov	di,WORD PTR [bp-0AH]
	mov	dx,WORD PTR [bp-0CH]
	add	di,ax
	adc	dx,0
	mov	ax,di
	and	di,0FH
	mov	WORD PTR [bp-0AH],di
	shr	ax,1
	shr	ax,1
	shr	ax,1
	shr	ax,1
	add	dx,ax
	mov	WORD PTR [bp-0CH],dx
loadSampleLength:
	mov	cx,WORD PTR [bp+8]
	or	cx,WORD PTR [bp+0AH]
	je	SHORT loadSampleFormat
	jmp	SHORT loadSampleHandle
loadSampleFormat:
	cmp	WORD PTR fileKind,2
	je	SHORT loadSampleTail
	sub	ax,ax
	jmp	SHORT loadSampleClose
loadSampleTail:
	push	es
	mov	di,WORD PTR [bp-0AH]
	mov	es,WORD PTR [bp-0CH]
	sub	ax,ax
	stosw
	pop	es
	cmp	WORD PTR [bp+6],0
	jne	SHORT loadSampleFinal
	sub	ax,ax
	jmp	SHORT loadSampleClose
loadSampleFinal:
	mov	WORD PTR [bp+8],2
	mov	cx,2
	call	makeBuffer
	sub	ax,ax

; save the read status across the close
loadSampleClose:
	pushf
	cmp	WORD PTR [bp+6],0
	je	SHORT loadSampleReturn
	cmp	WORD PTR [bp-8],0
	je	SHORT loadSampleSizeHi
	push	ax
	mov	es,WORD PTR [bp-8]
	call	DOSMEMF
	mov	WORD PTR [bp-8],0
	pop	ax
loadSampleSizeHi:
	mov	dx,WORD PTR [bp-6]
	popf
	pushf
	jae	SHORT loadSampleSetHi
	or	dx,dx
	je	SHORT loadSampleSetHi
	push	ax
	mov	ah,0AH
	call	DWORD PTR xmsEntry
	sub	dx,dx
	mov	WORD PTR [bp-6],dx
	pop	ax
loadSampleSetHi:
	mov	WORD PTR soundSeg,dx
	mov	WORD PTR soundHandle,dx
	popf
	ret
loadSampleReturn:
	popf
	jb	SHORT loadSampleCheck
	mov	WORD PTR readingHdr,1
	sub	ax,ax
	mov	dx,WORD PTR [bp-8]
	call	openVoice
	mov	WORD PTR readingHdr,0
	mov	dx,WORD PTR [bp-8]
	sub	ax,ax
	call	linearAddr
	mov	WORD PTR firstAddrLo,ax
	mov	WORD PTR firstAddrHi,dx
	mov	dx,WORD PTR [bp-8]
	sub	ax,ax
	ret
loadSampleCheck:
	cmp	WORD PTR [bp-8],0
	je	SHORT loadSampleFail
	push	ax
	mov	es,WORD PTR [bp-8]
	call	DOSMEMF
	pop	ax
	sub	dx,dx
loadSampleFail:
	stc
	ret
loadSampleTooBig:
	mov	ax,0FFFEH
	stc
	jmp	NEAR PTR loadSampleClose
loadSampleNoRoom:
	mov	ax,8
	stc
	jmp	NEAR PTR loadSampleClose

; Figure playing time from the rate and number of channels
sampleTime:
	mov	dx,0F42H
	mov	ax,4000H
	or	cx,cx
	jne	SHORT sampleTimeCheck
	mov	cx,2B11H
sampleTimeCheck:
	cmp	WORD PTR [bp-16H],0
	je	SHORT sampleTimeDivide
	cmp	cx,58DEH
	jb	SHORT sampleTimeStereo
	mov	cx,58DEH
sampleTimeStereo:
	shl	cx,1
sampleTimeDivide:
	div	cx
	neg	ax
	mov	WORD PTR [bp-18H],ax
	mov	BYTE PTR [bp-2],1
	cmp	ax,0D486H
	ja	SHORT sampleTimeRate
	mov	BYTE PTR [bp-2],0
sampleTimeRate:
	mov	ax,WORD PTR [bp-16H]
	or	al,BYTE PTR [bp-2]
	jne	SHORT sampleTimeBits
	mov	BYTE PTR es:[bx],5
	mov	WORD PTR es:[bx+1],6
	mov	BYTE PTR es:[bx+3],0
	add	bx,0AH
	jmp	SHORT sampleTimeLength
sampleTimeBits:
	mov	BYTE PTR es:[bx],8
	sub	ax,ax
	mov	WORD PTR es:[bx+1],6
	mov	BYTE PTR es:[bx+3],al
	mov	BYTE PTR es:[bx+6],al
	mov	WORD PTR es:[bx+8],4843H
	cmp	WORD PTR [bp-16H],1
	jne	SHORT sampleTimeType
	inc	al
sampleTimeType:
	mov	BYTE PTR es:[bx+7],al
	mov	ax,WORD PTR [bp-18H]
	mov	WORD PTR es:[bx+4],ax
	add	bx,0AH
sampleTimeLength:
	mov	dx,WORD PTR [bp+0AH]
	mov	BYTE PTR es:[bx],1
	mov	ax,WORD PTR [bp+8]
	adc	dx,0
	add	ax,2
	mov	WORD PTR es:[bx+1],ax
	adc	dx,0
	mov	BYTE PTR es:[bx+3],dl
	mov	BYTE PTR es:[bx+5],0
	mov	al,BYTE PTR [bp-17H]
	mov	BYTE PTR es:[bx+4],al
	ret

; Set up the transfer buffer
makeBuffer:
	mov	ax,WORD PTR [bp+8]
	or	ax,WORD PTR [bp+0AH]
	jne	SHORT makeBufferSize
	inc	cx
	test	cl,1
	je	SHORT makeBufferSize
	inc	cx
makeBufferSize:
	mov	WORD PTR xmsLenLo,cx
	mov	WORD PTR xmsLenHi,0
	mov	WORD PTR xmsSrc,0
	mov	ax,WORD PTR [bp-0AH]
	mov	WORD PTR xmsSrcOfs,ax
	mov	ax,WORD PTR [bp-0CH]
	cmp	BYTE PTR [bp-1],1
	jne	SHORT makeBufferHandle
	dec	ax
	mov	BYTE PTR [bp-1],0
	add	WORD PTR xmsLenLo,10H
	adc	WORD PTR xmsLenHi,0
makeBufferHandle:
	mov	WORD PTR xmsSrcSeg,ax
	mov	ax,WORD PTR [bp-6]
	mov	WORD PTR xmsDst,ax
	mov	ax,WORD PTR [bp-20H]
	mov	WORD PTR xmsDstOfs,ax
	mov	ax,WORD PTR [bp-1EH]
	mov	WORD PTR xmsDstSeg,ax
	add	WORD PTR [bp-20H],cx
	adc	WORD PTR [bp-1EH],0
	mov	si,OFFSET DGROUP:xmsLenLo
	mov	ah,0BH
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	SHORT makeBufferFail
	clc
	ret
makeBufferFail:
	stc
	ret

; Start a voice on the selected device
PlayDac:	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	sub	ax,ax
	mov	WORD PTR lastAddrLo,ax
	mov	WORD PTR lastAddrHi,ax
	mov	WORD PTR soundHandle,ax
	mov	WORD PTR dmaPlay,ax
	mov	WORD PTR modActive,ax
	or	BYTE PTR tuneFlags,al
	js	SHORT PlayDacKeys
	cmp	WORD PTR [bp+0CH],2
	je	SHORT PlayDacDevice
	cmp	WORD PTR [bp+0AH],0
	stc
	mov	ax,0E4H
	jne	SHORT PlayDacStop
	mov	ax,WORD PTR [bp+6]
	mov	dx,WORD PTR [bp+8]
	push	ax
	push	dx
	call	linearAddr
	mov	WORD PTR firstAddrLo,ax
	mov	WORD PTR firstAddrHi,dx
	pop	dx
	pop	ax
	call	openVoice
	cmp	WORD PTR [bp+0CH],0
	jne	SHORT PlayDacStart
	sub	ax,ax
	mov	es,ax
PlayDacKeys:
	mov	ax,WORD PTR es:[417H]
	and	ax,0CH
	cmp	ax,0CH
	je	SHORT PlayDacStop
	hlt
	cmp	WORD PTR dacIdle,0
	je	PlayDacKeys

; finish with the last voice before starting another
PlayDacStop:
	FCALL	EndDac
PlayDacStart:
	sub	ax,ax
	jmp	SHORT PlayDacDone
PlayDacDevice:
	cmp	WORD PTR dacDevice,4
	jae	SHORT PlayDacCall
	mov	ax,0DCH
	stc
	jmp	SHORT PlayDacDone
PlayDacCall:
	call	startSB
	mov	WORD PTR dmaPlay,1
	cmp	WORD PTR [bp+0AH],0
	jne	SHORT PlayDacRestore
	mov	ax,WORD PTR [bp+6]
	mov	dx,WORD PTR [bp+8]
	push	ax
	push	dx
	call	linearAddr
	mov	WORD PTR firstAddrLo,ax
	mov	WORD PTR firstAddrHi,dx
	pop	dx
	pop	ax
	call	prepareSB
	jmp	SHORT PlayDacDone
PlayDacRestore:
	mov	dx,WORD PTR [bp+0AH]
	call	releaseSB
PlayDacDone:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	8

; Make a recording buffer and start the board
RecordDac:
	push	bp
	mov	bp,sp
	sub	sp,2
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	sub	ax,ax
	mov	WORD PTR lastAddrLo,ax
	mov	WORD PTR lastAddrHi,ax
	mov	WORD PTR blockOfs,ax
	mov	WORD PTR blockSeg,ax
	mov	WORD PTR soundHandle,ax
	cmp	WORD PTR dacDevice,4
	jae	SHORT RecordDacInit
	mov	ax,0DCH
	stc
	jmp	NEAR PTR RecordDacStart
RecordDacInit:
	call	stopSB
	mov	WORD PTR dmaPlay,1
	cmp	WORD PTR [bp+10H],0
	jne	SHORT RecordDacClear
	mov	ax,WORD PTR [bp+0CH]
	or	ax,WORD PTR [bp+0EH]
	jne	SHORT RecordDacSlot
	sub	ax,ax
	call	addSample
	jae	SHORT RecordDacHandle
	jmp	NEAR PTR RecordDacStart
RecordDacHandle:
	mov	WORD PTR [bp-2],bx
	cmp	WORD PTR [bp+0AH],10H
	jb	SHORT RecordDacLength
	mov	ax,8
	jmp	NEAR PTR RecordDacFree
RecordDacLength:
	mov	ax,WORD PTR [bp+8]
	mov	dx,WORD PTR [bp+0AH]
	mov	cx,10H
	div	cx
	or	dx,dx
	je	SHORT RecordDacSpace
	inc	ax
RecordDacSpace:
	mov	bx,ax
	call	DOSMEMA
	jae	SHORT RecordDacCheck
	jmp	NEAR PTR RecordDacFree
RecordDacCheck:
	mov	bx,WORD PTR [bp-2]
	mov	WORD PTR cs:[bx],ax
	mov	WORD PTR [bp+0EH],ax
	mov	WORD PTR [bp+0CH],0
RecordDacSlot:
	mov	ax,WORD PTR [bp+0CH]
	mov	dx,WORD PTR [bp+0EH]
	call	linearAddr
	mov	WORD PTR firstAddrLo,ax
	mov	WORD PTR firstAddrHi,dx
	mov	ax,WORD PTR [bp+8]
	mov	dx,WORD PTR [bp+0AH]
	mov	cx,WORD PTR [bp+12H]
	les	di,DWORD PTR [bp+0CH]
	call	playSB
	jb	SHORT RecordDacFree
	mov	dx,WORD PTR [bp+0EH]
	mov	ax,WORD PTR [bp+0CH]
	jmp	SHORT RecordDacStart
RecordDacClear:
	mov	WORD PTR [bp-2],0
	cmp	WORD PTR [bp+10H],-1
	jne	SHORT RecordDacRate
	cmp	WORD PTR xmsEntrySeg,0
	jne	SHORT RecordDacAlloc
	mov	ax,0E3H
	stc
	jmp	SHORT RecordDacStart
RecordDacAlloc:
	mov	ax,1
	call	addSample
	jae	SHORT RecordDacSave
	jmp	SHORT RecordDacStart
RecordDacSave:
	mov	WORD PTR [bp-2],bx
	mov	dx,WORD PTR [bp+0AH]
	mov	ax,WORD PTR [bp+8]
	mov	cx,400H
	div	cx
	or	dx,dx
	je	SHORT RecordDacBlock
	inc	ax
RecordDacBlock:
	mov	dx,ax
	mov	ah,9
	call	DWORD PTR xmsEntry
	or	ax,ax
	jne	SHORT RecordDacSetup
	mov	ax,8
	stc
	jmp	SHORT RecordDacStart
RecordDacSetup:
	mov	bx,WORD PTR [bp-2]
	mov	WORD PTR cs:[bx],dx
	mov	WORD PTR [bp+10H],dx
RecordDacRate:
	mov	cx,WORD PTR [bp+12H]
	mov	dx,WORD PTR [bp+10H]
	call	recordSB
	jb	SHORT RecordDacFree
	mov	dx,WORD PTR [bp+10H]
	sub	ax,ax
RecordDacStart:
	call	freeSpace
	pop	es
	pop	ds
	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	retf	0EH

; give back the space on failure
RecordDacFree:
	cmp	WORD PTR [bp-2],0
	jne	SHORT RecordDacDone
	push	ax
	mov	dx,WORD PTR [bp+10H]
	mov	ah,0AH
	call	DWORD PTR xmsEntry
	pop	ax
RecordDacDone:
	sub	dx,dx
	stc
	jmp	SHORT RecordDacStart

; Write the recording with the selected file heading
StoreDac:
	push	bp
	mov	bp,sp
	sub	sp,18H
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	mov	ax,WORD PTR dacIdle
	and	ax,WORD PTR modIdle
	jne	SHORT StoreDacType
	mov	ax,0E0H
StoreDacFail:
	stc
	pop	es
	pop	ds
	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	retf	0CH
StoreDacType:
	cmp	WORD PTR [bp+8],0
	mov	ax,0E1H
	je	StoreDacFail
	cmp	WORD PTR [bp+8],-1
	je	SHORT StoreDacName
	cmp	WORD PTR [bp+8],2
	ja	StoreDacFail
StoreDacName:
	cmp	WORD PTR [bp+6],0
	jne	SHORT StoreDacDevice
	push	ds
	mov	di,OFFSET DGROUP:fileHeader
	lds	si,DWORD PTR [bp+0AH]
	mov	cx,18H
	rep	movsw
	pop	ds
	jmp	SHORT StoreDacInit
StoreDacDevice:
	cmp	WORD PTR xmsEntrySeg,0
	jne	SHORT StoreDacBuffer
StoreDacBadType:
	mov	ax,0E3H
	stc
	jmp	NEAR PTR StoreDacDone
StoreDacBuffer:
	mov	dx,WORD PTR [bp+6]
	mov	ah,0EH
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	StoreDacBadType
	mov	WORD PTR xmsLenLo,30H
	mov	WORD PTR xmsLenHi,0
	mov	ax,WORD PTR [bp+6]
	mov	WORD PTR xmsSrc,ax
	sub	ax,ax
	mov	WORD PTR xmsSrcOfs,ax
	mov	WORD PTR xmsSrcSeg,ax
	mov	WORD PTR xmsDst,0
	mov	WORD PTR xmsDstOfs,OFFSET DGROUP:fileHeader
	mov	WORD PTR xmsDstSeg,ds
	mov	si,OFFSET DGROUP:xmsLenLo
	mov	ah,0BH
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	StoreDacBadType
StoreDacInit:
	sub	ax,ax
	mov	WORD PTR [bp-18H],ax
	mov	WORD PTR [bp-16H],ax
	mov	WORD PTR [bp-6],ax
	mov	WORD PTR [bp-0AH],ax
	mov	WORD PTR [bp-8],ax
	cmp	WORD PTR [bp+8],-1
	je	SHORT StoreDacCreate
	push	ds
	lds	dx,DWORD PTR [bp+0EH]
	call	dosCreate
	pop	ds
	jb	SHORT StoreDacDone
	mov	WORD PTR [bp-0CH],ax
StoreDacCreate:
	call	buildHeader
	jb	SHORT StoreDacClose
	cmp	WORD PTR [bp+8],-1
	je	SHORT StoreDacHandle
	call	saveBlocks
	jb	SHORT StoreDacClose
StoreDacHandle:
	mov	ax,WORD PTR [bp-14H]
	mov	WORD PTR blockOfs,ax
	mov	ax,WORD PTR [bp-12H]
	mov	WORD PTR blockSeg,ax
	cmp	WORD PTR [bp+8],-1
	je	SHORT StoreDacDone

; save carry while closing the file
StoreDacClose:
	pushf
	cmp	WORD PTR [bp+8],-1
	je	SHORT StoreDacRestore
	push	ax
	mov	bx,WORD PTR [bp-0CH]
	call	dosClose
	pop	ax
StoreDacRestore:
	popf
StoreDacDone:
	pop	es
	pop	ds
	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	retf	0CH

; Fill in the counts and rates for the disk copy
buildHeader:
	cmp	WORD PTR [bp+8],2
	je	SHORT buildHeaderType
	cmp	WORD PTR [bp+8],-1
	je	SHORT buildHeaderInit
	mov	dx,OFFSET DGROUP:vocHeader
	mov	cx,1AH
	mov	bx,WORD PTR [bp-0CH]
	call	dosWrite
	jae	SHORT buildHeaderInit
	ret
buildHeaderInit:
	sub	ax,ax
	mov	dx,ax
	mov	WORD PTR [bp-0EH],ax
	mov	WORD PTR [bp-14H],ax
	mov	WORD PTR [bp-12H],ax
	mov	si,OFFSET DGROUP:fileHeader
	cmp	BYTE PTR [si],8
	jne	SHORT buildHeaderScan
	add	ax,WORD PTR [si+1]
	adc	ax,4
	add	si,WORD PTR [si+1]
	adc	si,4
buildHeaderScan:
	cmp	BYTE PTR [si],1
	je	SHORT buildHeaderAdd
	mov	ax,0E1H
	stc
	ret
buildHeaderAdd:
	add	ax,WORD PTR [si+1]
	adc	dx,0
	add	ax,5
	adc	dl,BYTE PTR [si+3]
	mov	WORD PTR [bp-14H],ax
	mov	WORD PTR [bp-12H],dx
	sub	ax,ax
	ret
buildHeaderType:
	mov	WORD PTR wavChannels,1
	mov	WORD PTR wavBits,8
	mov	WORD PTR wavAlign,1
	sub	di,di
	mov	si,OFFSET DGROUP:fileHeader
	cmp	BYTE PTR [si],8
	jne	SHORT buildHeaderFind
	inc	di
	mov	cx,WORD PTR [si+4]
	neg	cx
	mov	dx,0F42H
	mov	ax,4000H
	div	cx
	sub	dx,dx
	mov	WORD PTR wavBpsLo,ax
	mov	WORD PTR wavBpsHi,dx
	cmp	BYTE PTR [si+7],1
	jne	SHORT buildHeaderSize
	shr	ax,1
	mov	WORD PTR wavChannels,2
buildHeaderSize:
	mov	WORD PTR wavRateLo,ax
	mov	WORD PTR wavRateHi,dx
	add	si,WORD PTR [si+1]
	adc	si,4
buildHeaderFind:
	cmp	BYTE PTR [si],1
	je	SHORT buildHeaderOffset
	mov	ax,0E5H
	stc
	ret
buildHeaderOffset:
	mov	ax,si
	sub	ax,8C22H
	add	ax,6
	mov	WORD PTR [bp-0EH],ax
	sub	dx,dx
	mov	ax,WORD PTR [si+1]
	mov	dl,BYTE PTR [si+3]
	sub	ax,1
	sbb	dx,0
	mov	WORD PTR [bp-14H],ax
	mov	WORD PTR [bp-12H],dx
	mov	WORD PTR wavSizeLo,ax
	mov	WORD PTR wavSizeHi,dx
	add	ax,25H
	adc	dx,0
	mov	WORD PTR riffSizeLo,ax
	mov	WORD PTR riffSizeHi,dx
	dec	di
	je	SHORT buildHeaderAddress
	mov	cl,BYTE PTR [si+4]
	neg	cl
	mov	dx,0FH
	mov	ax,4240H
	sub	ch,ch
	div	cx
	sub	dx,dx
	mov	WORD PTR wavRateLo,ax
	mov	WORD PTR wavRateHi,dx
	mov	WORD PTR wavBpsLo,ax
	mov	WORD PTR wavBpsHi,dx
buildHeaderAddress:
	mov	dx,OFFSET DGROUP:wavHeader
	mov	cx,2CH
	mov	bx,WORD PTR [bp-0CH]
	call	dosWrite
	jb	SHORT buildHeaderDone
	sub	ax,ax
buildHeaderDone:
	ret

; Write one section of the recording at a time
saveBlocks:
	mov	ax,WORD PTR [bp+0AH]
	add	ax,WORD PTR [bp-0EH]
	mov	WORD PTR [bp-8],ax
	mov	ax,WORD PTR [bp+0CH]
	jae	SHORT saveBlocksSize
	add	ax,1000H
saveBlocksSize:
	mov	WORD PTR [bp-0AH],ax
	cmp	WORD PTR [bp+6],0
	je	SHORT saveBlocksHandle
	mov	bx,401H
	call	DOSMEMA
	jae	SHORT saveBlocksSegment
	jmp	NEAR PTR StoreDacClose
saveBlocksSegment:
	mov	WORD PTR [bp-6],ax
	mov	WORD PTR [bp-0AH],ax
	mov	ax,WORD PTR [bp-0EH]
	mov	WORD PTR [bp-8],ax
saveBlocksHandle:
	mov	bx,WORD PTR [bp-0CH]
	mov	cx,4000H
	cmp	WORD PTR [bp-12H],0
	ja	SHORT saveBlocksLast
	cmp	WORD PTR [bp-14H],cx
	ja	SHORT saveBlocksCopy
	mov	cx,WORD PTR [bp-14H]
	mov	WORD PTR [bp-14H],0
	jmp	SHORT saveBlocksWrite
saveBlocksCopy:
	sub	WORD PTR [bp-14H],cx
	jmp	SHORT saveBlocksWrite

; allow for a short last section
saveBlocksLast:
	sub	WORD PTR [bp-14H],cx
	sbb	WORD PTR [bp-12H],0
saveBlocksWrite:
	jcxz	saveBlocksClear
	cmp	WORD PTR [bp+6],0
	je	SHORT saveBlocksData
	call	finishStore
	jae	SHORT saveBlocksData
	jmp	SHORT saveBlocksClose
saveBlocksData:
	push	ds
	mov	dx,WORD PTR [bp-8]
	mov	ds,WORD PTR [bp-0AH]
	call	dosWrite
	pop	ds
	jb	SHORT saveBlocksClose
	mov	cx,WORD PTR [bp-14H]
	or	cx,WORD PTR [bp-12H]
	je	SHORT saveBlocksClear
	cmp	WORD PTR [bp+6],0
	jne	saveBlocksHandle
	mov	di,WORD PTR [bp-8]
	mov	dx,WORD PTR [bp-0AH]
	add	di,ax
	adc	dx,0
	mov	ax,di
	and	di,0FH
	mov	WORD PTR [bp-8],di
	shr	ax,1
	shr	ax,1
	shr	ax,1
	shr	ax,1
	add	dx,ax
	mov	WORD PTR [bp-0AH],dx
	jmp	SHORT saveBlocksHandle
saveBlocksClear:
	sub	ax,ax
saveBlocksClose:
	pushf
	cmp	WORD PTR [bp+6],0
	je	SHORT saveBlocksDone
	cmp	WORD PTR [bp-6],0
	je	SHORT saveBlocksDone
	push	ax
	mov	es,WORD PTR [bp-6]
	call	DOSMEMF
	mov	WORD PTR [bp-6],0
	pop	ax
saveBlocksDone:
	popf
	ret

; Finish the transfer and check for errors
finishStore:
	mov	ax,WORD PTR [bp-14H]
	or	ax,WORD PTR [bp-12H]
	jne	SHORT finishStoreSize
	test	cl,1
	je	SHORT finishStoreSize
	inc	cx
finishStoreSize:
	mov	WORD PTR xmsLenLo,cx
	mov	WORD PTR xmsLenHi,0
	mov	ax,WORD PTR [bp+6]
	mov	WORD PTR xmsSrc,ax
	mov	ax,WORD PTR [bp-18H]
	mov	WORD PTR xmsSrcOfs,ax
	mov	ax,WORD PTR [bp-16H]
	mov	WORD PTR xmsSrcSeg,ax
	add	WORD PTR [bp-18H],cx
	adc	WORD PTR [bp-16H],0
	mov	WORD PTR xmsDst,0
	mov	ax,WORD PTR [bp-8]
	mov	WORD PTR xmsDstOfs,ax
	mov	ax,WORD PTR [bp-0AH]
	mov	WORD PTR xmsDstSeg,ax
	mov	si,OFFSET DGROUP:xmsLenLo
	mov	ah,0BH
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	SHORT finishStoreFail
	clc
	ret
finishStoreFail:
	stc
	ret

; Shut off the current voice
EndDac:	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	WORD PTR dacPaused,0
	mov	WORD PTR dacIdle,1
	cmp	WORD PTR driverOn,0
	mov	ax,WORD PTR dacDevice
	mov	dx,WORD PTR dacPort
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	si,ax
	call	WORD PTR stopVec[si]
	sub	ax,ax
	push	ax
	push	ax
	call	setTimer
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	retf

; Hold or continue the voice
PauseDac:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	cmp	WORD PTR [bp+6],0
	je	SHORT PauseDacResume
	mov	WORD PTR dacPaused,1
	cmp	WORD PTR driverOn,0
	je	SHORT PauseDacClear
	cmp	WORD PTR dacDevice,4
	jb	SHORT PauseDacClear
	call	pauseDMA
PauseDacClear:
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	2
PauseDacResume:
	mov	WORD PTR dacPaused,0
	cmp	WORD PTR driverOn,0
	je	PauseDacClear
	cmp	WORD PTR dacDevice,4
	jb	PauseDacClear
	call	resumeDMA
	jmp	SHORT PauseDacClear

; Set the playback level
SetVolumeDac:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	cmp	WORD PTR dacDevice,4
	jb	SHORT SetVolumeDacLimit
	test	ah,80H
	jne	SHORT SetVolumeDacLimit
	or	ax,ax
	jne	SHORT SetVolumeDacCheck
	call	switchSpeaker
	jmp	SHORT SetVolumeDacGet
SetVolumeDacCheck:
	cmp	WORD PTR speakerOn,0
	jne	SHORT SetVolumeDacLimit
	mov	al,1
	call	switchSpeaker
SetVolumeDacGet:
	mov	ax,WORD PTR [bp+6]
SetVolumeDacLimit:
	cmp	ax,80H
	jb	SHORT SetVolumeDacSave
	mov	al,7FH
SetVolumeDacSave:
	mov	BYTE PTR volume,al
	sub	ax,ax
	pop	ds
	pop	bp
	retf	2

; Limit the clock rate for sample output
SetIntRateDac:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	cmp	ax,1388H
	ja	SHORT SetIntRateDacLimit
	mov	ax,1388H
SetIntRateDacLimit:
	cmp	ax,59D8H
	jb	SHORT SetIntRateDacSet
	mov	ax,59D8H
SetIntRateDacSet:
	mov	WORD PTR intRate,ax
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	2

; Set the sound priority
SetPriorityDac:
	push	bp
	mov	bp,sp
	push	WORD PTR [bp+6]
	call	removeTimer
	sub	ax,ax
	pop	bp
	retf	2

; Copy the current part of the sound to the caller
GetBufferDataDac:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	cmp	WORD PTR [bp+0EH],-10H
	jbe	SHORT GetBufferDataDacPosition
	mov	WORD PTR [bp+0EH],0FFF0H
GetBufferDataDacPosition:
	FCALL	GetBytePosDac
	add	ax,WORD PTR [bp+0AH]
	adc	dx,WORD PTR [bp+0CH]
	or	dx,dx
	jns	SHORT GetBufferDataDacCheck
	sub	ax,ax
	mov	dx,ax
	jmp	SHORT GetBufferDataDacReady
GetBufferDataDacCheck:
	cmp	WORD PTR soundHandle,0
	jne	SHORT GetBufferDataDacStatus
	add	ax,WORD PTR firstAddrLo
	adc	dx,WORD PTR firstAddrHi
	mov	cl,4
	ror	dx,cl
	call	normalizePtr
	mov	cx,WORD PTR [bp+0EH]
	les	di,DWORD PTR [bp+6]
	mov	si,ax
	mov	ds,dx
	shr	cx,1
	jae	SHORT GetBufferDataDacCopy
	movsb
GetBufferDataDacCopy:
	rep	movsw
GetBufferDataDacCount:
	mov	ax,WORD PTR [bp+0EH]
GetBufferDataDacReady:
	clc
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	0AH
GetBufferDataDacStatus:
	mov	WORD PTR xmsSrcOfs,ax
	mov	WORD PTR xmsSrcSeg,dx
	mov	ax,WORD PTR [bp+0EH]
	and	ax,0FFFEH
	mov	WORD PTR [bp+0EH],ax
	mov	WORD PTR xmsLenLo,ax
	mov	WORD PTR xmsLenHi,0
	mov	ax,WORD PTR soundSeg
	mov	WORD PTR xmsSrc,ax
	mov	WORD PTR xmsDst,0
	mov	ax,WORD PTR [bp+6]
	mov	dx,WORD PTR [bp+8]
	mov	WORD PTR xmsDstOfs,ax
	mov	WORD PTR xmsDstSeg,dx
	mov	si,OFFSET DGROUP:xmsLenLo
	mov	ah,0BH
	call	DWORD PTR xmsEntry
	or	ax,ax
	jne	GetBufferDataDacCount
	sub	ax,ax
	les	di,DWORD PTR [bp+6]
	mov	cx,WORD PTR [bp+0EH]
	shr	cx,1
	rep	stosw
	jmp	SHORT GetBufferDataDacCount

; Report the position in the voice
GetBytePosDac:
	push	si
	push	di
	push	ds
	pushf
	mov	ax,DGROUP
	mov	ds,ax
	sub	di,di
	cmp	WORD PTR dacIdle,di
	jne	SHORT GetBytePosDacOffset
	mov	bx,WORD PTR firstAddrLo
	mov	cx,WORD PTR firstAddrHi
	cmp	WORD PTR dmaPlay,di
	jne	SHORT GetBytePosDacCheck
	cmp	WORD PTR modActive,di
	jne	SHORT GetBytePosDacCheck
	push	ds
	lds	si,DWORD PTR cursorOfs
	lds	si,DWORD PTR [si]
	mov	dx,ds
	mov	ax,si
	pop	ds
	call	linearAddr
GetBytePosDacAdjust:
	sub	ax,bx
	sbb	dx,cx
	cmp	WORD PTR dacIdle,di
	je	SHORT GetBytePosDacRestore
GetBytePosDacOffset:
	mov	ax,di
	mov	dx,di
GetBytePosDacRestore:
	popf
	clc
	pop	ds
	pop	di
	pop	si
	retf
GetBytePosDacCheck:
	cmp	WORD PTR dmaActive,di
	jne	SHORT GetBytePosDacError
	mov	ax,WORD PTR lastAddrLo
	mov	dx,WORD PTR lastAddrHi
	jmp	SHORT GetBytePosDacBlock
GetBytePosDacError:
	mov	ax,810BH
	mov	bx,di
	mov	dx,di
	mov	bl,BYTE PTR sbDMA
	int	4BH
	jb	GetBytePosDacOffset
	cli
	sub	al,al
	out	0CH,al
	mov	dx,WORD PTR dmaAddrReg
	in	al,dx
	mov	ah,al
	in	al,dx
	xchg	al,ah
	mov	si,ax
	mov	ax,di
	mov	dx,WORD PTR dmaPageReg
	in	al,dx
	mov	dx,ax
	mov	ax,si
	mov	WORD PTR lastAddrLo,ax
	mov	WORD PTR lastAddrHi,dx
	push	ax
	push	dx
	mov	ax,810CH
	mov	bx,di
	mov	dx,di
	mov	bl,BYTE PTR sbDMA
	int	4BH
	pop	dx
	pop	ax
GetBytePosDacBlock:
	mov	bx,WORD PTR firstAddrLo
	mov	cx,WORD PTR firstAddrHi
	cmp	WORD PTR soundHandle,di
	je	GetBytePosDacAdjust
	mov	bx,WORD PTR moveBaseLo
	mov	cx,WORD PTR moveBaseHi
	jmp	SHORT GetBytePosDacAdjust
	DB	'T-REX'
	DB	90H

; Directory of sounds in memory
sampleNames	DB	194 DUP (0)
sampleSlots	DB	66 DUP (0)

; Look for room in the directory
addSample:
	mov	cx,20H
	mov	di,OFFSET sampleSlots
	or	ax,ax
	je	SHORT addSampleReady
	mov	cx,60H
	mov	di,OFFSET sampleNames
addSampleReady:
	sub	ax,ax
	push	es
	push	cs
	pop	es
	repne	scasw
	pop	es
	jne	SHORT addSampleFull
	mov	bx,di
	sub	bx,2
	clc
	ret
addSampleFull:
	mov	ax,54H
	stc
	ret

; Free the requested sample
DeallocDac:
	push	bp
	mov	bp,sp
	push	di
	push	ds
	push	es
	mov	cx,20H
	mov	di,OFFSET sampleSlots
	mov	ax,WORD PTR [bp+8]
	cmp	WORD PTR [bp+6],0
	je	SHORT DeallocDacStop
	mov	cx,60H
	mov	di,OFFSET sampleNames
DeallocDacStop:
	push	cs
	pop	es
	repne	scasw
	jne	SHORT DeallocDacError
	mov	WORD PTR es:[di-2],0
	cmp	WORD PTR [bp+6],0
	jne	SHORT DeallocDacAddress
	mov	es,WORD PTR [bp+8]
	call	DOSMEMF
	jb	SHORT DeallocDacError
	jmp	SHORT DeallocDacFree
DeallocDacAddress:
	mov	dx,WORD PTR [bp+8]
	mov	ah,0AH
	pop	es
	call	DWORD PTR es:[OFFSET DGROUP:xmsEntry]
	push	es
	or	ax,ax
	je	SHORT DeallocDacError
DeallocDacFree:
	sub	ax,ax
DeallocDacReset:
	mov	bx,DGROUP
	mov	ds,bx
	mov	WORD PTR sampleSpace,0
	call	freeSpace
	pop	es
	pop	ds
	pop	di
	pop	bp
	retf	4
DeallocDacError:
	mov	ax,9
	stc
	jmp	SHORT DeallocDacReset

; Walk the list of sound buffers
releaseSlot:
	push	es
	push	ds
	push	cs
	pop	ds
	mov	cx,20H
	mov	si,OFFSET sampleSlots
releaseSlotScan:
	lodsw
	or	ax,ax
	je	SHORT releaseSlotNext
	mov	WORD PTR [si],0
	mov	es,ax
	call	DOSMEMF
releaseSlotNext:
	loop	releaseSlotScan
	pop	ds
	push	cs
	pop	es
	mov	cx,60H
	mov	si,OFFSET sampleNames
releaseSlotRead:
	lods	WORD PTR es:[si]
	or	ax,ax
	je	SHORT releaseSlotSkip
	mov	WORD PTR [si],0
	mov	dx,ax
	mov	ah,0AH
	call	DWORD PTR xmsEntry
releaseSlotSkip:
	loop	releaseSlotRead
	mov	WORD PTR sampleSpace,0
	call	freeSpace
	pop	es
	ret

; Set up the volume for this device
setDacLevels:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	cmp	WORD PTR [bp+8],0
	jne	SHORT setDacLevelsClear
	mov	ax,WORD PTR [bp+6]
	and	WORD PTR [bp+6],7FFFH
	test	ah,80H
	jne	SHORT setDacLevelsClear
	or	ax,ax
	jne	SHORT setDacLevelsCheck
	call	switchSpeaker
	jmp	SHORT setDacLevelsClear
setDacLevelsCheck:
	cmp	WORD PTR speakerOn,0
	jne	SHORT setDacLevelsClear
	mov	al,1
	call	switchSpeaker
setDacLevelsClear:
	sub	dx,dx
	mov	cx,WORD PTR [bp+6]
	cmp	ch,cl
	je	SHORT setDacLevelsGet
	mov	ax,WORD PTR [bp+8]
	mov	dx,1
	mov	ch,dh
	mov	cl,BYTE PTR [bp+7]
	call	limitGain
	mov	dx,2
	mov	cl,BYTE PTR [bp+6]
setDacLevelsGet:
	mov	ax,WORD PTR [bp+8]
	sub	ch,ch
	call	limitGain
	call	setLevels
	sub	ax,ax
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	4

; Select the mixer channel
setMixerLevels:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	cmp	WORD PTR [bp+8],0
	je	SHORT setMixerLevelsGet
	mov	ax,WORD PTR [bp+6]
	not	ax
	and	ax,1
	mov	cx,ax
	mov	ax,1
	call	checkLevel
	jmp	SHORT setMixerLevelsWrite
setMixerLevelsGet:
	mov	ax,WORD PTR [bp+6]
	or	ax,ax
	jne	SHORT setMixerLevelsAdjust
	sub	ax,ax
	mov	cx,1
	call	checkLevel
	jmp	SHORT setMixerLevelsWrite
setMixerLevelsAdjust:
	dec	ax
	call	applyFilter
	sub	ax,ax
	mov	cx,ax
	call	checkLevel
setMixerLevelsWrite:
	call	setLevels
	sub	ax,ax
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	4

; Choose the recording input
SetSourceSBP:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	cmp	ax,1
	jbe	SHORT SetSourceSBPSet
	mov	ax,3
SetSourceSBPSet:
	call	swapMixer
	call	setLevels
	sub	ax,ax
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	2

; Select one or two channels
SetStereoSBP:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	call	swapVolume
	call	setLevels
	sub	ax,ax
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	2

; Find out how much sample space is available
freeSpace:
	push	ax
	push	bx
	push	cx
	push	dx
	pushf
	mov	bx,0FFFFH
	call	DOSMEMA
	mov	ax,bx
	sub	dx,dx
	mov	bx,40H
	div	bx
	mov	WORD PTR dosFreeK,ax
	cmp	WORD PTR xmsEntrySeg,0
	je	SHORT freeSpaceDone
	mov	ah,8
	call	DWORD PTR xmsEntry
	mov	WORD PTR xmsFreeK,ax
freeSpaceDone:
	popf
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; Set up the built-in speaker
initSpeaker:
	mov	WORD PTR driverOn,1
	clc
	ret

; Set up the printer port converter
initParallel:
	mov	WORD PTR driverOn,1
	clc
	ret

; Test the board at the selected address
initFM:	cmp	dx,260H
	ja	SHORT initFMReset
	stc
	mov	ax,0DCH
	ret
initFMReset:
	mov	al,80H
	out	dx,al
	add	dx,2
	mov	al,4
	out	dx,al
	mov	cx,0FFFFH

; give the board time to answer
initFMWait:
	loop	initFMWait
	mov	cx,40H
	sub	dx,2
initFMClear:
	sub	ax,ax
	out	dx,al
	add	dx,2
	mov	al,0CH
	out	dx,al
	push	cx
	mov	cx,WORD PTR ioDelay
initFMDelay:
	loop	initFMDelay
	pop	cx
	mov	al,4
	out	dx,al
	dec	dx
	in	al,dx
	dec	dx
	test	al,40H
	jne	SHORT initFMCheck
	loop	initFMClear
initFMCheck:
	jcxz	initFMStatus
	cmp	cx,32H
	ja	SHORT initFMStatus
initFMFound:
	mov	WORD PTR driverOn,1
	clc
	ret
initFMStatus:
	test	BYTE PTR memFlags,80H
	jne	initFMFound
	add	dx,2
	mov	al,0CH
	out	dx,al
	stc
	mov	ax,0DCH
	ret
	iret

; Test the FM chip before using it for sound
initSynth:
	call	testFM
	jb	SHORT initSynthDone
initSynthReady:
	mov	WORD PTR driverOn,1
	ret
initSynthDone:
	sub	ax,ax
	test	BYTE PTR memFlags,80H
	jne	initSynthReady
	stc
	mov	ax,0DCH
	ret

; Save the port, interrupt and DMA channel
initSB:	mov	WORD PTR sbBase,dx
	mov	BYTE PTR sbIRQ,bl
	mov	BYTE PTR sbDMA,bh
	call	setupCard
	jb	SHORT initSBDone
initSBReady:
	mov	WORD PTR driverOn,1
	clc
	ret
initSBDone:
	sub	ax,ax
	test	BYTE PTR memFlags,80H
	jne	initSBReady
	stc
	mov	WORD PTR driverOn,0
	mov	ax,0DCH
	ret

; Check the Pro mixer too
initPro:	push	dx
	call	initSB
	pop	dx
	jb	initSBDone
	cmp	WORD PTR dspVersion,300H
	jae	SHORT initProReady
	cmp	WORD PTR cardType,3
	jne	initSBDone
initProReady:
	clc
	ret

; Release the speaker
exitSpeaker:
	jmp	NEAR PTR stopSpeaker
exitParallel:
	ret

; Return the board to idle
exitFM:	cmp	WORD PTR driverOn,0
	jne	SHORT exitFMCheck
	ret
exitFMCheck:
	cmp	dx,260H
	ja	SHORT exitFMNext
	ret
exitFMNext:
	add	dx,2
	mov	al,0CH
	out	dx,al
	ret
exitSynth:
	jmp	NEAR PTR stopSynth

; Release the Sound Blaster
exitSB:	cmp	WORD PTR driverOn,0
	je	SHORT exitSBDone
	call	stopDMA
	sub	al,al
	call	switchSpeaker
exitSBDone:
	ret
exitPro:	call	exitSB
	ret

; Set up the speaker for pulse output
startSpeaker:
	cmp	dx,-1
	je	SHORT startSpeakerMode
	mov	dx,WORD PTR [bx]
	xchg	WORD PTR [di],dx
startSpeakerMode:
	mov	al,90H
	out	43H,al
	in	al,61H
	or	al,3
	out	61H,al
	clc
	ret

; Start a voice on the printer port
startParallel:
	clc
	ret
startFM:	clc
	ret

; Set up the FM registers for playback
startSynth:
	cmp	dx,-1
	je	SHORT startSynthAddress
	mov	dx,WORD PTR [bx]
	xchg	WORD PTR [di+6],dx
startSynthAddress:
	mov	dx,388H
	mov	cx,0C001H
	call	writeFM
	mov	ch,20H
	mov	cl,21H
	call	writeFM
	mov	ch,23H
	mov	cl,21H
	call	writeFM
	mov	cx,403FH
	call	writeFM
	mov	cx,433FH
	call	writeFM
	mov	cx,60F0H
	call	writeFM
	mov	cx,63F0H
	call	writeFM
	mov	cx,8007H
	call	writeFM
	mov	cx,8307H
	call	writeFM
	mov	cx,0A0B2H
	call	writeFM
	mov	ch,0B0H
	mov	cl,2EH
	call	writeFM
	mov	cx,0FFFFH
startSynthWait:
	loop	startSynthWait
	mov	cx,0A000H
	call	writeFM
	mov	ch,0B0H
	mov	cl,20H
	call	writeFM
	clc
	ret

; Start the first DMA block
startSB:	test	BYTE PTR memFlags,40H
	jne	SHORT startSBReady
	mov	al,1
	call	switchSpeaker
startSBReady:
	clc
	ret
startPro:
	jmp	SHORT startSB

; Turn off the speaker gate
stopSpeaker:
	in	al,61H
	and	al,0FCH
	out	61H,al
	mov	al,0B6H
	out	43H,al
	sub	ax,ax
	out	42H,al
	mov	al,ah
	out	42H,al
	ret
stopParallel:
	ret
stopFM:	ret

; Quiet the FM chip
stopSynth:
	cmp	WORD PTR driverOn,0
	je	SHORT stopSynthDone
	mov	dx,388H
	mov	cx,403FH
	call	writeFM
	mov	cx,433FH
	call	writeFM
	mov	cx,0B000H
	call	writeFM
stopSynthDone:
	ret

; Stop the board transfer
stopSB:	cmp	WORD PTR driverOn,0
	je	SHORT stopSBDone
	call	stopDMA
	test	BYTE PTR memFlags,40H
	jne	SHORT stopSBDone
	sub	al,al
	call	switchSpeaker
stopSBDone:
	ret
stopPro:	jmp	SHORT stopSB

; Select the output routine for the clock interrupt
setTickProc:
	push	es
	jae	SHORT setTickProcInstall
	push	di
	sub	di,di
	mov	es,ax
	sub	ax,ax
	mov	cx,bx
	shl	cx,1
	shl	cx,1
	shl	cx,1
	rep	stosw
	pop	di
	pop	es
	ret
setTickProcInstall:
	push	ds
	pop	es
	sub	ax,ax
	shr	cx,1
	rep	stosw
	jae	SHORT setTickProcDone
	stosb
setTickProcDone:
	pop	es
	ret

; Set up the sample pointer and fetch the first block
openVoice:
	push	di
	push	es
	mov	BYTE PTR outputMode,0
	mov	WORD PTR silentTicks,0
	mov	di,OFFSET DGROUP:monoProcs
	mov	WORD PTR [di],OFFSET speakerTick
	mov	WORD PTR [di+6],OFFSET synthTick
	call	normalizePtr
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	mov	ax,OFFSET DGROUP:voiceOfs
	mov	WORD PTR cursorOfs,ax
	mov	WORD PTR cursorSeg,ds
	mov	ax,WORD PTR dacPort
	mov	WORD PTR outputPort,ax
	mov	ax,WORD PTR dacIRQ
	mov	WORD PTR outputIRQ,ax
	mov	ax,WORD PTR dacDevice
	push	ax
	or	ax,ax
	jne	SHORT openVoiceDevice
	mov	bx,OFFSET DGROUP:speakerProc
	mov	dx,WORD PTR outputPort
	or	dx,dx
	je	SHORT openVoiceIndex
	mov	bx,OFFSET DGROUP:dacProc
	jmp	SHORT openVoiceIndex
openVoiceDevice:
	cmp	ax,3
	jne	SHORT openVoiceIndex
	mov	bx,OFFSET DGROUP:fmProc
	mov	dx,WORD PTR outputPort
	or	dx,dx
	je	SHORT openVoiceIndex
	mov	bx,OFFSET DGROUP:cardProc
openVoiceIndex:
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	si,ax
	call	WORD PTR startVec[si]
	pop	bx
	shl	bx,1
	mov	ax,WORD PTR [bx+di]
	mov	WORD PTR fmProcPtr,ax
	call	getBlock
	pop	es
	pop	di
	ret
	cmp	WORD PTR silentTicks,0
	je	SHORT openVoiceSelect
	dec	WORD PTR silentTicks
	ret
openVoiceSelect:
	mov	bx,WORD PTR samplePos
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT openVoiceRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
openVoiceSave:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT openVoiceNext
openVoiceRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	openVoiceSave
openVoiceNext:
	lodsb
	pop	ds
	add	WORD PTR voiceOfs,bx
	jae	SHORT openVoiceDone
	add	WORD PTR voiceSeg,1000H
openVoiceDone:
	ret

; Send the next level to the speaker timer
speakerTick:
	cmp	WORD PTR silentTicks,0
	je	SHORT speakerTickFetch
	dec	WORD PTR silentTicks
	ret
speakerTickFetch:
	mov	bx,WORD PTR samplePos
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT speakerTickRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
speakerTickBlock:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT speakerTickPair
speakerTickRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	speakerTickBlock
speakerTickPair:
	lodsw
	pop	ds
	cmp	BYTE PTR outputMode,0
	je	SHORT speakerTickStep
	add	al,ah
	rcr	al,1
speakerTickStep:
	add	WORD PTR voiceOfs,bx
	jae	SHORT speakerTickOutput
	add	WORD PTR voiceSeg,1000H
speakerTickOutput:
	mov	bx,OFFSET DGROUP:gainTable
	xlatb
	mov	ah,al
	shl	al,1
	shl	al,1
	add	al,ah
	out	42H,al
	ret

; Step through the voice at the requested rate
parallelTick:
	cmp	WORD PTR silentTicks,0
	je	SHORT parallelTickOutput
	dec	WORD PTR silentTicks
	ret
parallelTickOutput:
	mov	al,BYTE PTR samplePhase
	out	42H,al
	dec	BYTE PTR phaseLimit
	jne	SHORT parallelTickSave
	mov	al,BYTE PTR rateShift
	mov	BYTE PTR phaseLimit,al
	mov	bx,1
	cmp	BYTE PTR outputMode,0
	je	SHORT parallelTickStep
	inc	bx
parallelTickStep:
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT parallelTickRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
parallelTickSave:
	mov	BYTE PTR samplePhase,al
	ret
parallelTickBlock:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT parallelTickPair
parallelTickRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	parallelTickBlock
parallelTickPair:
	lodsw
	pop	ds
	cmp	BYTE PTR outputMode,0
	je	SHORT parallelTickScale
	add	al,ah
	rcr	al,1
parallelTickScale:
	mov	ah,BYTE PTR volume
	cmp	BYTE PTR scale,ah
	je	SHORT parallelTickShift
	add	al,80H
	imul	ah
	cmp	ax,4F0H
	jle	SHORT parallelTickLimit
	mov	ax,4F0H
	jmp	SHORT parallelTickDivide
parallelTickLimit:
	cmp	ax,0FB00H
	jge	SHORT parallelTickDivide
	mov	ax,0FB00H
parallelTickDivide:
	idiv	BYTE PTR scale
	sub	al,80H
parallelTickShift:
	mov	cl,BYTE PTR levelShift
	shr	al,cl
	add	al,4
	add	WORD PTR voiceOfs,bx
	jae	SHORT parallelTickStore
	add	WORD PTR voiceSeg,1000H
parallelTickStore:
	mov	BYTE PTR samplePhase,al
	ret

; Send a single channel to the output port
monoTick:
	cmp	WORD PTR silentTicks,0
	je	SHORT monoTickFetch
	dec	WORD PTR silentTicks
	ret
monoTickFetch:
	mov	bx,WORD PTR samplePos
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT monoTickRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
monoTickBlock:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT monoTickPair
monoTickRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	monoTickBlock
monoTickPair:
	lodsw
	pop	ds
	cmp	BYTE PTR outputMode,0
	je	SHORT monoTickScale
	add	al,ah
	rcr	al,1
monoTickScale:
	mov	ah,BYTE PTR volume
	cmp	BYTE PTR scale,ah
	je	SHORT monoTickStep
	add	al,80H
	imul	ah
	cmp	ax,4F0H
	jle	SHORT monoTickLimit
	mov	ax,4F0H
	jmp	SHORT monoTickDivide
monoTickLimit:
	cmp	ax,0FB00H
	jge	SHORT monoTickDivide
	mov	ax,0FB00H
monoTickDivide:
	idiv	BYTE PTR scale
	sub	al,80H
	shr	al,1
	add	al,4
monoTickStep:
	add	WORD PTR voiceOfs,bx
	jae	SHORT monoTickOutput
	add	WORD PTR voiceSeg,1000H
monoTickOutput:
	mov	dx,WORD PTR outputPort
	out	dx,al
	ret

; Combine both channels for output
dualTick:
	cmp	WORD PTR silentTicks,0
	je	SHORT dualTickFetch
	dec	WORD PTR silentTicks
	ret
dualTickFetch:
	mov	bx,WORD PTR samplePos
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT dualTickRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
dualTickBlock:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT dualTickPair
dualTickRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	dualTickBlock
dualTickPair:
	lodsw
	pop	ds
	cmp	BYTE PTR outputMode,0
	je	SHORT dualTickScale
	add	al,ah
	rcr	al,1
dualTickScale:
	mov	ah,BYTE PTR volume
	cmp	BYTE PTR scale,ah
	je	SHORT dualTickStep
	add	al,80H
	imul	ah
	cmp	ax,7F0H
	jle	SHORT dualTickLimit
	mov	ax,7F0H
	jmp	SHORT dualTickDivide
dualTickLimit:
	cmp	ax,0F810H
	jge	SHORT dualTickDivide
	mov	ax,0F810H
dualTickDivide:
	idiv	BYTE PTR scale
	sub	al,80H
dualTickStep:
	add	WORD PTR voiceOfs,bx
	jae	SHORT dualTickOutput
	add	WORD PTR voiceSeg,1000H
dualTickOutput:
	mov	dx,WORD PTR outputPort
	out	dx,al
	add	dx,2
	mov	al,0CH
	out	dx,al
	mov	cx,WORD PTR ioDelay
dualTickDelay:
	loop	dualTickDelay
	mov	al,4
	out	dx,al
	ret

; Send a sample to the FM chip
synthTick:
	cmp	WORD PTR silentTicks,0
	je	SHORT synthTickFetch
	dec	WORD PTR silentTicks
	ret
synthTickFetch:
	mov	bx,WORD PTR samplePos
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT synthTickRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
synthTickBlock:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT synthTickPair
synthTickRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	synthTickBlock
synthTickPair:
	lodsw
	pop	ds
	cmp	BYTE PTR outputMode,0
	je	SHORT synthTickStep
	add	al,ah
	rcr	al,1
synthTickStep:
	add	WORD PTR voiceOfs,bx
	jae	SHORT synthTickOutput
	add	WORD PTR voiceSeg,1000H
synthTickOutput:
	mov	dx,388H
	shr	al,1
	shr	al,1
	shr	al,1
	mov	ah,3FH
	sub	ah,al
	mov	cl,al
	mov	ch,40H
	call	writeFM
	ret

; Keep the output in step with the sample clock
cardTick:
	cmp	WORD PTR silentTicks,0
	je	SHORT cardTickOutput
	dec	WORD PTR silentTicks
	ret
cardTickOutput:
	mov	dx,388H
	mov	al,BYTE PTR samplePhase
	shr	al,1
	shr	al,1
	mov	ah,3FH
	sub	ah,al
	mov	cl,al
	mov	ch,40H
	call	writeFM
	dec	BYTE PTR phaseLimit
	jne	SHORT cardTickSave
	mov	al,BYTE PTR rateShift
	mov	BYTE PTR phaseLimit,al
	mov	bx,1
	cmp	BYTE PTR outputMode,0
	je	SHORT cardTickStep
	inc	bx
cardTickStep:
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT cardTickRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
cardTickSave:
	mov	BYTE PTR samplePhase,al
	ret
cardTickBlock:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT cardTickPair
cardTickRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	cardTickBlock
cardTickPair:
	lodsw
	pop	ds
	cmp	BYTE PTR outputMode,0
	je	SHORT cardTickScale
	add	al,ah
	rcr	al,1
cardTickScale:
	mov	ah,BYTE PTR volume
	cmp	BYTE PTR scale,ah
	je	SHORT cardTickShift
	add	al,80H
	imul	ah
	cmp	ax,4F0H
	jle	SHORT cardTickLimit
	mov	ax,4F0H
	jmp	SHORT cardTickDivide
cardTickLimit:
	cmp	ax,0FB00H
	jge	SHORT cardTickDivide
	mov	ax,0FB00H
cardTickDivide:
	idiv	BYTE PTR scale
	sub	al,80H
cardTickShift:
	mov	cl,BYTE PTR levelShift
	shr	al,cl
	add	al,4
	add	WORD PTR voiceOfs,bx
	jae	SHORT cardTickStore
	add	WORD PTR voiceSeg,1000H
cardTickStore:
	mov	BYTE PTR samplePhase,al
	ret

; Send left and right samples separately
stereoTick:
	cmp	WORD PTR silentTicks,0
	je	SHORT stereoTickFetch
	dec	WORD PTR silentTicks
	ret
stereoTickFetch:
	mov	bx,WORD PTR samplePos
	sub	WORD PTR remainLo,bx
	sbb	WORD PTR remainHi,0
	jns	SHORT stereoTickRead
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
	call	getBlock
	ret
stereoTickBlock:
	push	es
	mov	ax,DGROUP
	mov	es,ax
	mov	ax,si
	mov	dx,ds
	call	normalizePtr
	mov	WORD PTR es:[OFFSET DGROUP:voiceOfs],ax
	mov	WORD PTR es:[OFFSET DGROUP:voiceSeg],dx
	mov	ds,dx
	mov	si,ax
	pop	es
	jmp	SHORT stereoTickPair
stereoTickRead:
	push	ds
	lds	si,DWORD PTR voiceOfs
	cmp	si,-10H
	ja	stereoTickBlock
stereoTickPair:
	lodsw
	pop	ds
	cmp	BYTE PTR outputMode,0
	je	SHORT stereoTickScale
	add	al,ah
	rcr	al,1
stereoTickScale:
	mov	ah,BYTE PTR volume
	cmp	BYTE PTR scale,ah
	je	SHORT stereoTickStep
	add	al,80H
	imul	ah
	cmp	ax,7F0H
	jle	SHORT stereoTickLimit
	mov	ax,7F0H
	jmp	SHORT stereoTickDivide
stereoTickLimit:
	cmp	ax,0F810H
	jge	SHORT stereoTickDivide
	mov	ax,0F810H
stereoTickDivide:
	idiv	BYTE PTR scale
	sub	al,80H
stereoTickStep:
	add	WORD PTR voiceOfs,bx
	jae	SHORT stereoTickOutput
	add	WORD PTR voiceSeg,1000H
stereoTickOutput:
	mov	bx,ax
	mov	dx,WORD PTR outputPort
	add	dx,0CH
stereoTickLeft:
	in	al,dx
	or	al,al
	js	stereoTickLeft
	mov	al,10H
	out	dx,al
stereoTickRight:
	in	al,dx
	or	al,al
	js	stereoTickRight
	mov	ax,bx
	out	dx,al
	ret

; Get the next VOC command
getBlock:
	les	di,DWORD PTR voiceOfs
	mov	al,BYTE PTR es:[di]
	cbw
	cmp	ax,8
	ja	SHORT getBlockDecode
	mov	bx,ax
	mov	WORD PTR blockType,ax
	shl	bx,1
	call	WORD PTR blockTable[bx]
	jb	getBlock
	ret
getBlockDecode:
	call	advanceBlock
	jmp	SHORT getBlock

; End of the voice
vocEnd:	mov	WORD PTR nextBlock,0
	mov	BYTE PTR atEnd,1
	mov	WORD PTR dacIdle,1
	clc
	ret

; Get the rate and packing from the sound block
vocData:	mov	WORD PTR isStereo,0
	cmp	BYTE PTR es:[di],8
	jne	SHORT vocDataRate
	mov	bx,WORD PTR es:[di+4]
	mov	WORD PTR tickVector,bx
	neg	bx
	mov	dx,0F42H
	mov	ax,4000H
	div	bx
	mov	bl,BYTE PTR es:[di+7]
	mov	BYTE PTR outputMode,bl
	or	bl,bl
	je	SHORT vocDataLength
	mov	WORD PTR isStereo,1
	shr	ax,1
vocDataLength:
	mov	bx,WORD PTR es:[di+1]
	add	bx,4
	add	WORD PTR voiceOfs,bx
	jae	SHORT vocDataSkip
	add	WORD PTR voiceSeg,1000H
vocDataSkip:
	add	di,bx
	mov	bx,WORD PTR voiceOfs
	mov	dx,WORD PTR voiceSeg
	mov	WORD PTR streamLo,bx
	mov	WORD PTR streamHi,dx
	jmp	SHORT vocDataCheck
vocDataRate:
	mov	bx,WORD PTR voiceOfs
	mov	dx,WORD PTR voiceSeg
	mov	WORD PTR streamLo,bx
	mov	WORD PTR streamHi,dx
	mov	al,BYTE PTR es:[di+5]
	mov	BYTE PTR oldMask,al
	or	al,al
	je	SHORT vocDataClear
	call	advanceBlock
	stc
	ret
vocDataClear:
	sub	bx,bx
	mov	bl,BYTE PTR es:[di+4]
	mov	WORD PTR tickVector,bx
	neg	bl
	mov	dx,0FH
	mov	ax,4240H
	div	bx
vocDataCheck:
	cmp	WORD PTR readingHdr,0
	je	SHORT vocDataDevice
	mov	WORD PTR fileRate,ax
	mov	bx,WORD PTR es:[di+1]
	sub	bx,2
	mov	WORD PTR dataLenLo,bx
	mov	bh,0
	mov	bl,BYTE PTR es:[di+3]
	sbb	bl,0
	mov	WORD PTR dataLenHi,bx
	clc
	ret
vocDataDevice:
	cmp	WORD PTR monoProcs,OFFSET parallelTick
	je	SHORT vocDataDivisor
	cmp	WORD PTR stereoProcs,OFFSET cardTick
	je	SHORT vocDataDivisor
	jmp	NEAR PTR vocDataMore
vocDataDivisor:
	mov	bx,WORD PTR intRate
	mov	WORD PTR tickRate,bx
	mov	bx,ax
	mov	dx,12H
	mov	ax,34DCH
	div	bx
	mov	cx,ax
	mov	dx,12H
	mov	ax,34DCH
	div	WORD PTR tickRate
	mov	bx,ax
	mov	dl,1
vocDataLimit:
	cmp	cx,bx
	jbe	SHORT vocDataSetRate
	shr	cx,1
	inc	dl
	jmp	SHORT vocDataLimit
vocDataSetRate:
	mov	WORD PTR divisor,cx
	mov	BYTE PTR rateShift,dl
	sub	dl,dl
vocDataPack:
	cmp	cl,1
	je	SHORT vocDataBias
	shr	cl,1
	inc	dl
	jmp	SHORT vocDataPack
vocDataBias:
	add	dl,0F8H
	neg	dl
	mov	BYTE PTR levelShift,dl
	mov	dx,12H
	mov	ax,34DCH
	div	WORD PTR divisor
	mov	WORD PTR fileRate,ax
	mov	WORD PTR fmStep,ax
	mov	bx,WORD PTR es:[di+1]
	sub	bx,2
	mov	WORD PTR remainLo,bx
	mov	bh,0
	mov	bl,BYTE PTR es:[di+3]
	sbb	bl,0
	mov	WORD PTR remainHi,bx
	mov	bx,WORD PTR remainLo
	mov	dx,WORD PTR remainHi
	mov	WORD PTR dataLenLo,bx
	mov	WORD PTR dataLenHi,dx
	ror	dx,1
	ror	dx,1
	ror	dx,1
	ror	dx,1
	add	bx,6
	jae	SHORT vocDataCarry
	add	dx,1000H
vocDataCarry:
	add	WORD PTR streamLo,bx
	jae	SHORT vocDataCount
	add	dx,1000H
vocDataCount:
	add	WORD PTR streamHi,dx
	push	ax
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	call	normalizePtr
	mov	WORD PTR streamLo,ax
	mov	WORD PTR streamHi,dx
	pop	ax
	add	WORD PTR voiceOfs,6
	jae	SHORT vocDataSave
	add	WORD PTR voiceSeg,1000H
vocDataSave:
	pushf
	cli
	mov	dx,1
	push	dx
	push	WORD PTR divisor
	call	setTimer
	sub	ax,ax
	mov	WORD PTR fmData,ax
	popf
	mov	WORD PTR dacIdle,0
	clc
	ret
vocDataMore:
	mov	bx,WORD PTR es:[di+1]
	sub	bx,2
	mov	WORD PTR remainLo,bx
	mov	bh,0
	mov	bl,BYTE PTR es:[di+3]
	sbb	bl,0
	mov	WORD PTR remainHi,bx
	mov	bx,WORD PTR remainLo
	mov	dx,WORD PTR remainHi
	mov	WORD PTR dataLenLo,bx
	mov	WORD PTR dataLenHi,dx
	ror	dx,1
	ror	dx,1
	ror	dx,1
	ror	dx,1
	add	bx,6
	jae	SHORT vocDataAdvance
	add	dx,1000H
vocDataAdvance:
	add	WORD PTR streamLo,bx
	jae	SHORT vocDataHigh
	add	dx,1000H
vocDataHigh:
	add	WORD PTR streamHi,dx
	push	ax
	mov	ax,WORD PTR streamLo
	mov	dx,WORD PTR streamHi
	call	normalizePtr
	mov	WORD PTR streamLo,ax
	mov	WORD PTR streamHi,dx
	pop	ax
	mov	bx,1
vocDataCompare:
	cmp	ax,WORD PTR intRate
	jbe	SHORT vocDataFirst
	shr	ax,1
	shl	bx,1
	jmp	SHORT vocDataCompare
vocDataFirst:
	cmp	BYTE PTR outputMode,0
	je	SHORT vocDataUpdate
	shl	bx,1
vocDataUpdate:
	mov	WORD PTR samplePos,bx
	add	WORD PTR voiceOfs,6
	jae	SHORT vocDataStore
	add	WORD PTR voiceSeg,1000H
vocDataStore:
	mov	WORD PTR fileRate,ax
	push	ax
	mov	ax,0FFFFH
	push	ax
	call	installTimer
	mov	WORD PTR dacIdle,0
	clc
	ret

; Use the settings from the last sound block
vocContinue:
	sub	ax,ax
	mov	WORD PTR silentTicks,ax
	ret

; Count out the quiet interval
vocSilence:
	push	ds
	push	bx
	lds	bx,DWORD PTR voiceOfs
	mov	ax,WORD PTR [bx+4]
	pop	bx
	pop	ds
	mov	WORD PTR silentTicks,ax
	call	advanceBlock
	stc
	ret

; Save the voice marker
vocMarker:
	push	ds
	push	bx
	lds	bx,DWORD PTR voiceOfs
	mov	ax,WORD PTR [bx+4]
	pop	bx
	pop	ds
	call	setMarker
	call	advanceBlock
	stc
	ret

; Pass over a text block
vocText:	call	advanceBlock
	stc
	ret

; Remember where to start the repeat
vocRepeat:
	push	ds
	push	bx
	lds	bx,DWORD PTR voiceOfs
	mov	ax,WORD PTR [bx+4]
	pop	bx
	pop	ds
	mov	WORD PTR loopCount,ax
	call	advanceBlock
	mov	ax,WORD PTR voiceOfs
	mov	dx,WORD PTR voiceSeg
	mov	WORD PTR repeatOfs,ax
	mov	WORD PTR repeatSeg,dx
	mov	WORD PTR inLoop,1
	stc
	ret

; Repeat the group until the count runs out
vocLoop:	cmp	WORD PTR loopCount,0
	je	SHORT vocLoopRepeat
	mov	ax,WORD PTR repeatOfs
	mov	dx,WORD PTR repeatSeg
	mov	WORD PTR voiceOfs,ax
	mov	WORD PTR voiceSeg,dx
vocLoopRepeat:
	cmp	WORD PTR loopCount,-1
	je	SHORT vocLoopDone
	dec	WORD PTR loopCount
	jmp	SHORT vocLoopDone
	mov	WORD PTR inLoop,0
	call	advanceBlock
vocLoopDone:
	stc
	ret

; Step over the block heading and data
advanceBlock:
	push	ax
	push	bx
	push	dx
	sub	dh,dh
	push	ds
	lds	bx,DWORD PTR voiceOfs
	mov	ax,WORD PTR [bx+1]
	mov	dl,BYTE PTR [bx+3]
	pop	ds
	add	ax,4
	adc	dx,0
	add	ax,WORD PTR voiceOfs
	adc	dx,0
	ror	dx,1
	ror	dx,1
	ror	dx,1
	ror	dx,1
	add	dx,WORD PTR voiceSeg
	mov	bx,ax
	shr	bx,1
	shr	bx,1
	shr	bx,1
	shr	bx,1
	add	dx,bx
	and	ax,0FH
	mov	WORD PTR voiceSeg,dx
	mov	WORD PTR voiceOfs,ax
	pop	dx
	pop	bx
	pop	ax
	ret

; Time the speaker counter
speakerTest:
	in	al,61H
	push	ax
	mov	WORD PTR fmIndex,0
	or	al,1
	and	al,0FDH
	out	61H,al
	mov	al,0B6H
	out	43H,al
	jmp	SHORT speakerTestStart
speakerTestStart:
	xor	al,al
	out	42H,al
	jmp	SHORT speakerTestWrite
speakerTestWrite:
	out	42H,al
	jmp	SHORT speakerTestTime
speakerTestTime:
	mov	cx,10H
speakerTestOuter:
	push	cx
	cli
	mov	al,80H
	out	43H,al
	in	al,42H
	mov	bl,al
	in	al,42H
	mov	bh,al
	mov	cx,100H
speakerTestInner:
	loop	speakerTestInner
	mov	al,80H
	out	43H,al
	in	al,42H
	mov	dl,al
	in	al,42H
	mov	dh,al
	sti
	sub	bx,dx
	add	WORD PTR fmIndex,bx
	pop	cx
	loop	speakerTestOuter
	mov	bx,WORD PTR fmIndex
	shr	bx,1
	shr	bx,1
	shr	bx,1
	shr	bx,1
	cmp	bx,0A28H
	jle	SHORT speakerTestResult
	mov	bx,0A28H
speakerTestResult:
	mov	dx,0
	mov	ax,5140H
	div	bx
	inc	ax
	mov	ah,0
	mov	WORD PTR tuneCount,ax
	shr	ax,1
	shr	ax,1
	shr	ax,1
	inc	ax
	mov	ah,0
	mov	WORD PTR ioDelay,ax
	pop	ax
	out	61H,al
	ret

; Set up the clock for sample output
installTimer:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+4]
	cmp	ax,0FFFFH
	je	SHORT installTimerRate
	mov	WORD PTR fmCount,ax
installTimerRate:
	mov	ax,WORD PTR [bp+6]
	cmp	ax,0FA0H
	ja	SHORT installTimerLimit
	mov	ax,0FA0H
installTimerLimit:
	cmp	ax,5DC0H
	jb	SHORT installTimerSet
	mov	ax,5DC0H
installTimerSet:
	mov	WORD PTR fmStep,ax
	pushf
	cli
	mov	dx,12H
	mov	ax,34DCH
	div	WORD PTR fmStep
	mov	dx,1
	push	dx
	push	ax
	call	setTimer
	sub	ax,ax
	mov	WORD PTR fmData,ax
	popf
	pop	ds
	pop	bp
	ret	4

; Put the clock back on exit
removeTimer:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+4]
	cmp	ax,2
	jbe	SHORT removeTimerReset
	mov	ax,2
removeTimerReset:
	mov	WORD PTR fmChannel,ax
	sub	ax,ax
	mov	BYTE PTR fmValue,al
	pop	ds
	pop	bp
	ret	2

; Install our clock vector
setTimer:
	push	bp
	mov	bp,sp
	push	bx
	push	dx
	push	es
	cmp	WORD PTR [bp+6],0
	je	SHORT setTimerClear
	mov	ax,WORD PTR fmAddr
	or	ax,WORD PTR fmSegment
	jne	SHORT setTimerRate
	sub	ax,ax
	call	restoreTimer
	mov	WORD PTR fmDelay,ax
	mov	WORD PTR fmPhase,ax
	mov	WORD PTR fmTicks,ax
	inc	ax
	mov	WORD PTR fmMode,ax
	mov	ax,3508H
	int	21H
	mov	WORD PTR fmAddr,bx
	mov	WORD PTR fmSegment,es
	push	ds
	mov	ax,2508H
	mov	dx,1FC0H
	mov	bx,cs
	mov	ds,bx
	int	21H
	pop	ds
setTimerRate:
	mov	ax,WORD PTR [bp+4]
	sub	ax,WORD PTR mixTotal
	mov	WORD PTR mixTotal,0
	pushf
	cli
	mov	WORD PTR fmDelay,ax
	cmp	ax,1
	mov	WORD PTR fmMode,0
	adc	WORD PTR fmMode,0
	call	restoreTimer
	popf
setTimerRestore:
	pop	es
	pop	dx
	pop	bx
	pop	bp
	ret	4
setTimerClear:
	mov	WORD PTR mixTotal,0
	mov	ax,WORD PTR fmAddr
	or	ax,WORD PTR fmSegment
	je	setTimerRestore
	sub	ax,ax
	call	restoreTimer
	push	ds
	mov	ax,2508H
	lds	dx,DWORD PTR fmAddr
	int	21H
	pop	ds
	sub	ax,ax
	mov	WORD PTR fmAddr,ax
	mov	WORD PTR fmSegment,ax
	jmp	SHORT setTimerRestore

; Allow for the regular BIOS tick
restoreTimer:
	push	ax
	mov	al,36H
	out	43H,al
	pop	ax
	out	40H,al
	xchg	ah,al
	out	40H,al
	xchg	ah,al
	ret
	push	ax
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	BYTE PTR fmValue,0
	cmp	WORD PTR fmChannel,2
	jae	SHORT restoreTimerVector
	mov	ax,WORD PTR fmDelay
	add	WORD PTR fmPhase,ax
	mov	ax,WORD PTR fmMode
	adc	ax,0
	mov	BYTE PTR fmValue,al
	cmp	WORD PTR fmChannel,1
	jae	SHORT restoreTimerVector
	cmp	WORD PTR fmTicks,0
	jne	SHORT restoreTimerSend
	cmp	BYTE PTR fmValue,0
	je	SHORT restoreTimerAck
	pushf
	call	DWORD PTR fmAddr
	mov	BYTE PTR fmValue,0
	jmp	SHORT restoreTimerVector
restoreTimerAck:
	mov	al,20H
	out	20H,al
	sti
restoreTimerVector:
	mov	ax,WORD PTR dacIdle
	and	ax,WORD PTR modIdle
	or	ax,WORD PTR dacPaused
	jne	SHORT restoreTimerCheck
	cmp	WORD PTR fmTicks,0
	jne	SHORT restoreTimerSend
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	push	bp
	cld
	inc	WORD PTR fmTicks
	call	WORD PTR fmProcPtr
	dec	WORD PTR fmTicks
	pop	bp
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
restoreTimerCheck:
	cmp	BYTE PTR fmValue,0
	jne	SHORT restoreTimerChain
restoreTimerSend:
	mov	al,20H
	out	20H,al
	pop	ds
	pop	ax
	iret
restoreTimerChain:
	pushf
	call	DWORD PTR fmAddr
	mov	BYTE PTR fmValue,0
	pop	ds
	pop	ax
	iret

; Switch the board speaker on or off
SetSpeakerSB:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	sub	ax,ax
	cmp	WORD PTR [bp+6],ax
	je	SHORT SetSpeakerSBSet
	inc	ax
SetSpeakerSBSet:
	call	switchSpeaker
	pop	ds
	pop	bp
	retf	2

; Read a mixer setting
GetMixerRegSBP:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	call	checkMixer
	mov	ax,0DCH
	stc
	jne	SHORT GetMixerRegSBPDone
	mov	al,BYTE PTR [bp+6]
	call	readMixer
	sub	ah,ah
	clc
GetMixerRegSBPDone:
	pop	ds
	pop	bp
	retf	2

; Return the board settings
GetDacSB:
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	sub	ax,ax
	cmp	WORD PTR sbActive,0
	jne	SHORT GetDacSBReady
	mov	dx,WORD PTR sbBase
	add	dx,0CH
	mov	al,20H
	call	waitDSP
	jb	SHORT GetDacSBError
	call	getDSP
	xor	al,80H
	cbw
GetDacSBReady:
	clc
GetDacSBDone:
	pop	ds
	retf
GetDacSBError:
	mov	ax,0DCH
	stc
	jmp	SHORT GetDacSBDone

; Wait until the DSP will accept a command
waitDSP:	push	cx
	mov	ah,al
	mov	cx,200H
waitDSPBusy:
	in	al,dx
	or	al,al
	jns	SHORT waitDSPReady
	loop	waitDSPBusy
	stc
	pop	cx
	ret
waitDSPReady:
	mov	al,ah
	out	dx,al
	clc
	pop	cx
	ret

; Wait for a reply from the board
readDSP:	push	cx
	push	dx
	mov	dx,WORD PTR sbBase
	add	dl,0EH
	mov	cx,200H
readDSPPoll:
	in	al,dx
	or	al,al
	js	SHORT readDSPReady
	loop	readDSPPoll
	stc
	pop	dx
	pop	cx
	ret
readDSPReady:
	sub	dl,4
	in	al,dx
	clc
	pop	dx
	pop	cx
	ret

; Write to the DSP command port
writeDSP:
	mov	ah,al
writeDSPPoll:
	in	al,dx
	or	al,al
	js	writeDSPPoll
	mov	al,ah
	out	dx,al
	ret

; Fetch the reply at the data port
getDSP:	push	dx
	mov	dx,WORD PTR sbBase
	add	dl,0EH
getDSPPoll:
	in	al,dx
	or	al,al
	jns	getDSPPoll
	sub	dl,4
	in	al,dx
	pop	dx
	ret

; Pulse reset and wait for the board to answer
resetDSP:
	push	cx
	mov	dx,WORD PTR sbBase
	add	dl,6
	mov	al,1
	out	dx,al
	mov	cx,0AH
resetDSPDelay:
	in	al,dx
	loop	resetDSPDelay
	sub	al,al
	out	dx,al
	mov	cx,0AH
resetDSPRead:
	call	readDSP
	cmp	al,0AAH
	loopne	resetDSPRead
	jcxz	resetDSPFail
	sub	ax,ax
	pop	cx
	ret
resetDSPFail:
	mov	ax,2
	stc
	pop	cx
	ret

; Check the response from the DSP
testDSP:	mov	dx,WORD PTR sbBase
	add	dx,0CH
	mov	al,0E0H
	call	waitDSP
	jb	SHORT testDSPError
	mov	al,0AAH
	call	waitDSP
	jb	SHORT testDSPError
	call	readDSP
	jb	SHORT testDSPError
	cmp	al,55H
	jne	SHORT testDSPError
	sub	ax,ax
	ret
testDSPError:
	mov	ax,2
	stc
	ret

; Check the interrupt selection
detectIRQ:
	mov	WORD PTR sbStatus,0
	mov	ax,2358H
	call	hookIRQ
	mov	dx,DGROUP
	mov	ax,OFFSET DGROUP:irqVector
	call	linearAddr
	sub	cx,cx
	mov	dh,48H
	call	setDMA
	mov	dx,WORD PTR sbBase
	add	dx,0CH
	mov	al,40H
	call	writeDSP
	mov	al,64H
	call	writeDSP
	mov	al,14H
	call	writeDSP
	sub	al,al
	call	writeDSP
	sub	al,al
	call	writeDSP
	mov	cx,0FFFFH
	sub	ax,ax
detectIRQCheck:
	cmp	WORD PTR sbStatus,ax
	loope	detectIRQCheck
	jcxz	detectIRQTest
	call	unhookIRQ
	sub	ax,ax
	ret
detectIRQTest:
	call	unhookIRQ
	mov	ax,3
	stc
	ret

; Get the major and minor DSP numbers
dspVersionNo:
	mov	al,0E1H
	call	writeDSP
	call	getDSP
	mov	ah,al
	call	getDSP
	mov	WORD PTR dspVersion,ax
	cmp	ax,103H
	jb	SHORT dspVersionNoError
	push	bx
	mov	bx,0D486H
	cmp	ah,2
	jbe	SHORT dspVersionNoSave
	mov	bx,0EA01H
dspVersionNoSave:
	mov	WORD PTR transferSize,bx
	pop	bx
	sub	ax,ax
	ret
dspVersionNoError:
	mov	ax,1
	stc
	ret

; Wait for the command port with a time limit
sendDSP:	pushf
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	mov	cx,0FFFFH
sendDSPWait:
	sti
	cmp	WORD PTR sbActive,0
	je	SHORT sendDSPDone
	cli
	in	al,dx
	or	al,al
	js	SHORT sendDSPPoll
	loop	sendDSPWait
	jmp	SHORT sendDSPDone
sendDSPPoll:
	in	al,dx
	or	al,al
	js	sendDSPPoll
	mov	al,0D0H
	out	dx,al
sendDSPDone:
	popf
	clc
	ret

; Select the DMA controller registers
setDMA:	push	bx
	mov	bx,ax
	mov	al,BYTE PTR sbDMA
	or	al,4
	out	0AH,al
	sub	al,al
	out	0CH,al
	mov	al,BYTE PTR sbDMA
	or	al,dh
	out	0BH,al
	mov	al,bl
	push	dx
	mov	dx,WORD PTR dmaAddrReg
	out	dx,al
	mov	al,bh
	out	dx,al
	mov	al,cl
	inc	dx
	out	dx,al
	mov	al,ch
	out	dx,al
	pop	dx
	mov	al,dl
	mov	dx,WORD PTR dmaPageReg
	out	dx,al
	mov	al,BYTE PTR sbDMA
	out	0AH,al
	clc
	pop	bx
	ret

; Set the page port for this channel
dmaPagePort:
	push	dx
	mov	dx,87H
	or	ax,ax
	je	SHORT dmaPagePortSet
	mov	dx,83H
	cmp	ax,1
	je	SHORT dmaPagePortSet
	mov	dx,82H
dmaPagePortSet:
	mov	WORD PTR dmaPageReg,dx
	shl	ax,1
	mov	WORD PTR dmaAddrReg,ax
	inc	ax
	mov	WORD PTR dmaCountReg,ax
	clc
	pop	dx
	ret

; Convert the far address to a DMA address
linearAddr:
	push	cx
	mov	cl,4
	rol	dx,cl
	mov	cx,dx
	and	dx,0FH
	and	cx,-10H
	add	ax,cx
	adc	dx,0
	pop	cx
	clc
	ret

; Allow for a carry into the next page
addOffset:
	mov	dx,WORD PTR sbDataSeg
	add	ax,WORD PTR sbDataOfs
	jae	SHORT addOffsetDone
	add	dh,10H
addOffsetDone:
	ret

; Load the starting address
loadAddr:
	push	ds
	push	si
	sub	dx,dx
	lds	si,DWORD PTR sbDataOfs
	mov	ax,WORD PTR [si+1]
	mov	dl,BYTE PTR [si+3]
	pop	si
	pop	ds
	ret

; Save the vector and enable the board interrupt
hookIRQ:	pushf
	cmp	BYTE PTR sbHook,0
	jne	SHORT hookIRQDone
	push	bx
	push	cx
	push	dx
	mov	dx,ax
	mov	al,BYTE PTR sbIRQ
	test	al,8
	je	SHORT hookIRQMaster
	and	al,7
	add	al,70H
	jmp	SHORT hookIRQVector

; the first eight interrupts start at vector 8
hookIRQMaster:
	add	al,8
hookIRQVector:
	cbw
	shl	ax,1
	shl	ax,1
	mov	bx,ax
	cli
	push	es
	sub	ax,ax
	mov	es,ax
	mov	ax,WORD PTR es:[bx]
	mov	WORD PTR savedMask,ax
	mov	WORD PTR es:[bx],dx
	mov	ax,WORD PTR es:[bx+2]
	mov	WORD PTR savedMode,ax
	mov	WORD PTR es:[bx+2],cs
	pop	es
	mov	dx,21H
	test	BYTE PTR sbIRQ,8
	je	SHORT hookIRQMask
	in	al,21H
	mov	BYTE PTR savedPack,al
	and	al,0FBH
	out	21H,al
	mov	dx,0A1H
hookIRQMask:
	mov	cl,BYTE PTR sbIRQ
	and	cl,7
	mov	ah,1
	shl	ah,cl
	not	ah
	in	al,dx
	mov	BYTE PTR savedTime,al
	and	al,ah
	out	dx,al
	mov	BYTE PTR sbHook,1
	pop	dx
	pop	cx
	pop	bx
hookIRQDone:
	popf
	clc
	ret

; Put back the interrupt mask and vector
unhookIRQ:
	pushf
	push	bx
	push	dx
	mov	BYTE PTR sbHook,0
	mov	al,BYTE PTR sbIRQ
	test	al,8
	je	SHORT unhookIRQMaster
	and	al,7
	add	al,70H
	jmp	SHORT unhookIRQVector
unhookIRQMaster:
	add	al,8
unhookIRQVector:
	cbw
	shl	ax,1
	shl	ax,1
	mov	bx,ax
	cli
	push	es
	sub	ax,ax
	mov	es,ax
	mov	ax,WORD PTR savedMask
	mov	WORD PTR es:[bx],ax
	mov	ax,WORD PTR savedMode
	mov	WORD PTR es:[bx+2],ax
	pop	es
	mov	dx,21H
	test	BYTE PTR sbIRQ,8
	je	SHORT unhookIRQMask
	mov	al,BYTE PTR savedPack
	out	21H,al
	mov	dx,0A1H
unhookIRQMask:
	mov	al,BYTE PTR savedTime
	out	dx,al
	pop	dx
	pop	bx
	popf
	clc
	ret
	push	ds
	push	ax
	push	dx
	mov	ax,DGROUP
	mov	ds,ax
	mov	al,20H
	test	WORD PTR sbIRQ,8
	je	SHORT ackSlave
	out	0A0H,al

; acknowledge both controllers for a high interrupt
ackSlave:
	out	20H,al
	mov	dx,WORD PTR sbBase
	add	dx,0EH
	in	al,dx
	mov	WORD PTR sbStatus,1
	pop	dx
	pop	ax
	pop	ds
	iret
	push	ds
	push	es
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	bp
	sti
	cld
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	mov	dx,WORD PTR sbBase
	add	dl,0EH
	in	al,dx
	mov	WORD PTR dmaActive,0
	mov	al,20H
	test	WORD PTR sbIRQ,8
	je	SHORT ackMaster
	out	0A0H,al
ackMaster:
	out	20H,al
	mov	ax,WORD PTR dmaLeftLo
	or	ax,WORD PTR dmaLeftHi
	jne	SHORT irqNext
	call	nextSBBlock
	call	nextTransfer
	cmp	BYTE PTR sbBusy,0
	je	SHORT irqDone
	call	disableDMA
	mov	WORD PTR mixCount,0
	jmp	SHORT irqDone
irqNext:	call	dmaOutput
irqDone:	pop	bp
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	pop	ds
	iret
	push	ds
	push	es
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	bp
	cld
	sti
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	mov	dx,WORD PTR sbBase
	add	dl,0EH
	in	al,dx
	mov	WORD PTR dmaActive,0
	mov	al,20H
	test	WORD PTR sbBase,8
	je	SHORT recAck
	out	0A0H,al
recAck:	out	20H,al
	mov	ax,WORD PTR dmaLeftLo
	or	ax,WORD PTR dmaLeftHi
	jne	SHORT recNext
	call	disableDMA
	jmp	SHORT recDone
recNext:	call	dmaInput
recDone:	pop	bp
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	pop	ds
	iret

; Keep track of the marker for the calling program
setMarker:
	push	ds
	push	bx
	lds	bx,DWORD PTR sbBlockOfs
	mov	WORD PTR [bx],ax
	pop	bx
	pop	ds
	ret

; Set up a new sound block
startBlock:
	push	ds
	push	dx
	push	si
	cmp	WORD PTR soundHandle,1
	jne	SHORT startBlockData
	mov	ax,WORD PTR moveSizeLo
	mov	dx,WORD PTR moveSizeHi
	sub	ax,WORD PTR moveBaseLo
	sbb	dx,WORD PTR moveBaseHi
	mov	WORD PTR movedLo,ax
	mov	WORD PTR movedHi,dx
	mov	WORD PTR xmsSrcOfs,ax
	mov	WORD PTR xmsSrcSeg,dx
	mov	WORD PTR xmsLenLo,8
	mov	WORD PTR xmsLenHi,0
	mov	ax,WORD PTR soundSeg
	mov	WORD PTR xmsSrc,ax
	mov	WORD PTR xmsDst,0
	mov	WORD PTR xmsDstOfs,OFFSET DGROUP:moveRecord
	mov	WORD PTR xmsDstSeg,ds
	mov	si,OFFSET DGROUP:xmsLenLo
	mov	ah,0BH
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	SHORT startBlockActive
startBlockData:
	lds	si,DWORD PTR sbDataOfs
	mov	al,BYTE PTR [si]
startBlockReady:
	pop	si
	pop	dx
	pop	ds
	ret
startBlockActive:
	mov	BYTE PTR sbBusy,1
	jmp	SHORT startBlockReady

; Select the DSP time constant
adjustRate:
	mov	cx,ax
	cmp	WORD PTR soundHandle,1
	jne	SHORT adjustRateSet
	mov	dx,WORD PTR moveSizeHi
	add	ax,WORD PTR moveSizeLo
	adc	dx,0
	jmp	SHORT adjustRateClock
adjustRateSet:
	call	addOffset
	call	linearAddr
adjustRateClock:
	mov	BYTE PTR dmaPage,dl
	mov	WORD PTR dmaOffset,ax
	call	loadAddr
	sub	cx,4
	sub	ax,cx
	sbb	dx,0
	mov	WORD PTR dmaLeftLo,ax
	mov	WORD PTR dmaLeftHi,dx
	sub	ax,1
	sbb	dx,0
	add	ax,WORD PTR dmaOffset
	adc	dl,BYTE PTR dmaPage
	mov	WORD PTR sbRepeats,ax
	sub	dl,BYTE PTR dmaPage
	mov	BYTE PTR pagesLeft,dl
	ret

; Save the rate for this transfer
startTransfer:
	cmp	WORD PTR soundHandle,1
	je	SHORT startTransferSave
	call	linearAddr
startTransferSave:
	mov	BYTE PTR dmaPage,dl
	mov	WORD PTR dmaOffset,ax
	add	ax,WORD PTR dmaLeftLo
	adc	dx,WORD PTR dmaLeftHi
	sub	ax,1
	sbb	dx,0
	mov	WORD PTR sbRepeats,ax
	sub	dl,BYTE PTR dmaPage
	mov	BYTE PTR pagesLeft,dl
	ret

; Split playback at DMA page boundaries
dmaOutput:
	mov	cx,0FFFFH
	cmp	BYTE PTR pagesLeft,0
	jne	SHORT dmaOutputShort
	inc	BYTE PTR pagesLeft
	mov	cx,WORD PTR sbRepeats

; only the remainder of this page can go at once
dmaOutputShort:
	sub	cx,WORD PTR dmaOffset
	mov	WORD PTR dmaCount,cx
	inc	cx
	je	SHORT dmaOutputNext
	sub	WORD PTR dmaLeftLo,cx
	sbb	WORD PTR dmaLeftHi,0
	jmp	SHORT dmaOutputBlock
dmaOutputNext:
	dec	WORD PTR dmaLeftHi
dmaOutputBlock:
	mov	dh,48H
	mov	dl,BYTE PTR dmaPage
	mov	ax,WORD PTR dmaOffset
	mov	cx,WORD PTR dmaCount
	call	setDMA
	mov	WORD PTR dmaActive,1
	dec	BYTE PTR pagesLeft
	inc	BYTE PTR dmaPage
	mov	WORD PTR dmaOffset,0
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	cmp	BYTE PTR highSpeed,1
	jne	SHORT dmaOutputMode
	mov	al,48H
	jmp	SHORT dmaOutputSubmit
dmaOutputMode:
	mov	al,BYTE PTR ackPort
dmaOutputSubmit:
	call	writeDSP
	mov	al,cl
	call	writeDSP
	mov	al,ch
	call	writeDSP
	cmp	BYTE PTR highSpeed,1
	jne	SHORT dmaOutputDone
	mov	al,91H
	call	writeDSP
dmaOutputDone:
	ret

; Mask the DMA channel before changing it
disableDMA:
	mov	al,BYTE PTR sbDMA
	or	al,4
	out	0AH,al
	mov	WORD PTR dacIdle,1
	cmp	WORD PTR modIdle,0
	jne	SHORT disableDMAStop
	jmp	NEAR PTR disableDMAReady
disableDMAStop:
	call	unhookIRQ
	cmp	WORD PTR sbActive,2
	jne	SHORT disableDMAFormat
	cmp	BYTE PTR proMixer,1
	jne	SHORT disableDMAPort
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	mov	al,0A0H
	call	writeDSP
disableDMAPort:
	mov	dx,WORD PTR dmaCountReg
	in	al,dx
	mov	ah,al
	in	al,dx
	xchg	ah,al
	inc	ax
	push	ds
	lds	bx,DWORD PTR recOfs
	sub	WORD PTR [bx+1],ax
	sbb	BYTE PTR [bx+3],0
	add	WORD PTR [bx+1],2
	adc	BYTE PTR [bx+3],0
	pop	ds
	cmp	WORD PTR soundHandle,1
	jne	SHORT disableDMASave
	jmp	NEAR PTR disableDMAError
disableDMASave:
	push	ds
	lds	bx,DWORD PTR recOfs
	mov	dx,ds
	mov	ax,bx
	call	linearAddr
	add	ax,4
	adc	dx,0
	add	ax,WORD PTR [bx+1]
	adc	dl,BYTE PTR [bx+3]
	ror	dx,1
	ror	dx,1
	ror	dx,1
	ror	dx,1
	mov	ds,dx
	mov	bx,ax
	mov	BYTE PTR [bx],0
	pop	ds
	jmp	SHORT disableDMAClear
disableDMAFormat:
	cmp	WORD PTR soundHandle,1
	jne	SHORT disableDMAClear
disableDMACommand:
	mov	ah,6
	call	DWORD PTR xmsEntry
	mov	ah,0DH
	mov	dx,WORD PTR soundSeg
	call	DWORD PTR xmsEntry
	sub	ax,ax
	push	ax
	push	ax
	push	ax
	push	ax
	dec	ax
	push	ax
	push	WORD PTR soundSeg
	jmp	SHORT disableDMAMode
disableDMAClear:
	sub	ax,ax
	push	ax
	push	ax
	push	WORD PTR recSeg
	push	WORD PTR recOfs
	mov	ax,0FFFFH
	push	ax
	inc	ax
	push	ax
disableDMAMode:
	cmp	WORD PTR sbActive,2
	jne	SHORT disableDMARestore
	FCALL	StoreDac
	jmp	SHORT disableDMAReady
disableDMARestore:
	add	sp,0CH
disableDMAReady:
	sub	ax,ax
	mov	WORD PTR sbActive,ax
	mov	WORD PTR sbSpeed,ax
	mov	WORD PTR sampleClock,ax
	call	setMarker
	mov	dx,WORD PTR sbBase
	add	dl,0EH
	in	al,dx
	ret
disableDMAError:
	mov	dx,6
	call	setupRecord
	push	ds
	sub	dx,dx
	lds	bx,DWORD PTR recOfs
	mov	BYTE PTR [bx],dl
	mov	ax,WORD PTR [bx+1]
	mov	dl,BYTE PTR [bx+3]
	pop	ds
	add	ax,4
	adc	dx,0
	add	WORD PTR movedLo,ax
	adc	WORD PTR movedHi,dx
	mov	dx,2
	call	setupRecord
	jmp	NEAR PTR disableDMACommand

; Prepare the board for input
setupRecord:
	push	si
	mov	WORD PTR xmsLenLo,dx
	mov	WORD PTR xmsLenHi,0
	mov	WORD PTR xmsSrc,0
	mov	WORD PTR xmsSrcOfs,OFFSET DGROUP:moveRecord
	mov	WORD PTR xmsSrcSeg,ds
	mov	ax,WORD PTR soundSeg
	mov	WORD PTR xmsDst,ax
	mov	ax,WORD PTR movedLo
	mov	WORD PTR xmsDstOfs,ax
	mov	ax,WORD PTR movedHi
	mov	WORD PTR xmsDstSeg,ax
	mov	si,OFFSET DGROUP:xmsLenLo
	mov	ah,0BH
	call	DWORD PTR xmsEntry
	pop	si
	ret

; Split the recording at DMA page boundaries
dmaInput:
	mov	cx,0FFFFH
	cmp	BYTE PTR pagesLeft,0
	jne	SHORT dmaInputShort
	inc	BYTE PTR pagesLeft
	mov	cx,WORD PTR sbRepeats
dmaInputShort:
	sub	cx,WORD PTR dmaOffset
	mov	WORD PTR dmaCount,cx
	inc	cx
	je	SHORT dmaInputNext
	sub	WORD PTR dmaLeftLo,cx
	sbb	WORD PTR dmaLeftHi,0
	push	ds
	push	bx
	lds	bx,DWORD PTR recOfs
	add	WORD PTR [bx+1],cx
	adc	BYTE PTR [bx+3],0
	pop	bx
	pop	ds
	jmp	SHORT dmaInputMode
dmaInputNext:
	dec	WORD PTR dmaLeftHi
	push	ds
	push	bx
	lds	bx,DWORD PTR recOfs
	inc	BYTE PTR [bx+3]
	pop	bx
	pop	ds
dmaInputMode:
	mov	dh,44H
	mov	dl,BYTE PTR dmaPage
	mov	ax,WORD PTR dmaOffset
	mov	cx,WORD PTR dmaCount
	call	setDMA
	mov	WORD PTR dmaActive,1
	dec	BYTE PTR pagesLeft
	inc	BYTE PTR dmaPage
	mov	WORD PTR dmaOffset,0
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	cmp	BYTE PTR highSpeed,1
	jne	SHORT dmaInputCommand
	mov	al,48H
	call	writeDSP
	mov	al,cl
	call	writeDSP
	mov	al,ch
	call	writeDSP
	mov	al,99H
	call	writeDSP
	ret
dmaInputCommand:
	mov	al,24H
	call	writeDSP
	mov	al,cl
	call	writeDSP
	mov	al,ch
	call	writeDSP
	ret

; Handle the end of a DMA transfer
nextTransfer:
	cmp	WORD PTR prevIrqSeg,0
	jne	SHORT nextTransferSave
	cmp	WORD PTR prevIrqOfs,0
	je	SHORT nextTransferAdvance
nextTransferSave:
	push	es
	les	bx,DWORD PTR sbDataOfs
	cmp	WORD PTR soundHandle,1
	jne	SHORT nextTransferHandler
	les	bx,DWORD PTR moveSizeLo
nextTransferHandler:
	call	DWORD PTR prevIrqOfs
	pop	es
	jb	SHORT nextTransferFinish
nextTransferAdvance:
	call	startBlock
	cbw
	cmp	ax,8
	ja	SHORT nextTransferFinish
	mov	bx,ax
	mov	WORD PTR sbVersion,ax
	shl	bx,1
	call	WORD PTR sbBlockTable[bx]
	jb	nextTransfer
	ret
nextTransferFinish:
	call	nextSBBlock
	jmp	SHORT nextTransfer

; Pick up the next block in the voice
nextSBBlock:
	push	ax
	push	bx
	push	dx
	sub	dh,dh
	push	ds
	lds	bx,DWORD PTR sbDataOfs
	mov	ax,WORD PTR [bx+1]
	mov	dl,BYTE PTR [bx+3]
	pop	ds
	add	ax,4
	adc	dx,0
	cmp	WORD PTR soundHandle,1
	jne	SHORT nextSBBlockAdvance
	add	WORD PTR moveSizeLo,ax
	adc	WORD PTR moveSizeHi,dx
	pop	dx
	pop	bx
	pop	ax
	ret
nextSBBlockAdvance:
	add	ax,WORD PTR sbDataOfs
	adc	dx,0
	ror	dx,1
	ror	dx,1
	ror	dx,1
	ror	dx,1
	add	dx,WORD PTR sbDataSeg
	mov	bx,ax
	shr	bx,1
	shr	bx,1
	shr	bx,1
	shr	bx,1
	add	dx,bx
	and	ax,0FH
	mov	WORD PTR sbDataSeg,dx
	mov	WORD PTR sbDataOfs,ax
	pop	dx
	pop	bx
	pop	ax
	ret

; Reduce the offset to the last paragraph
normalizePtr:
	push	ax
	shr	ax,1
	shr	ax,1
	shr	ax,1
	shr	ax,1
	add	dx,ax
	pop	ax
	and	ax,0FH
	ret

; Stop at the voice terminator
sbEnd:	cmp	WORD PTR dmaActive,1
	je	SHORT sbEndStop
	mov	WORD PTR sbActive,0
sbEndStop:
	mov	BYTE PTR sbBusy,1
	mov	WORD PTR dacIdle,1
	clc
	ret

; Set the format and begin playback
sbData:	mov	WORD PTR isStereo,0
	cmp	BYTE PTR sbCommand,1
	je	SHORT sbDataStart
	push	es
	push	di
	sub	ax,ax
	les	di,DWORD PTR sbDataOfs
	mov	ah,BYTE PTR es:[di+4]
	mov	WORD PTR maskState,ax
	mov	al,BYTE PTR es:[di+5]
	mov	BYTE PTR dmaMode,al
	pop	di
	pop	es
	sub	ax,ax
	mov	BYTE PTR sbStereo,al
	jmp	SHORT sbDataRate
sbDataStart:
	sub	ax,ax
	mov	BYTE PTR sbCommand,al
	cmp	BYTE PTR sbStereo,1
	jne	SHORT sbDataRate
	inc	ax
	mov	WORD PTR isStereo,ax
sbDataRate:
	call	stereoMode
	push	es
	push	di
	les	di,DWORD PTR sbDataOfs
	mov	ax,WORD PTR es:[di+1]
	sub	ax,2
	mov	dh,0
	mov	dl,BYTE PTR es:[di+3]
	sbb	dl,0
	mov	WORD PTR dataLenLo,ax
	mov	WORD PTR dataLenHi,dx
	pop	di
	pop	es
	mov	ax,WORD PTR maskState
	cmp	ax,WORD PTR transferSize
	jbe	SHORT sbDataSave
	mov	ax,WORD PTR transferSize
	mov	WORD PTR maskState,ax
sbDataSave:
	push	ax
	mov	bx,ax
	neg	bx
	mov	dx,0F42H
	mov	ax,4000H
	div	bx
	cmp	WORD PTR modIdle,0
	je	SHORT sbDataRestore
	mov	WORD PTR fileRate,ax
sbDataRestore:
	pop	ax
	mov	BYTE PTR highSpeed,1
	cmp	ax,0D486H
	ja	SHORT sbDataCount
	sub	bx,bx
	mov	BYTE PTR highSpeed,0
	mov	bl,BYTE PTR dmaMode
	mov	al,BYTE PTR sbModes[bx]
	mov	BYTE PTR ackPort,al
sbDataCount:
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	mov	al,40H
	call	writeDSP
	mov	al,BYTE PTR maskBits
	call	writeDSP
	mov	ax,6
	call	adjustRate
	call	dmaOutput
	cmp	BYTE PTR highSpeed,1
	je	SHORT sbDataReady
	mov	al,BYTE PTR ackPort
	cmp	al,61H
	jb	SHORT sbDataAlign
	cmp	al,67H
	ja	SHORT sbDataAlign
	or	WORD PTR ackPort,8
	jmp	SHORT sbDataReady
sbDataAlign:
	and	WORD PTR ackPort,0FEH
sbDataReady:
	clc
	ret

; Continue with the same format
sbContinue:
	mov	ax,4
	call	adjustRate
	cmp	BYTE PTR highSpeed,1
	je	SHORT sbContinueTransfer
	mov	al,BYTE PTR ackPort
	cmp	al,61H
	jb	SHORT sbContinueAlign
	cmp	al,67H
	ja	SHORT sbContinueAlign
	or	WORD PTR ackPort,8
	jmp	SHORT sbContinueTransfer
sbContinueAlign:
	and	WORD PTR ackPort,0FEH
sbContinueTransfer:
	call	dmaOutput
	clc
	ret

; Handle a silent interval
sbSilence:
	sub	ax,ax
	call	stereoMode
	mov	WORD PTR dmaActive,1
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	mov	al,40H
	call	writeDSP
	push	ds
	push	bx
	lds	bx,DWORD PTR sbDataOfs
	mov	al,BYTE PTR [bx+6]
	call	writeDSP
	mov	ax,WORD PTR [bx+4]
	pop	bx
	pop	ds
	mov	bx,ax
	mov	al,80H
	call	writeDSP
	mov	al,bl
	call	writeDSP
	mov	al,bh
	call	writeDSP
	sub	ax,ax
	mov	WORD PTR dmaLeftLo,ax
	mov	WORD PTR dmaLeftHi,ax
	ret

; Pick up a marker
sbMarker:
	push	ds
	push	bx
	lds	bx,DWORD PTR sbDataOfs
	mov	ax,WORD PTR [bx+4]
	pop	bx
	pop	ds
	call	setMarker
	call	nextSBBlock
	stc
	ret

; Skip the message
sbText:	call	nextSBBlock
	stc
	ret

; Save the count and the address to come back to
sbRepeat:
	push	ds
	push	bx
	lds	bx,DWORD PTR sbDataOfs
	mov	ax,WORD PTR [bx+4]
	pop	bx
	pop	ds
	mov	WORD PTR sampleClock,ax
	call	nextSBBlock
	cmp	WORD PTR soundHandle,1
	je	SHORT sbRepeatGet
	mov	ax,WORD PTR sbDataOfs
	mov	dx,WORD PTR sbDataSeg
	jmp	SHORT sbRepeatSave
sbRepeatGet:
	mov	ax,WORD PTR moveSizeLo
	mov	dx,WORD PTR moveSizeHi
sbRepeatSave:
	mov	WORD PTR sbLoopOfs,ax
	mov	WORD PTR sbLoopSeg,dx
	mov	WORD PTR sbSpeed,1
	stc
	ret

; Go back for another pass
sbLoop:	cmp	WORD PTR sampleClock,0
	je	SHORT sbLoopClear
	mov	ax,WORD PTR sbLoopOfs
	mov	dx,WORD PTR sbLoopSeg
	cmp	WORD PTR soundHandle,1
	je	SHORT sbLoopSet
	mov	WORD PTR sbDataOfs,ax
	mov	WORD PTR sbDataSeg,dx
	jmp	SHORT sbLoopCheck
sbLoopSet:
	mov	WORD PTR moveSizeLo,ax
	mov	WORD PTR moveSizeHi,dx
sbLoopCheck:
	cmp	WORD PTR sampleClock,-1
	je	SHORT sbLoopDone
	dec	WORD PTR sampleClock
	jmp	SHORT sbLoopDone
sbLoopClear:
	mov	WORD PTR sbSpeed,0
	call	nextSBBlock
sbLoopDone:
	stc
	ret

; Dispatch on the block type
decodeSB:
	push	es
	push	di
	les	di,DWORD PTR sbDataOfs
	mov	al,BYTE PTR es:[di+7]
	and	al,1
	mov	BYTE PTR sbStereo,al
	mov	ax,WORD PTR es:[di+4]
	mov	WORD PTR maskState,ax
	mov	al,BYTE PTR es:[di+6]
	mov	BYTE PTR dmaMode,al
	pop	di
	pop	es
	mov	BYTE PTR sbCommand,1
	call	nextSBBlock
	stc
	ret

; Give the mixer time between address and data
readMixer:
	test	WORD PTR memFlags,10H
	jne	SHORT readMixerSave
	push	dx
	mov	dx,WORD PTR sbBase
	add	dx,4
	out	dx,al
	inc	dx
	jmp	SHORT readMixerWait
readMixerWait:
	jmp	SHORT readMixerSet
readMixerSet:
	jmp	SHORT readMixerGet
readMixerGet:
	in	al,dx
	pop	dx
	ret
readMixerSave:
	push	si
	push	bx
	mov	si,OFFSET DGROUP:fmRegisters
	sub	bx,bx
	mov	bl,al
	mov	al,BYTE PTR [bx+si]
	pop	bx
	pop	si
	ret

; Select the register before sending the new setting
writeMixer:
	test	WORD PTR memFlags,10H
	jne	SHORT writeMixerSave
	push	dx
	mov	dx,WORD PTR sbBase
	add	dx,4
	out	dx,al
	mov	al,ah
	inc	dx
	jmp	SHORT writeMixerWait
writeMixerWait:
	jmp	SHORT writeMixerSet
writeMixerSet:
	jmp	SHORT writeMixerSend
writeMixerSend:
	out	dx,al
	pop	dx
	ret
writeMixerSave:
	push	si
	push	bx
	mov	si,OFFSET DGROUP:fmRegisters
	sub	bx,bx
	mov	bl,al
	mov	BYTE PTR [bx+si],ah
	pop	bx
	pop	si
	ret

; Set the left channel
mixerLeft:
	mov	bl,al
	call	readMixer
	and	al,0F0H
	shr	al,1
	shr	al,1
	shr	al,1
	shr	al,1
	mov	ah,al
	mov	al,bl
	ret

; Set the right channel
mixerRight:
	mov	bl,al
	call	readMixer
	and	al,0FH
	mov	ah,al
	mov	al,bl
	ret
	mov	WORD PTR mixGain,1
	push	ax
	push	dx
	mov	al,0EH
	call	readMixer
	mov	BYTE PTR micLevel,al
	mov	dl,1
	and	al,20H
	jne	SHORT mixerRightSave
	dec	dl
mixerRightSave:
	mov	BYTE PTR lineLevel,dl
	mov	ah,BYTE PTR micLevel
	or	ah,20H
	mov	al,0EH
	call	writeMixer
	pop	dx
	pop	ax
	ret

; Set the stereo switch
stereoMode:
	mov	ah,al
	shl	ah,1
	mov	al,0EH
	call	readMixer
	and	al,0FDH
	or	ah,al
	mov	al,0EH
	call	writeMixer
	ret
	mov	BYTE PTR sbStereo,0
	mov	al,0EH
	call	readMixer
	and	al,0DDH
	mov	ah,BYTE PTR lineLevel
	mov	BYTE PTR mixGain,ah
	shl	ah,1
	shl	ah,1
	shl	ah,1
	shl	ah,1
	shl	ah,1
	or	ah,al
	mov	al,0EH
	call	writeMixer
	ret
mixerSetup:
	push	ax
	push	bx
	mov	al,0CH
	call	readMixer
	and	al,0F1H
	mov	bl,al
	mov	ah,BYTE PTR savedRight
	shl	ah,1
	shl	ah,1
	mov	al,BYTE PTR savedLeft
	shl	ax,1
	or	ah,al
	or	ah,bl
	mov	al,0CH
	call	writeMixer
	pop	bx
	pop	ax
	ret
	mov	WORD PTR mixStereo,1
	push	ax
	push	dx
	mov	al,0CH
	call	readMixer
	mov	BYTE PTR micLevel,al
	mov	dl,1
	and	al,20H
	jne	SHORT mixerSetupSave
	dec	dl
mixerSetupSave:
	mov	BYTE PTR cdLevel,dl
	mov	ah,BYTE PTR micLevel
	or	ah,20H
	mov	al,0CH
	call	writeMixer
	pop	dx
	pop	ax
	ret
	mov	al,0CH
	call	readMixer
	and	al,0DFH
	mov	ah,BYTE PTR cdLevel
	mov	BYTE PTR mixStereo,ah
	shl	ah,1
	shl	ah,1
	shl	ah,1
	shl	ah,1
	shl	ah,1
	or	ah,al
	mov	al,0CH
	call	writeMixer
	ret

; Change only the selected bits
maskedMix:
	push	cx
	mov	al,dl
	call	readMixer
	and	al,bl
	mov	cl,bh
	mov	ah,dh
	shl	ah,cl
	or	ah,al
	mov	al,dl
	pop	cx
	ret

; Test for a mixer
checkMixer:
	sub	ax,ax
	cmp	WORD PTR cardType,3
	je	SHORT checkMixerTest
	mov	ax,1
checkMixerTest:
	or	ax,ax
	ret

; Get the current level settings
readLevels:
	call	readMixer
	mov	ah,1
	and	al,20H
	jne	SHORT readLevelsDone
	sub	ah,ah
readLevelsDone:
	ret
	mov	ax,115H
	mov	dx,WORD PTR dspVersion
	ret
	mov	bx,ax
	mov	cl,4
	ror	ax,cl
	cmp	ax,21H
	jb	SHORT readLevelsError
	cmp	ax,26H
	ja	SHORT readLevelsError
	mov	WORD PTR sbBase,bx
	sub	ax,ax
	ret
readLevelsError:
	mov	ax,0FFFFH
	stc
	ret
	cmp	al,0AH
	je	SHORT readLevelsSave
	cmp	al,7
	je	SHORT readLevelsSave
	cmp	al,5
	je	SHORT readLevelsSave
	cmp	al,3
	je	SHORT readLevelsSave
	cmp	al,2
	jne	SHORT readLevelsFail
readLevelsSave:
	mov	BYTE PTR sbIRQ,al
	sub	ax,ax
	ret
readLevelsFail:
	mov	ax,0FFFFH
	stc
	ret

; Reset the card and check the DSP
setupCard:
	mov	ah,30H
	int	21H
	cmp	al,3
	jb	SHORT setupCardSave
	mov	ax,4300H
	int	2FH
	cmp	al,80H
	jne	SHORT setupCardSave
	push	es
	mov	ax,4310H
	int	2FH
	mov	WORD PTR xmsEntry,bx
	mov	WORD PTR xmsEntrySeg,es
	pop	es
	test	BYTE PTR umbMode,1
	je	SHORT setupCardSave
	test	WORD PTR memFlags,20H
	jne	SHORT setupCardSave
	mov	ah,0
	call	DWORD PTR xmsEntry
	cmp	ax,300H
	jae	SHORT setupCardSave
	sub	ax,ax
	mov	WORD PTR xmsEntry,ax
	mov	WORD PTR xmsEntrySeg,ax
setupCardSave:
	mov	WORD PTR sbBlockSeg,ds
	mov	WORD PTR sbBlockOfs,OFFSET DGROUP:irqVector
	mov	ax,WORD PTR sbDMA
	call	dmaPagePort
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	mov	al,0D3H
	call	waitDSP
	mov	cx,0FFFFH
setupCardDelay:
	loop	setupCardDelay
	call	resetDSP
	jb	SHORT setupCardDone
	call	testDSP
	jb	SHORT setupCardDone
	call	dspVersionNo
	jb	SHORT setupCardDone
	call	detectIRQ
	jb	SHORT setupCardDone
	mov	ax,OFFSET DGROUP:moveRecord
	mov	WORD PTR moveBufOfs,ax
	mov	WORD PTR moveBufSeg,ds
	mov	ax,1
	cmp	WORD PTR dspVersion,300H
	jb	SHORT setupCardStore
	mov	al,20H
	call	readMixer
	mov	BYTE PTR micLevel,al
	mov	ax,20H
	call	writeMixer
	mov	al,20H
	call	readMixer
	and	al,0EEH
	je	SHORT setupCardRead
	mov	ax,2
	jmp	SHORT setupCardStore
setupCardRead:
	mov	ah,BYTE PTR micLevel
	mov	al,20H
	call	writeMixer
	mov	ax,0FF26H
	call	writeMixer
	mov	ax,3
setupCardStore:
	mov	WORD PTR cardType,ax
	test	BYTE PTR memFlags,10H
	je	SHORT setupCardSet
	mov	WORD PTR cardType,3
setupCardSet:
	call	setLevels
	mov	al,1
	call	switchSpeaker
	mov	al,0CH
	call	readMixer
	mov	BYTE PTR mixerIn,al
	mov	al,0EH
	call	readMixer
	mov	BYTE PTR mixerOut,al
	sub	ax,ax
setupCardDone:
	ret

; Give the speaker circuit time to settle
switchSpeaker:
	push	ax
	sub	al,al
	call	muteVoice
	pop	ax
	mov	dx,WORD PTR sbBase
	add	dx,0CH
	mov	ah,0D1H
	mov	BYTE PTR speakerOn,al
	or	al,al
	jne	SHORT switchSpeakerSet
	mov	ah,0D3H
switchSpeakerSet:
	mov	al,ah
	call	writeDSP
	mov	cx,3
switchSpeakerWait:
	push	cx
	sub	cx,cx
switchSpeakerDelay:
	loop	switchSpeakerDelay
	pop	cx
	loop	switchSpeakerWait
	mov	al,1
	call	muteVoice
	sub	ax,ax
	ret

; Turn down the voice channel
muteVoice:
	or	al,al
	jne	SHORT muteVoiceLevel
	mov	al,4
	call	readMixer
	mov	BYTE PTR inputLevel,al
	mov	ax,4
	call	writeMixer
	mov	al,0EH
	call	readMixer
	and	al,0FDH
	mov	ah,al
	mov	al,0EH
	call	writeMixer
	ret
muteVoiceLevel:
	mov	ah,BYTE PTR inputLevel
	mov	al,4
	call	writeMixer
	ret
	mov	WORD PTR es:[di],0
	mov	WORD PTR sbBlockSeg,es
	mov	WORD PTR sbBlockOfs,di
	ret

; Set up the board for DMA
prepareSB:
	sub	cx,cx
prepareSBCheck:
	cmp	WORD PTR sbActive,0
	je	SHORT prepareSBActive
	mov	ax,0E0H
	stc
	ret
prepareSBActive:
	mov	WORD PTR sbActive,1
	mov	WORD PTR soundHandle,cx
	dec	cx
	je	SHORT prepareSBSave
	call	normalizePtr
	mov	WORD PTR sbDataSeg,dx
	mov	WORD PTR sbDataOfs,ax
	jmp	SHORT prepareSBReady
prepareSBSave:
	mov	WORD PTR moveSizeLo,ax
	mov	WORD PTR moveSizeHi,dx
prepareSBReady:
	sub	ax,ax
	mov	BYTE PTR sbBusy,al
	mov	WORD PTR sampleClock,ax
	mov	WORD PTR sbSpeed,ax
	mov	WORD PTR dmaActive,ax
	mov	WORD PTR dmaLeftLo,ax
	mov	WORD PTR dmaLeftHi,ax
	call	setMarker
	mov	ax,2380H
	call	hookIRQ
	sub	ax,ax
	mov	WORD PTR dacIdle,ax
	dec	ax
	call	setMarker
	call	nextTransfer
	sub	ax,ax
	cmp	BYTE PTR sbBusy,1
	jne	SHORT prepareSBDone
	call	setMarker
prepareSBDone:
	clc
	ret

; Restore the board settings
releaseSB:
	sub	ax,ax
	cmp	WORD PTR xmsEntrySeg,0
	jne	SHORT releaseSBRestore
releaseSBError:
	mov	ax,0E4H
	stc
	ret
releaseSBRestore:
	mov	WORD PTR soundSeg,dx
	mov	WORD PTR movedLo,ax
	mov	WORD PTR movedHi,ax
	mov	ax,WORD PTR moveBufOfs
	mov	WORD PTR sbDataOfs,ax
	mov	ax,WORD PTR moveBufSeg
	mov	WORD PTR sbDataSeg,ax
	mov	ah,5
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	releaseSBError
	mov	ah,0CH
	mov	dx,WORD PTR soundSeg
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	releaseSBError
	mov	ax,bx
	mov	WORD PTR moveBaseLo,ax
	mov	WORD PTR moveBaseHi,dx
	mov	cx,1
	jmp	NEAR PTR prepareSBCheck

; Start a sound on the Sound Blaster
playSB:	mov	WORD PTR soundHandle,0
playSBCheck:
	cmp	WORD PTR sbActive,0
	je	SHORT playSBSize
playSBBusy:
	mov	ax,0E0H
	stc
	ret
playSBSize:
	or	dx,dx
	jne	SHORT playSBStart
	cmp	ax,0FH
	jbe	playSBBusy
playSBStart:
	mov	WORD PTR sbActive,2
	sub	ax,10H
	sbb	dx,0
	mov	WORD PTR dmaLeftLo,ax
	mov	WORD PTR dmaLeftHi,dx
	mov	dx,0F42H
	mov	ax,4000H
	div	cx
	neg	ax
	cmp	WORD PTR transferSize,ax
	ja	SHORT playSBSave
	mov	ax,WORD PTR transferSize
playSBSave:
	mov	WORD PTR maskState,ax
	mov	BYTE PTR highSpeed,1
	cmp	ax,0D486H
	ja	SHORT playSBRate
	mov	BYTE PTR highSpeed,0
playSBRate:
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	mov	al,40H
	call	writeDSP
	mov	al,BYTE PTR maskBits
	call	writeDSP
	cmp	WORD PTR proMixer,1
	jne	SHORT playSBMode
	mov	al,0A8H
	call	writeDSP
	mov	al,20H
	call	writeDSP
	call	getDSP
playSBMode:
	cmp	WORD PTR soundHandle,1
	jne	SHORT playSBSegment
	mov	ax,WORD PTR moveBufOfs
	mov	dx,WORD PTR moveBufSeg
	mov	WORD PTR recOfs,ax
	mov	WORD PTR recSeg,dx
	mov	ax,6
	mov	bx,WORD PTR proMixer
	or	bl,BYTE PTR highSpeed
	je	SHORT playSBAdvance
	add	ax,8
playSBAdvance:
	add	WORD PTR moveSizeLo,ax
	adc	WORD PTR moveSizeHi,0
	mov	ax,WORD PTR moveSizeLo
	mov	dx,WORD PTR moveSizeHi
	jmp	SHORT playSBSetup
playSBSegment:
	mov	dx,es
	mov	ax,di
	call	normalizePtr
	mov	WORD PTR recOfs,ax
	mov	WORD PTR recSeg,dx
	add	ax,6
	mov	bx,WORD PTR proMixer
	or	bl,BYTE PTR highSpeed
	je	SHORT playSBStore
	add	ax,8
playSBStore:
	mov	WORD PTR sbDataOfs,ax
	mov	WORD PTR sbDataSeg,dx
playSBSetup:
	call	startTransfer
	mov	bx,WORD PTR proMixer
	or	bl,BYTE PTR highSpeed
	je	SHORT playSBCopy
	push	dx
	push	es
	mov	ax,ds
	mov	es,ax
	push	ds
	lds	bx,DWORD PTR recOfs
	mov	BYTE PTR [bx],8
	sub	ax,ax
	mov	WORD PTR [bx+1],4
	mov	BYTE PTR [bx+3],al
	mov	BYTE PTR [bx+6],al
	cmp	WORD PTR es:[OFFSET DGROUP:proMixer],1
	jne	SHORT playSBFormat
	inc	al
playSBFormat:
	mov	BYTE PTR [bx+7],al
	mov	ax,WORD PTR es:[OFFSET DGROUP:maskState]
	mov	WORD PTR [bx+4],ax
	pop	ds
	pop	es
	cmp	WORD PTR soundHandle,1
	jne	SHORT playSBBlock
	mov	dx,8
	call	setupRecord
	add	WORD PTR movedLo,8
	adc	WORD PTR movedHi,0
	jmp	SHORT playSBRestore
playSBBlock:
	mov	ax,WORD PTR recOfs
	mov	dx,WORD PTR recSeg
	call	normalizePtr
	add	ax,8
	mov	WORD PTR recOfs,ax
	mov	WORD PTR recSeg,dx
playSBRestore:
	pop	dx
playSBCopy:
	push	es
	mov	ax,ds
	mov	es,ax
	push	ds
	lds	bx,DWORD PTR recOfs
	mov	BYTE PTR [bx],1
	sub	ax,ax
	mov	WORD PTR [bx+1],ax
	mov	BYTE PTR [bx+3],al
	mov	BYTE PTR [bx+5],al
	mov	al,BYTE PTR es:[OFFSET DGROUP:maskBits]
	mov	BYTE PTR [bx+4],al
	pop	ds
	pop	es
	sub	ax,ax
	mov	WORD PTR dmaActive,ax
	call	setMarker
	call	checkMixer
	jne	SHORT playSBError
	call	mixerSetup
playSBError:
	mov	ax,23DCH
	call	hookIRQ
	sub	ax,ax
	mov	WORD PTR dacIdle,ax
	dec	ax
	call	setMarker
	call	dmaInput
	sub	ax,ax
	ret

; Start recording on the Sound Blaster
recordSB:
	cmp	WORD PTR xmsEntrySeg,0
	jne	SHORT recordSBReady
recordSBBusy:
	mov	ax,0E0H
	stc
	ret
recordSBReady:
	sub	ax,ax
	mov	WORD PTR movedLo,ax
	mov	WORD PTR movedHi,ax
	inc	ax
	mov	WORD PTR soundHandle,ax
	mov	WORD PTR soundSeg,dx
	mov	ah,0CH
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	recordSBBusy
	mov	WORD PTR moveSizeLo,bx
	mov	WORD PTR moveSizeHi,dx
	mov	WORD PTR moveBaseLo,bx
	mov	WORD PTR moveBaseHi,dx
	mov	ah,0EH
	mov	dx,WORD PTR soundSeg
	call	DWORD PTR xmsEntry
	or	ax,ax
	je	recordSBBusy
	mov	ax,400H
	mul	dx
	push	ax
	mov	ah,5
	call	DWORD PTR xmsEntry
	or	ax,ax
	pop	ax
	je	recordSBBusy
	clc
	jmp	NEAR PTR playSBCheck

; End the current transfer
stopDMA:	mov	ax,1
	cmp	WORD PTR sbActive,0
	je	SHORT stopDMADone
	mov	WORD PTR dmaActive,0
	cmp	BYTE PTR highSpeed,1
	jne	SHORT stopDMAStop
	call	resetDSP
stopDMAStop:
	call	sendDSP
	mov	WORD PTR modIdle,1
	call	disableDMA
	sub	ax,ax
stopDMADone:
	ret
	call	stopDMA
	sub	al,al
	call	switchSpeaker
	mov	ah,BYTE PTR mixerIn
	mov	al,0CH
	call	writeMixer
	mov	ah,BYTE PTR mixerOut
	mov	al,0EH
	call	writeMixer
	sub	ax,ax
	ret

; Halt the transfer at the DSP
pauseDMA:
	mov	ax,1
	cmp	WORD PTR sbActive,1
	jne	SHORT pauseDMADone
	cmp	BYTE PTR highSpeed,1
	jne	SHORT pauseDMAStop
	call	resetDSP
	mov	dx,WORD PTR dmaAddrReg
	in	al,dx
	mov	ah,al
	in	al,dx
	xchg	ah,al
	mov	WORD PTR savedRate,ax
	inc	dx
	in	al,dx
	mov	ah,al
	in	al,dx
	xchg	ah,al
	mov	WORD PTR savedSize,ax
	mov	dx,WORD PTR dmaPageReg
	in	al,dx
	mov	BYTE PTR sbFormat,al
	sub	ax,ax
	ret
pauseDMAStop:
	call	sendDSP
	sub	ax,ax
pauseDMADone:
	ret

; Restart after a pause
resumeDMA:
	mov	ax,1
	cmp	WORD PTR sbActive,1
	jne	SHORT resumeDMADone
	cmp	BYTE PTR highSpeed,1
	jne	SHORT resumeDMAPort
	mov	dh,48H
	mov	dl,BYTE PTR sbFormat
	mov	ax,WORD PTR savedRate
	mov	cx,WORD PTR savedSize
	call	setDMA
	mov	dx,WORD PTR sbBase
	add	dx,0CH
	mov	al,48H
	call	writeDSP
	mov	al,cl
	call	writeDSP
	mov	al,ch
	call	writeDSP
	mov	al,91H
	call	writeDSP
	sub	ax,ax
	ret
resumeDMAPort:
	mov	dx,WORD PTR sbBase
	add	dl,0CH
	mov	al,0D4H
	call	writeDSP
	sub	ax,ax
resumeDMADone:
	ret
	mov	bx,ax
	mov	ax,1
	pushf
	cli
	cmp	WORD PTR sbSpeed,0
	je	SHORT resumeDMARestore
	mov	WORD PTR sampleClock,0
	mov	WORD PTR sbSpeed,0
	or	bx,bx
	je	SHORT resumeDMAReady
	cmp	BYTE PTR highSpeed,1
	jne	SHORT resumeDMARestart
	call	resetDSP
	jmp	SHORT resumeDMASend
resumeDMARestart:
	call	sendDSP
resumeDMASend:
	call	nextSBBlock
	call	startBlock
	cmp	al,7
	jne	resumeDMASend
	mov	WORD PTR dmaActive,0
	call	nextSBBlock
	call	nextTransfer
	cmp	BYTE PTR sbBusy,0
	je	SHORT resumeDMAReady
	call	disableDMA
resumeDMAReady:
	sub	ax,ax
resumeDMARestore:
	popf
	ret
	pushf
	cli
	mov	WORD PTR prevIrqSeg,dx
	mov	WORD PTR prevIrqOfs,ax
	popf
	ret
swapVolume:
	xchg	WORD PTR proMixer,ax
	clc
	ret
swapMixer:
	xchg	WORD PTR savedLeft,ax
	call	mixerSetup
	clc
	ret

; Select the requested filter
applyFilter:
	xchg	WORD PTR savedRight,ax
	push	ax
	call	mixerSetup
	mov	al,0CH
	call	readMixer
	and	al,0DFH
	mov	ah,al
	mov	al,0CH
	call	writeMixer
	pop	ax
	clc
	ret
	cmp	ax,1
	jbe	SHORT applyFilterSave
	cmp	ax,3
	je	SHORT applyFilterSave
	mov	ax,0DCH
	stc
	ret
applyFilterSave:
	mov	BYTE PTR sbDMA,al
	call	dmaPagePort
	sub	ax,ax
	ret
	iret

; Check the level before writing the mixer
limitGain:
	cmp	cx,0FH
	jbe	SHORT limitGainCheck
	mov	cx,0FH
limitGainCheck:
	or	ax,ax
	jne	SHORT limitGainNext
	or	dx,dx
	je	SHORT limitGainPair
	call	checkMixer
	jne	SHORT limitGainMin
	cmp	dx,1
	jne	SHORT limitGainLeft
	mov	dh,cl
	xchg	WORD PTR mixVoice,cx
	mov	dl,22H
limitGainLow:
	mov	bl,0FH
	mov	bh,4
	jmp	NEAR PTR limitGainReady
limitGainLeft:
	mov	dh,cl
	xchg	WORD PTR mixMaster,cx
	mov	dl,22H
	jmp	SHORT limitGainMask
limitGainPair:
	mov	dx,cx
	mov	cx,WORD PTR mixMaster
	mov	WORD PTR mixVoice,dx
	mov	WORD PTR mixMaster,dx
	call	checkMixer
	je	SHORT limitGainDefault
limitGainMin:
	mov	dl,2
	mov	dh,BYTE PTR mixMaster
limitGainMask:
	mov	bx,0F0H
	jmp	NEAR PTR limitGainReady
limitGainDefault:
	mov	dl,22H
	mov	dh,BYTE PTR mixMaster
limitGainRight:
	mov	al,dh
	shl	al,1
	shl	al,1
	shl	al,1
	shl	al,1
	or	dh,al
	sub	bx,bx
	jmp	NEAR PTR limitGainReady
limitGainNext:
	dec	ax
	jne	SHORT limitGainLine
	or	dx,dx
	je	SHORT limitGainBoth
	cmp	dx,1
	jne	SHORT limitGainHigh
	mov	dh,cl
	xchg	WORD PTR mixCD,cx
	mov	dl,4
	jmp	SHORT limitGainLow
limitGainHigh:
	mov	dh,cl
	xchg	WORD PTR mixMusic,cx
	mov	dl,4
	jmp	SHORT limitGainMask
limitGainBoth:
	mov	dx,cx
	mov	cx,WORD PTR mixMusic
	mov	WORD PTR mixCD,dx
	mov	WORD PTR mixMusic,dx
	mov	dl,4
	mov	dh,BYTE PTR mixCD
	jmp	SHORT limitGainRight
limitGainLine:
	dec	ax
	jne	SHORT limitGainMic
	cmp	cx,7
	jbe	SHORT limitGainUpper
	mov	cx,7
limitGainUpper:
	mov	dh,cl
	xchg	WORD PTR mixLine,cx
	mov	dl,0AH
	mov	bx,0F0H
	jmp	NEAR PTR limitGainReady
limitGainMic:
	dec	ax
	jne	SHORT limitGainChannel
	or	dx,dx
	je	SHORT limitGainInput
	call	checkMixer
	jne	SHORT limitGainOutput
	cmp	dx,1
	jne	SHORT limitGainStereo
	mov	dh,cl
	xchg	WORD PTR mixSource,cx
	mov	dl,28H
	jmp	NEAR PTR limitGainLow
limitGainStereo:
	mov	dh,cl
	xchg	WORD PTR mixMic,cx
	mov	dl,28H
	jmp	NEAR PTR limitGainMask
limitGainInput:
	mov	dx,cx
	mov	cx,WORD PTR mixMic
	mov	WORD PTR mixSource,dx
	mov	WORD PTR mixMic,dx
	call	checkMixer
	je	SHORT limitGainWrite
limitGainOutput:
	mov	dl,8
	mov	dh,BYTE PTR mixMic
	jmp	NEAR PTR limitGainMask
limitGainWrite:
	mov	dl,28H
	mov	dh,BYTE PTR mixMic
	jmp	NEAR PTR limitGainRight
limitGainChannel:
	call	checkMixer
	jne	SHORT limitGainError
	or	dx,dx
	je	SHORT limitGainSet
	cmp	dx,1
	jne	SHORT limitGainLevels
	mov	dh,cl
	xchg	WORD PTR mixOutFilter,cx
	mov	dl,2EH
	jmp	NEAR PTR limitGainLow
limitGainLevels:
	mov	dh,cl
	xchg	WORD PTR mixInFilter,cx
	mov	dl,2EH
	jmp	NEAR PTR limitGainMask
limitGainSet:
	mov	dx,cx
	mov	cx,WORD PTR mixInFilter
	mov	WORD PTR mixOutFilter,dx
	mov	WORD PTR mixInFilter,dx
	mov	dl,2EH
	mov	dh,BYTE PTR mixOutFilter
	jmp	NEAR PTR limitGainRight
limitGainReady:
	call	maskedMix
	call	writeMixer
	mov	ax,cx
	clc
	ret
limitGainError:
	mov	ax,0DCH
	stc
	ret

; Check the left and right settings
checkLevel:
	mov	bx,ax
	call	checkMixer
	mov	ax,0DCH
	stc
	jne	SHORT checkLevelDone
	or	bx,bx
	je	SHORT checkLevelLeft
	mov	dh,cl
	xchg	WORD PTR mixGain,cx
	mov	dl,0EH
	jmp	SHORT checkLevelMax
checkLevelLeft:
	mov	dh,cl
	xchg	WORD PTR mixStereo,cx
	mov	dl,0CH
checkLevelMax:
	mov	bx,5DFH
	call	maskedMix
	call	writeMixer
	mov	ax,cx
	clc
checkLevelDone:
	ret
	push	es
	push	di
	push	ds
	pop	es
	sub	ax,ax
	call	writeMixer
	call	setLevels
	sub	ax,ax
	pop	di
	pop	es
	ret

; Write the selected level
setLevels:
	call	checkMixer
	jne	SHORT setLevelsMaster
	mov	al,22H
	call	mixerLeft
	mov	BYTE PTR mixVoice,ah
	call	mixerRight
	mov	BYTE PTR mixMaster,ah
	mov	al,28H
	call	mixerLeft
	mov	BYTE PTR mixSource,ah
	call	mixerRight
	mov	BYTE PTR mixMic,ah
	mov	al,2EH
	call	mixerLeft
	mov	BYTE PTR mixOutFilter,ah
	call	mixerRight
	mov	BYTE PTR mixInFilter,ah
	mov	al,0AH
	call	mixerRight
	and	ah,0F7H
	mov	BYTE PTR mixLine,ah
	mov	al,0CH
	call	readLevels
	mov	BYTE PTR mixStereo,ah
	mov	al,0EH
	call	readLevels
	mov	BYTE PTR mixGain,ah
	sub	ax,ax
	ret
setLevelsMaster:
	mov	al,4
	call	mixerLeft
	mov	BYTE PTR mixCD,ah
	call	mixerRight
	mov	BYTE PTR mixMusic,ah
	mov	al,2
	call	mixerRight
	mov	BYTE PTR mixMaster,ah
	mov	al,8
	call	mixerRight
	mov	BYTE PTR mixMic,ah
	mov	al,0AH
	call	mixerRight
	and	ah,0F7H
	mov	BYTE PTR mixLine,ah
	sub	ax,ax
	ret
	push	ax
	push	dx
	call	setLevels
	pop	dx
	pop	ax
	or	ax,ax
	jne	SHORT setLevelsVoice
	call	checkMixer
	mov	ax,WORD PTR mixMaster
	jne	SHORT setLevelsApply
	cmp	dx,1
	jne	SHORT setLevelsApply
	mov	ax,WORD PTR mixVoice
setLevelsApply:
	jmp	SHORT setLevelsReady
setLevelsVoice:
	dec	ax
	jne	SHORT setLevelsMusic
	mov	ax,WORD PTR mixMusic
	cmp	dx,1
	jne	SHORT setLevelsWrite
	mov	ax,WORD PTR mixCD
setLevelsWrite:
	jmp	SHORT setLevelsReady
setLevelsMusic:
	dec	ax
	jne	SHORT setLevelsLine
	mov	ax,WORD PTR mixLine
	jmp	SHORT setLevelsReady
setLevelsLine:
	dec	ax
	jne	SHORT setLevelsSet
	call	checkMixer
	mov	ax,WORD PTR mixMic
	jne	SHORT setLevelsSubmit
	cmp	dx,1
	jne	SHORT setLevelsSubmit
	mov	ax,WORD PTR mixSource
setLevelsSubmit:
	jmp	SHORT setLevelsReady
setLevelsSet:
	call	checkMixer
	mov	ax,WORD PTR mixInFilter
	jne	SHORT setLevelsReady
	cmp	dx,1
	jne	SHORT setLevelsReady
	mov	ax,WORD PTR mixOutFilter
setLevelsReady:
	clc
	ret
	mov	ax,0DCH
	call	checkMixer
	stc
	jne	SHORT setLevelsDone
	or	ax,ax
	mov	ax,WORD PTR mixGain
	jne	SHORT setLevelsDone
	mov	ax,WORD PTR mixStereo
	clc
setLevelsDone:
	ret
	sub	edi,edi
	push	cs
	pop	es
	mov	di,OFFSET notePeriods
	DB	0FH,7			; LOADALL (80386)
	nop
	nop
	nop
	nop

; Three octaves per tuning, followed by two rests
; Fine tune 0 through +7
notePeriods	DW	856,808,762,720,678,640,604,570,538,508
	DW	480,453,428,404,381,360,339,320,302,285
	DW	269,254,240,226,214,202,190,180,170,160
	DW	151,143,135,127,120,113,0,0
	DW	850,802,757,715,674,637,601,567,535,505
	DW	477,450,425,401,379,357,337,318,300,284
	DW	268,253,239,225,213,201,189,179,169,159
	DW	150,142,134,126,119,113,0,0
	DW	844,796,752,709,670,632,597,563,532,502
	DW	474,447,422,398,376,355,335,316,298,282
	DW	266,251,237,224,211,199,188,177,167,158
	DW	149,141,133,125,118,112,0,0
	DW	838,791,746,704,665,628,592,559,528,498
	DW	470,444,419,395,373,352,332,314,296,280
	DW	264,249,235,222,209,198,187,176,166,157
	DW	148,140,132,125,118,111,0,0
	DW	832,785,741,699,660,623,588,555,524,495
	DW	467,441,416,392,370,350,330,312,294,278
	DW	262,247,233,220,208,196,185,175,165,156
	DW	147,139,131,124,117,110,0,0
	DW	826,779,736,694,655,619,584,551,520,491
	DW	463,437,413,390,368,347,328,309,292,276
	DW	260,245,232,219,206,195,184,174,164,155
	DW	146,138,130,123,116,109,0,0
	DW	820,774,730,689,651,614,580,547,516,487
	DW	460,434,410,387,365,345,325,307,290,274
	DW	258,244,230,217,205,193,183,172,163,154
	DW	145,137,129,122,115,109,0,0
	DW	814,768,725,684,646,610,575,543,513,484
	DW	457,431,407,384,363,342,323,305,288,272
	DW	256,242,228,216,204,192,181,171,161,152
	DW	144,136,128,121,114,108,0,0
; Fine tune -8 through -1
	DW	907,856,808,762,720,678,640,604,570,538
	DW	508,480,453,428,404,381,360,339,320,302
	DW	285,269,254,240,226,214,202,190,180,170
	DW	160,151,143,135,127,120,0,0
	DW	900,850,802,757,715,675,636,601,567,535
	DW	505,477,450,425,401,379,357,337,318,300
	DW	284,268,253,238,225,212,200,189,179,169
	DW	159,150,142,134,126,119,0,0
	DW	894,844,796,752,709,670,632,597,563,532
	DW	502,474,447,422,398,376,355,335,316,298
	DW	282,266,251,237,223,211,199,188,177,167
	DW	158,149,141,133,125,118,0,0
	DW	887,838,791,746,704,665,628,592,559,528
	DW	498,470,444,419,395,373,352,332,314,296
	DW	280,264,249,235,222,209,198,187,176,166
	DW	157,148,140,132,125,118,0,0
	DW	881,832,785,741,699,660,623,588,555,524
	DW	494,467,441,416,392,370,350,330,312,294
	DW	278,262,247,233,220,208,196,185,175,165
	DW	156,147,139,131,123,117,0,0
	DW	875,826,779,736,694,655,619,584,551,520
	DW	491,463,437,413,390,368,347,328,309,292
	DW	276,260,245,232,219,206,195,184,174,164
	DW	155,146,138,130,123,116,0,0
	DW	868,820,774,730,689,651,614,580,547,516
	DW	487,460,434,410,387,365,345,325,307,290
	DW	274,258,244,230,217,205,193,183,172,163
	DW	154,145,137,129,122,115,0,0
	DW	862,814,768,725,684,646,610,575,543,513
	DW	484,457,431,407,384,363,342,323,305,288
	DW	272,256,242,228,216,203,192,181,171,161
	DW	152,144,136,128,121,114,0,0

; Dispatch on the effect in the low four bits
effectTable	LABEL	WORD
	DW	OFFSET fxArpeggio,OFFSET arpSet
	DW	OFFSET slideDown,OFFSET fxToneSlide
	DW	OFFSET fxVibrato,OFFSET fxToneVolume
	DW	OFFSET fxVibVolume,OFFSET tremoloSpeed
	DW	OFFSET fxNone,OFFSET fxSampleOffset
	DW	OFFSET volumeSlide,OFFSET fxJump
	DW	OFFSET fxVolume,OFFSET fxBreak
	DW	OFFSET fxExtended,OFFSET fxSpeed

; Second dispatch for the E commands
extendedTable	LABEL	WORD
	DW	OFFSET fxFilter,OFFSET fxFineUp
	DW	OFFSET fxFineDown,OFFSET fxGlissando
	DW	OFFSET fxVibWave,OFFSET specialFx
	DW	OFFSET fxLoop,OFFSET fxTremWave
	DW	OFFSET fxNone,OFFSET fxRetrigger
	DW	OFFSET fxVolumeUp,OFFSET fxVolumeDown
	DW	OFFSET fxCut,OFFSET fxNoteDelay
	DW	OFFSET fxRowDelay,OFFSET fxInvert

; Read a song, its patterns and its instruments
LoadMod:	push	bp
	mov	bp,sp
	sub	sp,0AH
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR dacIdle
	and	ax,WORD PTR modIdle
	mov	ax,0E0H
	stc
	jne	SHORT LoadModClear
	jmp	NEAR PTR LoadModDone
LoadModClear:
	mov	di,OFFSET DGROUP:modLoaded
	mov	cx,46H
	clc
	call	setTickProc
	mov	di,OFFSET DGROUP:songPos
	mov	cx,94H
	clc
	call	setTickProc
	push	ds
	lds	dx,DWORD PTR [bp+0CH]
	mov	al,40H
	call	dosOpen
	pop	ds
	jae	SHORT LoadModSave
	jmp	NEAR PTR LoadModDone
LoadModSave:
	mov	WORD PTR [bp-0AH],ax
	push	ds
	sub	ax,ax
	pop	es
	mov	di,OFFSET DGROUP:ch1Ptr
	mov	cx,40H
	shl	cx,1
	rep	stosw
	cmp	WORD PTR [bp+6],0
	je	SHORT LoadModOpen
	mov	ax,WORD PTR memFlags
	mov	WORD PTR [bp-2],ax
	and	ah,0FEH
	or	al,1
	mov	WORD PTR memFlags,ax
LoadModOpen:
	call	readModHeader
	jb	SHORT LoadModClose
	call	readSongLength
	jb	SHORT LoadModClose
	call	readPatterns
	jb	SHORT LoadModClose
	call	readSamples
	jb	SHORT LoadModClose
	mov	ax,WORD PTR tickDelay
	mov	cl,6
	shr	ax,cl
	mov	WORD PTR sampleSpace,ax
	call	freeSpace
	mov	BYTE PTR ch1Mask,1
	mov	BYTE PTR ch2Mask,2
	mov	BYTE PTR ch3Mask,4
	mov	BYTE PTR ch4Mask,8
	sub	ax,ax
	mov	WORD PTR songPos,ax
	mov	WORD PTR rowOffset,ax
	mov	WORD PTR rowTick,ax
	call	setMixRate
LoadModClose:
	push	ax
	pushf
	cmp	WORD PTR [bp+6],0
	je	SHORT LoadModHandle
	mov	ax,WORD PTR [bp-2]
	mov	WORD PTR memFlags,ax
LoadModHandle:
	mov	bx,WORD PTR [bp-0AH]
	call	dosClose
	popf
	jae	SHORT LoadModRestore
	pushf
	FCALL	ExitMod
	popf
LoadModRestore:
	pop	ax
LoadModDone:
	pop	es
	pop	ds
	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	retf	0AH

; Check for the long instrument directory
readModHeader:
	mov	bx,WORD PTR [bp-0AH]
	mov	cx,WORD PTR [bp+0AH]
	mov	dx,WORD PTR [bp+8]
	add	dx,438H
	adc	cx,0
	sub	al,al
	call	dosSeek
	jb	SHORT readModHeaderDone
	mov	dx,OFFSET DGROUP:voiceWork
	mov	cx,4
	call	dosRead
	jb	SHORT readModHeaderDone
	mov	bx,dx
	cmp	WORD PTR [bx],2E4DH
	je	SHORT readModHeaderFull
	cmp	WORD PTR [bx],4C46H
	je	SHORT readModHeaderFull
	mov	WORD PTR modLoaded,0FH
	mov	WORD PTR [bp-8],1D6H
	mov	WORD PTR [bp-6],258H
	clc
	ret
readModHeaderFull:
	mov	WORD PTR modLoaded,1FH
	mov	WORD PTR [bp-8],3B6H
	mov	WORD PTR [bp-6],43CH
	clc
readModHeaderDone:
	ret

; Get the length of the order list
readSongLength:
	mov	bx,WORD PTR [bp-8]
	shr	bx,1
	shr	bx,1
	shr	bx,1
	shr	bx,1
	inc	bx
	add	WORD PTR tickDelay,bx
	call	DOSMEMA
	jb	SHORT readSongLengthDone
	mov	WORD PTR headerSeg,ax
	stc
	call	setTickProc
	mov	bx,WORD PTR [bp-0AH]
	mov	cx,WORD PTR [bp+0AH]
	mov	dx,WORD PTR [bp+8]
	sub	al,al
	call	dosSeek
	jb	SHORT readSongLengthDone
	push	ds
	mov	ds,WORD PTR headerSeg
	sub	dx,dx
	mov	cx,WORD PTR [bp-8]
	call	dosRead
	pop	ds
readSongLengthDone:
	ret

; Find the highest pattern in use
readPatterns:
	mov	dx,OFFSET DGROUP:songLength
	mov	cx,82H
	cmp	WORD PTR modLoaded,1FH
	jne	SHORT readPatternsHandle
	add	cx,4
readPatternsHandle:
	mov	bx,WORD PTR [bp-0AH]
	call	dosRead
	jb	SHORT readPatternsDone
	sub	ax,ax
	mov	si,OFFSET DGROUP:orderTable
	sub	cx,cx
	mov	cl,BYTE PTR songLength
	mov	WORD PTR songLength,cx
	mov	cx,80H
readPatternsScan:
	lodsb
	cmp	al,ah
	jb	SHORT readPatternsNext
	mov	ah,al
readPatternsNext:
	loop	readPatternsScan
	mov	cl,8
	shr	ax,cl
	and	ax,3FH
	inc	ax
	mov	WORD PTR patternSize,ax
	mov	bx,40H
	mul	bx
	add	WORD PTR tickDelay,ax
	mov	bx,ax
	call	DOSMEMA
	jb	SHORT readPatternsDone
	mov	WORD PTR patternSeg,ax
	stc
	call	setTickProc
	mov	ax,400H
	mul	WORD PTR patternSize
	pushf
	sbb	ax,0
	mov	cx,ax
	push	ds
	mov	ds,WORD PTR patternSeg
	sub	dx,dx
	mov	bx,WORD PTR [bp-0AH]
	call	dosRead
	pop	ds
	jb	SHORT readPatternsError
	popf
	jae	SHORT readPatternsDone
	push	ds
	mov	cx,1
	mov	ds,WORD PTR patternSeg
	mov	dx,0FFFFH
	call	dosRead
	pop	ds
readPatternsDone:
	ret
readPatternsError:
	add	sp,2
	ret

; Read each instrument with a nonzero length
readSamples:
	push	ds
	push	ds
	pop	es
	mov	di,OFFSET DGROUP:sampleSegs
	mov	cx,WORD PTR modLoaded
	mov	ds,WORD PTR headerSeg
	mov	si,2AH
	mov	WORD PTR [bp-4],cx
readSamplesSize:
	mov	ax,WORD PTR [si+4]
	xchg	ah,al
	mov	WORD PTR [si+4],ax
	mov	ax,WORD PTR [si+6]
	xchg	ah,al
	mov	WORD PTR [si+6],ax
	mov	ax,WORD PTR [si]
	xchg	ah,al
	mov	WORD PTR [si],ax
	or	ax,ax
	js	SHORT readSamplesError
	je	SHORT readSamplesNext
	mov	cx,ax
	shl	cx,1
	shr	ax,1
	shr	ax,1
	shr	ax,1
	inc	ax
	add	WORD PTR es:[OFFSET DGROUP:tickDelay],ax
	mov	bx,ax
	push	ds
	mov	ax,es
	mov	ds,ax
	call	DOSMEMA
	pop	ds
	jb	SHORT readSamplesRestore
	mov	WORD PTR es:[di],ax
	push	ds
	mov	ds,ax
	sub	dx,dx
	mov	bx,WORD PTR [bp-0AH]
	call	dosRead
	pop	ds
	jb	SHORT readSamplesRestore
	inc	WORD PTR es:[OFFSET DGROUP:samplesRead]
readSamplesNext:
	add	di,2
	add	si,1EH
	dec	WORD PTR [bp-4]
	jne	readSamplesSize
	sub	ax,ax
readSamplesRestore:
	pop	ds
	ret
readSamplesError:
	mov	ax,0E1H
	stc
	jmp	SHORT readSamplesRestore

; Set up four channels and start the song
PlayMod:	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR dacIdle
	and	ax,WORD PTR modIdle
	mov	ax,0E0H
	stc
	jne	SHORT PlayModCheck
	jmp	NEAR PTR PlayModRestore
PlayModCheck:
	cmp	WORD PTR modLoaded,0
	mov	ax,0E1H
	stc
	jne	SHORT PlayModClear
	jmp	NEAR PTR PlayModRestore
PlayModClear:
	sub	ax,ax
	mov	WORD PTR modActive,ax
	mov	WORD PTR lastAddrLo,ax
	mov	WORD PTR lastAddrHi,ax
	mov	WORD PTR ticksLo,ax
	mov	WORD PTR ticksHi,ax
	mov	WORD PTR mixCount,ax
	mov	WORD PTR mixSize,ax
	mov	WORD PTR mixLimit,ax
	mov	WORD PTR songPos,ax
	mov	WORD PTR rowOffset,ax
	mov	WORD PTR rowTick,ax
	mov	WORD PTR ch1Seg,ax
	mov	WORD PTR ch2Seg,ax
	mov	WORD PTR ch3Seg,ax
	mov	WORD PTR ch4Seg,ax
	or	BYTE PTR tuneFlags,al
	js	SHORT PlayModKeys
	mov	di,OFFSET DGROUP:rowTick
	mov	cx,0EH
	clc
	call	setTickProc
	mov	WORD PTR ticksPerRow,6
	test	WORD PTR [bp+0AH],2
	jne	SHORT PlayModDevice
	cmp	WORD PTR [bp+6],0
	stc
	mov	ax,0E4H
	jne	SHORT PlayModRestore
	mov	ax,WORD PTR dacDevice
	mov	dx,0FFFFH
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	si,ax
	call	WORD PTR startVec[si]
	mov	BYTE PTR mixBias,80H
	mov	ax,40EEH
	mov	WORD PTR fmProcPtr,ax
	call	setMixRate
	mov	WORD PTR mixTotal,0
	mov	ax,1
	push	ax
	push	WORD PTR mixBlock
	call	setTimer
	mov	WORD PTR dacIdle,0
	mov	WORD PTR modIdle,0
	cmp	WORD PTR [bp+0AH],0
	jne	SHORT PlayModStart
	sub	ax,ax
	mov	es,ax
PlayModKeys:
	mov	ax,WORD PTR es:[417H]
	and	ax,0CH
	cmp	ax,0CH
	je	SHORT PlayModStop
	hlt
	cmp	WORD PTR modIdle,0
	je	PlayModKeys
PlayModStop:
	FCALL	EndMod
PlayModStart:
	sub	ax,ax
PlayModRestore:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	6
PlayModDevice:
	cmp	WORD PTR dacDevice,4
	jae	SHORT PlayModSetup
	mov	ax,0DCH
	stc
	jmp	NEAR PTR PlayModReturn
PlayModSetup:
	call	startSB
	mov	WORD PTR modActive,1
	call	setMixRate
	cmp	WORD PTR [bp+6],0
	je	SHORT PlayModOrder
	mov	ax,0E4H
	stc
	jmp	SHORT PlayModRestore
PlayModOrder:
	mov	bx,WORD PTR [bp+8]
	cmp	bx,800H
	ja	SHORT PlayModSave
	mov	bx,800H
PlayModSave:
	mov	WORD PTR mixBase,bx
	mov	cl,4
	shr	bx,cl
	inc	bx
	inc	bx
	push	bx
	call	DOSMEMA
	pop	bx
	jae	SHORT PlayModRate
	jmp	SHORT PlayModClose
PlayModRate:
	mov	WORD PTR mixPage,ax
	call	DOSMEMA
	jb	SHORT PlayModClose
	mov	WORD PTR mixPhase,ax
	sub	bx,bx
	push	es
	mov	es,WORD PTR mixPage[bx]
	call	initChannels
	mov	WORD PTR mixSeg,es
	mov	WORD PTR mixOfs,bx
	pop	es
	mov	ax,40EEH
	mov	WORD PTR fmProcPtr,ax
	sub	ax,ax
	mov	WORD PTR dacIdle,ax
	mov	WORD PTR modIdle,ax
	cmp	WORD PTR [bp+0AH],3
	je	SHORT PlayModStatus
PlayModInit:
	call	WORD PTR fmProcPtr
	sub	ax,ax
	mov	es,ax
	mov	ax,WORD PTR es:[417H]
	and	ax,0CH
	cmp	ax,0CH
	je	SHORT PlayModAbort
	mov	ax,WORD PTR dacIdle
	and	ax,WORD PTR modIdle
	je	PlayModInit
PlayModAbort:
	FCALL	EndMod
	jmp	SHORT PlayModReturn
PlayModStatus:
	mov	ax,WORD PTR mixFactor
	mov	WORD PTR mixTotal,ax
	mov	ax,1
	push	ax
	push	WORD PTR mixBlock
	call	setTimer
	sub	ax,ax
	mov	WORD PTR dacIdle,ax
	mov	WORD PTR modIdle,ax
PlayModReturn:
	jmp	NEAR PTR PlayModRestore
PlayModClose:
	pushf
	push	ax
	cmp	WORD PTR mixPage,0
	je	SHORT PlayModActive
	mov	es,WORD PTR mixPage
	call	DOSMEMF
PlayModActive:
	cmp	WORD PTR mixPhase,0
	je	SHORT PlayModDone
	mov	es,WORD PTR mixPhase
	call	DOSMEMF
PlayModDone:
	pop	ax
	popf
	jmp	SHORT PlayModReturn

; Clear the voices and set the starting rate
initChannels:
	push	bp
	mov	bp,sp
	sub	sp,4
	mov	WORD PTR mixStep,bx
	cmp	WORD PTR mixTotal,0
	je	SHORT initChannelsRate
	pushf
	cli
	call	setMixRate
	mov	ax,1
	push	ax
	push	WORD PTR mixBlock
	call	setTimer
	popf
initChannelsRate:
	mov	dx,0F42H
	mov	ax,4000H
	div	WORD PTR fileRate
	neg	ax
	cmp	WORD PTR transferSize,ax
	ja	SHORT initChannelsSave
	mov	ax,WORD PTR transferSize
initChannelsSave:
	mov	WORD PTR [bp-4],ax
	mov	WORD PTR [bp-2],1
	cmp	ax,0D486H
	ja	SHORT initChannelsBuffer
	mov	WORD PTR [bp-2],0
initChannelsBuffer:
	mov	ax,WORD PTR stereoMix
	or	al,BYTE PTR [bp-2]
	je	SHORT initChannelsType
	mov	BYTE PTR es:[bx],8
	sub	ax,ax
	mov	WORD PTR es:[bx+1],4
	mov	BYTE PTR es:[bx+3],al
	mov	BYTE PTR es:[bx+6],al
	cmp	WORD PTR stereoMix,0
	je	SHORT initChannelsFormat
	inc	al
initChannelsFormat:
	mov	BYTE PTR es:[bx+7],al
	mov	ax,WORD PTR [bp-4]
	mov	WORD PTR es:[bx+4],ax
	add	bx,8
initChannelsType:
	mov	BYTE PTR es:[bx],1
	mov	ax,WORD PTR mixBase
	add	WORD PTR mixStep,ax
	add	ax,2
	mov	WORD PTR es:[bx+1],ax
	mov	BYTE PTR es:[bx+3],0
	mov	BYTE PTR es:[bx+5],0
	mov	al,BYTE PTR [bp-3]
	mov	BYTE PTR es:[bx+4],al
	add	bx,6
	add	WORD PTR mixStep,bx
	mov	sp,bp
	pop	bp
	ret

; Stop the player
EndMod:	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	WORD PTR dacPaused,0
	mov	WORD PTR dacIdle,1
	mov	WORD PTR modIdle,1
	mov	ax,WORD PTR dacDevice
	mov	dx,0FFFFH
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	si,ax
	call	WORD PTR stopVec[si]
	sub	ax,ax
	push	ax
	push	ax
	call	setTimer
	mov	cx,2
	mov	si,OFFSET DGROUP:mixPage
EndModScan:
	lodsw
	or	ax,ax
	je	SHORT EndModNext
	mov	es,ax
	call	DOSMEMF
	mov	WORD PTR [si-2],0
EndModNext:
	loop	EndModScan
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	retf

; Free patterns and instrument samples
ExitMod:	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	FCALL	EndMod
	mov	ax,WORD PTR dacDevice
	mov	dx,0FFFFH
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	si,ax
	call	WORD PTR exitVec[si]
	mov	ax,WORD PTR headerSeg
	or	ax,ax
	je	SHORT ExitModBuffer
	mov	es,ax
	call	DOSMEMF
	mov	WORD PTR headerSeg,0
ExitModBuffer:
	mov	ax,WORD PTR patternSeg
	or	ax,ax
	je	SHORT ExitModClear
	mov	es,ax
	call	DOSMEMF
	mov	WORD PTR patternSeg,0
ExitModClear:
	mov	cx,1FH
	mov	si,OFFSET DGROUP:sampleSegs
ExitModFree:
	lodsw
	or	ax,ax
	je	SHORT ExitModNext
	mov	es,ax
	call	DOSMEMF
	mov	WORD PTR [si-2],0
ExitModNext:
	loop	ExitModFree
	mov	WORD PTR sampleSpace,0
	mov	WORD PTR modLoaded,0
	call	freeSpace
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	retf

; Shut down the player on exit to DOS
AtExitMod:
	push	cs
	mov	ax,OFFSET ExitMod
	push	ax
	call	_atexit
	add	sp,4
	or	ax,ax
	je	SHORT AtExitModDone
	stc
AtExitModDone:
	retf

; Hold or resume the song
PauseMod:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	or	ax,ax
	je	SHORT PauseModSave
	mov	ax,1
PauseModSave:
	mov	WORD PTR dacPaused,ax
	sub	ax,ax
	pop	ds
	pop	bp
	retf	2

; Set the level for the song
SetVolumeMod:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+0CH]
	mov	BYTE PTR ch1Volume,al
	mov	ax,WORD PTR [bp+0AH]
	mov	BYTE PTR ch2Volume,al
	mov	ax,WORD PTR [bp+8]
	mov	BYTE PTR ch3Volume,al
	mov	ax,WORD PTR [bp+6]
	mov	BYTE PTR ch4Volume,al
	sub	ax,ax
	pop	ds
	pop	bp
	retf	8

; Set the number of ticks in a row
SetSpeedMod:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	or	ax,ax
	je	SHORT SetSpeedModDefault
	cmp	ax,0FH
	ja	SHORT SetSpeedModDefault
SetSpeedModSave:
	mov	WORD PTR ticksPerRow,ax
	sub	ax,ax
	pop	ds
	pop	bp
	retf	2
SetSpeedModDefault:
	mov	ax,6
	jmp	SHORT SetSpeedModSave

; Move to a new position in the order list
SetPositionMod:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	cmp	ax,WORD PTR songLength
	jbe	SHORT SetPositionModSave
	mov	ax,WORD PTR songLength
SetPositionModSave:
	mov	WORD PTR songPos,ax
	sub	ax,ax
	mov	WORD PTR rowOffset,ax
	pop	ds
	pop	bp
	retf	2

; Change the output rate
SetIntRateMod:
	push	bp
	mov	bp,sp
	push	ds
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	cmp	ax,1388H
	ja	SHORT SetIntRateModLimit
	mov	ax,1388H
SetIntRateModLimit:
	cmp	ax,0B1BCH
	jb	SHORT SetIntRateModSave
	mov	ax,0B1BCH
SetIntRateModSave:
	mov	WORD PTR fileRate,ax
	cmp	WORD PTR modIdle,0
	jne	SHORT SetIntRateModDone
	cmp	WORD PTR modActive,0
	je	SHORT SetIntRateModSet
	mov	ax,WORD PTR mixFactor
	mov	WORD PTR mixTotal,ax
	jmp	SHORT SetIntRateModDone
SetIntRateModSet:
	pushf
	cli
	call	setMixRate
	mov	ax,1
	push	ax
	push	WORD PTR mixBlock
	call	setTimer
	popf
SetIntRateModDone:
	sub	ax,ax
	pop	ds
	pop	bp
	retf	2

; Set the left and right assignments
SetStereoMod:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	or	al,al
	jne	SHORT SetStereoModSave
	sub	ax,ax
SetStereoModSave:
	mov	WORD PTR stereoMix,ax
	or	al,al
	je	SHORT SetStereoModCheck
	dec	al
	jne	SHORT SetStereoModMode
	mov	si,OFFSET SetStereoModPan
	jmp	SHORT SetStereoModRight
SetStereoModMode:
	dec	al
	jne	SHORT SetStereoModLeft
	mov	si,OFFSET SetStereoModSplit
	jmp	SHORT SetStereoModRight
SetStereoModLeft:
	mov	si,OFFSET SetStereoModAdd
SetStereoModRight:
	mov	di,OFFSET panFour
	push	di
	mov	di,OFFSET panThree
	push	di
	mov	di,OFFSET panTwo
	push	di
	mov	ax,cs
	mov	es,ax
	cli
	mov	cx,3
SetStereoModDone:
	pop	di
	mov	ax,WORD PTR cs:[si]
	stosw
	add	si,2
	loop	SetStereoModDone
	sti
SetStereoModCheck:
	cmp	WORD PTR modIdle,0
	jne	SHORT SetStereoModClear
	mov	ax,WORD PTR mixFactor
	mov	WORD PTR mixTotal,ax
SetStereoModClear:
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	2
	mov	dl,ah
SetStereoModPan:
	mov	dh,ah
	add	dl,ah
	add	dh,ah
	mov	dl,ah
SetStereoModSplit:
	mov	dh,ah
	add	dh,ah
	add	dl,ah
	mov	dl,ah
SetStereoModAdd:
	add	dl,ah
	mov	dh,ah
	add	dh,ah

; Select shifts or multiplies for the four channels
SetFastMod:
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR [bp+6]
	or	ax,ax
	jle	SHORT SetFastModCopy
	cmp	ax,1000H
	jbe	SHORT SetFastModSave
	mov	ax,1000H
SetFastModSave:
	mov	WORD PTR fastLimit,ax
SetFastModCopy:
	cli
	mov	ax,cs
	mov	es,ax
	cmp	WORD PTR [bp+8],0
	je	SHORT SetFastModSlow
	js	SHORT SetFastModEnable
	mov	si,OFFSET fastGain
	mov	di,OFFSET scaleFour
	push	di
	mov	di,OFFSET scaleThree
	push	di
	mov	di,OFFSET scaleTwo
	push	di
	mov	di,OFFSET scaleOne
	push	di
	mov	cx,4
SetFastModRestore:
	pop	di
	mov	ax,WORD PTR cs:[si]
	stosw
	mov	ax,WORD PTR cs:[si+2]
	stosw
	mov	ax,WORD PTR cs:[si+4]
	stosw
	loop	SetFastModRestore
	mov	WORD PTR fastMix,1
	jmp	SHORT SetFastModEnable
SetFastModSlow:
	mov	si,OFFSET gainFour
	mov	di,OFFSET scaleFour
	push	si
	push	di
	mov	si,OFFSET gainThree
	mov	di,OFFSET scaleThree
	push	si
	push	di
	mov	si,OFFSET gainTwo
	mov	di,OFFSET scaleTwo
	push	si
	push	di
	mov	si,OFFSET gainOne
	mov	di,OFFSET scaleOne
	push	si
	push	di
	mov	cx,4
SetFastModDone:
	pop	di
	pop	si
	mov	ax,WORD PTR cs:[si]
	stosw
	mov	ax,WORD PTR cs:[si+2]
	stosw
	mov	ax,WORD PTR cs:[si+4]
	stosw
	loop	SetFastModDone
	mov	WORD PTR fastMix,0
SetFastModEnable:
	sti
	sub	ax,ax
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	4

; use shifts when speed counts more than volume control
fastGain:
	sar	al,1
	sar	al,1
	mov	ah,al
gainOne:	imul	BYTE PTR ch1Gain
	xchg	bx,bx
gainTwo:	imul	BYTE PTR ch2Gain
	xchg	bx,bx
gainThree:
	imul	BYTE PTR ch3Gain
	xchg	bx,bx
gainFour:
	imul	BYTE PTR ch4Gain
	xchg	bx,bx

; Work out how many samples to mix per clock tick
setMixRate:
	push	cx
	push	dx
	mov	ax,WORD PTR fileRate
	cmp	ax,1388H
	ja	SHORT setMixRateLimit
	mov	ax,1388H
setMixRateLimit:
	cmp	ax,0B1BCH
	jb	SHORT setMixRateSave
	mov	ax,0B1BCH
setMixRateSave:
	mov	WORD PTR fileRate,ax
	cmp	WORD PTR stereoMix,0
	je	SHORT setMixRateDivide
	shr	ax,1
setMixRateDivide:
	mov	cx,ax
	sub	dx,dx
	div	WORD PTR framesPerSec
	mov	WORD PTR mixRate,ax
	mov	WORD PTR frameDelay,ax
	mov	dx,12H
	mov	ax,34DCH
	div	cx
	mov	WORD PTR mixBlock,ax
	mul	WORD PTR clocksPerFrame
	mov	WORD PTR modFreq,ax
	mov	WORD PTR modPeriod,dx
	sub	ax,ax
	pop	dx
	pop	cx
	ret
setMixRateDone:
	ret
	mov	ax,DGROUP
	mov	ds,ax
	mov	ax,WORD PTR fastLimit
	mov	WORD PTR modFlags,ax

; Mix the four samples into the output buffer
mixVoices:
	sub	ax,ax
	cmp	WORD PTR mixCount,ax
	jne	setMixRateDone
	cmp	WORD PTR mixLimit,ax
	je	SHORT mixFrame
	push	es
	pushf
	les	di,DWORD PTR mixOfs
	stosw
	mov	dx,es
	push	ax
	push	dx
	mov	cl,4
	rol	dx,cl
	mov	cx,dx
	and	dx,0FH
	and	cx,-10H
	add	ax,cx
	adc	dx,0
	mov	WORD PTR firstAddrLo,ax
	mov	WORD PTR firstAddrHi,dx
	pop	dx
	pop	ax
	call	prepareSB
	mov	bx,WORD PTR mixSize
	xor	bx,1
	mov	WORD PTR mixSize,bx
	shl	bx,1
	mov	es,WORD PTR mixPage[bx]
	sub	bx,bx
	call	initChannels
	mov	WORD PTR mixSeg,es
	mov	WORD PTR mixOfs,bx
	mov	WORD PTR mixCount,0
	mov	WORD PTR mixLimit,0
	popf
	pop	es
mixFrame:
	sub	cx,cx
	mov	dx,cx
	mov	si,WORD PTR stereoMix
	mov	BYTE PTR ch1Pan,cl
	cmp	WORD PTR ch1Seg,cx
	je	SHORT muteOne
	les	bx,DWORD PTR ch1Ptr
	cmp	WORD PTR ch1StepHi,bx
	jae	SHORT mixOne
	cmp	WORD PTR ch1LoopSeg,cx
	je	SHORT muteOne
	mov	bx,WORD PTR ch1LoopPtr
	mov	ax,WORD PTR ch1LoopSeg
	mov	WORD PTR ch1StepHi,ax
mixOne:	mov	ax,WORD PTR ch1Step
	add	BYTE PTR ch1Phase,al
	mov	cl,ah
	adc	bx,cx
	mov	WORD PTR ch1Ptr,bx
	mov	al,BYTE PTR es:[bx]
scaleOne:
	imul	BYTE PTR ch1Gain
	xchg	bx,bx
	mov	dl,ah
	mov	BYTE PTR ch1Pan,ah
muteOne:	mov	BYTE PTR ch2Pan,0
	cmp	WORD PTR ch2Seg,0
	je	SHORT muteTwo
	les	bx,DWORD PTR ch2Ptr
	cmp	WORD PTR ch2StepHi,bx
	jae	SHORT mixTwo
	cmp	WORD PTR ch2LoopSeg,0
	je	SHORT muteTwo
	mov	bx,WORD PTR ch2LoopPtr
	mov	ax,WORD PTR ch2LoopSeg
	mov	WORD PTR ch2StepHi,ax
mixTwo:	mov	ax,WORD PTR ch2Step
	add	BYTE PTR ch2Phase,al
	mov	cl,ah
	adc	bx,cx
	mov	WORD PTR ch2Ptr,bx
	mov	al,BYTE PTR es:[bx]
scaleTwo:
	imul	BYTE PTR ch2Gain
	xchg	bx,bx
	or	si,si
	jne	SHORT panTwo
	add	dl,ah
	jmp	SHORT storeTwo
panTwo:	mov	dh,ah
storeTwo:
	mov	BYTE PTR ch2Pan,ah
muteTwo:	mov	BYTE PTR ch3Pan,0
	cmp	WORD PTR ch3Seg,0
	je	SHORT muteThree
	les	bx,DWORD PTR ch3Ptr
	cmp	WORD PTR ch3StepHi,bx
	jae	SHORT mixThree
	cmp	WORD PTR ch3LoopSeg,0
	je	SHORT muteThree
	mov	bx,WORD PTR ch3LoopPtr
	mov	ax,WORD PTR ch3LoopSeg
	mov	WORD PTR ch3StepHi,ax
mixThree:
	mov	ax,WORD PTR ch3Step
	add	BYTE PTR ch3Phase,al
	mov	cl,ah
	adc	bx,cx
	mov	WORD PTR ch3Ptr,bx
	mov	al,BYTE PTR es:[bx]
scaleThree:
	imul	BYTE PTR ch3Gain
	xchg	bx,bx
	or	si,si
	jne	SHORT panThree
	add	dl,ah
	jmp	SHORT storeThree
panThree:
	add	dl,ah
storeThree:
	mov	BYTE PTR ch3Pan,ah
muteThree:
	mov	BYTE PTR ch4Pan,0
	cmp	WORD PTR ch4Seg,0
	je	SHORT mixPair
	les	bx,DWORD PTR ch4Ptr
	cmp	WORD PTR ch4StepHi,bx
	jae	SHORT mixFour
	cmp	WORD PTR ch4LoopSeg,0
	je	SHORT mixPair
	mov	bx,WORD PTR ch4LoopPtr
	mov	ax,WORD PTR ch4LoopSeg
	mov	WORD PTR ch4StepHi,ax
mixFour:	mov	ax,WORD PTR ch4Step
	add	BYTE PTR ch4Phase,al
	mov	cl,ah
	adc	bx,cx
	mov	WORD PTR ch4Ptr,bx
	mov	al,BYTE PTR es:[bx]
scaleFour:
	imul	BYTE PTR ch4Gain
	xchg	bx,bx
	or	si,si
	jne	SHORT panFour
	add	dl,ah
	jmp	SHORT storeFour
panFour:	add	dh,ah
storeFour:
	mov	BYTE PTR ch4Pan,ah

; collect left and right in one word
mixPair:	mov	bx,dx
	cmp	WORD PTR modActive,0
	jne	SHORT mixSave
	jmp	NEAR PTR mixEnd
mixSave:	push	es
	les	di,DWORD PTR mixOfs
	mov	ax,bx
	xor	ax,8080H
	mov	bx,si
	or	bx,bx
	je	SHORT mixWrite
	mov	dx,7F80H
	add	ah,ah
	jb	SHORT mixRight
	and	ah,dh
	sub	dl,dl
mixRight:
	or	ah,dl
	mov	dl,80H
	add	al,al
	jb	SHORT mixLeft
	and	al,dh
	sub	dl,dl
mixLeft:	or	al,dl
	or	bx,bx
	js	SHORT mixWrite
	xchg	ah,al
mixWrite:
	stosw
	pop	es
	jne	SHORT mixAdvance
	dec	di
mixAdvance:
	mov	WORD PTR mixOfs,di
	cmp	di,WORD PTR mixStep
	jae	SHORT mixNext
	jmp	NEAR PTR modCount
mixNext:	mov	BYTE PTR mixCount,1
	cmp	BYTE PTR sbActive,0
	je	SHORT mixReset
	mov	BYTE PTR mixLimit,1
	jmp	NEAR PTR modReturn
mixReset:
	mov	BYTE PTR mixLimit,0
	push	es
	les	di,DWORD PTR mixOfs
	sub	ax,ax
	stosw
	mov	dx,es
	push	ax
	push	dx
	mov	cl,4
	rol	dx,cl
	mov	cx,dx
	and	dx,0FH
	and	cx,-10H
	add	ax,cx
	adc	dx,0
	mov	WORD PTR firstAddrLo,ax
	mov	WORD PTR firstAddrHi,dx
	pop	dx
	pop	ax
	call	prepareSB
	mov	bx,WORD PTR mixSize
	xor	bx,1
	mov	WORD PTR mixSize,bx
	shl	bx,1
	mov	es,WORD PTR mixPage[bx]
	sub	bx,bx
	call	initChannels
	mov	WORD PTR mixSeg,es
	mov	WORD PTR mixOfs,bx
	mov	WORD PTR mixCount,0
	pop	es
	jmp	NEAR PTR modCount
mixEnd:	mov	WORD PTR modFlags,1
	mov	dx,WORD PTR dacPort
	mov	al,BYTE PTR dacDevice
	cmp	al,4
	jae	SHORT modTest
	cmp	al,3
	jne	SHORT modDevice
	jmp	SHORT modSynth

; send the result to the selected output device
modDevice:
	cmp	al,2
	jne	SHORT modMono
	jmp	SHORT modPort
modMono:	cmp	al,1
	jne	SHORT modStereo
	jmp	SHORT modSpeaker
modSpeaker:
	mov	al,bl
	xor	al,80H
	out	dx,al
	jmp	SHORT modCount
modSynth:
	mov	dx,388H
	mov	al,bl
	xor	al,80H
	shr	al,1
	shr	al,1
	shr	al,1
	mov	ah,3FH
	sub	ah,al
	mov	cl,al
	mov	ch,40H
	call	writeFM
	jmp	SHORT modCount
modPort:	mov	al,bl
	xor	al,80H
	out	dx,al
	add	dx,2
	mov	al,0CH
	jmp	SHORT modSettle
modSettle:
	jmp	SHORT modWrite
modWrite:
	out	dx,al
	mov	al,4
	out	dx,al
	jmp	SHORT modCount
modStereo:
	mov	al,bl
	xor	al,80H
	mov	bx,OFFSET DGROUP:gainTable
	xlatb
	mov	ah,al
	shl	al,1
	shl	al,1
	add	al,ah
	out	42H,al
	jmp	SHORT modCount
modTest:	cmp	BYTE PTR mixBias,bl
	je	SHORT modCount
	mov	BYTE PTR mixBias,bl
	add	dx,0CH
modLeft:	in	al,dx
	or	al,al
	js	modLeft
	mov	al,10H
	out	dx,al
modRight:
	in	al,dx
	or	al,al
	js	modRight
	mov	al,bl
	xor	al,80H
	out	dx,al
modCount:
	dec	WORD PTR frameDelay
	je	SHORT modAdvance
modDelay:
	dec	WORD PTR modFlags
	je	SHORT modReturn
	jmp	NEAR PTR mixVoices
modReturn:
	ret
modAdvance:
	call	playTick
	jmp	SHORT modDelay

; Step the song on each music tick
playTick:
	mov	ax,WORD PTR mixRate
	mov	WORD PTR frameDelay,ax
	cmp	WORD PTR modIdle,0
	je	SHORT playTickNext
	ret
playTickNext:
	inc	WORD PTR ticksLo
	jne	SHORT playTickPattern
	inc	WORD PTR ticksHi
playTickPattern:
	mov	ax,ds
	mov	es,ax
	mov	ax,WORD PTR rowTick
	inc	ax
	cmp	ax,WORD PTR ticksPerRow
	je	SHORT playTickReset
	mov	WORD PTR rowTick,ax
	call	updateVoices
	jmp	NEAR PTR readChannelActive
playTickReset:
	mov	WORD PTR rowTick,0
	cmp	WORD PTR rowsLeft,0
	je	SHORT updateVoicesNext
	call	updateVoices
	jmp	NEAR PTR readChannelOffset

; Handle the four channels in turn
updateVoices:
	mov	si,OFFSET DGROUP:ch1Ptr
	call	tickEffect
	mov	si,OFFSET DGROUP:ch2Ptr
	call	tickEffect
	mov	si,OFFSET DGROUP:ch3Ptr
	call	tickEffect
	mov	si,OFFSET DGROUP:ch4Ptr
	jmp	NEAR PTR tickEffect
updateVoicesNext:
	mov	di,WORD PTR songPos
	sub	ax,ax
	mov	al,BYTE PTR orderTable[di]
	mov	cl,0AH
	shl	ax,cl
	mov	es,WORD PTR patternSeg
	mov	di,ax
	add	di,WORD PTR rowOffset
	mov	si,OFFSET DGROUP:ch1Ptr
	call	readChannel
	mov	si,OFFSET DGROUP:ch2Ptr
	call	readChannel
	mov	si,OFFSET DGROUP:ch3Ptr
	call	readChannel
	mov	si,OFFSET DGROUP:ch4Ptr
	call	readChannel
	jmp	NEAR PTR readChannelOffset

; Split the instrument number, period and effect
readChannel:
	cmp	WORD PTR [si+10H],0
	jne	SHORT readChannelFetch
	cmp	WORD PTR [si+12H],0
	jne	SHORT readChannelFetch
	call	setPeriod
readChannelFetch:
	mov	ax,WORD PTR es:[di]
	mov	WORD PTR [si+10H],ax
	mov	bx,ax
	mov	ax,WORD PTR es:[di+2]
	mov	WORD PTR [si+12H],ax
	add	di,4
	and	bl,0F0H
	shr	al,1
	shr	al,1
	shr	al,1
	shr	al,1
	or	al,bl
	je	SHORT readChannelPeriod
	sub	ah,ah
	mov	BYTE PTR [si+0FH],al
	mov	BYTE PTR [si+34H],al
	dec	ax
	mov	bl,al
	mov	bh,1EH
	mul	bh
	mov	dx,ax
	sub	bh,bh
	shl	bx,1
	mov	ax,WORD PTR sampleSegs[bx]
	mov	WORD PTR [si+14H],ax
	mov	bx,dx
	add	bx,14H
	push	es
	mov	es,WORD PTR headerSeg
	mov	ax,WORD PTR es:[bx+16H]
	mov	WORD PTR [si+16H],ax
	mov	WORD PTR [si+30H],ax
	mov	ax,WORD PTR es:[bx+18H]
	mov	WORD PTR [si+1EH],ax
	mov	al,ah
	mul	BYTE PTR [si+32H]
	mov	BYTE PTR [si+0EH],ah
	mov	cx,WORD PTR es:[bx+1CH]
	cmp	cx,4
	mov	ax,WORD PTR es:[bx+1AH]
	pop	es
	jb	SHORT readChannelClear
	shl	ax,1
	mov	WORD PTR [si+4],ax
	mov	WORD PTR [si+18H],ax
	mov	WORD PTR [si+2EH],ax
	mov	WORD PTR [si+1AH],cx
	add	ax,cx
	add	ax,cx
	sub	ax,3
	mov	WORD PTR [si+6],ax
	jmp	SHORT readChannelPeriod
readChannelClear:
	sub	ax,ax
	mov	WORD PTR [si+4],ax
	mov	WORD PTR [si+6],ax
	mov	WORD PTR [si+18H],ax
	mov	WORD PTR [si+2EH],ax
	mov	ax,WORD PTR [si+16H]
	mov	WORD PTR [si+1AH],ax
readChannelPeriod:
	mov	ax,WORD PTR [si+10H]
	xchg	ah,al
	and	ax,0FFFH
	je	SHORT readChannelEffect
	mov	ax,WORD PTR [si+12H]
	xchg	ah,al
	and	ax,0FF0H
	cmp	ax,0E50H
	je	SHORT readChannelApply
	cmp	ah,3
	je	SHORT readChannelDecode
	cmp	ah,5
	je	SHORT readChannelDecode
	cmp	ah,9
	jne	SHORT readChannelInstrument
	call	extendedFx
	jmp	SHORT readChannelInstrument
readChannelEffect:
	jmp	NEAR PTR extendedFx
readChannelApply:
	call	specialFx
	jmp	SHORT readChannelInstrument
readChannelDecode:
	call	decodePitch
	jmp	NEAR PTR extendedFx
readChannelInstrument:
	mov	ax,WORD PTR [si+10H]
	xchg	al,ah
	and	ax,0FFFH
	mov	bx,OFFSET notePeriods
	mov	cx,24H
	push	ds
	mov	dx,cs
	mov	ds,dx

; look up the closest period in the table
readChannelFind:
	cmp	ax,WORD PTR [bx]
	jae	SHORT readChannelRestore
	add	bx,2
	dec	cx
	jne	readChannelFind
readChannelRestore:
	pop	ds
	cmp	BYTE PTR [si+1EH],0
	je	SHORT readChannelFine
readChannelFine:
	mov	ax,WORD PTR cs:[bx]
	mov	WORD PTR [si+1CH],ax
	mov	ax,WORD PTR [si+12H]
	xchg	ah,al
	and	ax,0FF0H
	cmp	ax,0ED0H
	jne	SHORT readChannelRetrig
	jmp	NEAR PTR extendedFx
readChannelRetrig:
	mov	al,BYTE PTR [si+28H]
	test	al,4
	je	SHORT readChannelFlags
	mov	BYTE PTR [si+25H],0
readChannelFlags:
	and	al,40H
	je	SHORT readChannelSample
	mov	BYTE PTR [si+27H],0
readChannelSample:
	mov	ax,WORD PTR [si+14H]
	mov	WORD PTR [si+2],ax
	mov	WORD PTR [si],0
	mov	ax,WORD PTR [si+16H]
	shl	ax,1
	mov	WORD PTR [si+0AH],ax
	mov	cx,WORD PTR [si+1CH]
	call	applyPeriod
	jmp	NEAR PTR extendedFx
readChannelOffset:
	sub	dx,dx
	add	WORD PTR rowOffset,10H
	mov	ax,WORD PTR delayRows
	or	ax,ax
	je	SHORT readChannelSize
	mov	WORD PTR rowsLeft,ax
	mov	WORD PTR delayRows,dx
readChannelSize:
	cmp	WORD PTR delayRows,dx
	je	SHORT readChannelEnd
	dec	WORD PTR rowsLeft
	je	SHORT readChannelEnd
	sub	WORD PTR rowOffset,10H
readChannelEnd:
	cmp	WORD PTR jumpRow,dx
	je	SHORT readChannelLimit
	mov	ax,WORD PTR nextRow
	shl	ax,1
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	WORD PTR rowOffset,ax
	mov	WORD PTR jumpRow,dx
	mov	WORD PTR nextRow,dx
readChannelLimit:
	cmp	WORD PTR rowOffset,400H
	jb	SHORT readChannelActive
readChannelRate:
	mov	ax,WORD PTR nextRow
	shl	ax,1
	shl	ax,1
	shl	ax,1
	shl	ax,1
	mov	WORD PTR rowOffset,ax
	mov	WORD PTR nextRow,dx
	mov	WORD PTR breakPattern,dx
	mov	ax,WORD PTR songPos
	inc	ax
	and	ax,7FH
	mov	WORD PTR songPos,ax
	cmp	ax,WORD PTR songLength
	jne	SHORT readChannelActive
	mov	WORD PTR songPos,dx
	mov	WORD PTR modIdle,1
	ret
readChannelActive:
	cmp	WORD PTR breakPattern,0
	jne	readChannelRate
	ret

; Continue an effect between notes
tickEffect:
	call	waveValue
	mov	ax,WORD PTR [si+12H]
	xchg	al,ah
	and	ax,0FFFH
	je	SHORT setPeriod
	sub	bx,bx
	mov	bl,ah
	cmp	bx,6
	ja	SHORT tickEffectExtended
tickEffectDispatch:
	shl	bx,1
	mov	bx,WORD PTR cs:effectTable[bx]
	jmp	bx
tickEffectExtended:
	cmp	bx,0EH
	je	tickEffectDispatch
	call	setPeriod
	cmp	bl,7
	jne	SHORT tickEffectVolume
	jmp	NEAR PTR tremoloSpeed
tickEffectVolume:
	cmp	bl,0AH
	jne	SHORT tickEffectDone
	jmp	NEAR PTR volumeSlide
tickEffectDone:
	ret

; Set the channel frequency
setPeriod:
	mov	cx,WORD PTR [si+1CH]

; Convert period to a sample step
applyPeriod:
	sub	ax,ax
	or	cx,cx
	je	SHORT applyPeriodSave
	mov	ax,WORD PTR modFreq
	mov	dx,WORD PTR modPeriod
	div	cx
applyPeriodSave:
	mov	WORD PTR [si+8],ax
	ret
fxNone:
	ret
fxArpeggio:
	mov	ax,WORD PTR rowTick
	mov	bx,3
	div	bl
	xchg	al,ah
	or	al,al
	je	SHORT arpBase
	cmp	al,2
	je	SHORT arpeggio
	mov	bl,BYTE PTR [si+13H]
	shr	bl,1
	shr	bl,1
	shr	bl,1
	shr	bl,1
	jmp	SHORT arpIndex

; Pick one of three notes according to the tick
arpeggio:
	mov	bl,BYTE PTR [si+13H]
	and	bl,0FH
arpIndex:
	shl	bx,1
	mov	al,4CH
	mul	BYTE PTR [si+1EH]
	mov	dx,WORD PTR [si+1CH]
	push	di
	mov	di,OFFSET notePeriods
	add	di,ax
	push	ds
	mov	ax,cs
	mov	ds,ax
	mov	cx,24H
arpFind:	cmp	dx,WORD PTR [di]
	jae	SHORT arpPeriod
	add	di,2
	dec	cx
	jne	arpFind
	pop	ds
	pop	di
	ret
arpPeriod:
	mov	cx,WORD PTR [bx+di]
	pop	ds
	pop	di
	jmp	SHORT applyPeriod
arpBase:	mov	cx,WORD PTR [si+1CH]
	jmp	SHORT applyPeriod
arpSet:	sub	ax,ax
	mov	al,BYTE PTR [si+13H]
	and	al,BYTE PTR channelMask
	mov	BYTE PTR channelMask,0FFH
	sub	WORD PTR [si+1CH],ax
	mov	cx,WORD PTR [si+1CH]
	and	cx,0FFFH
	cmp	cx,71H
	jae	SHORT slideUp
	and	WORD PTR [si+1CH],0F000H
	mov	cx,71H
	mov	BYTE PTR [si+1CH],cl
slideUp:	jmp	NEAR PTR applyPeriod
slideDown:
	sub	ax,ax
	mov	al,BYTE PTR [si+13H]
	and	al,BYTE PTR channelMask
	mov	BYTE PTR channelMask,0FFH
	add	WORD PTR [si+1CH],ax
	mov	cx,WORD PTR [si+1CH]
	and	cx,0FFFH
	cmp	cx,358H
	jb	SHORT slideSet
	and	WORD PTR [si+1CH],0F000H
	or	WORD PTR [si+1CH],358H
	mov	cx,WORD PTR [si+1CH]
	and	ch,0FH
slideSet:
	jmp	NEAR PTR applyPeriod

; Find the period for this instrument
decodePitch:
	mov	dx,WORD PTR [si+10H]
	xchg	dh,dl
	and	dx,0FFFH
	mov	al,4EH
	mul	BYTE PTR [si+1EH]
	push	di
	mov	di,OFFSET notePeriods
	add	di,ax
	sub	bx,bx
decodePitchFind:
	cmp	dx,WORD PTR [bx+di]
	jae	SHORT decodePitchFine
	add	bx,2
	cmp	bx,4AH
	jb	decodePitchFind
	mov	bx,46H
decodePitchFine:
	mov	dl,BYTE PTR [si+1EH]
	and	dl,8
	je	SHORT decodePitchPeriod
	or	bx,bx
	je	SHORT decodePitchPeriod
	sub	bx,2
decodePitchPeriod:
	mov	dx,WORD PTR [bx+di]
	pop	di
	mov	WORD PTR [si+22H],dx
	mov	ax,WORD PTR [si+1CH]
	mov	BYTE PTR [si+20H],0
	cmp	dx,ax
	je	SHORT decodePitchReset
	jae	SHORT decodePitchDone
	mov	BYTE PTR [si+20H],1
	ret
decodePitchReset:
	mov	WORD PTR [si+22H],0
decodePitchDone:
	ret
fxToneSlide:
	sub	dx,dx
	mov	al,BYTE PTR [si+13H]
	or	al,al
	je	SHORT toneSlide
	mov	BYTE PTR [si+21H],al
	mov	BYTE PTR [si+13H],dl

; Slide towards the new note
toneSlide:
	cmp	WORD PTR [si+22H],dx
	je	decodePitchDone
	sub	ax,ax
	mov	al,BYTE PTR [si+21H]
	cmp	BYTE PTR [si+20H],dl
	jne	SHORT toneSlideHigher
	add	WORD PTR [si+1CH],ax
	mov	ax,WORD PTR [si+22H]
	cmp	ax,WORD PTR [si+1CH]
	jg	SHORT toneSlideSet
	mov	WORD PTR [si+1CH],ax
	mov	WORD PTR [si+22H],dx
	jmp	SHORT toneSlideSet
toneSlideHigher:
	sub	WORD PTR [si+1CH],ax
	mov	ax,WORD PTR [si+22H]
	cmp	ax,WORD PTR [si+1CH]
	jl	SHORT toneSlideSet
	mov	WORD PTR [si+1CH],ax
	mov	WORD PTR [si+22H],dx
toneSlideSet:
	mov	cx,WORD PTR [si+1CH]
	mov	al,BYTE PTR [si+29H]
	and	al,0FH
	je	SHORT toneSlideApply
	mov	al,4CH
	mul	BYTE PTR [si+1EH]
	push	di
	mov	di,OFFSET notePeriods
	add	di,ax
	sub	bx,bx
toneSlideFind:
	cmp	cx,WORD PTR [bx+di]
	jae	SHORT toneSlideRound
	add	bx,2
	cmp	bx,48H
	jb	toneSlideFind
	mov	bx,46H
toneSlideRound:
	mov	cx,WORD PTR [bx+di]
	pop	di
toneSlideApply:
	jmp	NEAR PTR applyPeriod
fxVibrato:
	mov	al,BYTE PTR [si+13H]
	or	al,al
	je	SHORT vibrato
	mov	bl,BYTE PTR [si+24H]
	and	al,0FH
	je	SHORT vibratoSpeed
	and	bl,0F0H
	or	bl,al
vibratoSpeed:
	mov	al,BYTE PTR [si+13H]
	and	al,0F0H
	je	SHORT vibratoSave
	and	bl,0FH
	or	bl,al
vibratoSave:
	mov	BYTE PTR [si+24H],bl

; Vary the pitch about the current period
vibrato:	mov	al,BYTE PTR [si+25H]
	shr	al,1
	shr	al,1
	and	ax,1FH
	mov	bl,BYTE PTR [si+28H]
	and	bl,3
	je	SHORT vibratoClear
	shl	al,1
	shl	al,1
	shl	al,1
	cmp	bl,1
	je	SHORT vibratoWave
	mov	bl,0FFH
	jmp	SHORT vibratoPhase
vibratoWave:
	cmp	BYTE PTR [si+25H],0
	jge	SHORT vibratoDepth
	mov	bl,0FFH
	sub	bl,al
	jmp	SHORT vibratoPhase
vibratoDepth:
	mov	bl,al
	jmp	SHORT vibratoPhase
vibratoClear:
	sub	bx,bx
	mov	bl,al
	mov	bl,BYTE PTR sineTable[bx]
vibratoPhase:
	mov	al,BYTE PTR [si+24H]
	and	al,0FH
	mul	bl
	push	cx
	mov	cl,7
	shr	ax,cl
	pop	cx
	mov	bx,ax
	mov	ax,WORD PTR [si+1CH]
	cmp	BYTE PTR [si+25H],0
	jl	SHORT vibratoSub
	add	ax,bx
	jmp	SHORT vibratoSet
vibratoSub:
	sub	ax,bx
vibratoSet:
	mov	cx,ax
	call	applyPeriod
	mov	al,BYTE PTR [si+24H]
	shr	ax,1
	shr	ax,1
	and	ax,3CH
	add	BYTE PTR [si+25H],al
	ret
fxToneVolume:
	call	toneSlide
	jmp	SHORT volumeSlide
fxVibVolume:
	call	vibrato

; Limit the volume to the range 0 to 64
volumeSlide:
	mov	al,BYTE PTR [si+13H]
	shr	al,1
	shr	al,1
	shr	al,1
	shr	al,1
	or	al,al
	je	SHORT volDown
volUp:	add	BYTE PTR [si+1FH],al
	cmp	BYTE PTR [si+1FH],40H
	jb	SHORT volTop
	mov	BYTE PTR [si+1FH],40H
volTop:	mov	al,BYTE PTR [si+1FH]
	mul	BYTE PTR [si+32H]
	mov	BYTE PTR [si+0EH],ah
	ret
volDown:	mov	al,BYTE PTR [si+13H]
	and	al,0FH
volSubtract:
	sub	BYTE PTR [si+1FH],al
	jae	SHORT volBottom
	mov	BYTE PTR [si+1FH],0
volBottom:
	mov	al,BYTE PTR [si+1FH]
	mul	BYTE PTR [si+32H]
	mov	BYTE PTR [si+0EH],ah
	ret

; Use the last speed or depth when either is zero
tremoloSpeed:
	mov	al,BYTE PTR [si+13H]
	or	al,al
	je	SHORT tremoloPhase
	mov	bl,BYTE PTR [si+26H]
	and	al,0FH
	je	SHORT tremoloDepth
	and	bl,0F0H
	or	bl,al
tremoloDepth:
	mov	al,BYTE PTR [si+13H]
	and	al,0F0H
	je	SHORT tremoloSave
	and	bl,0FH
	or	bl,al
tremoloSave:
	mov	BYTE PTR [si+26H],bl
tremoloPhase:
	mov	al,BYTE PTR [si+27H]
	shr	al,1
	shr	al,1
	and	ax,1FH
	mov	bl,BYTE PTR [si+28H]
	shr	bl,1
	shr	bl,1
	shr	bl,1
	shr	bl,1
	and	bl,3
	je	SHORT tremoloClear
	shl	al,1
	shl	al,1
	shl	al,1
	cmp	bl,1
	je	SHORT tremoloWave
	mov	bl,0FFH
	jmp	SHORT tremoloScale
tremoloWave:
	cmp	BYTE PTR [si+25H],0
	jge	SHORT tremoloValue
	mov	bl,0FFH
	sub	bl,al
	jmp	SHORT tremoloScale
tremoloValue:
	mov	bl,al
	jmp	SHORT tremoloScale
tremoloClear:
	sub	bx,bx
	mov	bl,al
	mov	bl,BYTE PTR sineTable[bx]
tremoloScale:
	mov	al,BYTE PTR [si+26H]
	and	al,0FH
	mul	bl
	mov	bx,ax
	push	cx
	mov	cl,6
	shr	bx,cl
	pop	cx
	mov	al,BYTE PTR [si+1FH]
	cmp	BYTE PTR [si+27H],0
	jl	SHORT tremoloSub
	add	al,bl
	jmp	SHORT tremoloLimit
tremoloSub:
	sub	al,bl
tremoloLimit:
	jge	SHORT tremoloMax
	sub	ax,ax
tremoloMax:
	cmp	al,40H
	jl	SHORT tremoloSet
	mov	al,40H
tremoloSet:
	mul	BYTE PTR [si+32H]
	mov	BYTE PTR [si+0EH],ah
	mov	al,BYTE PTR [si+26H]
	shr	al,1
	shr	al,1
	and	al,3CH
	add	BYTE PTR [si+27H],al
	ret
fxSampleOffset:
	sub	ax,ax
	mov	al,BYTE PTR [si+13H]
	or	al,al
	je	SHORT sampleOffset
	mov	BYTE PTR [si+2AH],al
sampleOffset:
	mov	al,BYTE PTR [si+2AH]
	push	cx
	mov	cl,8
	shl	ax,cl
	pop	cx
	cmp	ax,WORD PTR [si+0AH]
	jae	SHORT sampleStart
	mov	WORD PTR [si],ax
	ret
sampleStart:
	mov	ax,WORD PTR [si]
	mov	WORD PTR [si+0AH],ax
	ret
fxJump:
	mov	al,BYTE PTR [si+13H]
	dec	al
	mov	BYTE PTR songPos,al
	mov	WORD PTR nextRow,0
	mov	WORD PTR breakPattern,1
	ret
fxVolume:
	mov	al,BYTE PTR [si+13H]
	cmp	al,40H
	jb	SHORT channelVolume
	mov	al,40H
channelVolume:
	mov	BYTE PTR [si+1FH],al
	mul	BYTE PTR [si+32H]
	mov	BYTE PTR [si+0EH],ah
	ret
fxBreak:
	mov	al,BYTE PTR [si+13H]
	mov	bl,al
	shr	al,1
	shr	al,1
	shr	al,1
	shr	al,1
	mov	cl,0AH
	mul	cl
	and	bl,0FH
	add	al,bl
	cmp	al,3FH
	mov	WORD PTR breakPattern,1
	mov	WORD PTR nextRow,0
	jg	SHORT patternDone
	mov	BYTE PTR nextRow,al
patternDone:
	ret
fxSpeed:
	mov	al,BYTE PTR [si+13H]
	or	al,al
	je	SHORT speedDone
	cmp	al,20H
	jae	SHORT speedDone
	mov	WORD PTR rowTick,0
	mov	BYTE PTR ticksPerRow,al
speedDone:
	ret

; Select the extended effect
extendedFx:
	call	waveValue
	mov	bl,BYTE PTR [si+12H]
	and	bx,0FH
	cmp	bx,9
	jb	SHORT extendedFxDispatch
	cmp	bx,0AH
	je	SHORT extendedFxDispatch
	shl	bx,1
	mov	bx,WORD PTR cs:effectTable[bx]
	jmp	bx
extendedFxDispatch:
	jmp	NEAR PTR setPeriod
fxExtended:
	mov	bl,BYTE PTR [si+13H]
	and	bx,0F0H
	shr	bx,1
	shr	bx,1
	shr	bx,1
	mov	bx,WORD PTR cs:extendedTable[bx]
	jmp	bx
fxFilter:
	mov	al,BYTE PTR [si+13H]
	and	al,1
	shl	al,1
	ret
fxFineUp:
	cmp	WORD PTR rowTick,0
	jne	SHORT extendedFxDone
	mov	WORD PTR channelMask,0FH
	jmp	NEAR PTR arpSet
extendedFxDone:
	ret
fxFineDown:
	cmp	WORD PTR rowTick,0
	jne	SHORT extendedFxReturn
	mov	WORD PTR channelMask,0FH
	jmp	NEAR PTR slideDown
extendedFxReturn:
	ret
fxGlissando:
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	and	BYTE PTR [si+29H],0F0H
	or	BYTE PTR [si+29H],al
	ret
fxVibWave:
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	and	BYTE PTR [si+28H],0F0H
	or	BYTE PTR [si+28H],al
	ret
specialFx:
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	mov	BYTE PTR [si+1EH],al
	ret
fxLoop:
	cmp	WORD PTR rowTick,0
	je	SHORT patternLoop
specialFxReturn:
	ret

; Keep the loop count with the channel
patternLoop:
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	je	SHORT loopStart
	cmp	BYTE PTR [si+2CH],0
	je	SHORT loopSave
	dec	BYTE PTR [si+2CH]
	je	specialFxReturn
loopTest:
	mov	al,BYTE PTR [si+2BH]
	mov	BYTE PTR nextRow,al
	mov	BYTE PTR jumpRow,1
	ret
loopSave:
	mov	BYTE PTR [si+2CH],al
	jmp	SHORT loopTest
loopStart:
	mov	ax,WORD PTR rowOffset
	shr	ax,1
	shr	ax,1
	shr	ax,1
	shr	ax,1
	mov	BYTE PTR [si+2BH],al
	ret
fxTremWave:
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	shl	al,1
	shl	al,1
	shl	al,1
	shl	al,1
	and	BYTE PTR [si+28H],0FH
	or	BYTE PTR [si+28H],al
	ret
fxRetrigger:
	mov	bl,BYTE PTR [si+13H]
	and	bl,0FH
	je	SHORT retriggerDone
	sub	ax,ax
	mov	al,BYTE PTR rowTick
	or	al,al
	jne	SHORT retrigger
	mov	cx,WORD PTR [si+10H]
	xchg	ch,cl
	and	cx,0FFFH
	jne	SHORT retrigger
	mov	WORD PTR rowTick,0
retrigger:
	div	bl
	xchg	ah,al
	or	al,al
	jne	SHORT retriggerDone
retriggerStart:
	sub	ax,ax
	mov	WORD PTR [si],ax
	mov	ax,WORD PTR [si+16H]
	shl	ax,1
	mov	WORD PTR [si+0AH],ax
	mov	ax,WORD PTR [si+18H]
	mov	WORD PTR [si+4],ax
	mov	cx,WORD PTR [si+1AH]
	add	ax,cx
	add	ax,cx
	sub	ax,3
	mov	WORD PTR [si+6],ax
retriggerDone:
	ret
fxVolumeUp:
	cmp	WORD PTR rowTick,0
	jne	SHORT fineVolumeDone
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	jmp	NEAR PTR volUp
fineVolumeDone:
	ret
fxVolumeDown:
	cmp	WORD PTR rowTick,0
	jne	SHORT fineDownDone
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	jmp	NEAR PTR volSubtract
fineDownDone:
	ret
fxCut:
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	cmp	al,BYTE PTR rowTick
	jne	SHORT cutNoteDone
	mov	BYTE PTR [si+1FH],0
	mul	BYTE PTR [si+32H]
	mov	BYTE PTR [si+0EH],ah
cutNoteDone:
	ret
fxNoteDelay:
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	cmp	al,BYTE PTR rowTick
	jne	SHORT delayNoteDone
	mov	ax,WORD PTR [si+10H]
	or	ax,ax
	je	SHORT delayNoteDone
	jmp	SHORT retriggerStart
delayNoteDone:
	ret
fxRowDelay:
	cmp	WORD PTR rowTick,0
	jne	SHORT delayRowDone
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	cmp	WORD PTR rowsLeft,0
	jne	SHORT delayRowDone
	inc	al
	mov	BYTE PTR delayRows,al
delayRowDone:
	ret
fxInvert:
	cmp	WORD PTR rowTick,0
	jne	SHORT waveValueDone
	mov	al,BYTE PTR [si+13H]
	and	al,0FH
	shl	al,1
	shl	al,1
	shl	al,1
	shl	al,1
	and	BYTE PTR [si+29H],0FH
	or	BYTE PTR [si+29H],al
	or	al,al
	je	SHORT waveValueDone
waveValue:
	sub	bx,bx
	mov	bl,BYTE PTR [si+29H]
	shr	bl,1
	shr	bl,1
	shr	bl,1
	shr	bl,1
	or	bl,bl
	je	SHORT waveValueDone
	mov	al,BYTE PTR rampTable[bx]
	add	BYTE PTR [si+2DH],al
	mov	al,BYTE PTR [si+2DH]
	and	al,80H
	je	SHORT waveValueDone
	mov	BYTE PTR [si+2DH],0
waveValueDone:
	ret

; Make a new sound file
dosCreate:
	push	bp
	mov	bp,sp
	sub	sp,8
	push	bx
	push	cx
	mov	bl,1
	call	dosErrorMode
	sub	cx,cx
	mov	ah,5BH
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT dosCreateError
	popf
dosCreateDone:
	pop	cx
	pop	bx
	mov	sp,bp
	pop	bp
	ret
dosCreateError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT dosCreateDone

; Write CX from the caller's buffer
dosWrite:
	push	bp
	mov	bp,sp
	sub	sp,8
	push	bx
	push	si
	push	bx
	mov	bl,1
	call	dosErrorMode
	pop	bx
	mov	si,cx
	mov	ah,40H
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT dosWriteError
	popf
	jb	SHORT dosWriteDone
	cmp	ax,si
	je	SHORT dosWriteDone
	mov	ax,0FFFEH
dosWriteDone:
	pop	si
	pop	bx
	mov	sp,bp
	pop	bp
	ret
dosWriteError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT dosWriteDone

; Open a sound file
dosOpen:	push	bp
	mov	bp,sp
	sub	sp,8
	push	bx
	mov	bl,1
	call	dosErrorMode
	mov	ah,3DH
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT dosOpenError
	popf
dosOpenDone:
	pop	bx
	mov	sp,bp
	pop	bp
	ret
dosOpenError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT dosOpenDone

; Move the file pointer
dosSeek:	push	bp
	mov	bp,sp
	sub	sp,8
	push	bx
	push	bx
	mov	bl,1
	call	dosErrorMode
	pop	bx
	mov	ah,42H
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT dosSeekError
	popf
dosSeekDone:
	pop	bx
	mov	sp,bp
	pop	bp
	ret
dosSeekError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT dosSeekDone

; Find the end and put the pointer back
fileSize:
	push	bp
	mov	bp,sp
	sub	sp,8
	push	cx
	sub	cx,cx
	mov	dx,cx
	mov	al,1
	call	dosSeek
	jb	SHORT fileSizeDone
	mov	WORD PTR [bp-6],dx
	mov	WORD PTR [bp-8],ax
	sub	cx,cx
	mov	dx,cx
	mov	al,2
	call	dosSeek
	jb	SHORT fileSizeDone
	mov	WORD PTR [bp-2],dx
	mov	WORD PTR [bp-4],ax
	mov	cx,WORD PTR [bp-6]
	mov	dx,WORD PTR [bp-8]
	sub	al,al
	call	dosSeek
	jb	SHORT fileSizeDone
	mov	dx,WORD PTR [bp-2]
	mov	ax,WORD PTR [bp-4]
fileSizeDone:
	pop	cx
	mov	sp,bp
	pop	bp
	ret

; Read into the transfer buffer
dosRead:	push	bp
	mov	bp,sp
	sub	sp,8
	push	bx
	push	bx
	mov	bl,1
	call	dosErrorMode
	pop	bx
	mov	ah,3FH
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT dosReadError
	popf
dosReadDone:
	pop	bx
	mov	sp,bp
	pop	bp
	ret
dosReadError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT dosReadDone

; Close the sound file
dosClose:
	push	bp
	mov	bp,sp
	sub	sp,8
	push	bx
	push	bx
	mov	bl,1
	call	dosErrorMode
	pop	bx
	mov	ah,3EH
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT dosCloseError
	popf
	sub	ax,ax
dosCloseDone:
	pop	bx
	mov	sp,bp
	pop	bp
	ret
dosCloseError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT dosCloseDone

; Save the drive, path and DTA during a directory search
savedDrive DW 0FFFFH   ; drive to go back to (-1 = none)
rootSlash	DB	'\'
savedDir	DB	64 DUP (0)		; directory to go back to
dtaOfs	DW	0
dtaSeg	DW	0
filesFound	DW	0
	push	bp
	mov	bp,sp
	sub	sp,8
	push	si
	push	ds
	cmp	WORD PTR [bp+6],0
	jne	SHORT filesFoundCheck
	cmp	WORD PTR cs:savedDrive,-1
	jne	SHORT filesFoundDefault
	mov	ah,19H
	int	21H
	sub	ah,ah
	mov	WORD PTR cs:savedDrive,ax
	mov	bl,1
	call	dosErrorMode
	mov	ax,cs
	mov	ds,ax
	mov	si,OFFSET savedDir
	sub	dx,dx
	mov	ah,47H
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT filesFoundError
	popf
	jb	SHORT filesFoundRestore
	sub	ax,ax
	jmp	SHORT filesFoundRestore
filesFoundDefault:
	mov	ax,1
	stc
	jmp	SHORT filesFoundRestore
filesFoundCheck:
	cmp	WORD PTR cs:savedDrive,-1
	je	SHORT filesFoundDefault
	mov	dl,BYTE PTR cs:savedDrive
	mov	ah,0EH
	int	21H
	mov	WORD PTR cs:savedDrive,0FFFFH
	mov	bl,1
	call	dosErrorMode
	push	ds
	mov	ax,cs
	mov	ds,ax
	mov	dx,OFFSET rootSlash
	mov	ah,3BH
	int	21H
	pop	ds
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT filesFoundError
	popf
	jb	SHORT filesFoundRestore
	sub	ax,ax
filesFoundRestore:
	pop	ds
	pop	si
	mov	sp,bp
	pop	bp
	retf	2
filesFoundError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT filesFoundRestore
	push	bp
	mov	bp,sp
	sub	sp,8
	push	ds
	cmp	WORD PTR [bp+0AH],-1
	je	SHORT pathDrive
	mov	dl,BYTE PTR [bp+0AH]
	mov	ah,0EH
	int	21H
	mov	ah,19H
	int	21H
	cmp	BYTE PTR [bp+0AH],al
	je	SHORT pathDrive
	mov	ax,0FH
	stc
	jmp	SHORT pathDone
pathDrive:
	mov	bl,1
	call	dosErrorMode
	lds	dx,DWORD PTR [bp+6]
	mov	ah,3BH
	int	21H
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	jne	SHORT pathError
	popf
	jb	SHORT pathDone
	mov	ah,19H
	int	21H
	add	al,41H
	lds	bx,DWORD PTR [bp+6]
	mov	BYTE PTR [bx],al
	mov	WORD PTR [bx+1],5C3AH
	add	bx,3
	mov	si,bx
	sub	dx,dx
	mov	ah,47H
	int	21H
	sub	ax,ax
pathDone:
	pop	ds
	mov	sp,bp
	pop	bp
	retf	6
pathError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT pathDone
	push	bp
	mov	bp,sp
	sub	sp,8
	push	si
	push	di
	push	ds
	push	es
	mov	WORD PTR cs:filesFound,0
	mov	ah,2FH
	int	21H
	mov	WORD PTR cs:dtaOfs,bx
	mov	WORD PTR cs:dtaSeg,es
	push	ds
	mov	dx,OFFSET DGROUP:fileHeader
	mov	ax,DGROUP
	mov	ds,ax
	mov	ah,1AH
	int	21H
	pop	ds
	mov	bl,1
	call	dosErrorMode
	push	ds
	mov	cx,WORD PTR [bp+8]
	and	cl,7FH
	lds	dx,DWORD PTR [bp+0AH]
	mov	ah,4EH
	int	21H
	pop	ds
	pushf
	sub	bl,bl
	call	dosErrorMode
	cmp	WORD PTR [bp-4],0
	je	SHORT findRestore
	jmp	SHORT findError
findRestore:
	popf
	jae	SHORT findName
	cmp	ax,12H
	stc
	jne	SHORT findClose
	sub	ax,ax
	jmp	SHORT findClose
findName:
	mov	si,OFFSET DGROUP:fileHeader+1EH
	mov	ax,DGROUP
	mov	ds,ax
	les	di,DWORD PTR [bp+0EH]
	jmp	SHORT findCopy

; Ask DOS for the next name
findNext:
	mov	ah,4FH
	int	21H
	jae	SHORT findCopy
	cmp	ax,12H
	stc
	jne	SHORT findClose
	sub	ax,ax
	jmp	SHORT findClose
findCopy:
	push	si
	mov	cx,0CH
	mov	al,BYTE PTR [si-9]
	and	al,7FH
	stosb
findChar:
	lodsb
	or	al,al
	je	SHORT findSpace
	stosb
	loop	findChar
	jcxz	SHORT findSaved
findSpace:
	mov	al,20H
	rep stosb
findSaved:
	pop	si
	mov	ax,WORD PTR [si-4]
	stosw
	mov	ax,WORD PTR [si-2]
	stosb
	or	ah,ah
	je	SHORT findCount
	or	BYTE PTR es:[di-10H],80H
findCount:
	inc	WORD PTR cs:filesFound
	dec	WORD PTR [bp+6]
	jne	SHORT findNext
findClose:
	pushf
	push	ax
	lds	dx,DWORD PTR cs:dtaOfs
	mov	ah,1AH
	int	21H
	pop	ax
	popf
	jb	SHORT findDone
	mov	dx,WORD PTR cs:filesFound
	sub	ax,ax
findDone:
	pop	es
	pop	ds
	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	retf	0CH
findError:
	add	sp,2
	mov	ax,WORD PTR [bp-4]
	stc
	jmp	SHORT findClose

; Change the critical error vector
dosErrorMode:
	push	es
	push	ds
	push	dx
	push	ax
	or	bl,bl
	je	SHORT dosErrorModeSet
	mov	WORD PTR [bp-4],0
	mov	ax,3524H
	int	21H
	mov	WORD PTR [bp-6],es
	mov	WORD PTR [bp-8],bx
	mov	ax,2524H
	mov	dx,OFFSET dosErrorModeSave
	push	cs
	pop	ds
dosErrorModeGet:
	int	21H
	pop	ax
	pop	dx
	pop	ds
	pop	es
	ret
dosErrorModeSet:
	mov	ax,2524H
	lds	dx,DWORD PTR [bp-8]
	jmp	SHORT dosErrorModeGet

; pass the disk error back to the file routine
dosErrorModeSave:
	cli
	push	bp
	mov	bp,sp
	mov	bp,WORD PTR [bp+14H]
	mov	WORD PTR [bp-2],ax
	mov	ax,di
	sub	ah,ah
	add	al,13H
	mov	WORD PTR [bp-4],ax
	pop	bp
	sub	ax,ax
	iret
checkDates:
	push	ds
	push	es
	mov	ax,DGROUP
	mov	ds,ax
	mov	es,ax
	mov	bx,OFFSET DGROUP:tuneTable
	mov	ax,WORD PTR [bx]
	mov	dx,WORD PTR [bx+2]
	xor	ax,WORD PTR [bx-0BH]
	add	dl,BYTE PTR [bx-0CH]
	sub	dh,BYTE PTR [bx-0CH]
	shr	WORD PTR [bx-9],1
	rcr	WORD PTR [bx-7],1
	mov	si,ax
	mov	di,dx
	sub	bx,bx
	sub	ax,WORD PTR dosDate
	je	SHORT checkDatesType
	jae	SHORT checkDatesDevice
checkDatesType:
	jb	SHORT checkDatesClear
	sub	dh,BYTE PTR dosMonth
	jb	SHORT checkDatesClear
	jne	SHORT checkDatesDevice
	sub	dl,BYTE PTR dosDay
	jae	SHORT checkDatesDevice
checkDatesClear:
	sub	ax,ax
	dec	ah
	or	BYTE PTR tuneFlags,al
	jmp	SHORT checkDatesReset
checkDatesDevice:
	mov	dx,di
	mov	ax,si
	cmp	dh,1
	jne	SHORT checkDatesDrive
	mov	dh,0DH
	dec	ax
checkDatesDrive:
	dec	dh
	mov	bx,WORD PTR dosDate
	mov	cl,BYTE PTR dosDay
	mov	ch,BYTE PTR dosMonth
	cmp	bx,ax
	jb	checkDatesClear
	jne	SHORT checkDatesReset
	cmp	ch,dh
	jb	checkDatesClear
checkDatesReset:
	sub	ax,ax
	mov	di,ax
	mov	WORD PTR tuneName,ax
	cld
	mov	cx,8000H
checkDatesScan:
	repne	scasb
	jne	SHORT checkDatesLength
	cmp	BYTE PTR es:[di],al
	jne	checkDatesScan
	inc	di
	cmp	WORD PTR es:[di],1
	jne	SHORT checkDatesLength
	sub	di,2
	mov	WORD PTR tuneName,di
checkDatesLength:
	mov	cx,2
	mov	si,OFFSET DGROUP:dosDate
	mov	di,OFFSET DGROUP:rtcDate
	shr	WORD PTR [di],1
	rcr	WORD PTR [di+2],1
	repe	cmpsw
	je	SHORT checkDatesDone
	sub	ax,ax
	dec	ah
	or	BYTE PTR tuneFlags,al
checkDatesDone:
	pop	es
	pop	ds
	ret
	cmp	ax,WORD PTR es:[bx]
	stc
	jne	checkDatesLength
	clc
	DB	0EAH			; JMP FAR to the previous handler
rtcRegs	DB	32H,9,8,7		; century, year, month, day
dosVector	DW	84H

; Read the DOS and calendar clock dates
readDates:
	push	ds
	pushf
	sub	ax,ax
	mov	ds,ax
	mov	ah,2AH
	mov	cx,0FFFFH
	mov	si,OFFSET DGROUP:dosDate
	mov	di,170H
	mov	bx,WORD PTR cs:dosVector
	call	DWORD PTR [bx]
	pop	ds
	shl	dx,1
	rcl	cx,1
	mov	WORD PTR [si],cx
	mov	WORD PTR [si+2],dx
	mov	ax,di
	mov	si,OFFSET rtcRegs
	mov	di,OFFSET DGROUP:rtcDate
	mov	WORD PTR [di],cx
	mov	WORD PTR [di+2],dx
	cli
	xchg	ax,dx
	lods	BYTE PTR cs:[si]
	dec	dh
	out	dx,al
	inc	dx
	in	al,dx
	cmp	al,19H
	jne	SHORT readDatesDone
	mov	ah,al
	lods	BYTE PTR cs:[si]
	dec	dx
	out	dx,al
	inc	dx
	in	al,dx
	mov	cx,ax
	and	al,0FH
	mov	ah,cl
	and	ah,0F0H
	shr	ah,1
	shr	ah,1
	shr	ah,1
	shr	ah,1
	aad
	push	ax
	mov	al,ch
	and	al,0FH
	mov	ah,ch
	and	ah,0F0H
	shr	ah,1
	shr	ah,1
	shr	ah,1
	shr	ah,1
	aad
	push	dx
	mov	dx,64H
	mul	dx
	pop	dx
	pop	cx
	add	ax,cx
	mov	WORD PTR [di],ax
	lods	BYTE PTR cs:[si]
	dec	dx
	out	dx,al
	inc	dx
	in	al,dx
	mov	ah,al
	mov	cx,100H
readDatesDelay:
	loop	readDatesDelay
	mov	ah,al
	shr	ah,1
	shr	ah,1
	shr	ah,1
	shr	ah,1
	and	ax,0F0FH
	aad
	mov	BYTE PTR [di+3],al
	lods	BYTE PTR cs:[si]
	dec	dx
	out	dx,al
	inc	dx
	in	al,dx
	sti
	mov	ah,al
	shr	ah,1
	shr	ah,1
	shr	ah,1
	shr	ah,1
	and	ax,0F0FH
	aad
	mov	BYTE PTR [di+2],al
	shl	WORD PTR [di],1
	rcl	WORD PTR [di+2],1
readDatesDone:
	clc
	ret

; Check the FM timers at 388h
testFM:	mov	dx,388H
	sub	cx,cx
testFMFirst:
	inc	ch
	sub	cl,cl
	call	writeFM
	cmp	ch,3FH
	jb	testFMFirst
testFMSecond:
	inc	ch
	mov	cl,3FH
	call	writeFM
	cmp	ch,5FH
	jb	testFMSecond
testFMThird:
	inc	ch
	sub	cl,cl
	call	writeFM
	cmp	ch,0F5H
	jb	testFMThird
	mov	cx,100H
	call	writeFM
	mov	cx,460H
	call	writeFM
	mov	cx,480H
	call	writeFM
	sub	ax,ax
	in	al,dx
	push	ax
	mov	cx,2FFH
	call	writeFM
	mov	cx,421H
	call	writeFM
	mov	ax,0AH
testFMTime:
	mov	cx,WORD PTR tuneCount
testFMWait:
	loop	testFMWait
	dec	ax
	jne	testFMTime
	in	al,dx
	push	ax
	mov	cx,460H
	call	writeFM
	mov	cx,480H
	call	writeFM
	pop	bx
	pop	cx
	and	bx,0E0H
	and	cx,0E0H
	cmp	bx,0C0H
	jne	SHORT testFMError
	or	cx,cx
	jne	SHORT testFMError
	sub	ax,ax
	ret
testFMError:
	mov	ax,0DCH
	stc
	ret

; Allow time between the address and data writes
writeFM:	push	cx
	mov	ax,cx
	xchg	ah,al
	mov	cx,WORD PTR tuneCount
writeFMOuter:
	loop	writeFMOuter
	out	dx,al
	mov	cx,WORD PTR ioDelay
writeFMInner:
	loop	writeFMInner
	inc	dx
	mov	al,ah
	out	dx,al
	dec	dx
	pop	cx
	ret
startTick	DW	0
endTick	DW	0
elapsedTicks	DW	0
savedFlags	DB	0
timerMode	DB	0

; Start the interval count on channel zero
startTimer:
	push	ax
	pushf
	pop	ax
	mov	BYTE PTR cs:savedFlags,ah
	and	ah,0FDH
	push	ax
	sti
	mov	al,34H
	out	43H,al
	jmp	SHORT startTimerDelay1
startTimerDelay1:
	jmp	SHORT startTimerDelay2
startTimerDelay2:
	jmp	SHORT startTimerDelay3
startTimerDelay3:
	sub	al,al
	out	40H,al
	jmp	SHORT startTimerDelay4
startTimerDelay4:
	jmp	SHORT startTimerDelay5
startTimerDelay5:
	jmp	SHORT startTimerDelay6
startTimerDelay6:
	out	40H,al
	jmp	SHORT startTimerDelay7
startTimerDelay7:
	jmp	SHORT startTimerDelay8
startTimerDelay8:
	jmp	SHORT startTimerDelay9
startTimerDelay9:
	jmp	SHORT startTimerDelay10
startTimerDelay10:
	jmp	SHORT startTimerDelay11
startTimerDelay11:
	jmp	SHORT startTimerDelay12
startTimerDelay12:
	jmp	SHORT startTimerDelay13
startTimerDelay13:
	jmp	SHORT startTimerDelay14
startTimerDelay14:
	jmp	SHORT startTimerDelay15
startTimerDelay15:
	cli
	mov	al,34H
	out	43H,al
	jmp	SHORT startTimerDelay16
startTimerDelay16:
	jmp	SHORT startTimerDelay17
startTimerDelay17:
	jmp	SHORT startTimerDelay18
startTimerDelay18:
	sub	al,al
	out	40H,al
	jmp	SHORT startTimerDelay19
startTimerDelay19:
	jmp	SHORT startTimerDelay20
startTimerDelay20:
	jmp	SHORT startTimerDelay21
startTimerDelay21:
	sub	al,al
	out	40H,al
	popf
	pop	ax
	ret

; Check for a pending clock interrupt at the end
readTimer:
	push	ax
	push	cx
	pushf
	mov	al,0
	out	43H,al
	mov	al,0AH
	out	20H,al
	jmp	SHORT readTimerDelay1
readTimerDelay1:
	jmp	SHORT readTimerDelay2
readTimerDelay2:
	jmp	SHORT readTimerDelay3
readTimerDelay3:
	in	al,20H
	and	al,1
	mov	BYTE PTR cs:timerMode,al
	sti
	in	al,40H
	jmp	SHORT readTimerDelay4
readTimerDelay4:
	jmp	SHORT readTimerDelay5
readTimerDelay5:
	jmp	SHORT readTimerDelay6
readTimerDelay6:
	mov	ah,al
	in	al,40H
	xchg	ah,al
	neg	ax
	mov	WORD PTR cs:startTick,ax
	mov	WORD PTR cs:endTick,0
	mov	cx,10H
	cli
readTimerDelay7:
	call	resetClock
	call	latchTimer
	loop	readTimerDelay7
	mov	al,36H
	out	43H,al
	jmp	SHORT readTimerDelay8
readTimerDelay8:
	sub	al,al
	out	40H,al
	jmp	SHORT readTimerDelay9
readTimerDelay9:
	out	40H,al
	sti
	add	WORD PTR cs:endTick,8
	mov	cl,4
	shr	WORD PTR cs:endTick,cl
	pop	ax
	mov	ch,BYTE PTR cs:savedFlags
	and	ch,2
	and	ah,0FDH
	or	ah,ch
	push	ax
	popf
	pop	cx
	pop	ax
	ret

; Reload both halves of the counter
resetClock:
	push	ax
	pushf
	mov	al,34H
	out	43H,al
	jmp	SHORT resetClockDelay1
resetClockDelay1:
	jmp	SHORT resetClockDelay2
resetClockDelay2:
	jmp	SHORT resetClockDelay3
resetClockDelay3:
	sub	al,al
	out	40H,al
	jmp	SHORT resetClockDelay4
resetClockDelay4:
	jmp	SHORT resetClockDelay5
resetClockDelay5:
	jmp	SHORT resetClockDelay6
resetClockDelay6:
	out	40H,al
	popf
	pop	ax
	ret

; Latch the count before reading either half
latchTimer:
	push	ax
	push	cx
	pushf
	mov	al,0
	out	43H,al
	jmp	SHORT latchTimerDelay1
latchTimerDelay1:
	jmp	SHORT latchTimerDelay2
latchTimerDelay2:
	jmp	SHORT latchTimerDelay3
latchTimerDelay3:
	in	al,40H
	jmp	SHORT latchTimerDelay4
latchTimerDelay4:
	jmp	SHORT latchTimerDelay5
latchTimerDelay5:
	jmp	SHORT latchTimerDelay6
latchTimerDelay6:
	mov	ah,al
	in	al,40H
	xchg	ah,al
	neg	ax
	add	WORD PTR cs:endTick,ax
	popf
	pop	cx
	pop	ax
	ret
endTimer:
	pushf
	push	bx
	push	cx
	push	dx
	push	si
	push	ds
	push	cs
	pop	ds
	sub	ax,ax
	mov	WORD PTR cs:elapsedTicks,ax
	mov	ax,WORD PTR cs:startTick
	sub	ax,WORD PTR cs:endTick
	mov	dx,20BDH
	mul	dx
	mov	bx,2710H
	div	bx
	mov	WORD PTR cs:elapsedTicks,ax
	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	popf
	ret

; Entry points in order by BASIC function number
functionTable	DW	OFFSET doSysInfoDac
	DW	OFFSET doInitDac
	DW	OFFSET doExitDac
	DW	OFFSET doAtExitDac
	DW	OFFSET doLoadDac
	DW	OFFSET doPlayDac
	DW	OFFSET doRecordDac
	DW	OFFSET doStoreDac
	DW	OFFSET doEndDac
	DW	OFFSET doPauseDac
	DW	OFFSET doDeallocDac
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET doSetAllDac
	DW	OFFSET doSetVolumeDac
	DW	OFFSET doSetIntRateDac
	DW	OFFSET doSetPriorityDac
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET doGetBufferDataDac
	DW	OFFSET doGetBytePosDac
	DW	OFFSET doSetAllSBP
	DW	OFFSET doSetVolMainSBP
	DW	OFFSET doSetVolVocSBP
	DW	OFFSET doSetLevelMicSBP
	DW	OFFSET doSetLevelCDSBP
	DW	OFFSET doSetLevelLineSBP
	DW	OFFSET doSetFilterOutSBP
	DW	OFFSET doSetFilterInSBP
	DW	OFFSET doSetSourceSBP
	DW	OFFSET doSetStereoSBP
	DW	OFFSET doSetSpeakerSB
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET badfunc
	DW	OFFSET doGetMixerRegSBP
	DW	OFFSET doGetDacSB
	DW	OFFSET doExitMod
	DW	OFFSET doAtExitMod
	DW	OFFSET doLoadMod
	DW	OFFSET doPlayMod
	DW	OFFSET doEndMod
	DW	OFFSET doPauseMod
	DW	OFFSET doSetIntRateMod
	DW	OFFSET doSetSpeedMod
	DW	OFFSET doSetVolumeMod
	DW	OFFSET doSetPositionMod
	DW	OFFSET doSetStereoMod
	DW	OFFSET doSetFastMod

; Get the call number from the parameter block
RUCKUS	LABEL	FAR
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	push	es
	pushf
	cld
	mov	dx,DGROUP
	mov	es,dx
	lds	si,DWORD PTR [bp+6]
	mov	bx,WORD PTR [si]
	cmp	bx,3DH
	mov	ax,0C8H
	ja	SHORT RUCKUSError
	cmp	bl,1
	jbe	SHORT RUCKUSDispatch
	cmp	WORD PTR es:[OFFSET DGROUP:dacReady],0
	mov	ax,0DFH
	je	SHORT RUCKUSError
RUCKUSDispatch:
	mov	WORD PTR [si+2],0
	shl	bx,1
	call	WORD PTR cs:functionTable[bx]
RUCKUSDone:
	popf
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	4
RUCKUSError:
	mov	WORD PTR [si+2],ax
	stc
	jmp	SHORT RUCKUSDone

; Return a bad function number to BASIC
badfunc:	mov	ax,0C8H
	add	sp,2
	jmp	SHORT RUCKUSError
doSysInfoDac:
	push	ds
	push	si
	FCALL	SysInfoDac
	sub	ax,ax
	ret

; Unpack board settings in call order
doInitDac:
	push	WORD PTR [si+4]
	push	WORD PTR [si+6]
	push	WORD PTR [si+8]
	push	WORD PTR [si+0AH]
	push	WORD PTR [si+0CH]
	FCALL	InitDac
	jb	SHORT doInitDacDone
	mov	WORD PTR [si+18H],SEG RUCKUS
	mov	WORD PTR [si+16H],OFFSET ExitMod
	mov	WORD PTR [si+14H],SEG RUCKUS
	mov	WORD PTR [si+12H],OFFSET ExitDac
	mov	WORD PTR [si+10H],DGROUP
	mov	WORD PTR [si+0EH],OFFSET DGROUP:dacDevice
	sub	ax,ax
	ret
doInitDacDone:
	mov	WORD PTR [si+2],ax
	ret
doExitDac:
	FCALL	ExitDac
	jb	SHORT doExitDacDone
	sub	ax,ax
	ret
doExitDacDone:
	mov	WORD PTR [si+2],ax
	ret
doAtExitDac:
	FCALL	AtExitDac
	jb	SHORT doAtExitDacDone
	sub	ax,ax
	ret
doAtExitDacDone:
	mov	WORD PTR [si+2],ax
	ret

; Return the sound address in the same block
doLoadDac:
	push	WORD PTR [si+6]
	push	WORD PTR [si+4]
	push	WORD PTR [si+0AH]
	push	WORD PTR [si+8]
	push	WORD PTR [si+0EH]
	push	WORD PTR [si+0CH]
	push	WORD PTR [si+10H]
	FCALL	LoadDac
	jb	SHORT doLoadDacDone
	cmp	WORD PTR [si+10H],0
	je	SHORT doLoadDacCall
	mov	WORD PTR [si+12H],dx
	sub	ax,ax
	mov	dx,ax
doLoadDacCall:
	mov	WORD PTR [si+16H],dx
	mov	WORD PTR [si+14H],ax
	sub	ax,ax
	ret
doLoadDacDone:
	mov	WORD PTR [si+2],ax
	ret
doPlayDac:
	push	WORD PTR [si+4]
	push	WORD PTR [si+6]
	push	WORD PTR [si+0AH]
	push	WORD PTR [si+8]
	FCALL	PlayDac
	jb	SHORT doPlayDacDone
	sub	ax,ax
	ret
doPlayDacDone:
	mov	WORD PTR [si+2],ax
	ret

; Save the recording buffer for the caller
doRecordDac:
	push	WORD PTR [si+4]
	push	WORD PTR [si+6]
	push	WORD PTR [si+0AH]
	push	WORD PTR [si+8]
	push	WORD PTR [si+0EH]
	push	WORD PTR [si+0CH]
	push	WORD PTR [si+10H]
	FCALL	RecordDac
	jb	SHORT doRecordDacDone
	cmp	WORD PTR [si+6],0
	je	SHORT doRecordDacSave
	mov	WORD PTR [si+6],dx
	jmp	SHORT doRecordDacClear
doRecordDacSave:
	mov	WORD PTR [si+8],ax
	mov	WORD PTR [si+0AH],dx
doRecordDacClear:
	sub	ax,ax
	ret
doRecordDacDone:
	mov	WORD PTR [si+2],ax
	ret
doStoreDac:
	push	WORD PTR [si+6]
	push	WORD PTR [si+4]
	push	WORD PTR [si+0AH]
	push	WORD PTR [si+8]
	push	WORD PTR [si+0CH]
	push	WORD PTR [si+0EH]
	FCALL	StoreDac
	jb	SHORT doStoreDacDone
	ret
doStoreDacDone:
	mov	WORD PTR [si+2],ax
	ret
doEndDac:
	FCALL	EndDac
	jb	SHORT doEndDacDone
	sub	ax,ax
	ret
doEndDacDone:
	mov	WORD PTR [si+2],ax
	ret
doPauseDac:
	push	WORD PTR [si+4]
	FCALL	PauseDac
	jb	SHORT doPauseDacDone
	sub	ax,ax
	ret
doPauseDacDone:
	mov	WORD PTR [si+2],ax
	ret
doDeallocDac:
	push	WORD PTR [si+4]
	push	WORD PTR [si+6]
	FCALL	DeallocDac
	jb	SHORT doDeallocDacDone
	sub	ax,ax
	ret
doDeallocDacDone:
	mov	WORD PTR [si+2],ax
	ret

; Set volume, interrupt rate and priority together
doSetAllDac:
	call	doSetVolumeDac
	jb	SHORT doSetAllDacDone
	call	doSetIntRateDac
	jb	SHORT doSetAllDacDone
	call	doSetPriorityDac
	jb	SHORT doSetAllDacDone
doSetAllDacDone:
	ret
doSetVolumeDac:
	push	WORD PTR [si+4]
	FCALL	SetVolumeDac
	jb	SHORT doSetVolumeDacDone
	sub	ax,ax
	ret
doSetVolumeDacDone:
	mov	WORD PTR [si+2],ax
	ret
doSetIntRateDac:
	push	WORD PTR [si+6]
	FCALL	SetIntRateDac
	jb	SHORT doSetIntRateDacDone
	sub	ax,ax
	ret
doSetIntRateDacDone:
	mov	WORD PTR [si+2],ax
	ret
doSetPriorityDac:
	push	WORD PTR [si+8]
	FCALL	SetPriorityDac
	jb	SHORT doSetPriorityDacDone
	sub	ax,ax
	ret
doSetPriorityDacDone:
	mov	WORD PTR [si+2],ax
	ret
doGetBufferDataDac:
	push	WORD PTR [si+10H]
	push	WORD PTR [si+0EH]
	push	WORD PTR [si+0CH]
	push	WORD PTR [si+0AH]
	push	WORD PTR [si+8]
	FCALL	GetBufferDataDac
	or	ax,ax
	je	SHORT doGetBufferDataDacDone
	sub	ax,ax
	ret
doGetBufferDataDacDone:
	mov	ax,0DFH
	mov	WORD PTR [si+2],ax
	ret
doGetBytePosDac:
	FCALL	GetBytePosDac
	mov	WORD PTR [si+4],ax
	mov	WORD PTR [si+6],dx
	sub	ax,ax
	ret

; Apply the Pro mixer settings in turn
doSetAllSBP:
	call	doSetVolMainSBP
	jb	SHORT doSetAllSBPDone
	call	doSetVolVocSBP
	jb	SHORT doSetAllSBPDone
	call	doSetLevelMicSBP
	jb	SHORT doSetAllSBPDone
	call	doSetLevelCDSBP
	jb	SHORT doSetAllSBPDone
	call	doSetLevelLineSBP
	jb	SHORT doSetAllSBPDone
	call	doSetFilterOutSBP
	jb	SHORT doSetAllSBPDone
	call	doSetFilterInSBP
	jb	SHORT doSetAllSBPDone
	call	doSetSourceSBP
	jb	SHORT doSetAllSBPDone
	call	doSetStereoSBP
doSetAllSBPDone:
	ret
doSetVolMainSBP:
	sub	ax,ax
	push	ax
	push	WORD PTR [si+4]
doSetVolMainSBPCall:
	FCALL	setDacLevels
	jb	SHORT doSetVolMainSBPDone
	sub	ax,ax
	ret
doSetVolMainSBPDone:
	mov	WORD PTR [si+2],ax
	ret
doSetVolVocSBP:
	mov	ax,1
	push	ax
	push	WORD PTR [si+6]
	jmp	SHORT doSetVolMainSBPCall
doSetLevelMicSBP:
	mov	ax,2
	push	ax
	mov	bx,WORD PTR [si+8]
	mov	bh,bl
	push	bx
	jmp	SHORT doSetVolMainSBPCall
doSetLevelCDSBP:
	mov	ax,3
	push	ax
	push	WORD PTR [si+0AH]
	jmp	SHORT doSetVolMainSBPCall
doSetLevelLineSBP:
	mov	ax,4
	push	ax
	push	WORD PTR [si+0CH]
	jmp	SHORT doSetVolMainSBPCall
doSetFilterOutSBP:
	mov	ax,1
	push	ax
	push	WORD PTR [si+0EH]
doSetFilterOutSBPCall:
	FCALL	setMixerLevels
	jb	SHORT doSetFilterOutSBPDone
	sub	ax,ax
	ret
doSetFilterOutSBPDone:
	mov	WORD PTR [si+2],ax
	ret
doSetFilterInSBP:
	sub	ax,ax
	push	ax
	push	WORD PTR [si+10H]
	jmp	SHORT doSetFilterOutSBPCall
doSetSourceSBP:
	push	WORD PTR [si+12H]
	FCALL	SetSourceSBP
	jb	SHORT doSetSourceSBPDone
	sub	ax,ax
	ret
doSetSourceSBPDone:
	mov	WORD PTR [si+2],ax
	ret
doSetStereoSBP:
	push	WORD PTR [si+14H]
	FCALL	SetStereoSBP
	jb	SHORT doSetStereoSBPDone
	sub	ax,ax
	ret
doSetStereoSBPDone:
	mov	WORD PTR [si+2],ax
	ret
doSetSpeakerSB:
	push	WORD PTR [si+4]
	FCALL	SetSpeakerSB
	sub	ax,ax
	ret
doGetMixerRegSBP:
	push	WORD PTR [si+12H]
	FCALL	GetMixerRegSBP
	jb	SHORT doGetMixerRegSBPDone
	ret
doGetMixerRegSBPDone:
	mov	WORD PTR [si+2],ax
	sub	ax,ax
	ret
doGetDacSB:
	FCALL	GetDacSB
	jb	SHORT doGetDacSBDone
	ret
doGetDacSBDone:
	mov	WORD PTR [si+2],ax
	sub	ax,ax
	ret
doExitMod:
	FCALL	ExitMod
	jb	SHORT doExitModDone
	sub	ax,ax
	ret
doExitModDone:
	mov	WORD PTR [si+2],ax
	ret
doAtExitMod:
	FCALL	AtExitMod
	jb	SHORT doAtExitModDone
	sub	ax,ax
	ret
doAtExitModDone:
	mov	WORD PTR [si+2],ax
	ret

; Return the module information to BASIC
doLoadMod:
	push	WORD PTR [si+6]
	push	WORD PTR [si+4]
	push	WORD PTR [si+0AH]
	push	WORD PTR [si+8]
	push	WORD PTR [si+10H]
	FCALL	LoadMod
	jb	SHORT doLoadModDone
	cmp	WORD PTR [si+10H],0
	je	SHORT doLoadModCall
	mov	WORD PTR [si+12H],dx
	sub	ax,ax
	mov	dx,ax
doLoadModCall:
	mov	WORD PTR [si+16H],dx
	mov	WORD PTR [si+14H],ax
	sub	ax,ax
	ret
doLoadModDone:
	mov	WORD PTR [si+2],ax
	ret
doPlayMod:
	push	WORD PTR [si+4]
	push	WORD PTR [si+0CH]
	push	WORD PTR [si+6]
	FCALL	PlayMod
	jb	SHORT doPlayModDone
	sub	ax,ax
	ret
doPlayModDone:
	mov	WORD PTR [si+2],ax
	ret
doEndMod:
	FCALL	EndMod
	jb	SHORT doEndModDone
	sub	ax,ax
	ret
doEndModDone:
	mov	WORD PTR [si+2],ax
	ret
doPauseMod:
	push	WORD PTR [si+4]
	FCALL	PauseMod
	jb	SHORT doPauseModDone
	sub	ax,ax
	ret
doPauseModDone:
	mov	WORD PTR [si+2],ax
	ret
doSetIntRateMod:
	push	WORD PTR [si+10H]
	FCALL	SetIntRateMod
	jb	SHORT doSetIntRateModDone
	sub	ax,ax
	ret
doSetIntRateModDone:
	mov	WORD PTR [si+2],ax
	ret
doSetSpeedMod:
	push	WORD PTR [si+14H]
	FCALL	SetSpeedMod
	jb	SHORT doSetSpeedModDone
	sub	ax,ax
	ret
doSetSpeedModDone:
	mov	WORD PTR [si+2],ax
	ret
doSetVolumeMod:
	push	WORD PTR [si+4]
	push	WORD PTR [si+6]
	push	WORD PTR [si+8]
	push	WORD PTR [si+0AH]
	FCALL	SetVolumeMod
	jb	SHORT doSetVolumeModDone
	sub	ax,ax
	ret
doSetVolumeModDone:
	mov	WORD PTR [si+2],ax
	ret
doSetPositionMod:
	push	WORD PTR [si+12H]
	FCALL	SetPositionMod
	jb	SHORT doSetPositionModDone
	sub	ax,ax
	ret
doSetPositionModDone:
	mov	WORD PTR [si+2],ax
	ret
doSetStereoMod:
	push	WORD PTR [si+0CH]
	FCALL	SetStereoMod
	jb	SHORT doSetStereoModDone
	sub	ax,ax
	ret
doSetStereoModDone:
	mov	WORD PTR [si+2],ax
	ret
doSetFastMod:
	push	WORD PTR [si+0EH]
	push	WORD PTR [si+16H]
	FCALL	SetFastMod
	jb	SHORT doSetFastModDone
	sub	ax,ax
	ret
doSetFastModDone:
	mov	WORD PTR [si+2],ax
	ret
RUCKUS_TEXT ENDS
	END
