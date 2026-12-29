	include CONFIG.LIB
	list off
	include	equ.lib
	include macro.lib
	list on

	.PUBLIC	boss6,b6blk,boss7pat,boss7chg
	.XREF	boss1pat,boss1chg,speedset,speedset_m,boss2pat,bossbomb
	.XREF	switch2pat
	.extern	frameout,patchg,sinset,random,actionsub2,speedset2
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk,scoreup

xstop_r		equ	$2140
sw_x		equ	$2130	;スイッチのＸ位置。
sw_y		equ	$05bc	;	　 Ｙ
initx		equ	$2160
inity		equ	$05a4
xposi_m		equ	$30		;4:
yposi_m		equ	$38		;4:
boss_time	equ	$3c		;2:汎用のタイマー
boss_flag	equ	$3e		;1:汎用のフラグ
boss_angle	equ	$3f		;1:三角関数用ワーク。
actwkadr	equ	$34		;4:本体のワークのアドレス。


;------------------------------------------------------------------------------
;	?ｮ?｢?｢?｢?｢?ｲ
;	?､ＥＸＩＴ?､
;	?ｶ?｢?｢?｢?｢?ｺ
	erase_status:
		jmp	frameout
;------------------------------------------------------------------------------
;
;	ＺＯＮＥ６（ＳＣＲＡＰ ＢＲＡＩＮ）用　ボス１のアクション。
;

boss6:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:							;r_no0 
		dc.w	boss6init-?jt	;boss6init   初期化	00
		dc.w	boss6move-?jt	;boss6move  エッグマン	04
		dc.w	boss6swtch-?jt	;boss6switch スイッチ	06
		
;---------------------------------------
	boss6_tbl:	;r_no0 mstno sprpri
		dc.b	word*1,0,3	;エッグマン
		dc.b	word*2,0,3	;スイッチ
;---------------------------------------
;
;	ボス６初期化。
;
boss6init:
		lea	boss6_tbl(pc),a2	;初期化データテーブル。
	?body:
		move.w	#initx,xposi(a0)	;基本ポジションを
		move.w	#inity,yposi(a0)	;セット。
		move.b	#$0f,colino(a0)		;
		move.b	#16,colicnt(a0)		;ＨＰ
		bclr.b	#cd_right,cddat(a0)	;左を向く。
		clr.b	r_no1(a0)		;ステータスをセット。
		move.b	(a2)+,r_no0(a0)		;
		move.b	(a2)+,mstno(a0)		;
		move.b	(a2)+,sprpri(a0)	;
		move.l	#boss7pat,patbase(a0)	;
		move.w	#$0400,sproffset(a0)	;
		move.b	#af_scra,actflg(a0)	;
		bset.b	#af_screen,actflg(a0)	;
		move.b	#$40/2,sprhsize(a0)	;
	?switch:
		jsr	actwkchk2		;以下?pass0まで、本体以外用。
		bne.s	?no_work_left		;ここで飛んだら少し困る。
		move.l	a0,actwkadr(a1)		;本体を覚える
		move.b	#boss6_act,(a1)		;actno
		move.w	#sw_x,xposi(a1)		;位置を設定。
		move.w	#sw_y,yposi(a1)		;
		clr.b	r_no1(a0)		;ステータスをセット。
		move.b	(a2)+,r_no0(a1)		;
		move.b	(a2)+,mstno(a1)		;
		move.b	(a2)+,sprpri(a1)	;
		move.l	#switch2pat,patbase(a1)	;
		move.w	#$04a4,sproffset(a1)	;
		move.b	#af_scra,actflg(a1)	;
		bset.b	#af_screen,actflg(a1)	;
		move.b	#$20/2,sprhsize(a1)	;
		move.b	#$00,patno(a1)		;来たからパターンを変える。
	?no_work_left:				;イニシアルの終了。
;---------------------------------------
;
;	ボス６のアクション。
;

boss6move:
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jsr	?jt(pc,d1.w)	
		lea	boss7chg(pc),a1	;パターンチェンジ。
		jsr	patchg		;
;		moveq	#03,d0		;cddat のうちの左右のビットと
;		and.b	cddat(a0),d0	;（ジャンプ／歩き）のビットを保持。
;		andi.b	#$fc,actflg(a0)	;
;		or.b	d0,actflg(a0)	;
		jmp	actionsub	;
	?jt:			;			     r_no1(a0)
		dc.w	b6_wait-?jt	;ソニックを待つ。	00
		dc.w	b6_smile-?jt	;笑う。			02
		dc.w	b6_jump-?jt	;飛ぶ。			04
		dc.w	b6_s_again-?jt	;終わる。		06

