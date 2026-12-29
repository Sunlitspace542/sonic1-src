	include CONFIG.LIB
	list off
	include	equ.lib
	include macro.lib
	list on
;
;
;	エンディングにいくのはここをサーチして下さい(Eが６こ)
;	EEEEEE
;
	.extern	frameout,patchg,sinset,random,actionsub2,speedset2
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk,scoreup

	.PUBLIC	boss7,b7oyaji

	.XREF	boss7pat,boss7chg,pistonpat
	.XREF	boss1pat,boss1chg,bossbomb

b7flag0		equ	$30		;2:汎用フラグ１(主にOUT)
b7flag1		equ	$32		;2:汎用フラグ２(主に IN)
subr		equ	$34		;1:r_no1の代わり。
bywork		equ	$35		;1:汎用ワーク
lampadr		equ	$36		;2:ランプのアドレス。下位
pisadr0		equ	$38		;2:ピストンのアドレス。下位
pisadr1		equ	$3a		;2:
pisadr2		equ	$3c		;2:
pisadr3		equ	$3e		;2:

actwkadr	equ	$34		;4:本体のワークのアドレス。

wait_x		equ	$26e0
wait_y		equ	$0596

;ピストン専用。
boss_ride	equ	$30		;2:ボスが乗っているかどうか。
;	00 == no ride		ff == ride

;	ＣＧのロード状況。
;
;	dco	pistoncg ,$300*$20	;$9c
;	dco	boss1cg  ,$400*$20	;$6c
;	dco	boss7cg  ,$470*$20	;$90
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;	?ｮ?｢?｢?｢?｢?ｲ
;	?､ＥＸＩＴ?､
;	?ｶ?｢?｢?｢?｢?ｺ
	erase_status:
		jmp	frameout
;------------------------------------------------------------------------------
;
;	最後の大ボスだーっ！！
;
;	.GLOBALS	ON

boss7:
		moveq	#00,d0
		move.b	r_no0(a0),d0
		move.w	?jt(pc,d0.w),d0
		jmp	?jt(pc,d0.w)
	?jt:	
		dc.w	b7init-?jt	;0:様々なステータスを確保。

		dc.w	b7body-?jt	;1:エッグマン本体。
		dc.w	b7console-?jt	;2:コンソールパネル。
		dc.w	b7leg-?jt	;3:待機している飛行機の脚。
		dc.w	b7oyaji-?jt	;4:飛行機に乗ってから。
		dc.w	b7ufo-?jt	;5:待機している飛行機。
		dc.w	b7fire-?jt	;6:飛行機に乗ってから。

	b7init_word:	;xposi yposi sprof batbase
		dc.w	$0100,$0100,$0470	;0:b7body		ok
		dc.l	boss7pat

		dc.w	$25b0,$0590,$0300	;1:b7console	OK
		dc.l	pistonpat

		dc.w	wait_x,wait_y,$03a0	;2:b7leg		OK
		dc.l	b7legpat

		dc.w	wait_x,wait_y,$0470	;3:b7oyaji
		dc.l	boss7pat

		dc.w	wait_x,wait_y,$0400	;4:b7ufo		OK
		dc.l	boss1pat

		dc.w	wait_x,wait_y,$0400	;5:b7fire		OK
		dc.l	boss1pat

	IFTRUE REV_JPN
	b7init_byte:	;r_no0 mstno sprpri sprhsize sprvsize
	else
	b7init_byte:	;r_no0 mstno sprpri sprhs sprvs
	endif
		dc.b	word*1,00,04,$40/2,50/2		;b7body		0
		dc.b	word*2,00,01,$24/2,$10/2	;b7console	1
		dc.b	word*3,00,03,00,00		;b7leg		2
		dc.b	word*4,00,03,00,00		;b7oyaji	3
		dc.b	word*5,00,03,$40/2,$40/2	;b7ufo		4
		dc.b	word*6,00,03,00,00		;b7fire		5
	b7init:
