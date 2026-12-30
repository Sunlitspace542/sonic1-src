	include CONFIG.LIB
	list	off
	include	equ.lib
	include	macro.lib
	list	on

;-------------------------------------------------------
;	scroll
;-------------------------------------------------------

	.extern	bitdev,bitdevr,colorset,colorset2,soundset,boxwrt,bgmset
	IFTRUE REV_JPN
	.extern	alldevset,divdevset,divdevset2,playload,awasintbl
	else
	.extern	alldevset,divdevset,divdevset2,playload
	endif
	.extern	mapinittbl,zonemaptbl,scrchk,unlze,mapdevr
*	.public scr_set,scroll,scrollwrt,mapwrt,vramadrset,mapinit,mapset
*	.public	playset,mapwrt2,scrollwrtadva
	globals	on

*********************************************************************** 
**		  set scroll limit etc.    for stage start.	     ** 
*********************************************************************** 
scr_set:
	moveq 	#00,d0 
	move.b	d0,scrh_flag
	move.b	d0,scrv_flag
	move.b	d0,scr_die
	move.b	d0,scr_timer
	move.b	d0,zone_flag
	move.w	stageno,d0
	IFTRUE	FIX_BUGS ; Fix title screen not always scrolling after a game over
	move.b	d0,(scroll_start).w
	ENDIF
;0000_0111
;0000_0001
	lsl.b	#6,d0
	lsr.w	#4,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	scr_dir_tbl(pc,d0.w),a0
	move.w	(a0)+,d0
	move.w	d0,scrar_no 
	move.l	(a0)+,d0
	move.l	d0,scralim_left
	move.l	d0,scralim_n_left
*	cmp.w	scralim_left,d0
*	bne.b	scr_set1_1
*	move.b	#$01,scrh_flag
*scr_set1_1:
	move.l	(a0)+,d0
	move.l	d0,scralim_up
	move.l	d0,scralim_n_up
*	cmp.w	scralim_up,d0
*	bne.b	scr_set1_2
*	move.b	#$01,scrv_flag
*scr_set1_2:
	move.w	scralim_left,d0
	addi.w	#$180+$c0,d0
	move.w	d0,scra_h_keep
	move.w	#$1010,scra_h_count

	move.w	(a0)+,d0
	move.w	d0,scra_vline
	bra.w	playposiset

;------------------------------------------------------ 
;  zone init set				   0
;    zone scroll data. 	       direction 3 + 1	4 = no check
;--------------------------------------------------2--- 
scr_dir_tbl:
	;	direct;lim,l;lim,r;lim,u;lim,d;vline;

;zone 1
	dc.w	$0004,$0000,$24bf,$0000,$0300,$0060	; zone 4 stage 1
	dc.w	$0004,$0000,$1ebf,$0000,$0300,$0060	; zone 4 stage 2
	dc.w	$0004,$0000,$2960,$0000,$0300,$0060	; zone 4 stage 3
	dc.w	$0004,$0000,$2abf,$0000,$0300,$0060	; zone 4 stage 4
*	dc.w	$0004,$0000,$1cbf,$0080,$0200,$0060	; zone 1 stage 1
*	dc.w	$0004,$0000,$1cbf,$0080,$0200,$0060	; zone 1 stage 2
*	dc.w	$0004,$0000,$1fbf,$0080,$0200,$0060	; zone 1 stage 3
*	dc.w	$0004,$0000,$1fbf,$0080,$0200,$0060	; zone 1 stage 4
;zone 2
	dc.w	$0004,$0000,$19bf,$0000,$0530,$0060	; zone 2 stage 1
	dc.w	$0004,$0000,$10af,$0000,$0720,$0060	; zone 2 stage 2
	dc.w	$0004,$0000,$202f,$ff00,$0800,$0060	; zone 2 stage 3
	dc.w	$0004,$0000,$20bf,$0000,$0720,$0060	; zone 2 stage 4
;zone 3
	dc.w	$0004,$0000,$17bf,$0000,$01d0,$0060	; zone 3 stage 1
	dc.w	$0004,$0000,$17bf,$0000,$0520,$0060	; zone 3 stage 2
	dc.w	$0004,$0000,$1800,$0000,$0720,$0060	; zone 3 stage 3
	dc.w	$0004,$0000,$16bf,$0000,$0720,$0060	; zone 3 stage 4
;zone 4
	dc.w	$0004,$0000,$1fbf,$0000,$0640,$0060	; zone 4 stage 1
	dc.w	$0004,$0000,$1fbf,$0000,$0640,$0060	; zone 4 stage 2
	dc.w	$0004,$0000,$2000,$0000,$06c0,$0060	; zone 4 stage 3
	dc.w	$0004,$0000,$3ec0,$0000,$0720,$0060	; zone 4 stage 4
;zone 5
	dc.w	$0004,$0000,$22c0,$0000,$0420,$0060	; zone 5 stage 1
	dc.w	$0004,$0000,$28c0,$0000,$0520,$0060	; zone 5 stage 2
	dc.w	$0004,$0000,$2c00,$0000,$0620,$0060	; zone 5 stage 3
	dc.w	$0004,$0000,$2ec0,$0000,$0620,$0060	; zone 5 stage 3
;zone 6
	dc.w	$0004,$0000,$21c0,$0000,$0720,$0060	; zone 6 stage 1
	dc.w	$0004,$0000,$1e40,$ff00,$0800,$0060	; zone 6 stage 2
	dc.w	$0004,$2080,$2460,$0510,$0510,$0060	; zone 6 stage 3
	dc.w	$0004,$0000,$3ec0,$0000,$0720,$0060	; zone 6 stage 4
;ending
	dc.w	$0004,$0000,$0500,$0110,$0110,$0060	; ending
	dc.w	$0004,$0000,$0dc0,$0110,$0110,$0060	; ending
	dc.w	$0004,$0000,$2fff,$0000,$0320,$0060	; test zone
	dc.w	$0004,$0000,$2fff,$0000,$0320,$0060	; test zone

endplpositbl:
	dc.w	$0050,$03b0
	dc.w	$0ea0,$046c
	dc.w	$1750,$00bd
	dc.w	$0a00,$062c
	dc.w	$0bb0,$004c
	dc.w	$1570,$016c
	dc.w	$01b0,$072c
	dc.w	$1400,$02ac

playposiset:
	tst.b	plflag
	beq.b	?jump
	jsr	playload
	move.w	playerwk+xposi,d1
	move.w	playerwk+yposi,d0
	bra.b	?jump2
?jump:
	IFTRUE	FIX_BUGS
	; Fix title screen position to specific position to avoid
	; conflicts when GHZ1's start location gets changed.
	cmpi.b	#$04,(gmmode).w			; is this the title screen?
	bne.s	?getStartLocEntry		; if not, branch
	move.w	#$0050,d1				; X coordinate (this also dictates the little delay before the title screen starts scrolling)
	move.w	#$03B0,d0				; Y coordinate
	move.w	d1,(playerwk+xposi).w	; set X coordinate
	move.w	d0,(playerwk+yposi).w	; set Y coordinate
	bra.s	?jump2					; skip normal Sonic's start location logic
	ENDIF
?getStartLocEntry:
	move.w	stageno,d0
	lsl.b	#6,d0
	lsr.w	#4,d0
	lea	playpositbl(pc,d0.w),a1
	tst.w	demoflag
	bpl.b	?jump1
	move.w	enddemono,d0
	subq.w	#1,d0
	lsl.w	#2,d0
	lea	endplpositbl(pc,d0.w),a1
?jump1:
	moveq	#0,d1
	move.w	(a1)+,d1
	move.w	d1,playerwk+xposi
	moveq	#0,d0
	move.w	(a1),d0
	move.w	d0,playerwk+yposi
?jump2:
	sub.w	#$a0,d1
	bcc.b	?jump3
	moveq	#0,d1
?jump3:
	move.w	scralim_right,d2
	cmp.w	d2,d1
	bcs.b	?jump6
	move.w	d2,d1
?jump6:
	move.w	d1,scra_h_posit
	subi.w	#$60,d0
	bcc.b	?jump4
	moveq	#0,d0
?jump4:
	cmp.w	scralim_down,d0
	blt.b	?jump5
	move.w	scralim_down,d0
?jump5:
	move.w	d0,scra_v_posit

	bsr.w	scrbinit

	moveq	#0,d0
	move.b	stageno,d0
	lsl.b	#2,d0
	move.l	playmapnotbl(pc,d0.w),loopmapno
	IFTRUE REV_JPN
	rts
*	bra.w	hscrollset
	else
	endif

	IFTRUE REV_JPN
	else
	bra.w	hscrollset

	endif
playpositbl:
	dc.w	$0050,$03b0,$0050,$00fc,$0050,$03b0,$0080,$00a8	;zone1
	dc.w	$0060,$006c,$0050,$00ec,$0050,$02ec,$0b80,$0000	;zone2
	dc.w	$0030,$0266,$0030,$0266,$0030,$0166,$0080,$00a8	;zone3
	dc.w	$0040,$02cc,$0040,$014c,$0040,$014c,$0080,$00a8	;zone4
	dc.w	$0030,$03bd,$0030,$01bd,$0030,$00ec,$0080,$00a8	;zone5
	dc.w	$0030,$048c,$0030,$074c,$2140,$05ac,$0080,$00a8	;zone6
	dc.w	$0620,$016b,$0ee0,$016c,$0080,$00a8,$0080,$00a8	;test stage

playmapnotbl:
	dc.b	$b5,$7f,$1f,$20
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$aa,$b4,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f

	IFTRUE REV_JPN
*	comment				@
*hscrollset:
*	moveq	#0,d0
*	move.b	stageno,d0
*	lsl.w	#3,d0
*	lea	hscrolltbl(pc,d0.w),a1
*	lea	hscrollwk,a2
*	move.l	(a1)+,(a2)+
*	move.l	(a1)+,(a2)+
*	rts
*hscrolltbl:
*	dc.w	07*16,16*16,16*16,16*16	;zone1
*	dc.w	128*16,16*16,16*16,0*16	;zone2
*	dc.w	128*16,16*16,16*16,0*16	;zone3
*	dc.w	128*16,16*16,16*16,0*16	;zone4
*	dc.w	128*16,16*16,16*16,0*16	;zone5
*	dc.w	128*16,16*16,16*16,0*16	;zone6
*	dc.w	07*16,16*16,16*16,16*16	;zone7
*					@
	else
