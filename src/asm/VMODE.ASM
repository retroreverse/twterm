; BIOS mode selection and display adapter tests

VMODE_TEXT SEGMENT WORD PUBLIC 'CODE'
	ASSUME	CS:VMODE_TEXT
	PUBLIC	SETMODE,GETMODE,ISEGA,ISVGA,ISMONO

SETMODE	PROC	FAR
	push	bp
	mov	bp,sp
	mov	bx,[bp+6]
	mov	ax,[bx]
	sub	ah,ah
	int	10H
	pop	bp
	ret	2
SETMODE	ENDP

GETMODE	PROC	FAR
	mov	ah,0FH
	int	10H
	sub	ah,ah
	ret
GETMODE	ENDP

ISEGA	PROC	FAR
	mov	bl,10H
	mov	ah,12H
	int	10H
	sub	ax,ax
	cmp	bl,10H
	je	notega			; no EGA BIOS if BL is unchanged
	mov	es,ax
	mov	bx,es:[487H]
	test	bx,8
	jne	notega
	mov	ax,-1
notega:	ret
ISEGA	ENDP

ISVGA	PROC	FAR
	mov	ax,1A00H
	int	10H
	cmp	bl,6
	jbe	notvga
	cmp	bl,9
	jae	notvga
	mov	ax,-1
	ret
notvga:	cmp	al,1AH
	je	combi
	sub	ax,ax
	ret
combi:	sub	ax,ax
	mov	es,ax
	test	BYTE PTR es:[489H],1	; VGA active
	je	inact
	mov	ax,-1
inact:	ret
ISVGA	ENDP

ISMONO	PROC	FAR
	sub	ax,ax
	mov	es,ax
	mov	bx,es:[463H]
	cmp	bl,0B4H
	je	mono
	mov	ax,-1
mono:	ret
ISMONO	ENDP

VMODE_TEXT ENDS
	END