;		move.w	#$25a0,scralim_right	;スクロールを止める
		lea	b7init_word(pc),a2
		lea	b7init_byte(pc),a3
		movea.l	a0,a1
		moveq	#06-1,d1	;６つのパートに分かれる。
		bra.s	?pass0
	?lp:
		jsr	actwkchk2
		bne.s	?no_work_left	;飛んだら好ましくない。
	?pass0:
		move.b	#boss7_act,(a1)	;actno
		move.w	(a2)+,xposi(a1)
		move.w	(a2)+,yposi(a1)
		move.w	(a2)+,sproffset(a1)
		move.l	(a2)+,patbase(a1)
		move.b	(a3)+,r_no0(a1)
		move.b	(a3)+,mstno(a1)
		move.b	(a3)+,sprpri(a1)
	IFTRUE REV_JPN
		move.b	(a3)+,sprhsize(a1)
		move.b	(a3)+,sprvsize(a1)
	else
		move.b	(a3)+,sprhs(a1)
		move.b	(a3)+,sprvs(a1)
	endif
		move.b	#af_scra,actflg(a1)
		bset.b	#af_screen,actflg(a0)
		move.l	a0,actwkadr(a1)
		dbra	d1,?lp
	?no_work_left:
;ピストン×４とランプを出す。
	make_lamp_and_pistons:
		lea	lampadr(a0),a2
		jsr	actwkchk
		bne.s	?no_work_left
		move.b	#lamp_act,(a1)
		move.w	a1,(a2)
		move.l	a0,actwkadr(a1)
		
		lea	pisadr0(a0),a2
		moveq	#00,d2		;ＩＤナンバー。
		moveq	#04-1,d1	;ピストン４台。
	?lp:
		jsr	actwkchk2
		bne.s	?no_work_left
		move.w	a1,(a2)+	;アドレスを記録。
		move.b	#piston_act,(a1)
		move.l	a0,actwkadr(a1)
		move.b	d2,userflag(a1)		;ピストンの番号。
		addq.w	#word,d2
		dbra	d1,?lp
	?no_work_left:
		move.w	#00,subr(a0)
		move.b	#08,colicnt(a0)		;ＨＰ
*		move.b	#01,colicnt(a0)		;TEST
		
		move.w	#-1,b7flag0(a0)		;初期化。

;------------------------------------------------------------------------------
	b7body:
		moveq	#00,d0
		move.b	subr(a0),d0
		move.w	?jt(pc,d0.w),d0
		jsr	?jt(pc,d0.w)
		jmp	actionsub
	?jt:
		dc.w	b7m_wait-?jt	;0
		dc.w	b7m_piston-?jt	;1
		dc.w	b7m_lamp-?jt	;2
		dc.w	b7m_giveup-?jt	;3
		dc.w	b7m_run-?jt	;4
		dc.w	b7m_jump-?jt	;5
		dc.w	b7m_fly0-?jt	;6
		dc.w	b7m_fly1-?jt	;7

;---------------------------------------
;
;	条件が揃うまで動かない。
;

	b7m_wait:
		tst.l	divdevwk+0
		bne.s	?exit
		cmpi.w	#$2450,scra_h_posit
		bcs.s	?exit
		addq.b	#word,subr(a0)	;モードを進める。
	?exit:
		addq.l	#01,ranum
		rts