hscrollset:
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#3,d0
	lea	hscrolltbl(pc,d0.w),a1
	lea	hscrollwk,a2
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	rts
hscrolltbl:
	dc.w	07*16,16*16,16*16,16*16	;zone1
	dc.w	128*16,16*16,16*16,0*16	;zone2
	dc.w	128*16,16*16,16*16,0*16	;zone3
	dc.w	128*16,16*16,16*16,0*16	;zone4
	dc.w	128*16,16*16,16*16,0*16	;zone5
	dc.w	128*16,16*16,16*16,0*16	;zone6
	dc.w	07*16,16*16,16*16,16*16	;zone7
	endif
;------------------------------------------------------------------------------
scrbinit:
	tst.b	plflag
	bne.b	?jump
	move.w	d0,scrb_v_posit
	move.w	d0,scrc_v_posit
	move.w	d1,scrb_h_posit
	move.w	d1,scrc_h_posit
	move.w	d1,scrz_h_posit
?jump:
	moveq	#0,d2
	move.b	stageno,d2
	add.w	d2,d2
	move.w	scrbinittbl(pc,d2.w),d2
	jmp	scrbinittbl(pc,d2.w)
scrbinittbl:
	dc.w	zone1init-scrbinittbl
	dc.w	zone2init-scrbinittbl
	dc.w	zone3init-scrbinittbl
	dc.w	zone4init-scrbinittbl
	dc.w	zone5init-scrbinittbl
	dc.w	zone6init-scrbinittbl
	dc.w	zone7init-scrbinittbl
;------------------------------------------------------------------------------
zone1init:
	IFTRUE REV_JPN
	clr.l	scrb_h_posit
	clr.l	scrb_v_posit
	clr.l	scrc_v_posit
	clr.l	scrz_v_posit
	lea	hscrollwork,a2
	clr.l	(a2)+
	clr.l	(a2)+
	clr.l	(a2)+
	rts
*	bra.w	zone1set
	else
	bra.w	zone1set
	endif
zone2init:
	asr.l	#1,d0
	IFTRUE REV_JPN
	else
*	addi.w	#$c0,d0
	endif
	move.w	d0,scrb_v_posit
	rts
zone3init:
	rts
zone4init:
	asr.l	#1,d0
	addi.w	#$c0,d0
	move.w	d0,scrb_v_posit
	IFTRUE REV_JPN
	clr.l	scrb_h_posit
	else
	endif
	rts
zone5init:
	asl.l	#4,d0		*16
	move.l	d0,d2
	asl.l	#1,d0		*32
	add.l	d2,d0
	asr.l	#8,d0
	IFTRUE REV_JPN
*	andi.w	#$fffe,d0
*	addq.w	#2,d0
	addq.w	#1,d0
	else
	endif
	move.w	d0,scrb_v_posit
	IFTRUE REV_JPN
	clr.l	scrb_h_posit
	else
	move.w	d0,scrc_v_posit
	endif
	rts
zone6init:
	IFTRUE REV_JPN
	andi.w	#$7f8,d0
	asr.w	#3,d0
	addq.w	#1,d0
	else
	asl.l	#4,d0		*16
*	move.l	d0,d2
	asl.l	#1,d0		*32
*	add.l	d2,d0
	asr.l	#8,d0
	endif
	move.w	d0,scrb_v_posit
	rts
zone7init:
	IFTRUE REV_JPN
	move.w	scra_h_posit,d0
	asr.w	#1,d0
	move.w	d0,scrb_h_posit
	move.w	d0,scrc_h_posit
	asr.w	#2,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	move.w	d0,scrz_h_posit

	clr.l	scrb_v_posit
	clr.l	scrc_v_posit
	clr.l	scrz_v_posit
	lea	hscrollwork,a2
	clr.l	(a2)+
	clr.l	(a2)+
	clr.l	(a2)+
	else
	move.w	#$001e,scrb_v_posit
	move.w	#$001e,scrc_v_posit
	endif
	rts
	IFTRUE REV_JPN
**	move.w	#$001e,scrb_v_posit
**	move.w	#$001e,scrc_v_posit
**	move.w	#$001e,scrz_v_posit
*	move.w	#$00a8,scrb_h_posit
*	move.w	#$001e,scrb_v_posit
**	move.w	#$00e0,scrc_h_posit
*	move.w	#$ffc0,scrc_h_posit
*	move.w	#$001e,scrc_v_posit
*	rts
	else
	move.w	#$00a8,scrb_h_posit
	move.w	#$001e,scrb_v_posit
*	move.w	#$00e0,scrc_h_posit
	move.w	#$ffc0,scrc_h_posit
	move.w	#$001e,scrc_v_posit
	rts
	endif
;------------------------------------------------------------------------------

***********************************************************************
**		  move scroll					     **
***********************************************************************
scroll:
	tst.b	scroll_start
	beq.b	?jump
	rts
?jump:
	clr.w	scrflaga
	clr.w	scrflagb
	clr.w	scrflagc
	clr.w	scrflagz

*	tst.b	scrh_flag
*	bne	scroll_hh
	bsr	scroll_h	      ; h control.(left & right)
scroll1:
*	tst.b	scrv_flag
*	bne	scroll_vv
	bsr	scroll_v	      ; v control.(up	& down )
scroll2:
	bsr.w	scrchk
scroll_end:
	IFTRUE REV_JPN
*	move.w	scra_h_posit,hscroll
	else
	move.w	scra_h_posit,hscroll
	endif
	move.w	scra_v_posit,vscroll
	IFTRUE REV_JPN
*	move.w	scrb_h_posit,hscroll+2
	else
	move.w	scrb_h_posit,hscroll+2
	endif
	move.w	scrb_v_posit,vscroll+2
	IFTRUE REV_JPN
*	move.w	scrz_h_posit,hscroll3
*	move.w	scrz_v_posit,vscroll3
	else
	move.w	scrz_h_posit,hscroll3
	move.w	scrz_v_posit,vscroll3
	endif

	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	scrsettbl(pc,d0.w),d0
	jmp	scrsettbl(pc,d0.w)
scrsettbl:
	dc.w	zone1set-scrsettbl
	dc.w	zone2set-scrsettbl
	dc.w	zone3set-scrsettbl
	dc.w	zone4set-scrsettbl
	dc.w	zone5set-scrsettbl
	dc.w	zone6set-scrsettbl
	dc.w	zone1set-scrsettbl
;------------------------------------------------------------------------------
zone1set:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
	IFTRUE REV_JPN
	moveq	#0,d6
	bsr.w	scrollz_h		*山１
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	moveq	#0,d6
	bsr.w	scrollc_h		*山２
	else
*	move.w	scrb_vz,d5
*	ext.l	d5
*	asl.l	#8,d5
	moveq	#0,d5
	bsr.w	scrollb_hv
	bsr.w	scrollc_hv
	endif

	lea	hscrollbuff,a1
	move.w	scra_v_posit,d0
	andi.w	#$07ff,d0
	lsr.w	#5,d0
	neg.w	d0
	IFTRUE REV_JPN
	addi.w	#$20,d0
	bpl.b	?jump2
	moveq	#0,d0
?jump2:
	else
*	addi.w	#$40,d0
*	addi.w	#$30,d0
	addi.w	#$4c/2,d0
	move.w	d0,scrc_v_posit
	endif
	move.w	d0,d4
	IFTRUE REV_JPN
	move.w	d0,vscroll+2

	else
	bsr.w	scrollb_v
	move.w	scrb_v_posit,vscroll+2
	move.w	#7*16-1,d1
	sub.w	d4,d1
	endif
	move.w	scra_h_posit,d0
	IFTRUE REV_JPN
	else

	endif
	cmpi.b	#advamd,gmmode
	IFTRUE REV_JPN
	bne.b	?jump3
	else
	bne.b	?jump
*	tst.w	demoflag
*	beq.b	?jump
	endif
	moveq	#0,d0
	IFTRUE REV_JPN
?jump3:
	else
?jump:
	endif
	neg.w	d0
	swap	d0
	IFTRUE REV_JPN

	lea	hscrollwork,a2
	addi.l	#$10000,(a2)+
	addi.l	#$0c000,(a2)+
	addi.l	#$08000,(a2)+

	move.w	hscrollwork+0,d0
	add.w	scrz_h_posit,d0
	else
	move.w	scrb_h_posit,d0
	endif
	neg.w	d0
	IFTRUE REV_JPN
	move.w	#2*16-1,d1
	sub.w	d4,d1
	bcs.b	?jump4
?loop00:
	else
?loop:
	endif
	move.l	d0,(a1)+
	IFTRUE REV_JPN
	dbra	d1,?loop00
?jump4:
	move.w	hscrollwork+4,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#1*16-1,d1
?loop01:
	move.l	d0,(a1)+
	dbra	d1,?loop01
	move.w	hscrollwork+8,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#1*16-1,d1
?loop02:
	move.l	d0,(a1)+
	dbra	d1,?loop02
	move.w	#3*16-1,d1
	move.w	scrz_h_posit,d0
	neg.w	d0
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1
	else
	dbra	d1,?loop
	endif
	move.w	#2*16+8-1,d1
	move.w	scrc_h_posit,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2
	move.w	scrc_h_posit,d0
	IFTRUE REV_JPN
	else
	addi.w	#$0000,d0
	endif
	move.w	scra_h_posit,d2
	IFTRUE REV_JPN
	else
	addi.w	#$fe00,d2
	endif
	sub.w	d0,d2			*$0000~$2000
	ext.l	d2
	asl.l	#8,d2
	divs	#104,d2
	ext.l	d2
	asl.l	#8,d2
	moveq	#0,d3
	move.w	d0,d3
	move.w	#72-1,d1		*#104-1,d1
	add.w	d4,d1
