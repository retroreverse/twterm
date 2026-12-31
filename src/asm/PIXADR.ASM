; AX row, BX column, CX pitch.  Return ES:BX and bit number in CL.

PIXADR_TEXT SEGMENT WORD PUBLIC 'CODE'
	ASSUME	CS:PIXADR_TEXT
	PUBLIC	PIXADR

PIXADR	PROC	FAR
	push	dx
	mov	dx,cx
	mul	dx
	pop	dx
	mov	cl,bl
	shr	bx,1
	shr	bx,1
	shr	bx,1
	add	bx,ax
	mov	ax,0A000H
	mov	es,ax
	and	cl,7
	xor	cl,7
	mov	ah,1
	ret
PIXADR	ENDP

PIXADR_TEXT ENDS
	END