;---------------------------------------
;
;	移動はピストンに任せる。
;

	b7m_piston:	;ピストンで攻撃する。
		tst.w	b7flag0(a0)
		bpl.s	?reguler
	;?init:
		clr.w	b7flag0(a0)
		jsr	random		;returned in d0.
		andi.w	#$0c,d0		;組み合わせ番号を得る。0.4.8,c
		move.w	d0,d1	
		addq.w	#02,d1	
		tst.l	d0		;どっちに乗るか。
		bpl.s	?pl
	;?mi:	
		exg	d1,d0
	?pl:
	;この時点で、ｄ０の方にエッグマンは乗る。
		lea	?piston_tbl(pc),a1
		move.w	(a1,d0.w),d0	;
		move.w	(a1,d1.w),d1	;

		move.w	d0,b7flag0(a0)	;ナンバーを記録。
		moveq	#-1,d2
		move.w	pisadr0(a0,d0.w),d2
		movea.l	d2,a1		;ピストンのアドレス。
		move.b	#-1,userflag+1(a1)	;いくぜ！
		move.w	#-1,boss_ride(a1)	;(乗ってる)

		move.w	pisadr0(a0,d1.w),d2
		movea.l	d2,a1		;ピストンのアドレス。
		move.b	#01,userflag+1(a1)	;いくぜ！
		move.w	#00,boss_ride(a1)	;(乗ってない)
		move.w	#02-1,b7flag1(a0)	;ピストンカウンタ。
		clr.b	bywork(a0)
		
		move.w	#$b7,d0			;
		jsr	soundset
		
	?reguler:	;ダメージングと行動中かだけを見る。
		tst.w	b7flag1(a0)	;
		bmi.w	?finish		;終了
	?damaging:	;ダメージ中 ???
		bclr.b	#cd_right,cddat(a0)	;左を向く。
		move.w	xposi+actwk00,d0	;
		sub.w	xposi(a0),d0		;
		bcs.s	?left0			;
	;?rihgt:				;
		bset.b	#cd_right,cddat(a0)	;右を向く。
	?left0:
		move.w	#($40+22)/2,d1	;コリジョンをとる。
		move.w	#40/2,d2	;
		move.w	#40/2,d3	;
		move.w	xposi(a0),d4	;
		jsr	atariridesub	;

		tst.w	d4
		bgt.s	?collision
	?no_collision:
		tst.b	bywork(a0)	;ダメージングの最中か
		bne.s	?pass0		;
		bra.s	?go_on
	?collision:	;コリジョン発生。
		addq.w	#07,ranum	;適当。
		cmpi.b	#02,mstno+actwk00
		bne.s	?no_collision
		move.w	#$0300,d0		;右向きのスピード。
		btst.b	#cd_right,cddat(a0)	;どっちにいるのか。
		bne.s	?right
	;?left:
		neg.w	d0			;左向きのスピード。
	?right:
		move.w	d0,xspeed+actwk00	;スピードをセット
		tst.b	bywork(a0)	;ダメージングの最中か
		bne.s	?pass0		;

		subq.b	#01,colicnt(a0)	;ＨＰ減算。
		move.b	#100,bywork(a0)	;怒ってる時間。
		move.w	#$ac,d0			;爆発音。
		jsr	soundset
	?pass0:
		subq.b	#01,bywork(a0)
		beq.s	?go_on
		move.b	#03,mstno(a0)	;怒ってる
		bra.s	?patchg
	?go_on:
		move.b	#01,mstno(a0)	;笑ってる。
	?patchg:
		lea	boss7chg(pc),a1
		jmp	patchg
	?finish:
		tst.b	colicnt(a0)
		beq.s	?out
		
		addq.b	#word,subr(a0)	;鬼火で攻撃だ！！
		move.w	#-1,b7flag0(a0)	;
		clr.w	b7flag1(a0)	;
		rts
	?out:
	IFTRUE REV_JPN
		moveq	#1000/10,d0
		bsr.w	scoreup
	else
	endif
		move.b	#word*03,subr(a0)	;やられた。
		move.w	#$25c0,xposi(a0)	;初期位置。
		move.w	#$053c,yposi(a0)	;
	IFTRUE REV_JPN
		move.b	#40/2,sprvsize(a0)	;縦コリジョン用。
	else
		move.b	#40/2,sprvs(a0)		;縦コリジョン用。
	endif
		rts

	?piston_tbl:	;出てくるピストンの組み合わせ。
		dc.w	00*2,01*2	;下２本		０
		dc.w	01*2,02*2	;外２本		４
		dc.w	02*2,03*2	;上２本		８
		dc.w	03*2,00*2	;中２本		１２