?loop3:
	move.w	d3,d0
	neg.w	d0
	move.l	d0,(a1)+
	swap	d3
	add.l	d2,d3
	swap	d3
	dbra	d1,?loop3
	rts
;------------------------------------------------------------------------------
zone2set:
	move.w	scra_hz,d4
	ext.l	d4
	IFTRUE REV_JPN
	else
*	asl.l	#6,d4
	endif
	asl.l	#7,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5
	IFTRUE REV_JPN
	else
*	asl.l	#4,d5		*16
*	move.l	d5,d1
*	asl.l	#1,d5		*32
*	add.l	d1,d5
	endif
	bsr.w	scrollb_hv
	IFTRUE REV_JPN
	else
*	andi.w	#$03ff,scrb_v_posit
	endif
	move.w	scrb_v_posit,vscroll+2
	IFTRUE REV_JPN

	lea	zone2settbl,a3
	lea	awasintbl,a2
	move.b	waterdirec,d2
	move.b	d2,d3
	addi.w	#$80,waterdirec
	add.w	scrb_v_posit,d2
	andi.w	#$ff,d2
	add.w	scra_v_posit,d3
	andi.w	#$ff,d3

	else
	endif
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	IFTRUE REV_JPN
	move.w	d0,d6
	else
	endif
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
	IFTRUE REV_JPN
	move.w	waterposi,d4
	move.w	scra_v_posit,d5
	else
	endif
?loop:
	IFTRUE REV_JPN
	cmp.w	d4,d5
	bge.b	?loop2
	else
	endif
	move.l	d0,(a1)+
	IFTRUE REV_JPN
	addq.w	#1,d5
	addq.b	#1,d2
	addq.b	#1,d3
	else
	endif
	dbra	d1,?loop
	IFTRUE REV_JPN
	rts
?loop2:
	move.b	(a3,d3.w),d4
	ext.w	d4
	add.w	d6,d4
	move.w	d4,(a1)+
	move.b	(a2,d2.w),d4
	ext.w	d4
	add.w	d0,d4
	move.w	d4,(a1)+
	addq.b	#1,d2
	addq.b	#1,d3
	dbra	d1,?loop2
	else
	move.w	waterposi,d0
	sub.w	scra_v_posit,d0
	endif
	rts

	IFTRUE REV_JPN
zone2settbl:
	dc.b	$01,$01,$02,$02,$03,$03,$03,$03,$02,$02,$01,$01,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$ff,$ff,$fe,$fe,$fd,$fd,$fd,$fd,$fe,$fe,$ff,$ff,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$01,$01,$02,$02,$03,$03,$03,$03,$02,$02,$01,$01,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

*	comment				@
*	lea	hscrollwork,a1
*	lea	zone2settbl,a3
*	move.b	waterdirec,d2
*	move.b	d2,d3
*	addi.w	#$80,waterdirec
*	add.w	scrb_v_posit,d2
*	andi.w	#$7f,d2
*	add.w	scra_v_posit,d3
*	andi.w	#$ff,d3
*	lea	awasintbl,a2
*	move.w	#28*8-1,d1
*?loop0:
*	move.b	(a3,d3.w),(a1)+
*	addq.b	#1,d3
**	andi.w	#$7f,d3
*	move.b	(a2,d2.w),(a1)+
*	addq.w	#1,d2
*	andi.w	#$7f,d2
*	dbra	d1,?loop0
*					@
*	comment				@
*?loop2:
*	move.b	(a2)+,d3
*	ext.w	d3
*	swap	d0
*	add.w	d0,d3
*	swap	d0
*	swap	d3
*	move.b	(a2)+,d3
*	ext.w	d3
*	add.w	d0,d3
*	move.l	d3,(a1)+
*	dbra	d1,?loop2
*	rts
*					@
	else
	endif
;------------------------------------------------------------------------------
zone3set:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
	IFTRUE REV_JPN
	moveq	#2,d6
	bsr.w	scrollb_h		*壁＆雲

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	moveq	#6,d6
	bsr.w	scrollz_h		*山
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	moveq	#4,d6
	bsr.w	scrollc_h		*森

	else
*	move.w	scra_vz,d5
*	ext.l	d5
*	asl.l	#8,d5
*	asl.l	#6,d5
*	move.l	d5,d1
*	asl.l	#1,d5
*	add.l	d1,d5
	moveq	#0,d5
	bsr.w	scrollb_hv
	endif
	move.w	#$200,d0
	move.w	scra_v_posit,d1
	sub.w	#$1c8,d1
	bcs.b	?jump
	move.w	d1,d2
	add.w	d1,d1
	add.w	d2,d1
	asr.w	#2,d1
	add.w	d1,d0
?jump:
	move.w	d0,scrc_v_posit
	IFTRUE REV_JPN
	move.w	d0,scrz_v_posit
	else
	endif
	bsr.w	scrollb_v
	move.w	scrb_v_posit,vscroll+2
	IFTRUE REV_JPN

	move.b	scrflagb,d0
	or.b	scrflagc,d0
	or.b	d0,scrflagz
	clr.b	scrflagb
	clr.b	scrflagc

	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2
	move.w	d2,d0
	asr.w	#2,d0
	sub.w	d2,d0			*$0000~$2000
	ext.l	d0
	asl.l	#4-1,d0
	divs	#5,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	asr.w	#1,d3
	move.w	#5-1,d1
?loop1:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop1

	move.w	scrz_h_posit,d0
	else
*	bsr.w	scrollc_hv
	lea	hscrollbuff,a1
*	move.w	scra_v_posit,d0
*	move.w	d0,scrb_v_posit
*	move.w	d0,scrc_v_posit
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	endif
	neg.w	d0
	IFTRUE REV_JPN
	move.w	#2-1,d1
?loop2:
	move.w	d0,(a1)+
	dbra	d1,?loop2

	move.w	scrc_h_posit,d0
	neg.w	d0
	move.w	#9-1,d1
?loop3:
	move.w	d0,(a1)+
	dbra	d1,?loop3

	else
	swap	d0
	endif
	move.w	scrb_h_posit,d0
	neg.w	d0
	IFTRUE REV_JPN
	move.w	#16-1,d1
?loop4:
	move.w	d0,(a1)+
	dbra	d1,?loop4

	lea	hscrollwork,a2
	move.w	scrb_v_posit,d0
	subi.w	#$200,d0
	move.w	d0,d2
	cmpi.w	#$100,d0
	bcs.b	?jump2
	move.w	#$100,d0
?jump2:
	andi.w	#$1f0,d0
	lsr.w	#3,d0
	lea	(a2,d0.w),a2
	bra.w	zonescrsetsub
	else
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
	endif
;------------------------------------------------------------------------------
zone4set:
	IFTRUE REV_JPN
	else
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	endif
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5		*16
	bsr.w	scrollb_hv2
	move.w	scrb_v_posit,vscroll+2
	IFTRUE REV_JPN

	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2
	move.w	d2,d0
	asr.w	#3,d0
	sub.w	d2,d0			*$0000~$2000
	ext.l	d0
	asl.l	#4,d0
	divs	#24+4,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	move.w	#24-1+4,d1
?loop1:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop1
	move.w	d2,d0
	asr.w	#3,d0
	move.w	d0,d1
	asr.w	#1,d1
	add.w	d1,d0
	move.w	#5-1,d1
?loop2:
	move.w	d0,(a1)+
	dbra	d1,?loop2
	move.w	d2,d0
	asr.w	#2,d0
	move.w	#5-1,d1
?loop3:
	move.w	d0,(a1)+
	dbra	d1,?loop3
	move.w	d2,d0
	asr.w	#1,d0
	move.w	#30-1,d1
?loop4:
	move.w	d0,(a1)+
	dbra	d1,?loop4

	else
*	lea	hscrollbuff,a1
*	move.w	#28*8-1,d1
*	move.w	scra_h_posit,d0
*	neg.w	d0
*	swap	d0
*	move.w	scrb_h_posit,d0
*	neg.w	d0
*?loop:
*	move.l	d0,(a1)+
*	dbra	d1,?loop
	bsr.w	?sub
	endif
	lea	hscrollwork,a2
	move.w	scrb_v_posit,d0
	move.w	d0,d2
	subi.w	#$c0,d0
	andi.w	#$3f0,d0
	lsr.w	#3,d0
	lea	(a2,d0.w),a2
	IFTRUE REV_JPN
zonescrsetsub:
	else
	endif
	lea	hscrollbuff,a1
	move.w	#14-1+1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	andi.w	#$0f,d2
	add.w	d2,d2
	move.w	(a2)+,d0
	jmp	?jump(pc,d2.w)
?loop:
	move.w	(a2)+,d0
?jump:
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
	IFTRUE REV_JPN
	else
?sub:
	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2
	move.w	d2,d0
	asr.w	#3,d0
	sub.w	d2,d0			*$0000~$2000
	ext.l	d0
	asl.l	#4,d0
	divs	#24+4,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	move.w	#24-1+4,d1
?loop1:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop1
	move.w	d2,d0
	asr.w	#3,d0
	move.w	#5-1,d1
?loop2:
	move.w	d0,(a1)+
	dbra	d1,?loop2
	move.w	d2,d0
	asr.w	#2,d0
	move.w	#5-1,d1
?loop3:
	move.w	d0,(a1)+
	dbra	d1,?loop3
	move.w	d2,d0
	asr.w	#1,d0
	move.w	#30-1,d1
?loop4:
	move.w	d0,(a1)+
	dbra	d1,?loop4
	rts
	endif

;------------------------------------------------------------------------------
zone5set:
	IFTRUE REV_JPN
	else
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	endif
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#4,d5		*16
	move.l	d5,d1
	asl.l	#1,d5		*32
	add.l	d1,d5
	IFTRUE REV_JPN
	bsr.w	scrollb_hv2
	else
	bsr.w	scrollb_hv
	endif
	move.w	scrb_v_posit,vscroll+2
	IFTRUE REV_JPN

	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2
	move.w	d2,d0
	asr.w	#3,d0
	sub.w	d2,d0			*$0000~$2000
	ext.l	d0
	asl.l	#4-1,d0
	divs	#8,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	asr.w	#1,d3
	move.w	#8-1,d1