;-------------------------------
	b6_wait:	;ソニックを待つ。	00
		move.w	xposi(a0),d0	
		sub.w	xposi+actwk00,d0
		cmpi.w	#$0080,d0		;ソニックは来たか？
		bcc.s	?pass0			;移動したか？
		addq.b	#word,r_no1(a0)		;アクションを進める。
		move.w	#60*3,boss_time(a0)	;カウンター
		move.b	#01,mstno(a0)
	?pass0:
;		bra.s	b6move_common
;-------------------------------
;
;	ボス６の共通部分。
;

	b6_s_again:		;終わる。		06
	b6move_common:
		jmp	speedset2		;マスタポジションで移動。
;-------------------------------
	b6_smile:	;笑う。			02
		subq.w	#01,boss_time(a0)	
		bne.s	?exit			
		addq.b	#word,r_no1(a0)		;アクションを進める。
		move.b	#02,mstno(a0)
		addi.w	#04,yposi(a0)		;しゃがむ
		move.w	#15,boss_time(a0)	;ウエイトカウンタ。
	?exit:
		bra.s	b6move_common
;-------------------------------
	b6_jump:	;飛ぶ。		04
		subq.w	#01,boss_time(a0)
		bgt.s	?exit
		bne.s	?reguler
		move.w	#-$00fc,xspeed(a0)	;次回移動速度をセット。
		move.w	#-$03c0,yspeed(a0)	;
	?reguler:
		cmpi.w	#sw_x+2,xposi(a0)
		bgt.s	?pass0
		clr.w	xspeed(a0)
	?pass0:
		addi.w	#$0024,yspeed(a0)
		tst.w	yspeed(a0)
		bmi.s	?pass1
		cmpi.w	#sw_y-39,yposi(a0)
		bcs.s	?pass1
		move.w	#"SW",userflag(a0)	;スイッチにスイッチ（？？）
		cmpi.w	#sw_y-33,yposi(a0)
		bcs.s	?pass1
		move.w	#sw_y-33,yposi(a0)
		clr.w	yspeed(a0)
	?pass1:
		move.w	xspeed(a0),d0
		or.w	yspeed(a0),d0
		bne.s	?exit
	?break_floor:
		lea	actwk00,a1	;ブロックをさがせ！
		moveq	#63-1,d0	
		moveq	#$40,d1		
	?lp:
		adda.w	d1,a1
		cmpi.b	#b6blk_act,(a1)
		dbeq	d0,?lp
		bne.s	?exit
		move.w	#"GO",userflag(a1)	;落ちろ！！
		addq.b	#word,r_no1(a0)		;モードを進める。
		move.b	#01,mstno(a0)
	?exit:
		bra.w	b6move_common

;------------------------------------------------------------------------------
boss6swtch:		;スイッチ
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d0	
		jmp	?jt(pc,d0.w)	
	?jt:
		dc.w	b6s_wait-?jt
		dc.w	b6s_pushed-?jt
	b6s_wait:
		movea.l	actwkadr(a0),a1		;ボスは所定の位置に来たのか？
		cmpi.w	#"SW",userflag(a1)	
		bne.s	?exit			
		move.b	#01,patno(a0)		;来たからパターンを変える。
		addq.b	#word,r_no1(a0)		;アクションも進める。
	?exit:
	b6s_pushed:
		jmp	actionsub	;
;------------------------------------------------------------------------------

boss7chg:
	dc.w	b7chg00-boss7chg	;立っているおやじ
	dc.w	b7chg01-boss7chg	;立って笑っているおやじ
	dc.w	b7chg02-boss7chg	;しゃがんでジャンプするおやじ
	dc.w	b7chg03-boss7chg	;立って怒っているおやじ
	dc.w	b7chg04-boss7chg	;逃げるおやじ
	dc.w	b7chg05-boss7chg	;飛び乗るおやじ
	dc.w	b7chg06-boss7chg	;両手を広げたおやじ

b7chg00:	;立っているおやじ
	dc.b	127-1
	dc.b	00,-1
