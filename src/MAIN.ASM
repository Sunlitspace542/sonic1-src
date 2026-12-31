	include CONFIG.LIB
	list off
	include	equ.lib
	include macro.lib
	list on

	.extern	logo,adva,game,spgame,continue,ending,enddemo
	.extern	vdpinit,v_int,h_int,ioinit,soundinit
	IFNZ REVISION
	.public start
	else
	.public start,cs_error
	endif

	IFTRUE	((REVISION=2)&(FIX_BUGS=0))
	.public Rev02_SpikeBugFix
	.extern	Rev02_SpikeBugFix_Return ; import from TOGE.ASM
	endif

cs_endadr	equ	$1a4
cs_dataadr	equ	$18e
cs_startadr	equ	$200

;-------------------------------------------------------
;	vector ( manual p97 )
;-------------------------------------------------------

	dc.l	stack,start
*	blkl	23,error		;blkl = assembler's macro (size,value)
	dc.l	buserr_pro,adderr_pro,illins_pro,zerdiv_pro,chkins_pro
	dc.l	trpins_pro,privio_pro,trace_pro,line10_pro,line11_pro
	blkl	13,error_pro

	dc.l	nouse_int,nouse_int,nouse_int,h_int,nouse_int,v_int,nouse_int
	blkl	16,trap
	IFNTRUE	((REVISION=2)&(FIX_BUGS=0))
	blkl	16,error
	ELSE
	blkl	8,error
Rev02_SpikeBugFix:
	; Relocated code from TOGE.ASM, label togemove, sublabel ?jump1.
	move.l	yposi(a0),d3				; get Sonic's Y-position (with subpixels)
	move.w	yspeed(a0),d0				; get Sonic's Y-velocity
	ext.l	d0							; extend velocity to longword
	asl.l	#8,d0						; shift velocity to upper word (16.16 fixed point)
	jmp	(Rev02_SpikeBugFix_Return).l	; return to main spikes logic
	dc.w	error
	blkl	3,error
	ENDIF
;------------------------------------------------------------------------------
	dc.b	'SEGA MEGA DRIVE '	;100
	dc.b	'(C)SEGA 1991.APR'	;110
	dc.b	'SONIC THE       '	;120
	dc.b	'        HEDGEHOG'	;130
	dc.b	'                '	;140
	dc.b	'SONIC THE       '	;150
	dc.b	'        HEDGEHOG'	;160
	dc.b	'                '	;170
	IFTRUE CONTEST
;Contest version (modified REV00)
;for Event
	dc.b	'GM 00001009-00',$8e,$f3	;180 good number & check sum
	else
	IFNZ REVISION
	IFTRUE	((REVISION=2)&(FIX_BUGS=0))
;REVXB (Sonic Mega Collection)
	dc.b	'GM 00004049-01',$2f,$9c	;180 good number & check sum
	else
;REV01 (JPN)
	dc.b	'GM 00004049-01',$af,$c7	;180 good number & check sum
	endif
	else
;REV00 (USA)
	dc.b	'GM 00001009-00',$26,$4a	;180 good number & check sum
	endif
	endif
	dc.b	'J               '		;190 controller
	dc.l	$00000000,$0007ffff,$00ff0000,$00ffffff		;1a0
	blkb	$40,' '				;1b0 - 1ef memo
	dc.b	'JUE             '	;1f0
;------------------------------------------------------------------------------
error:
nouse_int:
trap:
	nop
	nop
	bra	error
;------------------------------------------------------------------------------
start:
	include	icd_blk4.prg

	btst.b	#6,cont_c		; control register c reset check
	beq.b	startinit
	cmpi.l	#'init',resetflg
	beq.w	resetinit
startinit:			;power_on initial
	movea.l	#cs_startadr,a0
	movea.l	#cs_endadr,a1
	move.l	(a1),d0
	moveq	#0,d1
?loop0:
	add.w	(a0)+,d1
	cmp.l	a0,d0
	bcc.b	?loop0
	movea.l	#cs_dataadr,a1
	cmp.w	(a1),d1
	bne.w	cs_error
*	nop
*	nop

	lea	ramfe,a6		;first page ram clear
	moveq	#0,d7
	move.w	#$200/4-1,d6
?loop:
	move.l	d7,(a6)+
	dbra	d6,?loop
					;first page ram set
	move.b	vdpstatus,d0		; vdp status (version no,etc..)
	andi.b	#%11000000,d0		; (Jp or Us,NTSC or PAL)
	move.b	d0,mdstatus		; mega drive status

	move.l	#'init',resetflg
resetinit:			;reset initial
	lea	$ff0000,a6		;left ram clear
	moveq	#0,d7
	move.w	#($10000-$200)/4-1,d6
?loop:
	move.l	d7,(a6)+
	dbra	d6,?loop

	bsr.w	vdpinit			;vdp register initial
	bsr.w	soundinit		;sound initial
	bsr.w	ioinit			;io port initial

	move.b	#logomd,gmmode
mainloop:
	move.b	gmmode,d0
	and.w	#0000000000011100b,d0
	jsr	gmtbl(pc,d0.w)
	bra.b	mainloop
gmtbl:
	bra.w	logo		;$00
	bra.w	adva		;$04
*	bra.w	demo
	bra.w	game		;$08
	bra.w	game		;$0C
	bra.w	spgame		;$10
	bra.w	continue	;$14
	bra.w	ending		;$18
	bra.w	enddemo		;$1C
demo:
	rts
;------------------------------------------------------------------------------
;-------------------------------------------------------
;	check_sum error
;-------------------------------------------------------
cs_error:
	bsr.w	vdpinit			;vdp register initial
	scram	0
	moveq	#64-1,d7
?loop0:
	move.w	#$00e,vdp_data
	dbra	d7,?loop0
?loop1:
	bra.b	?loop1

	include	mdice.asm

	end