?loop1:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop1
	move.w	d2,d0
	asr.w	#3,d0
	move.w	#5-1,d1
?loop2:
	move.w	d0,(a1)+
	dbra	d1,?loop2
	move.w	d2,d0
	asr.w	#2,d0
	move.w	#6-1,d1
?loop3:
	move.w	d0,(a1)+
	dbra	d1,?loop3
	move.w	d2,d0
	move.w	d2,d1
	asr.w	#1,d1
	sub.w	d1,d0			*$0000~$2000
	ext.l	d0
	asl.l	#4,d0
	divs	#14,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	asr.w	#1,d3
	move.w	#14-1,d1
?loop4:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop4

	lea	hscrollwork,a2
	move.w	scrb_v_posit,d0
	move.w	d0,d2
	andi.w	#$1f0,d0
	lsr.w	#3,d0
	lea	(a2,d0.w),a2
	bra.w	zonescrsetsub

	else
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
	endif
;------------------------------------------------------------------------------
zone6set:
	IFTRUE REV_JPN
	tst.b	stageno+1
	bne.w	zone6set_2

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	moveq	#2,d6
	bsr.w	scrollb_h		*建物Ｃ

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	moveq	#6,d6
	bsr.w	scrollz_h		*建物Ａ

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
	moveq	#4,d6
	bsr.w	scrollc_h		*建物Ｂ

	moveq	#0,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#5,d5
	bsr.w	scrollb_hvv
	move.w	scrb_v_posit,d0
	move.w	d0,scrc_v_posit
	move.w	d0,scrz_v_posit
	move.w	d0,vscroll+2

	move.b	scrflagb,d0
	or.b	scrflagz,d0
	or.b	d0,scrflagc
	clr.b	scrflagb
	clr.b	scrflagz

	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2
	asr.w	#2,d2
	move.w	d2,d0
	asr.w	#1,d0
	sub.w	d2,d0
	ext.l	d0
	asl.l	#4-1,d0
	divs	#4,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	move.w	#4-1,d1
?loop1:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop1

	move.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#10-1,d1
?loop2:
	move.w	d0,(a1)+
	dbra	d1,?loop2

	move.w	scrc_h_posit,d0
	neg.w	d0
	move.w	#7-1,d1
?loop3:
	move.w	d0,(a1)+
	dbra	d1,?loop3

	move.w	scrb_h_posit,d0
	neg.w	d0
	move.w	#11-1,d1
?loop4:
	move.w	d0,(a1)+
	dbra	d1,?loop4

	lea	hscrollwork,a2
	move.w	scrb_v_posit,d0
	move.w	d0,d2
	andi.w	#$1f0,d0
	lsr.w	#3,d0
	lea	(a2,d0.w),a2
	bra.w	zonescrsetsub
;------------------------------------------------------------------------------
zone6set_2:
	else
	endif
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	IFTRUE REV_JPN
	asl.l	#5,d5		*16
	else
	asl.l	#4,d5		*16
*	move.l	d5,d1
	asl.l	#1,d5		*32
*	add.l	d1,d5
	endif
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
;------------------------------------------------------------------------------
	IFTRUE REV_JPN
	else

*	comment				@
*	lea	hscrollbuff,a1
*	lea	hscrollwk,a2
*
*	move.w	scra_h_posit,d0
*	neg.w	d0
*	swap	d0
*	moveq	#0,d3
*	move.b	hintposi+1,d3
*	addq.w	#1,d3
*
*	move.w	scrb_v_posit,d2		*$20
*	move.w	(a2)+,d1		*$b0
*	sub.w	d2,d1
*	ble.b	?jump2
*	sub.w	d3,d1
*	bls.b	?jump
*	moveq	#0,d1
*?jump:
*	add.w	d3,d1
*	move.w	d1,d4
*	subq.w	#1,d1
*	move.w	scrb_h_posit,d0
*	neg.w	d0
*?loop:
*	move.l	d0,(a1)+
*	dbra	d1,?loop
*	move.w	d4,d1
*?jump2:
*	move.w	d1,d4
*	cmp.w	d3,d4
*	beq.b	?jump4
*	move.w	(a2)+,d1		$0100
*	add.w	d4,d1
*
*	sub.w	d3,d1
*	bcs.b	?jump3
*	moveq	#0,d1
*?jump3:
*	add.w	d3,d1
*	sub.w	d4,d1
*	bls.b	?jump4
*	subq.w	#1,d1
*	move.w	scrc_h_posit,d0
*	neg.w	d0
*?loop2:
*	move.l	d0,(a1)+
*	dbra	d1,?loop2
*?jump4:
*	move.w	#$100,d1
*	sub.w	d3,d1
*	subq.w	#1,d1
*	move.w	scrz_h_posit,d0
*	neg.w	d0
*?loop3:
*	move.l	d0,(a1)+
*	dbra	d1,?loop3
*	rts
*hscrolltbl:
*	dc.w	07*16,16*16,16*16,16*16
*					@

;------------------------------------------------------ 
	endif
*******************************************************************************
scroll_h:
	move.w	scra_h_posit,d4
	bsr.b	scrh_move
	move.w	scra_h_posit,d0
	andi.w	#$0010,d0
	move.b	scra_h_count,d1
	eor.b	d1,d0
	bne.b	?end
	eori.b	#$0010,scra_h_count
	move.w	scra_h_posit,d0
	sub.w	d4,d0
	bpl.b	?jump
	bset.b	#2,scrflaga	; scroll write flag set
	rts
?jump:
	bset.b	#3,scrflaga	; scroll write flag set
?end:
	rts
scrh_move:
	move.w	playerwk+xposi,d0
	sub.w	scra_h_posit,d0
*	subi.w	#$00a0,d0
	sub.w	#$90,d0			*$90
	bcs.b	left_check
	sub.w	#$10,d0			*$20
	bcc.b	right_check
scrl_h_end:
	clr.w	scra_hz
	rts
*	move.w	d0,d1
*	beq.w	scrl_h_end
*	bmi.b	left_check
right_check:
	cmpi.w	#$10,d0
	bcs.b	?jump
	move.w	#$10,d0
?jump:
	add.w	scra_h_posit,d0
	cmp.w	scralim_right,d0
	blt.b	check_ok
	move.w	scralim_right,d0
check_ok:
	move.w	d0,d1
	sub.w	scra_h_posit,d1
	asl.w	#8,d1
	move.w	d0,scra_h_posit
	move.w	d1,scra_hz
	rts
left_check:
	add.w	scra_h_posit,d0
	cmp.w	scralim_left,d0
	bgt.b	check_ok
	move.w	scralim_left,d0
	bra.b	check_ok
hs_move:
	tst.w	d0
	bpl.b	hs_plus
	move.w	#-2,d0
	bra.b	left_check
hs_plus:
	move.w	#02,d0
	bra.b	right_check
*******************************************************************************
scroll_v:
	moveq	#0,d1
	move.w	playerwk+yposi,d0
	sub.w	scra_v_posit,d0
	btst.b	#cd_ball,playerwk+cddat
	beq.b	?jump1
	subq.w	#5,d0
?jump1:
	btst.b	#cd_walk,playerwk+cddat
	beq.b	?jump2
	addi.w	#$20,d0
	sub.w	scra_vline,d0
	bcs.b	sv_move_main2
	subi.w	#$40,d0
	bcc.b	sv_move_main2
	tst.b	limmoveflag
	bne.b	sv_move_sub2
	bra.b	sv_end
?jump2:
*普通　$60 上　$08　下　$c8
	sub.w	scra_vline,d0
	bne.b	sv_move_main
	tst.b	limmoveflag
	bne.b	sv_move_sub2
sv_end:
	clr.w	scra_vz
	rts
sv_move_main:
	cmpi.w	#$60,scra_vline
	bne.b	sv_move_main1
*プレイヤー歩き
	move.w	playerwk+mspeed,d1
	bpl.b	?jump
	neg.w	d1
?jump:
	cmpi.w	#$800,d1
	bcc.b	sv_move_main2
	move.w	#$0600,d1
	cmpi.w	#$0006,d0
	bgt.b	sv_move_plus
	cmpi.w	#-$006,d0
	blt.b	sv_move_minus
	bra.b	sv_move_sub
sv_move_main1:
*上や下を見たとき
	move.w	#$0200,d1
	cmpi.w	#$0002,d0
	bgt.b	sv_move_plus
	cmpi.w	#-$002,d0
	blt.b	sv_move_minus
	bra.b	sv_move_sub

sv_move_main2:
*プレイヤージャンプ
	move.w	#$1000,d1
	cmpi.w	#$0010,d0
	bgt.b	sv_move_plus
	cmpi.w	#-$010,d0
	blt.b	sv_move_minus
	bra.b	sv_move_sub
sv_move_sub2:
	moveq	#0,d0
	move.b	d0,limmoveflag
sv_move_sub:
	moveq	#0,d1
	move.w	d0,d1			; 2dot move
	add.w	scra_v_posit,d1		; data set d1
	tst.w	d0
	bpl.w	scrv_down_ch
	bra	scrv_up_ch
sv_move_minus:
	neg.w	d1
*	move.w	#-$0400,d1
	ext.l	d1
	asl.l	#8,d1
	add.l	scra_v_posit,d1
	swap	d1
scrv_up_ch:
	cmp.w	scralim_up,d1
	bgt.b	scrv_move
	cmpi.w	#$ff00,d1
	bgt.b	?jump
	andi.w	#$07ff,d1
	andi.w	#$07ff,playerwk+yposi
	andi.w	#$07ff,scra_v_posit
	andi.w	#$03ff,scrb_v_posit
	bra.b	scrv_move
?jump:
	move.w	scralim_up,d1
	bra.b	scrv_move
sv_move_plus:
*	move.w	#$0400,d1
	ext.l	d1
	asl.l	#8,d1
	add.l	scra_v_posit,d1
	swap	d1