b7chg01:	;立って笑っているおやじ
	dc.b	7-1
	dc.b	01,02,-1
b7chg02:	;しゃがんでジャンプするおやじ
	dc.b	15-1
	dc.b	03,04,04,00,00,00,-1
b7chg03:	;立って怒っているおやじ
	dc.b	01-1
	dc.b	05,09,-1
b7chg04:	;逃げるおやじ
	dc.b	07-1
	dc.b	$07,$04,$08,$04,-1
b7chg05:	;飛び乗るおやじ
	dc.b	16-1
	dc.b	04,03,03,-1
b7chg06:	;どっひゃー
	dc.b	127-1
	dc.b	06,-1
;------------------------------------------------------------------------------
boss7pat:
		dc.w	b7pat00-boss7pat	;立ちボス。
		dc.w	b7pat01-boss7pat	;立ち笑いボス①
		dc.w	b7pat02-boss7pat	;立ち笑いボス②
		dc.w	b7pat03-boss7pat	;しゃがみボス。
		dc.w	b7pat04-boss7pat	;飛びボス。
		dc.w	b7pat05-boss7pat	;立ち驚きボス。①
		dc.w	b7pat06-boss7pat	;どっひゃー　と驚くボス。
		dc.w	b7pat07-boss7pat	;走り①
		dc.w	b7pat08-boss7pat	;走り②
		dc.w	b7pat09-boss7pat	;立ち驚きボス。②
		dc.w	b7pat10-boss7pat	;風防・背もたれ
;
;	いっとくが、全部のパターンは左向きだ。
;

b7pat00:	;立ちボス。
	dc.b	03
	dc.b	$fc,$00,$00,$8f,$e8	;BB13
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01

b7pat01:	;立ち笑いボス①
	dc.b	04
	dc.b	$e8,$0d,$00,$0e,$f0	;B03
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01
	dc.b	$fc,$00,$00,$8f,$e8	;BB13

b7pat02:	;立ち笑いボス②
	dc.b	04
	dc.b	$e8+1,$0d,$00,$0e,$f0	;B03
	dc.b	$e8+1,$0e,$00,$00,$f0	;B01
	dc.b	$00+1,$0f,$00,$7f,$f0	;BB02
	dc.b	$fc+1,$00,$00,$8f,$e8	;BB13

b7pat03:	;しゃがみボス。
	dc.b	04
	dc.b	$f4,$0f,$08,$20,$f0	;B05
	dc.b	$f5,$04,$08,$30,$10	;B06
	dc.b	$08,$09,$08,$4e,$f0	;B13
	dc.b	$ec,$0e,$00,$00,$f0	;B01

b7pat04:	;飛びボス。
	dc.b	04
	dc.b	$f0,$0f,$08,$20,$f0	;B05
	dc.b	$f1,$04,$08,$30,$10	;B06
	dc.b	$08,$06,$08,$3e,$f8	;B10
	dc.b	$e8,$0e,$00,$00,$f0	;B01


b7pat05:	;立ち驚きボス。
	dc.b	04
	dc.b	$e8,$0d,$00,$16,$ec	;B04(1)
	dc.b	$e8,$01,$00,$1e,$0c	;B04(2)
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01

b7pat06:	;どっひゃー　と驚くボス。
	dc.b	07
	dc.b	$e8,$0d,$00,$16,$ec	;B04(1)
	dc.b	$e8,$01,$00,$1e,$0c	;B04(2)
	dc.b	$04,$09,$08,$34,$00	;B08
	dc.b	$04,$05,$08,$3a,-$18	;B09
	dc.b	$f0,$0f,$08,$20,$f0	;B05
	dc.b	$f1,$04,$08,$54,$10	;B14	
	dc.b	$f1,$04,$00,$54,-$20	;B14	

b7pat07:	;走り①
	dc.b	05
	dc.b	$f0+0,$0f,$08,$20,$f0	;B05
	dc.b	$f1+0,$04,$08,$30,$10	;B06
	dc.b	$04+0,$09,$08,$34,$00	;B08
	dc.b	$04+0,$05,$08,$3a,-$18	;B09
	dc.b	$e8+0,$0e,$00,$00,$f0	;B01