;---------------------------------------
;
;	鬼火で攻撃だ！！
;

	b7m_lamp:	;鬼火で攻撃する。
		moveq	#-1,d0		;
		move.w	lampadr(a0),d0	;アドレスを引き出す。
		movea.l	d0,a1		;
		tst.w	b7flag0(a0)
		bpl.s	?reguler
	;?init:	
		clr.w	b7flag0(a0)
		move.b	#-1,userflag+1(a1)	;ちょっと変更。
		bsr.s	?sound
	?reguler:
		moveq	#$0f,d0
		and.w	systemtimer+2,d0
		bne.s	?nosnd
		bsr.s	?sound
	?nosnd:
		tst.w	b7flag1(a0)		;終わったか？
		beq.s	?exit
		subq.b	#word,subr(a0)	;モードを戻す。
		move.w	#-1,b7flag0(a0)	;
		clr.w	b7flag1(a0)	;
	?exit:
		rts
	?sound:
		move.w	#$b1,d0			;
		jmp	soundset
		
;---------------------------------------
;
;	ＯＨ　ＭＹ　ＧＯＤ！！		subr==word*3
;
	b7m_giveup:
	IFTRUE REV_JPN
		move.b	#$60/2,sprhsize(a0)
	else
		move.b	#$60/2,sprhs(a0)
	endif
		bset.b	#cd_right,cddat(a0)	;右を向く。
		jsr	speedset2	;加速度に影響されない移動。
		move.b	#06,patno(a0)	;両手を広げたアクション。
		addi.w	#$0010,yspeed(a0)	;加速だ！！
		cmpi.w	#$05b0-20,yposi(a0)
		bcs.s	?exit
		move.w	#$05b0-20,yposi(a0)
		addq.b	#word,subr(a0)	;モードチェンジ。
	IFTRUE REV_JPN
		move.b	#$40/2,sprhsize(a0)
	else
		move.b	#$40/2,sprhs(a0)
	endif
		move.w	#$0100,xspeed(a0)
		move.w	#-$100,yspeed(a0)
		addq.b	#word,zone_flag		;5/1 wed
	?exit:
		bra.w	runaway_common2
;-----------------------------------
;
;	走って逃げる。		subr==word*4
;
	b7m_run:
		bset.b	#cd_right,cddat(a0)	;右を向く。
		move.b	#04,mstno(a0)
		jsr	speedset2	;加速度に影響されない移動。
		addi.w	#$0010,yspeed(a0)	;加速だ！！
		cmpi.w	#$05c0-29,yposi(a0)
		bcs.s	?pass
		move.w	#-$040,yspeed(a0)
	?pass:
		move.w	#$0400,xspeed(a0)
		move.w	xposi(a0),d0		
		sub.w	xposi+actwk00,d0	
		bpl.s	?left
		move.w	#$0500,xspeed(a0)
		bra	?00			;5/1 wed
	?left:
		subi.w	#14*8,d0		;14
		bcs.s	?00		;
		subi.w	#$0100,xspeed(a0)	;$0300
		
		subi.w	#8,d0			;15
		bcs.s	?00		;
		subi.w	#$0100,xspeed(a0)	;$0200

		subi.w	#8,d0			;16
		bcs.s	?00		;
		subi.w	#$0080,xspeed(a0)	;$0180
		
		subi.w	#8,d0			;17
		bcs.s	?00		;
		subi.w	#$0080,xspeed(a0)	;$0100
		
		subi.w	#8,d0			;18
		bcs.s	?00		;
		subi.w	#$0080,xspeed(a0)	;$0080

		subi.w	#8*7,d0			;19
		bcs.s	?00		;
		clr.w	xspeed(a0)
	?00:
		cmpi.w	#$26a0,xposi(a0)
		bcs.s	?exit
		move.w	#$26a0,xposi(a0)	;ジャンプ用のスピード。
		move.w	#$0240,xspeed(a0)	;
		move.w	#-$4c0,yspeed(a0)
		addq.b	#word,subr(a0)	;モードチェンジ。
	?exit:
		bra.s	runaway_common
