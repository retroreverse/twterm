; DOS memory for the sound driver
; DOSMEMA takes paragraphs in BX and returns the segment in AX.
; On error carry is set and BX is the largest block.
; DOSMEMF takes the segment in ES.

DGROUP	GROUP	_DATA
_DATA	SEGMENT WORD PUBLIC 'DATA'
	EXTRN	UMBFLG:WORD
_DATA	ENDS

DOSMEM_TEXT SEGMENT WORD PUBLIC 'CODE'
	ASSUME	CS:DOSMEM_TEXT,DS:DGROUP
	PUBLIC	DOSMEMA,DOSMEMF

umblnk	EQU	WORD PTR [bp-8]		; saved UMB link state (-1 = unknown)
strat	EQU	WORD PTR [bp-6]
lnkchg	EQU	WORD PTR [bp-4]
strchg	EQU	WORD PTR [bp-2]

DOSMEMA	PROC	FAR
	push	bp
	mov	bp,sp
	sub	sp,8
	push	bx
	sub	ax,ax
	mov	umblnk,-1
	mov	strat,ax
	mov	lnkchg,ax
	mov	strchg,ax
	test	BYTE PTR UMBFLG+1,1
	je	conv
	mov	ax,5802H
	int	21H
	jb	nolink
	mov	umblnk,ax
nolink:	mov	ax,5800H
	int	21H
	jb	alloc
	mov	strat,ax
	cmp	strat,40H
	jb	lowfst
	mov	bx,1
	mov	strchg,bx
	mov	ax,5801H
	int	21H
lowfst:	mov	ax,umblnk
	or	ax,ax
	jle	alloc
	mov	lnkchg,1
	sub	bx,bx
	mov	ax,5803H
	int	21H
alloc:	pop	bx
	mov	ah,48H
	int	21H
	pushf
	push	ax
	push	bx
	cmp	lnkchg,1
	jne	nolnk
	mov	bx,umblnk
	mov	ax,5803H
	int	21H
nolnk:	cmp	strchg,1
	jne	nostr
	mov	bx,strat
	mov	ax,5801H
	int	21H
nostr:	pop	bx
	pop	ax
	popf
	mov	sp,bp
	pop	bp
	ret

conv:	test	UMBFLG,1
	je	alloc
	mov	ax,5802H
	int	21H
	jb	nolnk2
	mov	umblnk,ax
nolnk2:	mov	ax,5800H
	int	21H
	jb	alloc
	mov	strat,ax
	mov	bx,81H
	mov	strchg,1
	mov	ax,5801H
	int	21H
	mov	bx,1
	mov	lnkchg,bx
	mov	ax,5803H
	int	21H
	jmp	alloc
DOSMEMA	ENDP

DOSMEMF	PROC	FAR
	mov	ah,49H
	int	21H
	ret
DOSMEMF	ENDP

DOSMEM_TEXT ENDS
	END
