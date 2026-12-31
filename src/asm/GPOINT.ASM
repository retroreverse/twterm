; GPOINT MODE%, COLOUR%, X%, Y%
; Use 0 for replace or 18h for XOR.

	INCLUDE	EVGFX.INC

pMODE	EQU	[bp+12]
pCOLOR	EQU	[bp+10]
pX	EQU	[bp+8]
pY	EQU	[bp+6]

GCTRL	EQU	3CEH

	EXTRN	PIXADR:FAR

GPOINT_TEXT SEGMENT WORD PUBLIC 'CODE'
	ASSUME	CS:GPOINT_TEXT,DS:DGROUP
	PUBLIC	GPOINT

GPOINT	PROC	FAR
	push	bp
	mov	bp,sp
	push	si
	push	di
	cld
	mov	bx,pMODE
	mov	di,[bx]
	mov	bx,pCOLOR
	mov	si,[bx]
	mov	bx,pY
	mov	ax,[bx]
	mov	PENY,ax
	mov	bx,pX
	mov	bx,[bx]
	mov	PENX,bx
	mov	cx,ROWLEN
	call	PIXADR
	shl	ah,cl
	mov	dx,GCTRL
	mov	al,8
	out	dx,ax
	mov	ax,205H
	out	dx,ax
	mov	ax,di
	xchg	ah,al
	mov	al,3
	out	dx,ax
	mov	al,es:[bx]		; fill the latches
	mov	ax,si
	mov	es:[bx],al
	mov	ax,0FF08H
	out	dx,ax
	mov	ax,5
	out	dx,ax
	mov	ax,3
	out	dx,ax
	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	ret	8
GPOINT	ENDP

GPOINT_TEXT ENDS
	END