;-----------------------------------------------
;
;	飛行機に飛び乗る。	subr==word*5
;
	b7m_jump:
		jsr	speedset2	;加速度に影響されない移動。
		cmpi.w	#$26e0,xposi(a0)	
		bcs.s	?pass0			
		clr.w	xspeed(a0)		
	?pass0:					
		addi.w	#$0034,yspeed(a0)	
		tst.w	yspeed(a0)		
		bmi.s	?pass1			
		cmpi.w	#wait_y-4,yposi(a0)	
		bcs.s	?pass1			
		move.w	#wait_y-4,yposi(a0)	
		clr.w	yspeed(a0)		
	?pass1:					
		move.w	xspeed(a0),d0
		or.w	yspeed(a0),d0
		bne.s	?exit
	?next_mode:
		addq.b	#word,subr(a0)		;モードチェンジ
		move.w	#-$180,yspeed(a0)	;上昇速度。
		move.b	#01,colicnt(a0)		;なんと戦闘までするか！
	?exit:
	runaway_common:
		lea	boss7chg(pc),a1
		jsr	patchg
	runaway_common2:
		cmpi.w	#$2700,scralim_right
		bge.s	?already
		addq.w	#02,scralim_right
	?already:
						;5/1 wed
		cmpi.b	#word*6,subr(a0)	;
		bge.s	?no_coli		;
						;5/1 wed
		move.w	#($20+22)/2,d1	;コリジョンをとる。
		move.w	#$e0/2,d2	;
		move.w	#$e0/2+1,d3	;
		move.w	xposi(a0),d4	;
		jmp	atariridesub	;
		
	?no_coli:				;5/1 wed
		rts				;5/1 wed
;---------------------------------------
;
;	鳥になって・・・①	subr==word*6
;
	b7m_fly0:	;飛んで逃げる。
		move.l	#boss1pat,patbase(a0)
		move.w	#$0400,sproffset(a0)
		move.b	#00,mstno(a0)
		bset.b	#cd_right,cddat(a0)	;右を向く。
		jsr	speedset2		;加速度に影響されない移動。
		cmpi.w	#$0544,yposi(a0)	
		bcc.s	?pass0			
		move.w	#$0180,xspeed(a0)	;横移動速度。
		move.w	#-$018,yspeed(a0)	;
		move.b	#$0f,colino(a0)		;
		addq.b	#word,subr(a0)		;モードチェンジ
;		addq.b	#word,zone_flag		;5/1 wed
	?pass0:
		bra.w	runaway_common	;
;---------------------------------------
;
;	鳥になって・・・②	subr==word*7
;
	b7m_fly1:	;飛んで逃げる。
		bset.b	#cd_right,cddat(a0)	;右を向く。
		jsr	speedset2		;加速度に影響されない移動。
		tst.w	b7flag0(a0)		;カウンター
		bne.s	?damaging
		tst.b	colino(a0)
		bne.s	?pass1
		move.w	#30,b7flag0(a0)

		move.w	#$ac,d0			;爆発音。
		jsr	soundset

	?damaging:
		subq.w	#01,b7flag0(a0)
		bne.s	?pass1
		tst.b	cddat(a0)	;死んだらもうこりじょん取らない。
		bpl.s	?again		;
		move.w	#$060,yspeed(a0)	;落ちていく。
		bra.s	?pass1
	?again:		;
		move.b	#$0f,colino(a0)	;
	?pass1:
		cmpi.w	#$2790,xposi+actwk00
		blt.s	?pass2
		move.b	#01,plautoflag	;ソニックのコントロール。
		move.w	#00,swdata	;
		clr.w	mspeed+actwk00	;

		tst.w	yspeed(a0)		
		bpl.s	?pass3			
	*	move.b	#07,mstno+actwk00	;上を見る
		move.w	#$0100,swdata		

	?pass2:
		cmpi.w	#$27e0,xposi+actwk00
		blt.s	?pass3
		move.w	#$27e0,xposi+actwk00
	?pass3:
		cmpi.w	#$2900,xposi(a0)
		bcs.s	?no_erase
		tst.b	actflg(a0)		;はみ出たら消す。
		bmi.s	?no_erase