b7pat08:	;走り②
	dc.b	06
	dc.b	$f0-2,$0f,$08,$20,$f0	;B05
	dc.b	$f1-2,$04,$08,$30,$10	;B06
	dc.b	$0b-2,$05,$08,$44,$00	;B11
	dc.b	$05-2,$01,$08,$48,$f8	;B12(1)
	dc.b	$0d-2,$05,$08,$4a,$e8	;B12(2)
	dc.b	$e8-2,$0e,$00,$00,$f0	;B01

b7pat09:	;立ち怒りボス②
	dc.b	08
	dc.b	$e8,$0d,$00,$16,$ec	;B04(1)
	dc.b	$e8,$01,$00,$1e,$0c	;B04(2)
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01
	dc.b	$e0,$0d,$3e,$f0,$f0	;白ベタ
	dc.b	$f0,$0d,$3e,$f0,$f0	;
	dc.b	$00,$0d,$3e,$f0,$f0	;
	dc.b	$10,$0d,$3e,$f0,$f0	;

b7pat10	equ	$	; B15              Ｈサイズ 056 Ｖサイズ 016
	dc.b	$03			;風防
	dc.b	-$14,$0d,$00,$56,-$1c
	dc.b	-$0c,$08,$00,$5e,$04
	dc.b	-$14,$0d,$00,$61,-$04	;背もたれ

;------------------------------------------------------------------------------
;
;	ＺＯＮＥ６（ＳＣＲＡＰ ＢＲＡＩＮ）用　ブロック。
;
b6blk:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:				
		dc.w	b6blk_init-?jt	;0	マスター
		dc.w	b6blk_wait-?jt	;1
		dc.w	b6blk_break-?jt	;2
		dc.w	b6blk_exit-?jt	;3

		dc.w	b6mini_wait-?jt	;4	個別。
		dc.w	b6mini_fall-?jt	;5	ばらける。
;---------------------------------------
	b6blk_init:
		move.w	#$2080,xposi(a0)	
		move.w	#$05d0,yposi(a0)	
		move.b	#$100/2,sprhsize(a0)	
		move.b	#$020/2,sprvsize(a0)	
		move.b	#af_scra,actflg(a0)	;スクロールに乗る。
		bset.b	#af_screen,actflg(a0)
		moveq	#00,d4			;ブロックの番号
		move.w	#$2010,d5		;左端。
		moveq	#08-1,d6		;ブロックは８個。
		lea	$30(a0),a2
	?loop:
		jsr	actwkchk
		bne.s	?no_work_left
		move.w	a1,(a2)+		;子のアドレス。
		move.b	#b6blk_act,(a1)		;actno
		move.l	#b6blk_pat,patbase(a1)	;スプライト表示用。
		move.w	#$4518,sproffset(a1)	;	〃
		move.b	#af_scra,actflg(a1)	;スクロールに乗る。
		move.b	#$20/2,sprhsize(a1)	;横の大きさ。
		move.b	#$20/2,sprvsize(a1)	;縦の大きさ。
		move.b	#03,sprpri(a1)		;スプライトプライオリティ。

		move.w	d5,xposi(a1)		;横位置。
		move.w	#$5c0+$10,yposi(a1)	;縦位置。

		addi.w	#$20,d5			;次の奴のＸポジション。
		move.b	#word*4,r_no0(a1)	;アクションを変える。
		dbra	d6,?loop
	?no_work_left:
		addq.b	#word,r_no0(a0)		;アクションを進める。
		rts
;-------------------------------
	b6blk_wait:
		cmpi.w	#"GO",userflag(a0)	
		bne.s	?reguler			
		clr.b	patno(a0)		;ブロックのインデックス。
		addq.b	#word,r_no0(a0)		
	?reguler:
;		bra.s	b6blk_common
;-------------------------------
	b6blk_common:
		moveq	#00,d0		;
		move.b	patno(a0),d0	; 0, 1, 2, 3, 4, 5, 6, 7
		neg.b	d0		;
		ext.w	d0		;
		addq.w	#08,d0		; 8, 7, 6, 5, 4, 3, 2, 1
		asl.w	#05-1,d0	;x16/2
		move.w	#$2100,d4	;
		sub.w	d0,d4		;xposi
		move.b	d0,sprhsize(a0)	;H size
		move.w	d4,xposi(a0)	;center X position.
		moveq	#22/2,d1	;
		add.w	d0,d1		;
		moveq	#$20/2,d2	;
		moveq	#$11,d3		;