scrv_down_ch:
	cmp.w	scralim_down,d1
	blt.b	scrv_move
	subi.w	#$800,d1
	bcs.b	?jump
	andi.w	#$07ff,playerwk+yposi
	subi.w	#$0800,scra_v_posit
	andi.w	#$03ff,scrb_v_posit
	bra.b	scrv_move
?jump:
	move.w	scralim_down,d1
scrv_move:
	move.w	scra_v_posit,d4
	swap	d1
	move.l	d1,d3
	sub.l	scra_v_posit,d3
	ror.l	#8,d3
	move.w	d3,scra_vz
	move.l	d1,scra_v_posit

	move.w	scra_v_posit,d0
	andi.w	#$0010,d0
	move.b	scra_v_count,d1
	eor.b	d1,d0
	bne.b	?end
	eori.b	#$0010,scra_v_count
	move.w	scra_v_posit,d0
	sub.w	d4,d0
	bpl.b	?jump
	bset.b	#0,scrflaga	; scroll write flag set
	rts
?jump:
	bset.b	#1,scrflaga	; scroll write flag set
?end:
	rts
*******************************************************************************
*	comment				@
*scroll_hh:
*	move.w	scralim_left,d0
*	moveq	#$01,d1
*	sub.w	scra_h_posit,d0
*	beq.b	scroll_hh_e
*	bpl.b	scroll_hh_1
*	moveq	#-1,d1
*scroll_hh_1:
*	add.w	d1,scra_h_posit
*	move.w	d1,d0
*scroll_hh_e:
*	move.w	d0,scra_hz
*	bra	scroll1
*;-----------------------------------------------------------
*scroll_vv:
*	move.w	scralim_up,d0
**	addi.w	#$20,d0
*	moveq	#$01,d1
*	sub.w	scra_v_posit,d0
*	beq.b	scroll_vv_e
*	bpl.b	scroll_vv_1
*	moveq	#-1,d1
*scroll_vv_1:
*	add.w	d1,scra_v_posit
*	move.w	d1,d0
*scroll_vv_e:
*	move.w	d0,scra_vz
*	bra	scroll2
*					@
;------------------------------------------------------------------------------
scrollb_hv:
	move.l	scrb_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrb_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrb_h_count
	sub.l	d2,d0
	bpl.b	?jump
	bset.b	#2,scrflagb	; scroll write flag set
	bra.b	?jump2
?jump:
	bset.b	#3,scrflagb	; scroll write flag set
?jump2:
	IFTRUE REV_JPN
scrollb_hvv:
	else
	endif
	move.l	scrb_v_posit,d3
	move.l	d3,d0
	add.l	d5,d0
	move.l	d0,scrb_v_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_v_count,d2
	eor.b	d2,d1
	bne.b	?jump4
	eori.b	#$0010,scrb_v_count
	sub.l	d3,d0
	bpl.b	?jump3
	bset.b	#0,scrflagb	; scroll write flag set
	rts
?jump3:
	bset.b	#1,scrflagb	; scroll write flag set
?jump4:
	rts
	IFTRUE REV_JPN
;------------------------------------------------------------------------------
	else
	endif
scrollb_hv2:
	IFTRUE REV_JPN
*	move.l	scrb_h_posit,d2
*	move.l	d2,d0
*	add.l	d4,d0
*	move.l	d0,scrb_h_posit
	else
	move.l	scrb_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrb_h_posit
	endif
	move.l	scrb_v_posit,d3
	move.l	d3,d0
	add.l	d5,d0
	move.l	d0,scrb_v_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_v_count,d2
	eor.b	d2,d1
	bne.b	?jump4
	eori.b	#$0010,scrb_v_count
	sub.l	d3,d0
	bpl.b	?jump3
	IFTRUE REV_JPN
	bset.b	#4,scrflagb	; scroll write flag set
	else
	bset.b	#0,scrflagb	; scroll write flag set
	endif
	rts
?jump3:
	IFTRUE REV_JPN
	bset.b	#5,scrflagb	; scroll write flag set
	else
	bset.b	#1,scrflagb	; scroll write flag set
	endif
?jump4:
	rts
	IFTRUE REV_JPN
;------------------------------------------------------------------------------
	else
	endif
scrollb_v:
	move.w	scrb_v_posit,d3
	move.w	d0,scrb_v_posit
	move.w	d0,d1
	andi.w	#$0010,d1
	move.b	scrb_v_count,d2
	eor.b	d2,d1
	bne.b	?jump4
	eori.b	#$0010,scrb_v_count
	sub.w	d3,d0
	bpl.b	?jump3
	bset.b	#0,scrflagb	; scroll write flag set
	rts
?jump3:
	bset.b	#1,scrflagb	; scroll write flag set
?jump4:
	rts
	IFTRUE REV_JPN
	else

*	comment				@
*scrollb_hv:
*	move.w	scrb_h_posit,d2
*	move.w	scrb_v_posit,d3
*	move.w	scra_hz,d0
*	ext.l	d0
*	asl.l	#5,d0
*	move.l	d0,d1
*	asl.l	#1,d0
*	add.l	d1,d0
**	asl.l	#6,d0
*	add.l	d0,scrb_h_posit
*	move.w	scrb_vz,d0
*	ext.l	d0
*	asl.l	#8,d0
*	add.l	d0,scrb_v_posit
*	;
*	move.w	scrb_h_posit,d0
*	andi.w	#$0010,d0
*	move.b	scrb_h_count,d1
*	eor.b	d1,d0
*	bne.b	?jump2
*	eori.b	#$0010,scrb_h_count
*	move.w	scrb_h_posit,d0
*	sub.w	d2,d0
*	bpl.b	?jump
*	bset.b	#2,scrflagb	; scroll write flag set
*	bra.b	?jump2
*?jump:
*	bset.b	#3,scrflagb	; scroll write flag set
*?jump2:
*	move.w	scrb_v_posit,d0
*	andi.w	#$0010,d0
*	move.b	scrb_v_count,d1
*	eor.b	d1,d0
*	bne.b	?jump4
*	eori.b	#$0010,scrb_v_count
*	move.w	scrb_v_posit,d0
*	sub.w	d3,d0
*	bpl.b	?jump3
*	bset.b	#0,scrflagb	; scroll write flag set
*	rts
*?jump3:
*	bset.b	#1,scrflagb	; scroll write flag set
*?jump4:
*	rts
*					@
	endif
;------------------------------------------------------------------------------
	IFTRUE REV_JPN
scrollb_h:
	move.l	scrb_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrb_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_h_count,d3
	eor.b	d3,d1
	else
scrollc_hv:
	move.w	scrc_h_posit,d2
	move.w	scrc_v_posit,d3
	move.w	scra_hz,d0
	ext.l	d0
	asl.l	#7,d0
	add.l	d0,scrc_h_posit
	;
	move.w	scrc_h_posit,d0
	andi.w	#$0010,d0
	move.b	scrc_h_count,d1
	eor.b	d1,d0
	endif
	bne.b	?jump2
	IFTRUE REV_JPN
	eori.b	#$0010,scrb_h_count
	sub.l	d2,d0
	else
	eori.b	#$0010,scrc_h_count
	move.w	scrc_h_posit,d0
	sub.w	d2,d0
	endif
	bpl.b	?jump
	IFTRUE REV_JPN
	bset.b	d6,scrflagb	; scroll write flag set
	else
	bset.b	#2,scrflagc	; scroll write flag set
	endif
	bra.b	?jump2
?jump:
	IFTRUE REV_JPN
	addq.b	#1,d6
	bset.b	d6,scrflagb	; scroll write flag set
	else
	bset.b	#3,scrflagc	; scroll write flag set
	endif
?jump2:
	rts
;------------------------------------------------------------------------------
	IFTRUE REV_JPN
scrollc_h:
	move.l	scrc_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrc_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrc_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrc_h_count
	sub.l	d2,d0
	bpl.b	?jump
	bset.b	d6,scrflagc	; scroll write flag set
	bra.b	?jump2
?jump:
	addq.b	#1,d6
	bset.b	d6,scrflagc	; scroll write flag set
?jump2:
	rts
;------------------------------------------------------------------------------
scrollz_h:
	move.l	scrz_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrz_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrz_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrz_h_count
	sub.l	d2,d0
	bpl.b	?jump
	bset.b	d6,scrflagz	; scroll write flag set
	bra.b	?jump2
?jump:
	addq.b	#1,d6
	bset.b	d6,scrflagz	; scroll write flag set
?jump2:
	rts

	else
*	comment				@
*scrollz_hv:
*	move.w	scrz_h_posit,d2
*	move.w	scrz_v_posit,d3
*	move.w	scra_hz,d0
*	ext.l	d0
*	asl.l	#8,d0
*	asl.l	#1,d0
*	add.l	d0,scrz_h_posit
*	;
*	move.w	scrz_h_posit,d0
*	andi.w	#$0010,d0
*	move.b	scrz_h_count,d1
*	eor.b	d1,d0
*	bne.b	?jump2
*	eori.b	#$0010,scrz_h_count
*	move.w	scrz_h_posit,d0
*	sub.w	d2,d0
*	bpl.b	?jump
*	bset.b	#2,scrflagz	; scroll write flag set
*	bra.b	?jump2
*?jump:
*	bset.b	#3,scrflagz	; scroll write flag set
*?jump2:
*	rts
*					@
	endif
;------------------------------------------------------------------------------
;
;	scroll write
;
scrollwrtadva:
	lea	vdp_cmd,a5
	lea	vdp_data,a6

	lea	scrflagb,a2		; scroll write flag
	lea	scrb_h_posit,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
	bsr.w	scrollwrtb

	lea	scrflagc,a2		; scroll write flag
	lea	scrc_h_posit,a3
	bra.w	scrollwrtc
scrollwrt:
	lea	vdp_cmd,a5
	lea	vdp_data,a6

	lea	scrflagbw,a2		; scroll write flag
	lea	scrb_h_posiw,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
	bsr.w	scrollwrtb

	lea	scrflagcw,a2		; scroll write flag
	lea	scrc_h_posiw,a3
