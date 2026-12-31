; N% = SVAL%(TEXT$)    Decimal input without floating point

SVAL_TEXT SEGMENT WORD PUBLIC 'CODE'
	ASSUME	CS:SVAL_TEXT
	PUBLIC	SVAL

minus	DB	0

SVAL	PROC	FAR
	push	bp
	mov	bp,sp
	push	si
	push	di
	push	ds
	mov	cs:minus,0
	mov	si,[bp+6]
	mov	cx,[si]
	mov	si,[si+2]
	xor	ax,ax
	jcxz	finish
skip:	lodsb				; leading blanks and control characters
	cmp	al,' '
	ja	sign
	loop	skip
finish:	cmp	cs:minus,0
	je	posit
	neg	ax
posit:	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	2

sign:	cmp	al,'-'
	jne	nosign
	mov	cs:minus,1
	dec	cx
	jmp	SHORT number
nosign:	dec	si
number:	xor	ax,ax
	mov	bx,ax
	mov	di,10
digit:	jcxz	finish
	mov	bl,[si]
	cmp	bl,'0'
	jb	finish
	cmp	bl,'9'
	ja	finish
	inc	si
	dec	cx
	sub	bl,'0'
	mul	di
	add	ax,bx
	jmp	digit
SVAL	ENDP

SVAL_TEXT ENDS
	END