;		EEEEEE
		move.b	#endingmd,gmmode	;エンディングだぜ！！

		bra.w	erase_status		;
	?no_erase:
		bra.w	runaway_common	;;

;---------------------------------------
;
;	バックファイア
;
	b7fire:
		movea.l	actwkadr(a0),a1
		move.b	(a1),d0		
		cmp.b	(a0),d0		
		bne.w	erase_status	
		move.b	#7,mstno(a0)	;普段は出さない。
		cmpi.b	#word*6,subr(a1)	;逃げて居る最中か？
		bge.s	?with_boss7
		bra.s	parts_sub2
	?with_boss7:
		tst.w	xspeed(a1)	;横に移動しないときは、
		beq.s	?jump		;出さない。
		move.b	#11,mstno(a0)
	?jump:
		lea	boss1chg(pc),a1
		jsr	patchg

;		bra.s	parts_sub
;-------------------------------
;
;	飛行船とＭｒ．エッグマン・脚を同調させる。
;

parts_sub:
		movea.l	actwkadr(a0),a1		;本体のポジションをもらう。
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;
parts_sub2:
		movea.l	actwkadr(a0),a1		;本体のポジションをもらう。
		move.b	cddat(a1),cddat(a0)	;
		moveq	#03,d0		;本体のステータスをもらう。
		and.b	cddat(a0),d0	;
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub

;---------------------------------------
;
;	おやじは、マスターナンバーと位置を操作。
;
	b7oyaji:
		movea.l	actwkadr(a0),a1	
		move.b	(a1),d0		
		cmp.b	(a0),d0		
		bne.w	erase_status	

		cmpi.l	#boss1pat,patbase(a1)	;空なのかおやじ込みなのか。
		beq.s	?with_boss7		;
	;?empty:
		move.b	#10,patno(a0)	
		bra.s	parts_sub2	

	?with_boss7:
		move.b	#01,mstno(a0)	;デフォルトのマスターナンバー
		tst.b	colicnt(a1)	;
		ble.s	?broken		;
	;?living:
		move.b	#06,mstno(a0)
		move.l	#boss1pat,patbase(a0)	;
		move.w	#$0400,sproffset(a0)	;
		lea	boss1chg(pc),a1
		jsr	patchg
		bra.w	parts_sub
	?broken:
		tst.b	actflg(a0)
		bpl.w	erase_status
		bsr	bossbomb
		move.b	#02,sprpri(a0)
		move.b	#00,mstno(a0)		;ダメージ中のmstno
		move.l	#broken_pat,patbase(a0)	;
		move.w	#$03a0,sproffset(a0)	;
		lea	brokenchg(pc),a1
		jsr	patchg
		bra.w	parts_sub

;---------------------------------------
;
;	引き込み脚のアクション。
;
	b7leg:
		bset.b	#cd_right,cddat(a0)	;右向きだ！
		movea.l	actwkadr(a0),a1		;空なのかおやじ込みなのか。
		cmpi.l	#boss1pat,patbase(a1)	;
		beq.s	?with_boss7
		bra	parts_sub2
	?with_boss7:
		move.w	xposi(a1),xposi(a0)	;位置をもらう。
		move.w	yposi(a1),yposi(a0)	;
		
		tst.b	pattim(a0)	
		bne.s	?reguler	
		move.b	#20,pattim(a0)	
	?reguler:
		subq.b	#01,pattim(a0)	
		bgt.s	?pass0		
		addq.b	#01,patno(a0)	
		cmpi.b	#2,patno(a0)	
		bgt.w	erase_status	;引き込み終了。
	?pass0:
		bra.w	parts_sub