*	lea	mapwkb,a4
*	move.w	#$6000,d2		; scroll c vram address set
	bsr.w	scrollwrtc

	IFTRUE REV_JPN
	lea	scrflagzw,a2		; scroll write flag
	lea	scrz_h_posiw,a3
*	lea	mapwkb,a4
	else
*	lea	scrflagzw,a2		; scroll write flag
*	lea	scrz_h_posiw,a3
*	lea	mapwkz,a4
	endif
**	move.w	#$6000,d2		; scroll z vram address set
	IFTRUE REV_JPN
	bsr.w	scrollwrtz
	else
*	bsr.w	scrollwrtz
	endif

	lea	scrflagaw,a2		; scroll write flag
	lea	scra_h_posiw,a3
	lea	mapwka,a4
	move.w	#$4000,d2		; scroll a vram address set
	IFTRUE REV_JPN
;---------------------------------------
	else
	endif
scrollwrt2:
	tst.b	(a2)
	IFTRUE REV_JPN
	beq.b	?end
	else
	beq.b	?jump4
	endif

	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
	IFTRUE REV_JPN
*up write
	else
*	bsr.w	scrollupwrt
*	moveq	#-$18,d4
	endif
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
	IFTRUE REV_JPN
*down write
	else
*	bsr.w	scrolldowrt
	endif
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump2:
	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
	IFTRUE REV_JPN
*left write
	else
*	bsr.w	scrolllewrt
	endif
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vblockwrt
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
	IFTRUE REV_JPN
*right write
	else
*	bsr.w	scrollriwrt
	endif
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vblockwrt
?jump4:
	IFTRUE REV_JPN
?end:
	else
	endif
	rts
	IFTRUE REV_JPN
;---------------------------------------
	else
	endif
scrollwrtb:
	tst.b	(a2)
	IFTRUE REV_JPN
	beq.w	?end
	else
	beq.w	?jump4
	endif

	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
	IFTRUE REV_JPN
*up write
	else
	endif
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	IFTRUE REV_JPN
	bsr.w	hblockwrt
	else
	moveq	#32-1,d6
	bsr.w	hblockwrt2
	endif
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
	IFTRUE REV_JPN
*down write
	else
	endif
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$0e0,d4
	moveq	#-$10,d5
	IFTRUE REV_JPN
	bsr.w	hblockwrt
	else
	moveq	#32-1,d6
	bsr.w	hblockwrt2
	endif
?jump2:
	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
	IFTRUE REV_JPN
*left write
	else
	endif
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	IFTRUE REV_JPN
	bsr.w	vblockwrt
	else
*	moveq	#10-1,d6
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump3
	lsr.w	#4,d6
	cmpi.w	#16-1,d6
	bcs.b	?jump30
	moveq	#16-1,d6
?jump30:
	bsr.w	vblockwrt2
	endif
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
	IFTRUE REV_JPN
*right write
	else
	endif
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	move.w	#$140,d5
	IFTRUE REV_JPN
	bsr.w	vblockwrt
	else
*	moveq	#10-1,d6
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump4
	lsr.w	#4,d6
	cmpi.w	#16-1,d6
	bcs.b	?jump40
	moveq	#16-1,d6
?jump40:
	bsr.w	vblockwrt2
	endif
?jump4:
	IFTRUE REV_JPN
*ＺＯＮＥ４＆ＺＯＮＥ５
	bclr.b	#4,(a2)			; scroll write flag check
	beq.b	?jump5
*up write
	moveq	#-$10,d4
	moveq	#0,d5
	bsr.w	vramadrset1
	moveq	#-$10,d4
	moveq	#0,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt1
?jump5:
	bclr.b	#5,(a2)			; scroll write flag check
	beq.b	?jump6
*down write
	move.w	#$0e0,d4
	moveq	#0,d5
	bsr.w	vramadrset1
	move.w	#$0e0,d4
	moveq	#0,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt1
?jump6:
*	comment				@
**ＺＯＮＥ３＆ＺＯＮＥ６
*	bclr.b	#6,(a2)			; scroll write flag check
*	beq.b	?jump7
**left write
**	moveq	#16-1,d6
*	move.w	#$220,d6
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	sub.w	d6,d1
*	bcs.b	?jump7
*	move.w	d1,d6
*	lsr.w	#4,d6
*	cmpi.w	#16-1,d6
*	bcs.b	?jump70
*	moveq	#16-1,d6
*	move.w	#$0f0,d1
*?jump70:
*	move.w	#$0e0,d4
*	sub.w	d1,d4
*	moveq	#-$10,d5
*	bsr.w	vramadrset
*	move.w	#$0e0,d4
*	sub.w	d1,d4
*	moveq	#-$10,d5
*	bsr.w	vblockwrt2
*?jump7:
*	bclr.b	#7,(a2)			; scroll write flag check
*	beq.b	?jump8
**right write
*	move.w	#$220,d6
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	sub.w	d6,d1
*	bcs.b	?jump8
*	move.w	d1,d6
*	lsr.w	#4,d6
*	cmpi.w	#16-1,d6
*	bcs.b	?jump80
*	moveq	#16-1,d6
*	move.w	#$0f0,d1
*?jump80:
*	move.w	#$0e0,d4
*	sub.w	d1,d4
*	move.w	#$140,d5
*	bsr.w	vramadrset
*	move.w	#$0e0,d4
*	sub.w	d1,d4
*	move.w	#$140,d5
*	bsr.w	vblockwrt2
*?jump8:
*					@
?end:
	else
	endif
	rts
	IFTRUE REV_JPN
;---------------------------------------
	else
	endif
scrollwrtc:
	tst.b	(a2)
	IFTRUE REV_JPN
	beq.w	?end
	cmpi.b	#6-1,stageno
	beq.w	scrollwrtc2
*	tst.b	stageno
*	bne.w	scrollwrtc2
*ＺＯＮＥ１　山２
	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*left write
	move.w	#$70,d4
	else
	beq.w	?jump4

	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
	cmpi.w	#$10,(a3)		; h scroll position
	bcs.b	?jump3
	move.w	hscrollwk,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	endif
	moveq	#-$10,d5
	bsr.w	vramadrset
	IFTRUE REV_JPN
	move.w	#$70,d4
	else
	move.w	(sp)+,d4
	endif
	moveq	#-$10,d5
	IFTRUE REV_JPN
	moveq	#03-1,d6
	else
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump3
	lsr.w	#4,d6
	subi.w	#14,d6
	bcc.b	?jump3
	neg.w	d6
	endif
	bsr.w	vblockwrt2
	IFTRUE REV_JPN
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*right write
	move.w	#$70,d4
	else
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	hscrollwk,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	endif
	move.w	#$140,d5
	bsr.w	vramadrset
	IFTRUE REV_JPN
	move.w	#$70,d4
	else
	move.w	(sp)+,d4
	endif
	move.w	#$140,d5
	IFTRUE REV_JPN
	moveq	#03-1,d6
	else
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump4
	lsr.w	#4,d6
	subi.w	#14,d6
	bcc.b	?jump4
	neg.w	d6
	endif
	bsr.w	vblockwrt2
	IFTRUE REV_JPN
?jump2:
*ＺＯＮＥ３　森
*	comment				@
*	bclr.b	#2,(a2)			; scroll write flag check
*	beq.b	?jump3
**left write
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	subi.w	#$200,d1
*	move.w	#$70,d4
*	sub.w	d1,d4
*	moveq	#-$10,d5
*	bsr.w	vramadrset
*	move.w	#$70,d4
*	sub.w	d1,d4
*	moveq	#-$10,d5
**	moveq	#09-1,d6
*	move.w	#$300,d6
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	sub.w	d1,d6
*	blt.b	?jump3
*	lsr.w	#4,d6
*	cmpi.w	#09-1,d6
*	bcs.b	?jump30
*	moveq	#09-1,d6
*?jump30:
*	bsr.w	vblockwrt2
*?jump3:
*	bclr.b	#3,(a2)			; scroll write flag check
*	beq.b	?jump4
**right write
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	subi.w	#$200,d1
*	move.w	#$70,d4
*	sub.w	d1,d4
*	move.w	#$140,d5
*	bsr.w	vramadrset
*	move.w	#$70,d4
*	sub.w	d1,d4
*	move.w	#$140,d5
**	moveq	#09-1,d6
*	move.w	#$300,d6
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	sub.w	d1,d6
*	blt.b	?jump4
*	lsr.w	#4,d6
*	cmpi.w	#09-1,d6
*	bcs.b	?jump40
*	moveq	#09-1,d6
*?jump40:
*	bsr.w	vblockwrt2
*?jump4:
*					@
?end:
	rts
;---------------------------------------
*ＺＯＮＥ６
zone6wrttbl:
	dc.b	0
	dc.b	0,0,0,0,6,6,6,6,6,6,6,6,6,6,4,4
	dc.b	4,4,4,4,4,2,2,2,2,2,2,2,2,2,2,2
scrollwrtc2:
	moveq	#-$10,d4
	bclr.b	#0,(a2)			; scroll write flag check
	bne.b	?jump
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	#$0e0,d4
?jump:
	lea	zone6wrttbl+1,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$1f0,d0
	lsr.w	#4,d0
	move.b	(a0,d0.w),d0
	lea	vblockwrt3tbl,a3
	movea.w	(a3,d0.w),a3
	beq.b	?jump3
	moveq	#-$10,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	hblockwrt
	bra.b	?jump4
?jump3:
	moveq	#0,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset1
	movem.l	(sp)+,d4-d5		;reg. pop
	moveq	#32-1,d6
	bsr.w	hblockwrt1
	else
	endif
?jump4:
	IFTRUE REV_JPN
	tst.b	(a2)
	bne.b	?jump5
	else
	endif
	rts
	IFTRUE REV_JPN
?jump5:
scrollwrtc3:
*left & right write
	moveq	#-$10,d4
	moveq	#-$10,d5
	move.b	(a2),d0
	andi.b	#%10101000,d0
	beq.b	?jump
	lsr.b	#1,d0
	move.b	d0,(a2)
	move.w	#$140,d5
