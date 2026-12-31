; X% = FPRINT%(MODE%, TEXT$, X%, Y%, FORE%, BACK%, SPACING%)
; Return the next X position.  FPRINTC clips to the view port.
; Use zero spacing for proportional lettering.

	INCLUDE	EVGFX.INC

DGROUP	GROUP	_BSS

_BSS	SEGMENT WORD PUBLIC 'BSS'
	EXTRN	SHIFT:WORD,CLIPON:WORD
	EXTRN	CHRHGT:WORD,FONTSG:WORD,FONTOF:WORD,WIDTHS:WORD
_BSS	ENDS

pMODE	EQU	[bp+18]
pTEXT	EQU	[bp+16]
pX	EQU	[bp+14]
pY	EQU	[bp+12]
pFORE	EQU	[bp+10]
pBACK	EQU	[bp+8]
pSPACE	EQU	[bp+6]

GCTRL	EQU	3CEH

	EXTRN	PIXADR:FAR

FPRINT_TEXT SEGMENT WORD PUBLIC 'CODE'
	ASSUME	CS:FPRINT_TEXT,DS:DGROUP
	PUBLIC	FPRINT,FPRINTC

FPRINT	PROC	FAR
	mov	CLIPON,0
	jmp	SHORT begin
FPRINTC	LABEL	FAR
	mov	CLIPON,1

begin:	push	bp
	mov	bp,sp
	push	ds
	push	si
	push	di
	cld
	mov	bx,pMODE
	mov	ax,[bx]
	mov	GMODE,ax
	mov	bx,pTEXT
	mov	ax,[bx]
	or	ax,ax
	jne	hastxt
	jmp	done
hastxt:	mov	TXTLEN,ax
	mov	ax,[bx+2]
	mov	TXTPTR,ax
	mov	bx,pX
	mov	ax,[bx]
	mov	PENX,ax
	mov	bx,pY
	mov	ax,[bx]
	mov	PENY,ax
	mov	bx,pFORE
	mov	ax,[bx]
	mov	FORE,ax
	mov	bx,pBACK
	mov	ax,[bx]
	mov	BACK,ax
	mov	bx,pSPACE
	mov	ax,[bx]
	mov	SPACNG,ax

	cmp	CLIPON,0
	je	noclip
	mov	ax,PENX			; drop characters left of the view port
clipl:	cmp	ax,VIEWX1
	jge	inleft
	dec	TXTLEN
	je	outsid
	add	ax,8
	mov	PENX,ax
	inc	TXTPTR
	jmp	clipl
inleft:	add	ax,8
	cmp	ax,VIEWX2
	jg	outsid
	mov	ax,PENY
	cmp	ax,VIEWY1
	jl	outsid
	push	ds
	sub	ax,ax
	mov	ds,ax
	mov	ax,ds:[485H]		; BIOS character height
	pop	ds
	add	ax,PENY
	cmp	ax,VIEWY2
	jg	outsid
noclip:	cmp	TXTLEN,0
	jg	draw
	jmp	done
outsid:	mov	ax,-1
	jmp	return

draw:	mov	dx,GCTRL
	mov	ax,0A05H		; read mode 1, write mode 2
	out	dx,ax
	mov	ah,BYTE PTR GMODE
	mov	al,3
	out	dx,ax
	mov	ax,7
	out	dx,ax
	push	ds
	sub	ax,ax
	mov	ds,ax
	mov	cx,ds:[485H]
	ASSUME	DS:NOTHING,SS:DGROUP
	mov	CHRHGT,cx
	mov	bx,43H*4
	les	di,[bx]
	pop	ds
	ASSUME	DS:DGROUP,SS:NOTHING
	mov	FONTSG,es
	mov	FONTOF,di
	mov	ax,256			; the width table comes after it
	mul	cx
	add	ax,di
	mov	WIDTHS,ax
	mov	cx,TXTLEN
	mov	si,TXTPTR
	mov	dx,GCTRL

nxtchr:	lodsb
	xor	ah,ah
	mov	CURCHR,ax
	push	cx
	push	si
	push	ds
	mov	ax,PENY
	mov	bx,PENX
	mov	cx,ROWLEN
	call	PIXADR
	inc	cx
	and	cl,7
	mov	ch,0FFH
	shl	ch,cl
	mov	SHIFT,cx		; shift count and left-hand mask
	push	es
	mov	si,bx
	mov	es,FONTSG
	mov	cx,CHRHGT
	mov	di,FONTOF
	mov	ax,CURCHR
	mul	cl
	add	di,ax
	ASSUME	DS:NOTHING,SS:DGROUP
	pop	ds			; ds:si points to video, es:di to font
	mov	bl,BYTE PTR FORE
	mov	bh,BYTE PTR BACK
	cmp	BYTE PTR SHIFT,0
	jne	shiftd

	mov	al,8
row1:	mov	ah,es:[di]
	out	dx,ax
	and	[si],bl
	not	ah
	out	dx,ax
	and	[si],bh
	inc	di
	add	si,ROWLEN
	loop	row1
	jmp	SHORT advanc

shiftd:	push	cx			; split the character at the mask
	mov	cx,SHIFT
	mov	al,es:[di]
	xor	ah,ah
	shl	ax,cl
	push	ax
	mov	al,8
	out	dx,ax
	and	[si],bl
	not	ch
	xor	ah,ch
	out	dx,ax
	and	[si],bh
	pop	ax
	mov	ah,al
	mov	al,8
	out	dx,ax
	inc	si
	and	[si],bl
	not	ch
	xor	ah,ch
	out	dx,ax
	and	[si],bh
	inc	di
	dec	si
	add	si,ROWLEN
	pop	cx
	loop	shiftd

	ASSUME	DS:DGROUP,SS:NOTHING
advanc:	pop	ds
	mov	ax,SPACNG
	or	ax,ax
	jne	fixed
	mov	bx,WIDTHS
	mov	al,BYTE PTR CURCHR
	xlat	es:[bx]
fixed:	add	ax,PENX
	mov	PENX,ax
	pop	si
	pop	cx
	dec	cx
	je	finish
	cmp	CLIPON,0
	je	again
	add	ax,8
	cmp	ax,VIEWX2
	jg	finish
again:	jmp	nxtchr

finish:	mov	ax,0FF08H		; back to the BIOS register values
	out	dx,ax
	mov	ax,5
	out	dx,ax
	mov	ax,3
	out	dx,ax
	mov	ax,0F07H
	out	dx,ax
done:	mov	ax,PENX
return:	xor	dx,dx
	pop	di
	pop	si
	pop	ds
	mov	sp,bp
	pop	bp
	ret	14
FPRINT	ENDP

FPRINT_TEXT ENDS
	END