;-------------------------------
;
;	コントロールパネルのアクション。（いるだけ）

	b7console:
		move.b	#11,patno(a0)
		move.w	xposi+actwk00,d0
		sub.w	xposi(a0),d0
		bcs.s	?exit
		tst.b	actflg(a0)
		bpl.w	erase_status
	?exit:
		jmp	actionsub

;-------------------------------
;
;	えっぐまんを待つ飛行機（乗るまで）
;

	b7ufo:
		move.b	#00,patno(a0)
		bset.b	#cd_right,cddat(a0)	;右向きだ！
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*6,subr(a1)
		bne.s	?exit
		cmpi.l	#boss1pat,patbase(a1)
		beq.w	erase_status
	?exit:
		bra	parts_sub2
;------------------------------------------------------------------------------
;	マップ　テーブル
;	新しい黒こげ。

brokenchg:
	dc.w	?attack-brokenchg
?attack:
	dc.b	04-1
	dc.b	00,01,-1

broken_pat:
	dc.w	bo_demo_smp0-broken_pat	;00
	dc.w	bo_demo_smp1-broken_pat	;01

bo_demo_smp0	equ	$	;黒こげおやじ（大）
; E01              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$06
	dc.b	-$1c,$08,$00,$20,-$0c	
	dc.b	-$14,$0d,$00,$23,-$1c	
	dc.b	-$14,$09,$00,$2b,$04	
	dc.b	-$4,$05,$20,$3a,-$1c	;ぶち壊れライト
	dc.b	-$4,$0e,$20,$3e,$04	;ぼろぼろエンジン
	dc.b	$14,$04,$20,$4a,$04	;エンジンのケツ

bo_demo_smp1	equ	$	;黒こげおやじ（小）
; E02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$06
	dc.b	-$1c,$0a,$00,$31,-$0c
	dc.b	-$14,$05,$00,$23,-$1c	
	dc.b	-$14,$09,$00,$2b,$04	
	dc.b	-$4,$05,$20,$3a,-$1c	;ぶち壊れライト
	dc.b	-$4,$0e,$20,$3e,$04	;ぼろぼろエンジン
	dc.b	$14,$04,$20,$4a,$04	;エンジンのケツ
;bo_demo_smp2	equ	$
; E03              Ｈサイズ 016 Ｖサイズ 016
;	dc.b	$01
;bo_demo_smp3	equ	$
; E04              Ｈサイズ 032 Ｖサイズ 032
;	dc.b	$02



;---------------------------------------
;	マップ　テーブル	脚	
;
b7legpat:
	dc.w	b7leg_smp00-b7legpat	;0
	dc.w	b7leg_smp01-b7legpat	;1
	dc.w	b7leg_smp02-b7legpat	;2
b7leg_smp00	equ	$
; MM01             Ｈサイズ 056 Ｖサイズ 032
	dc.b	$02
	dc.b	$14,$0e,$28,$00,-$0c
	dc.b	$24,$00,$28,$0c,-$14

b7leg_smp01	equ	$
; MM02             Ｈサイズ 056 Ｖサイズ 024
	dc.b	$03
	dc.b	$0c,$05,$28,$0d,$0c
	dc.b	$1c,$00,$28,$11,$0c
	dc.b	$14,$0d,$28,$12,-$14

b7leg_smp02	equ	$
; MM03             Ｈサイズ 056 Ｖサイズ 016
	dc.b	$02
	dc.b	$0c,$01,$28,$1a,$0c
	dc.b	$14,$0c,$28,$1c,-$14