?jump:
	lea	zone6wrttbl,a0
	move.w	scrb_v_posit,d0
	andi.w	#$1f0,d0
	lsr.w	#4,d0
	lea	(a0,d0.w),a0
	bra.w	vblockwrt3
;---------------------------------------
	else
	endif
scrollwrtz:
	tst.b	(a2)
	IFTRUE REV_JPN
	beq.w	?end
	cmpi.b	#3-1,stageno
	beq.w	scrollwrtz2
*	tst.b	stageno
*	bne.w	scrollwrtz2
*ＺＯＮＥ１　山１
	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*left write
	move.w	#$40,d4
	else
	beq.b	?jump4

	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
	move.w	#$d0,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	endif
	moveq	#-$10,d5
	IFTRUE REV_JPN
	bsr.w	vramadrset
	move.w	#$40,d4
	else
	bsr.w	vramadrset2
	move.w	(sp)+,d4
	endif
	moveq	#-$10,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
	IFTRUE REV_JPN
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*right write
	move.w	#$40,d4
	else
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	#$d0,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	endif
	move.w	#$140,d5
	IFTRUE REV_JPN
	bsr.w	vramadrset
	move.w	#$40,d4
	else
	bsr.w	vramadrset2
	move.w	(sp)+,d4
	endif
	move.w	#$140,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
	IFTRUE REV_JPN
?jump2:
*ＺＯＮＥ３　山
*	comment				@
*	bclr.b	#2,(a2)			; scroll write flag check
*	beq.b	?jump3
**left write
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	subi.w	#$200,d1
*	move.w	#$50,d4
*	sub.w	d1,d4
*	moveq	#-$10,d5
*	bsr.w	vramadrset
*	move.w	#$50,d4
*	sub.w	d1,d4
*	moveq	#-$10,d5
**	moveq	#02-1,d6
*	move.w	#$270,d6
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	sub.w	d1,d6
*	blt.b	?jump3
*	lsr.w	#4,d6
*	cmpi.w	#02-1,d6
*	bcs.b	?jump30
*	moveq	#02-1,d6
*?jump30:
*	bsr.w	vblockwrt2
*?jump3:
*	bclr.b	#3,(a2)			; scroll write flag check
*	beq.b	?jump4
**right write
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	subi.w	#$200,d1
*	move.w	#$50,d4
*	sub.w	d1,d4
*	move.w	#$140,d5
*	bsr.w	vramadrset
*	move.w	#$50,d4
*	sub.w	d1,d4
*	move.w	#$140,d5
**	moveq	#02-1,d6
*	move.w	#$270,d6
*	move.w	4(a3),d1
*	andi.w	#$fff0,d1
*	sub.w	d1,d6
*	blt.b	?jump4
*	lsr.w	#4,d6
*	cmpi.w	#02-1,d6
*	bcs.b	?jump40
*	moveq	#02-1,d6
*?jump40:
*	bsr.w	vblockwrt2
*?jump4:
*					@
?end:
	rts
;============================================
*ＺＯＮＥ３
zone3wrttbl:
	dc.b	0
	dc.b	0,0,0,0,0,6,6,4,4,4,4,4,4,4,4,4
	dc.b	2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
	dc.b	2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
	dc.b	2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
	dc.b	2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
	dc.b	2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
scrollwrtz2:
	moveq	#-$10,d4
	bclr.b	#0,(a2)			; scroll write flag check
	bne.b	?jump
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	#$0e0,d4
?jump:
	lea	zone3wrttbl+1,a0
	move.w	scrb_v_posit,d0
	subi.w	#$200,d0
*	cmpi.w	#$100,d0
*	bcs.b	?jump2
*	move.w	#$100,d0
*?jump2:
	add.w	d4,d0
	andi.w	#$7f0,d0
	lsr.w	#4,d0
	move.b	(a0,d0.w),d0
	movea.w	vblockwrt3tbl(pc,d0.w),a3
	beq.b	?jump3
	moveq	#-$10,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	hblockwrt
	bra.b	?jump4
?jump3:
	moveq	#0,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset1
	movem.l	(sp)+,d4-d5		;reg. pop
	moveq	#32-1,d6
	bsr.w	hblockwrt1
	else
	endif
?jump4:
	IFTRUE REV_JPN
	tst.b	(a2)
	bne.b	?jump5
	else
	endif
	rts
	IFTRUE REV_JPN
?jump5:
scrollwrtz3:
*left & right write
	moveq	#-$10,d4
	moveq	#-$10,d5
	move.b	(a2),d0
	andi.b	#%10101000,d0
	beq.b	?jump
	lsr.b	#1,d0
	move.b	d0,(a2)
	move.w	#$140,d5
?jump:
	lea	zone3wrttbl,a0
	move.w	scrb_v_posit,d0
	subi.w	#$200,d0
*	cmpi.w	#$100,d0
*	bcs.b	?jump2
*	move.w	#$100,d0
*?jump2:
	andi.w	#$7f0,d0
	lsr.w	#4,d0
	lea	(a0,d0.w),a0
	bra.w	vblockwrt3
vblockwrt3tbl:
	dc.w	scrb_h_posiw.and.$ffff
	dc.w	scrb_h_posiw.and.$ffff
	dc.w	scrc_h_posiw.and.$ffff
	dc.w	scrz_h_posiw.and.$ffff
vblockwrt3:
	moveq	#16-1,d6
	move.l	#(32*2*2)*$10000,d7
?loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	btst.b	d0,(a2)			; scroll write flag check
	beq.b	?jump
	movea.w	vblockwrt3tbl(pc,d0.w),a3
	movem.l	d4-d5/a0,-(sp)		;reg. push
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	vramadrset
	bsr.w	blockwrt
	movem.l	(sp)+,d4-d5/a0		;reg. pop
?jump:
	addi.w	#$10,d4
	dbra	d6,?loop
	clr.b	(a2)
	rts
	else
scrollupwrt:
scrolldowrt:
scrolllewrt:
scrollriwrt:
	endif

	IFTRUE REV_JPN
;------------------------------------------------------------------------------
	else
	endif
hblockwrt:
	moveq	#22-1,d6
hblockwrt2:
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	move.l	d1,d0
	bsr.w	blockwrt
	addq.b	#$04,d1
	andi.b	#$7f,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d5
	dbra	d6,?loop
	rts
	IFTRUE REV_JPN
hblockwrt1:
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset1
	move.l	d1,d0
	bsr.w	blockwrt
	addq.b	#$04,d1
	andi.b	#$7f,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d5
	dbra	d6,?loop
	rts
	else
	endif
vblockwrt:
	moveq	#16-1,d6
vblockwrt2:
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	move.l	d1,d0
	bsr.w	blockwrt
	addi.w	#$100,d1
	andi.w	#%0000111111111111,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
	IFTRUE REV_JPN
;------------------------------------------------------------------------------
	else

	endif
blockwrt:
	or.w	d2,d0
	swap	d0
*	tst.w	dualmode		; dual mode ?
*	bne.b	?jump
*	btst.l	#13,d2
*	bne.w	blkwrt_pr
*?jump:
blkwrt_nl:
	btst.b	#4,(a0)
	bne.b	blkwrt_ud
	btst.b	#3,(a0)
	bne.b	blkwrt_lr
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,(a6)		;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,(a6)		;h_write
	rts
blkwrt_lr:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d4
	eor.l	#$08000800,d4
	swap	d4
	move.l	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d4
	eor.l	#$08000800,d4
	swap	d4
	move.l	d4,(a6)			;h_write
	rts
blkwrt_ud:
	btst.b	#3,(a0)
	bne.b	blkwrt_ul
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d5
	move.l	(a1)+,d4
	eor.l	#$10001000,d4
	move.l	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	eor.l	#$10001000,d5
	move.l	d5,(a6)			;h_write
	rts
blkwrt_ul:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d5
	move.l	(a1)+,d4
	eor.l	#$18001800,d4
	swap	d4
	move.l	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	eor.l	#$18001800,d5
	swap	d5
	move.l	d5,(a6)			;h_write
	rts

	IFTRUE REV_JPN
*	comment				@
*blkwrt_pr:
*	rts
*	move.l	d0,(a5)			;address set up
*	move.w	#$2000,d5
*	move.w	(a1)+,d4
*	add.w	d5,d4
*	move.w	d4,(a6)			;h_write
*	move.w	(a1)+,d4
*	add.w	d5,d4
*	move.w	d4,(a6)			;h_write
*	add.l	d7,d0			;next line address set
*	move.l	d0,(a5)			;address set up
*	move.w	(a1)+,d4
*	add.w	d5,d4
*	move.w	d4,(a6)			;h_write
*	move.w	(a1)+,d4
*	add.w	d5,d4
*	move.w	d4,(a6)			;h_write
*	rts
*					@
;------------------------------------------------------------------------------
	else
blkwrt_pr:
	rts
	move.l	d0,(a5)			;address set up
	move.w	#$2000,d5
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	rts
	endif

mapadrset:
	IFTRUE REV_JPN
	add.w	(a3),d5			; h scroll position
mapadrset1:
	else
	lea	blockwk,a1		; block map work
	endif
	add.w	4(a3),d4		; v scroll position
	IFTRUE REV_JPN
	else
	add.w	(a3),d5			; h scroll position
	endif
mapadrset2:
	IFTRUE REV_JPN
	lea	blockwk,a1		; block map work
	else
	endif
	move.w	d4,d3
	lsr.w	#1,d3
	andi.w	#$0380,d3
	lsr.w	#3,d5			; hposi
	move.w	d5,d0
	lsr.w	#5,d0
	andi.w	#$007f,d0
	add.w	d3,d0
	moveq	#-1,d3			;lea	mapwk,a0	;$ff0000
	move.b	0(a4,d0.w),d3
	beq.b	?end
	subq.b	#1,d3
	andi.w	#$7f,d3