;		add.b	sprvsize(a0),d3	;
;		move.w	xposi(a0),d4	;
		jmp	atariridesub	;コリジョンを取る。
;-------------------------------
	b6blk_break:
		subi.b	#$0e,pattim(a0)	;
		bcc.s	?exit		;
		moveq	#-1,d0		;
		move.b	patno(a0),d0	;0,1,2,3,4,5,6,7
		ext.w	d0		;$ffffxxxx
		add.w	d0,d0		;
		move.w	$30(a0,d0.w),d0	;
		move.l	d0,a1		;
		move.w	#"GO",userflag(a1)
		addq.b	#01,patno(a0)	;
		cmpi.b	#08,patno(a0)	;
		beq.s	?nextmode
	?exit:
		bra.s	b6blk_common	;
	?nextmode:
;-------------------------------
	b6blk_exit:
		bclr.b	#cd_rideon,cddat(a0)
		bclr.b	#cd_rideon,cddat+actwk00
		bra.w	erase_status

;-------------------------------
	b6mini_wait:	;4	個別のブロック。
		cmpi.w	#"GO",userflag(a0)	;ボスに操作されたか？
		beq.s	break_work		;
	;?make_break:
		jmp	actionsub

;-------------------------------
	b6mini_fall:	;5	ばらける。
		tst.b	actflg(a0)	;画面外に出るまで、落下を続ける。
		bpl.w	erase_status
		jsr	speedset	;
		jmp	actionsub	;
;-------------------------------
	break_work:
		lea	b6blkspdtbl(pc),a4	;
		lea	b6blk_offset(pc),a5	;
		moveq	#01,d4			;patno.
		moveq	#04-1,d1		;loop_counter
		moveq	#$0038,d2		;additional Y speed.
	;?make_original_status:
		addq.b	#word,r_no0(a0)		;アクションを進める。
		move.b	#$10/2,sprhsize(a0)
		move.b	#$10/2,sprvsize(a0)
		lea	(a0),a1
		bra.b	?pass0
	?loop:
		jsr	actwkchk2
		bne.b	?no_work_left		;z=0:ok	z=1:no
	?pass0:
		lea	(a0),a2	;source
		lea	(a1),a3	;distination
		moveq	#04-1,d3	;copy original status.
	?lp:				;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		dbra	d3,?lp		;copy original status.

		move.w	(a4)+,yspeed(a1)	;
		move.w	(a5)+,d3		;offset position
		add.w	d3,xposi(a1)		;  against origin.
		move.w	(a5)+,d3		;
		add.w	d3,yposi(a1)		;
		move.b	d4,patno(a1)		;
		addq.w	#01,d4			;パターンナンバーを進める
		dbra	d1,?loop
	?no_work_left:
		move.w	#$cb,d0			*b9,d0
		jsr	soundset
		jmp	actionsub
;---------------------------------------
;	バラけるスピード。		

b6blkspdtbl:	; v0   v1   v2    v3
	dc.w	$080,$000,$120,$0c0
;---------------------------------------
;	オリジナルからのオフセット。
b6blk_offset:	;  h    v    h    v    h    v    h    v
	dc.w	00-8,00-8,08+8,08-8,08-8,08+8,08+8,08+8

;------------------------------------------------------------------------------
;
;	マップ　テーブル
;

b6blk_pat:
	dc.w	b6blk00-b6blk_pat	;完全
	dc.w	b6blk01-b6blk_pat	;左上
	dc.w	b6blk02-b6blk_pat	;右上
	dc.w	b6blk03-b6blk_pat	;左下
	dc.w	b6blk04-b6blk_pat	;右下
b6blk00:	;Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01
	dc.b	$f0,$0f,$00,$00,$f0
b6blk01:	;H 16	V 16	右上
	dc.b	$02
	dc.b	$f8,$01,$00,$00,$f8
	dc.b	$f8,$01,$00,$04,$00
b6blk02:	;H 16	V 16
	dc.b	$02
	dc.b	$f8,$01,$00,$08,$f8
	dc.b	$f8,$01,$00,$0c,$00
b6blk03:	;H 16	V 16
	dc.b	$02
	dc.b	$f8,$01,$00,$02,$f8
	dc.b	$f8,$01,$00,$06,$00
b6blk04:	;H 16	V 16
	dc.b	$02
	dc.b	$f8,$01,$00,$0a,$f8
	dc.b	$f8,$01,$00,$0e,$00