*	ext.w	d3
	ror.w	#7,d3
	;
	add.w	d4,d4
	andi.w	#$01e0,d4
	andi.w	#$001e,d5
	add.w	d4,d3
	add.w	d5,d3
	movea.l	d3,a0
	;
	move.w	(a0),d3
	andi.w	#$3ff,d3
	lsl.w	#3,d3
	adda.w	d3,a1
?end:
	rts
	IFTRUE REV_JPN
;------------------------------------------------------------------------------
	else
	endif
vramadrset:
	IFTRUE REV_JPN
	add.w	(a3),d5			; h scroll position
vramadrset1:
	else
	endif
	add.w	4(a3),d4		; v scroll position
	IFTRUE REV_JPN
	else
	add.w	(a3),d5			; h scroll position
	endif
	andi.w	#%0000000011110000,d4	; $0010~$00f0
	andi.w	#%0000000111110000,d5	; $0010~$01f0
	lsl.w	#4,d4		; $0200~$0e00
	lsr.w	#2,d5		; $0008~$0078
	add.w	d5,d4		; $0208~$0e78
	moveq	#3,d0
	swap	d0
	move.w	d4,d0		; $0208~$0e78
	rts
vramadrset2:
	add.w	4(a3),d4		; v scroll position
	add.w	(a3),d5			; h scroll position
	andi.w	#%0000000011110000,d4	; $0010~$00f0
	andi.w	#%0000000111110000,d5	; $0010~$01f0
	lsl.w	#4,d4		; $0200~$0e00
	lsr.w	#2,d5		; $0008~$0078
	add.w	d5,d4		; $0208~$0e78
	moveq	#2,d0
	swap	d0
	move.w	d4,d0		; $0208~$0e78
	rts
	IFTRUE REV_JPN
;------------------------------------------------------------------------------
	else

	endif
mapwrt:
	lea	vdp_cmd,a5
	lea	vdp_data,a6
	lea	scra_h_posit,a3
	lea	mapwka,a4
	move.w	#$4000,d2		; scroll a vram address set
	bsr.b	mapwrt2
	lea	scrb_h_posit,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
	IFTRUE REV_JPN
	tst.b	stageno
	beq.w	mapwrt_z1
	cmpi.b	#3-1,stageno
	beq.w	mapwrt_z3
	cmpi.w	#$500,stageno
	beq.w	mapwrt_z6
	cmpi.b	#7-1,stageno
	beq.w	mapwrt_z1
	else
*	bsr.b	mapwrt2
*	bra.w	mapwrt4
	endif
mapwrt2:
	IFTRUE REV_JPN
	else
*	moveq	#0,d4
	endif
	moveq	#-$10,d4
	moveq	#16-1,d6
mapwrt3:
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	moveq	#0,d5
	move.w	d4,d1
	bsr.w	vramadrset
	move.w	d1,d4
	moveq	#0,d5
	moveq	#32-1,d6		*22-1
	bsr.w	hblockwrt2
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	IFTRUE REV_JPN
	rts

mapwrt_z1:
	moveq	#0,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	lea	zone1wrttbl,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$0f0,d0
	bsr.w	mapwrt_sub
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
zone1wrttbl:
	dc.b	0,0,0,0,6,6,6,4,4,4,0,0,0,0,0,0
mapwrt_z3:
	moveq	#-$10,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	lea	zone3wrttbl+1,a0
	move.w	scrb_v_posit,d0
	subi.w	#$200,d0
	add.w	d4,d0
	andi.w	#$7f0,d0
	bsr.w	mapwrt_sub
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
mapwrt_z6:
	moveq	#-$10,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	lea	zone6wrttbl+1,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$1f0,d0
	bsr.w	mapwrt_sub
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
mapwrt_tbl:
	dc.w	scrb_h_posit.and.$ffff
	dc.w	scrb_h_posit.and.$ffff
	dc.w	scrc_h_posit.and.$ffff
	dc.w	scrz_h_posit.and.$ffff
mapwrt_sub:
	lsr.w	#4,d0
	move.b	(a0,d0.w),d0
	movea.w	mapwrt_tbl(pc,d0.w),a3
	beq.b	?jump3
	moveq	#-$10,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	hblockwrt
	bra.b	?jump4
?jump3:
	moveq	#0,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset1
	movem.l	(sp)+,d4-d5		;reg. pop
	moveq	#32-1,d6
	bsr.w	hblockwrt1
?jump4:
	else
	endif
	rts

*	comment				@
*mapwrt4:
*	lea	scrz_h_posit,a3
**	lea	mapwkz,a4
*	move.w	#$6000,d2		; scroll z vram address set
**	moveq	#-$10,d4
**	moveq	#16-1,d6
*	move.w	#$0b0,d4
*	moveq	#03-1,d6
*?loop:
*	movem.l	d4-d6,-(sp)		;reg. push
*	moveq	#0,d5
*	move.w	d4,d1
*	bsr.w	vramadrset2
*	move.w	d1,d4
*	moveq	#0,d5
*	moveq	#32-1,d6		*22-1
*	bsr.w	hblockwrt2
*	movem.l	(sp)+,d4-d6		;reg. pop
*	addi.w	#$10,d4
*	dbra	d6,?loop
*	rts
*					@
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
; map init
mapinit:
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#4,d0
	lea	mapinittbl,a2
	lea	0(a2,d0.w),a2
	move.l	a2,-(sp)	;reg. push
					;stage fix cg set
*	svram	$000*$20
*	tst.b	d0
*	bne.b	?jump0
*	svram	$1ce*$20
*?jump0:
*	move.l	(a2)+,a0
*	bsr.w	bitdev
	addq.l	#4,a2
					;stage block data set
	move.l	(a2)+,a0
;	move.l	a0,blockadr		; block map address set
	lea	blockwk,a1
	move.w	#$0000,d0
	bsr.w	mapdevr

*	lea	blockwk,a4
;	bsr.w	bitdevr
*	move.w	#$300*8/4-1,d0
*?loop0:
*	move.l	(a0)+,(a4)+
*	dbra	d0,?loop0
					;stage map data set
	move.l	(a2)+,a0
*	lea	mapwk,a4
*	bsr.w	bitdevr
	lea	mapwk,a1
	bsr.w	unlze
					;stage map work set
	bsr.w	mapset

	move.w	(a2)+,d0
*	andi.w	#$ff,d0
*	bsr.w	soundset
*	bsr.w	bgmset			; bgm set

	move.w	(a2),d0			; area 1 color
*	tst.b	stageno+1
*	beq.b	?jump0
*	move.b	(a2),d0			; area 2 color
*?jump0:
	andi.w	#$ff,d0
	cmpi.w	#$103,stageno
	bne.b	?jump0
	moveq	#12,d0
?jump0:
	cmpi.w	#$501,stageno
	beq.b	?jump2
	cmpi.w	#$502,stageno
	bne.b	?jump3
?jump2:
	moveq	#14,d0
?jump3:
	bsr.w	colorset		; color set

	movea.l	(sp)+,a2	;reg. pop
*	tst.b	stageno+1
*	beq.b	?jump
*	addq.w	#8,a2
*?jump:
					;stage sprite cg set
*	moveq	#0,d0
*	move.b	(a2),d0
*	beq.b	?jump2
*	bsr.w	alldevset
*?jump2:
	addq.w	#4,a2
					;stage sprite cg set
	moveq	#0,d0
	move.b	(a2),d0
	beq.b	?jumpe2
	bsr.w	divdevset
?jumpe2:
	rts

*	comment				@
*	bsr.w	playset
*
*	svram	windbase+01*64*2+09*2		;player-1 & player-2
*	move.w	#$8562,d0
*	tst.b	play_status			;1P or 2P  ?
*	beq.b	?jump3
*	addq.w	#1,d0
*?jump3:
*	move.w	d0,(a6)
*	rts
*					@
;------------------------------------------------------------------------------
*	comment				@
*playset:
*	moveq	#0,d0
*	move.b	pl_suu,d1
*	cmpi.b	#2,d1
*	bcs.b	?jump
*	move.b	d1,d0
*	subq.b	#1,d0
*
*	cmpi.b	#5,d0
*	bcs.b	?jump
*	move.b	#4,d0
*?jump:
*	lea	vdp_data,a6
*	svram	windbase+25*64*2+31*2
*	move.l	#$8579857a,d2
*	bsr.b	?sub
*	svram	windbase+26*64*2+31*2
*	move.l	#$857b857c,d2
*?sub:
*	moveq	#0,d3
*	moveq	#4-1,d1
*	sub.w	d0,d1
*	bcs.b	?jump2
*?loop:
*	move.l	d3,(a6)
*	dbra	d1,?loop
*?jump2:
*	move.w	d0,d1
*	subq.w	#1,d1
*	bcs.b	?end
*?loop2:
*	move.l	d2,(a6)
*	dbra	d1,?loop2
*?end:
*	rts
*					@
;------------------------------------------------------------------------------
mapset:
	lea	mapwka,a3
	move.w	#$800/4-1,d1
	moveq	#0,d0
?loop:
	move.l	d0,(a3)+
	dbra	d1,?loop

	lea	mapwka,a3
	moveq	#0,d1
	bsr.w	mapset2
	lea	mapwkb,a3
	moveq	#2,d1
*	bsr.w	mapset2
*	lea	mapwkz,a3
*	moveq	#4,d1
mapset2:
	move.w	stageno,d0
	lsl.b	#6,d0
	lsr.w	#5,d0
	move.w	d0,d2
	add.w	d0,d0
	add.w	d2,d0
	add.w	d1,d0
	lea	zonemaptbl,a1
	move.w	(a1,d0.w),d0
	lea	(a1,d0.w),a1
	moveq	#0,d1
	move.w	d1,d2
	move.b	(a1)+,d1		; hsize
	move.b	(a1)+,d2		; vsize
?loop:
	move.w	d1,d0
	move.l	a3,a0
?loop2:
	move.b	(a1)+,(a0)+
	dbra	d0,?loop2
	lea	128(a3),a3
	dbra	d2,?loop
	rts
;------------------------------------------------------------------------------

	end
