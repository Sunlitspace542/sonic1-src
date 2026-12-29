	include CONFIG.LIB
	list off
	include	equ.lib
	include macro.lib
	list on

	.PUBLIC	boss4,b4sball,b4sb_mini,boss4fire
	.XREF	boss1,boss1pat,bossbomb,sballpat,brobopat
	.XREF	speedset_m,speedset2,speedset,scoreup
	.XREF	boss1chg,boss2pat
	.XREF	firepat,emycol_d,ballset

	.extern	frameout,patchg,sinset,random,bgmset
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk
	.extern	burankoposiset,burankoposiset2,burankopat,ballpat

;ワークアサイン
;１．ボス専用
;userflag+1	equ	$29	;1:良く使うワークだね。
b4siso0		equ	$2a	;2:シーソーのワークアドレスの下位①
b4siso1		equ	$2c	;2:		〃		 ②
b4siso2		equ	$2e	;2:		〃		 ③

;２．ボスとパーツ共用。
xposi_m		equ	$30	;4:移動の基本になる横位置。
yposi_m		equ	$38	;4:移動の基本になる縦位置。
boss_time	equ	$3c	;1:汎用のタイマー
boss_flag	equ	$3e	;1:汎用のフラグ
boss_angle	equ	$3f	;1:三角関数用ワーク。

;３．おやじ・バックファイア・ノズル用
actwkadr	equ	$34	;4:本体のワークのアドレス。

;４．ソニック用。
jumpflag	equ	$3c	;1: jumpflag

;５．シーソーの爆弾用。
sxp_m		equ	$30	;4:xposi_m  相当
syp_m		equ	$34	;4:yposi_m  相当
sysp_m		equ	$38	;4:yspeed_m 相当
sisoo_flag	equ	$3a	;1:左下０，水平１，右下２
				;　パターンナンバーとイコールになる。
s_actwkadr	equ	$3c	;4:




;ナンバーアサイン。
screen_l	equ	$2000		;左側スクロールの限界。
xstop_l		equ	screen_l+08	;移動時の左端と
xstop_r		equ	xstop_l+8*(40-1-1)	;右端のポジション。
y_upper		equ	$02c0-19*8	;基準になる縦位置。
end_scr_limit	equ	$2160	;1fc8

horizon_V	equ	$0200	;通常の横スピード。今回は絶対１以下！！！
rise_V		equ	$02c0	;上昇するスピード。
fall_V		equ	$0280	;降下するスピード。
fire_wait	equ	40	;攻撃中の停止時間。
swidth	equ	$28		;
xs0	equ	screen_l+$10	;
xs1	equ	xs0+swidth*2	;
xs2	equ	xs1+12		;
xs3	equ	xs2+swidth*2	;
xs4	equ	xs3+12		;
xs5	equ	xs4+swidth*2	;


;------------------------------------------------------------------------------
;	?ｮ?｢?｢?｢?｢?ｲ
;	?､ＥＸＩＴ?､
;	?ｶ?｢?｢?｢?｢?ｺ
	erase_status:
		jmp	frameout
;------------------------------------------------------------------------------
;
;	ＺＯＮＥ４（ＳＴＡＲ ＬＩＧＨＴ ＺＯＮＥ）のボス。
;
;
boss4
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:							;r_no0 
		dc.w	boss4init-?jt	;boss4init   初期化	    00
		dc.w	boss4move-?jt	;boss4move   飛行船	    02
		dc.w	boss4oyaji-?jt	;boss4oyaji  エッグマン	    04
		dc.w	boss4fire-?jt	;boss4fire   バックファイア 06
		dc.w	boss4nozzle-?jt	;boss4nozzle ノズル	    08
;---------------------------------------
	boss4_tbl:	;r_no0 mstno sprpri
		dc.b	word*1,0,4	;飛行船
		dc.b	word*2,1,4	;エッグマン
		dc.b	word*3,7,4	;バックファイア
		dc.b	word*4,0,3	;ノズル	mstno はダミー。
;---------------------------------------
;
;	ボス４初期化。
;
boss4init:
		move.w	#xstop_r+$50,xposi(a0)
		move.w	#y_upper,yposi(a0)
		
		move.w	xposi(a0),xposi_m(a0)	;基本ポジションを
		move.w	yposi(a0),yposi_m(a0)	;セット。
		move.b	#$0f,colino(a0)		;コリジョンの大きさ。
		move.b	#8,colicnt(a0)		;ＨＰ

		lea	boss4_tbl(pc),a2	;初期化データテーブル。
		movea.l	a0,a1		;
		moveq	#4-1,d1		;４つのパーツに分かれる。
		bra.s	?pass0		;
	?lp:
		jsr	actwkchk2		;以下?pass0まで、本体以外用。
		bne.s	?no_work_left		;ここで飛んだら少し困る。
		move.b	#boss4_act,actno(a1)	
		move.w	xposi(a0),xposi(a1)	;本体ポジションをコピー。
		move.w	yposi(a0),yposi(a1)	;
	?pass0:
		bclr.b	#cd_right,cddat(a0)	;左を向く。
		clr.b	r_no1(a1)		;ステータスをセット。
		move.b	(a2)+,r_no0(a1)		
		move.b	(a2)+,mstno(a1)		
		move.b	(a2)+,sprpri(a1)	
		move.l	#boss1pat,patbase(a1)	
		move.w	#$0400,sproffset(a1)	
		move.b	#af_scra,actflg(a1)	
		move.b	#$40/2,sprhsize(a1)	
		move.l	a0,actwkadr(a1)		;本体のワークのアドレス。
		dbra	d1,?lp
	?no_work_left:				;イニシアルの終了。
;シーソーを捜せ！！	３台あるはずだ！
		lea	actwk01,a1	;ワークの先頭。
		lea	b4siso0(a0),a2	;ばっふぁ。
		moveq	#sisoo_act,d0
		moveq	#63-1,d1
	?lp1:
		cmp.b	(a1),d0		;こいつはシーソーか？
		bne.s	?next
		tst.b	userflag(a1)	;しかもボス用か？
		beq.s	?next
		move.w	a1,(a2)+	;下位アドレスだけ保存。
	?next:
		adda.w	#$40,a1		;アドレスを進める。
		dbra	d1,?lp1

;---------------------------------------
;
;	ボス４のアクション。
;

boss4move:
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d0
		jsr	?jt(pc,d0.w)

		lea	boss1chg,a1	;パターンチェンジ。
		jsr	patchg		;

		moveq	#03,d0		;cddat のうちの左右のビットと
		and.b	cddat(a0),d0	;（ジャンプ／歩き）のビットを保持。
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub	;
	?jt:				;		     r_no1
		dc.w	b4_cutin-?jt	;右端から出てくる。	00
		dc.w	b4_swing-?jt	;左右に振る。		01
		dc.w	b4_attack-?jt	;攻撃する。		02
		dc.w	b4_bomb-?jt	;爆発する。		03
		dc.w	b4_fall-?jt	;落ちる。		04
		dc.w	b4_runaway-?jt	;逃げる。		05

;-------------------------------
;
;	ボス４登場。
;	r_no1 == word*0

	b4_cutin:
		move.w	#-$100,xspeed(a0)		;横スピードを設定。
		cmpi.w	#xstop_r-$18,xposi_m(a0)	;所定の位置まで
		bcc.s	?pass0				;移動したか？
		addq.b	#word,r_no1(a0)			;アクションを進める。
	?pass0:
;		bra.s	b4move_common

;-------------------------------
;
;	ボス４の共通部分。
;

	b4move_common:
		bsr	speedset_m		;マスタポジションで移動。
		move.b	boss_angle(a0),d0	;上下に小さくフワフワする。
		addq.b	#2,boss_angle(a0)	;
		jsr	sinset			;
		asr.w	#6,d0			;
		add.w	yposi_m(a0),d0		;
		move.w	d0,yposi(a0)		;
		move.w	xposi_m(a0),xposi(a0)	;
		bra.s	b4move_common3
	b4move_common2:
		bsr	speedset_m		;マスタポジションで移動。
		move.w	yposi_m(a0),yposi(a0)	;表示用の処置。
		move.w	xposi_m(a0),xposi(a0)	;　　 〃
	b4move_common3:

		cmpi.b	#word*3,r_no1(a0)	;爆発中か？
		bcc.s	?jump2
		tst.b	cddat(a0)		;ダメージを受けきったか？
		bmi.s	?die
		tst.b	colino(a0)		;ダメージを受けたか？
		bne.s	?jump2
		tst.b	boss_flag(a0)		;ダメージング中か？
		bne.s	?jump
		move.b	#32,boss_flag(a0)	;点滅時間の設定。
		move.w	#$ac,d0			;爆発音。
		jsr	soundset
	?jump:					;ダメージ中の点滅。
		lea	colorwk+$11*2,a1	
		moveq	#0,d0			;黒。
		tst.w	(a1)
		bne.s	?jump1
		move.w	#$eee,d0		;白。
	?jump1:
		move.w	d0,(a1)			;カラー設定。
		subq.b	#1,boss_flag(a0)
		bne.b	?jump2
		move.b	#$0f,colino(a0)		;コリジョン再開。
	?jump2:
		rts
	?die:		;やられちゃった。
		moveq	#1000/10,d0
		bsr.w	scoreup
		move.b	#word*3,r_no1(a0)	;爆発のモードへ。
		move.b	#60*2,boss_time(a0)	;爆発時間の設定
		clr.w	xspeed(a0)
		rts

;-------------------------------
;
;	ボス４左右に移動。
;	r_no1 == word*1

	b4_swing:
		move.w	xposi_m(a0),d0		;横位置を得る。
		move.w	#horizon_V,xspeed(a0)	;左から右へ。
		btst.b	#cd_right,cddat(a0)	;どちらを向いているか？
		bne.s	?right
	;?left:
		neg.w	xspeed(a0)	;右から左へ。
		cmpi.w	#xstop_l,d0	;左端に来たかな？
		bgt.s	?common		;まだ。
		bra.s	?dir_change	;方向転換。
	?right:
		cmpi.w	#xstop_r,d0	;右端へ着いたか？
		blt.s	?common		;まだ。
	?dir_change:
		bchg.b	#cd_right,cddat(a0)	;方向を転換。
	?common:
		;位置をみて、ここで攻撃するかを判断。
		move.w	xposi(a0),d0	;ボス横位置。
		moveq	#-1,d1		;符号拡張用。
		moveq	#03-1,d2	;シーソー３台。
		lea	b4siso0(a0),a2	;格納元。
		moveq	#swidth,d4	;中心からのオフセット。
		tst.w	xspeed(a0)
		bpl.s	?going_right
	;?going_left:
		neg.w	d4
	?going_right:
	?lp:
		move.w	(a2)+,d1	;
		movea.l	d1,a3		;シーソーのアドレスを取り出す。

		btst.b	#cd_rideon,cddat(a3)	;ソニックが乗っていたら
		bne.s	?next			;落とさない。

		move.w	xposi(a3),d3	;シーソーの中心位置。
		add.w	d4,d3		;シーソーの端。
		sub.w	d0,d3		;
		beq.s	?go_fight	;
	?next:
		dbra	d2,?lp
	?exit:
		move.b	d2,userflag(a0)	;ここにきたら攻撃は無しよ。
		bra.w	b4move_common
	?go_fight:
		move.b	d2,userflag(a0)	;どのシーソーの上か記録。
		addq.b	#word,r_no1(a0)	;モードを攻撃へ。
		move.b	#fire_wait,boss_time(a0)	;攻撃中は止まる。
		bra.w	b4move_common

;-------------------------------
;
;	ボス４攻撃。
;	r_no1 == word*2

	b4_attack:
		cmpi.b	#fire_wait,boss_time(a0)
		bne.s	?reguler
	;?siso_address:
		moveq	#-1,d0		;符号拡張用。
		move.b	userflag(a0),d0
		ext.w	d0
		bmi.s	?no_attack	;ここでジャンプは非常に困る。
		subq.w	#02,d0	
		neg.w	d0	
		add.w	d0,d0	
		lea	b4siso0(a0),a1
		move.w	(a1,d0.w),d0
		movea.l	d0,a2		;シーソーのアドレス。
	;?Does_this_siso_have_a_ball???:
		lea	actwk01,a1
		moveq	#63-1,d1
	?lp:
		cmp.l	s_actwkadr(a1),d0	;
		beq.s	?no_attack		;
		adda.w	#$40,a1			;
		dbra	d1,?lp
	;?There_are_no_balls_Then_go_ATTACK!!	鉄球を作る。

		move.l	a0,-(sp)		;ボスアドレスをプッシュ。
		lea	(a2),a0			;シーソーアドレスをセット。
		jsr	actwkchk2
		movea.l	(sp)+,a0	;movea は ccr が変化しない。
		bne.s	?no_attack	;ワークがなけりゃしかたない。
		move.b	#b4sball_act,(a1)	;actno
		move.w	xposi(a0),xposi(a1)	;
		move.w	yposi(a0),yposi(a1)	;
		addi.w	#$20,yposi(a1)		;ボスのyposiを記録。
		move.b	cddat(a2),cddat(a1)	;
		move.l	a2,s_actwkadr(a1)	;シーソーのアドレスを記録。
	?reguler:
		subq.b	#01,boss_time(a0)
		beq.s	?no_attack
	?exit:
		bra.w	b4move_common3
	?no_attack:
		subq.b	#word,r_no1(a0)
		bra.w	b4move_common

;-------------------------------
;
;	ボス４爆発
;	r_no1 == word*3

	b4_bomb:
		subq.b	#1,boss_time(a0)	;?die で設定してある。
		bmi.s	?jump
		bra.w	bossbomb		;in  boss1.asm
	?jump:
		addq.b	#word,r_no1(a0)		;モードを進める。
		clr.w	yspeed(a0)		;落下のため。
		bset.b	#cd_right,cddat(a0)	;右を向く。
		bclr.b	#cd_die,cddat(a0)
		clr.w	xspeed(a0)		;横移動停止。
		move.b	#-24,boss_time(a0)	;落ちるタイマー。
		tst.b	bossflag
		bne.s	?exit
		move.b	#1,bossflag		;なにかを伝える。
	?exit:
		bra.w	b4move_common3
		
;-------------------------------
;
;	ボス４落下
;	r_no1 == word*4

	b4_fall:
		addq.b	#01,boss_time(a0)
		beq.s	?turn		
		bpl.s	?rise_up	
	?falling:
		addi.w	#$18,yspeed(a0)		;加速しながら落ちる。
		bra.s	?exit
	?turn:
		clr.w	yspeed(a0)	
		bra.s	?exit
	?rise_up:
		cmpi.b	#32,boss_time(a0)	;上昇終わりか？
		bcs.s	?go_up			;上昇中
		beq.s	?fire			;アフタバーナー点火
		cmpi.b	#42,boss_time(a0)
		bcs.s	?exit
		addq.b	#word,r_no1(a0)		;モードを進める。
		bra.s	?exit
	?go_up:
		subi.w	#$08,yspeed(a0)		;加速しながら上がる。
		bra.s	?exit
	?fire:
		clr.w	yspeed(a0)		;上昇終了。
;		jsr	actwkchk		;アフターバーナー
;		bne.s	?exit			;ワークの空きが無かった。
;		move.b	#yarare2_act,(a1)	;actno
;		move.w	xposi(a0),xposi(a1)
;		move.w	yposi(a0),yposi(a1)
;		addq.w	#07,yposi(a1)
;		subi.w	#34,xposi(a1)
		move.w	#$84,d0
		jsr	bgmset
	?exit:
		bra.w	b4move_common2
;-------------------------------
;
;	ボス４逃避行
;	r_no1 == word*5

	b4_runaway:
		move.w	#$400,xspeed(a0)	;逃げのスピード。
		move.w	#-$040,yspeed(a0)	;　　　〃
		cmpi.w	#end_scr_limit,scralim_right	;リミッター設定。
		bcc.s	?jump
		addq.w	#2,scralim_right	;リミッターを先に進める。
		bra.s	?jump2
	?jump:
		tst.b	actflg(a0)		;画面内に居るか？
		bpl.w	erase_status		;出たから消しちゃえ！
	?jump2:
		bsr.w	speedset_m		;移動
		bra.w	b4move_common
;------------------------------------------------------------------------------
;
;	飛行船に乗っているＭｒ．エッグマンのアクション。
;

boss4oyaji:
		moveq	#00,d0
		moveq	#01,d1		;マスタナンバー。
		movea.l	actwkadr(a0),a1	;本体のワークを探し出す。
		move.b	r_no1(a1),d0	;本体の状態。

		cmpi.b	#word*3,d0	;爆発中か？
		bmi.s	?pass1
		moveq	#10,d1		;黒こげエッグマン。
		bra.s	?jump
	?pass1:
		tst.b	colino(a1)	;ダメージングの最中か？？
		bne.s	?pass2
		moveq	#05,d1		;びっくりエッグマン。
		bra.s	?jump
	?pass2:
		cmpi.b	#word*2,actwk+r_no0	;ソニックはダメージ中か？
		bcs.s	?jump
		moveq	#04,d1			;笑うエッグマン。
	?jump:
		move.b	d1,mstno(a0)	;マスタナンバーをセット。

		cmpi.b	#word*5,d0	;逃げている最中か？
		bne.b	?jump0
		move.b	#06,mstno(a0)	;マスタナンバーをセット。
		tst.b	actflg(a0)	;画面外まで逃げ切ったのか？
		bpl.w	erase_status
	?jump0:
		bra.s	boss4sub

;------------------------------------------------------------------------------
;
;	飛行船のバックファイア。
;

boss4fire:
		move.b	#08,mstno(a0)
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*5,r_no1(a1)	;逃げて居る最中か？
		bne.b	?jump0
		tst.b	actflg(a0)	;逃げの処理。
		bpl.w	erase_status	;　　〃
		move.b	#11,mstno(a0)
		bra.s	?jump
	?jump0:
;		tst.w	xspeed(a1)	;横に移動しないときは、
;		beq.b	?jump		;出さない。
		cmpi.b	#word*4,r_no1(a1)	;爆発中？？
		bgt.s	?jump
		cmpi.b	#word*2,r_no1(a1)	;攻撃中？？
		blt.s	?jump
		move.b	#7,mstno(a0)
	?jump:
;		bra.s	boss4sub
;-------------------------------
;
;	飛行船とＭｒ．エッグマン・ノズルを同調させる。
;

boss4sub:
		lea	boss1chg,a1	;Ｍｒ．エッグマンとバックファイアは
		jsr	patchg		;パターンチェンジをする。
boss4sub2:
		movea.l	actwkadr(a0),a1		;本体のポジションをもらう。
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;
		move.b	cddat(a1),cddat(a0)	;
		moveq	#03,d0		;本体のステータスをもらう。
		and.b	cddat(a0),d0	;
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub
;-------------------------------
;
;	飛行船のノズル。
;

boss4nozzle:
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*5,r_no1(a1)	;逃げて居る最中か？
		bne.b	?jump0
		tst.b	actflg(a0)	;逃げの処理。
		bpl.w	erase_status
	?jump0:
		move.l	#boss2pat,patbase(a0)	;スプライト表示用。
		move.w	#$246c,sproffset(a0)	;
		move.b	#03,patno(a0)		;
		bra.s	boss4sub2


;------------------------------------------------------------------------------
;
;	ボスがシーソーに落とす鉄球のアクション。


b4sball:
		moveq	#00,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d0	
		jsr	?jt(pc,d0.w)	

		move.w	sxp_m(a0),d0	;
		andi.w	#$ff80,d0	;横位置からフレームアウトを判断。
		move.w	scra_h_posit,d1	;
		subi.w	#$0080,d1	;
		andi.w	#$ff80,d1	;
		sub.w	d1,d0		;
		bmi.w	erase_status	;
		cmpi.w	#$280,d0	;
		bhi.w	erase_status	;
		jmp	actionsub	;
	?jt:
		dc.w	b4sb_init-?jt	;0
		dc.w	b4sb_fall-?jt	;1
		dc.w	b4sb_wait-?jt	;2
		dc.w	b4sb_jump-?jt	;3
		dc.w	b4sb_bomb-?jt	;4
		dc.w	b4sb_mini-?jt	;5

;---------------------------------------
;
;	イニシアル。	r_no0 == word * 0
;

	b4sb_init:
		move.l	#sballpat,patbase(a0)	;マップアドレス。
		move.w	#$0518,sproffset(a0)	;オフセットデータ。
		move.b	#01,patno(a0)		;パターンナンバーをセット
		ori.b	#af_scra,actflg(a0)	;スクロールに乗る。
		move.b	#4,sprpri(a0)		;内部的なプライオリティ。
		move.b	#$8b,colino(a0)		;コリジョンのデータ。	
		move.b	#$18/2,sprhsize(a0)	;横の大きさ。
		movea.l	s_actwkadr(a0),a1	;本体になるシーソーのアドレス。
		move.w	xposi(a1),sxp_m(a0)	;
		move.w	yposi(a1),syp_m(a0)	;
		bset.b	#cd_right,cddat(a0)	;右を向く。
		move.w	xposi(a0),d0		;自分の位置。
		cmp.w	xposi(a1),d0		;シーソーのどちら側にあるのか？
		bgt.s	?pass0
		bclr.b	#cd_right,cddat(a0)	;左を向く。
		move.b	#2,sisoo_flag(a0)	;
	?pass0:
		addq.b	#word,r_no0(a0)		;アクションを進める。
;-------------------------------
;
;	堕ちていく・・・	r_no0 == word * 1
;
	b4sb_fall:
		jsr	speedset	;落下。
		move.l	s_actwkadr(a0),a1	;シーソーのアドレス。
		lea	sballtbl,a2	;
		moveq	#0,d0		;
		move.b	patno(a1),d0	;0,1,2
		move.w	xposi(a0),d1	;
		sub.w	sxp_m(a0),d1	;
		bcc.s	?jump0		
		addq.w	#2,d0		;d0 == 2 or 3
	?jump0:
		add.w	d0,d0		
		move.w	syp_m(a0),d1	
		add.w	(a2,d0.w),d1	;基本縦位置にオフセットを加える。
		cmp.w	yposi(a0),d1	
		bgt.s	?jump2		;まだシーソーにとどかない。

;シーソーについた。
		move.l	s_actwkadr(a0),a1
		moveq	#2,d1			;
		btst.b	#cd_right,cddat(a0)	;どちらを向いているのか。
		beq.s	?jump			;左
		moveq	#0,d1			;右
	?jump:					;
		move.w	#30*08,userflag(a0)	;時限爆弾。
		move.b	#10,pattimm(a0)
		move.b	pattimm(a0),pattim(a0)
		bra.w	fall_down_common
	?jump2:
		rts

;-------------------------------
;
;	シーソーに乗っている。r_no0 == word * 2
;

	b4sb_wait:
		move.l	s_actwkadr(a0),a1		;本体のワークアドレス。
		moveq	#0,d0			;
		move.b	sisoo_flag(a0),d0	;本体とシーソーフラグを比較
		sub.b	sisoo_flag(a1),d0	;①水平→傾き
		beq.b	?jump4			;②傾き→反転
		bcc.b	?jump			;③変化せず	?jump4
		neg.b	d0			;を求める。
	?jump:
		move.w	#-$818,d1		;①水平→傾きの場合のyspeed
		move.w	#-$114,d2		;　　　　〃　　      xspeed
		cmpi.b	#1,d0			
		beq.b	?jump3			

		move.w	#-$0960,d1		;a10	以下②傾き→反転の場合
		move.w	#-$00f4,d2		;0de
		cmpi.w	#$09c0,sysp_m(a1)	;ソニックのyspeed。
		blt.b	?jump3			;
		move.w	#-$a20,d1		;-$e00
		move.w	#-$080,d2		;-$096
	?jump3:
		move.w	d1,yspeed(a0)		;①②の共通部分。
		move.w	d2,xspeed(a0)		
		move.w	xposi(a0),d0		;
		sub.w	sxp_m(a0),d0		;
		bcc.b	?jump2			;横の位置を中心と比べて、
		neg.w	xspeed(a0)		;必要ならば横向きのスピードを
	?jump2:					;符号反転する。
		move.b	#01,patno(a0)		;gray

		move.w	#"SP",userflag(a0)

		addq.b	#word,r_no0(a0)		;アクションを進める。
		bra	b4sb_jump		;ジャンプに移行。


	?jump4:	;本体と sisoo_flag が同じ場合。
		lea	sballtbl,a2		
		moveq	#0,d0			;　　 傾き： 左　平　右
		move.b	patno(a1),d0		;本体のpatno　0 , 1 & 2
		move.w	#$28,d2			;中心からの距離の大きさ。
		move.w	xposi(a0),d1		;
		sub.w	sxp_m(a0),d1		;中心からどちら側にいるのか。
		bcc.b	?jump0			;
		neg.w	d2			;左側の場合。
		addq.w	#2,d0			;d0 == 2 or 3
	?jump0:
		add.w	d0,d0			;d0=0/1/2/3
		move.w	syp_m(a0),d1		;中心位置。
		add.w	(a2,d0.w),d1		;縦位置オフセット。
		move.w	d1,yposi(a0)		;新縦位置。
		add.w	sxp_m(a0),d2		;
		move.w	d2,xposi(a0)		;
		clr.w	yposi+2(a0)		;ずれるのは困るので
		clr.w	xposi+2(a0)		;小数点以下を切り捨てる。
;	時限爆弾の処理。
		subq.w	#01,userflag(a0)
		bne.s	blink_sball
	?bomb:
		move.w	#"SP",userflag(a0)
		move.b	#word*4,r_no0(a0)
		rts

	blink_sball:
		cmpi.w	#120,userflag(a0)
		bne.s	?pass2
		move.b	#05,pattimm(a0)
	?pass2:
		cmpi.w	#60,userflag(a0)
		bne.s	?pass1
		move.b	#02,pattimm(a0)
	?pass1:
		subq.b	#01,pattim(a0)
		bgt.s	?pass0
		bchg.b	#00,patno(a0)
		move.b	pattimm(a0),pattim(a0)
	?pass0:
		rts
;-------------------------------
;
;	飛び上がっている。	r_no0 == word * 3
;
	b4sb_jump:
;	ボスとのコリジョン。
		lea	actwk01,a1	;ボスを探す。
		moveq	#boss4_act,d0
		moveq	#$40,d1
		moveq	#63-1,d2
	?lp:
		cmp.b	(a1),d0	;
		beq.s	?find	;
		adda.w	d1,a1	;
		dbra	d2,?lp	;
		bra.s	?reguler	;ここでジャンプはぜってーまじー。
	?find:
		move.w	xposi(a1),d0	;ボス
		move.w	yposi(a1),d1	;
		move.w	xposi(a0),d2	;爆弾
		move.w	yposi(a0),d3	;
		lea	special_colision0(pc),a2
		lea	special_colision1(pc),a3

		move.b	(a2)+,d4	;boss left edge
		ext.w	d4
		add.w	d4,d0
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d2
		cmp.w	d0,d2
		bcs.s	?reguler

		move.b	(a2)+,d4	;boss right edge
		ext.w	d4
		add.w	d4,d0
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d2
		cmp.w	d2,d0
		bcs.s	?reguler
		
		move.b	(a2)+,d4	;boss upper edge
		ext.w	d4
		add.w	d4,d1
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d3
		cmp.w	d1,d3
		bcs.s	?reguler
		
		move.b	(a2)+,d4	;boss lower edge
		ext.w	d4
		add.w	d4,d1
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d3
		cmp.w	d3,d1
		bcs.s	?reguler
		
		addq.b	#word,r_no0(a0)		;自分も爆発。
		clr.w	userflag(a0)
		clr.b	colino(a1)		;ボスとコリジョン発生。
		subq.b	#1,colicnt(a1)		;
		bne.s	?reguler		;
		bset.b	#cd_die,cddat(a1)	;
		clr.w	xspeed(a0)		;移動もしない。
		clr.w	yspeed(a0)		;
	?reguler:
		tst.w	yspeed(a0)	
		bpl.b	?down		
	?up:	;上昇
		jsr	speedset	
		move.w	syp_m(a0),d0	
		subi.w	#$2f,d0		
		cmp.w	yposi(a0),d0	;もとの位置から$30以上あがったか？
		bgt.b	?end		
		jsr	speedset	;まだ上がってないからもう一回移動。
	?end:
		bra	blink_sball
;		rts
	?down:	;降下
		jsr	speedset	;移動。
		move.l	s_actwkadr(a0),a1	;シーソーのアドレス。
		lea	sballtbl,a2	;
		moveq	#0,d0		
		move.b	patno(a1),d0	;0,1,2
		move.w	xposi(a0),d1	;
		sub.w	sxp_m(a0),d1	;
		bcc.b	?jump0		
		addq.w	#2,d0		;d0 == 2 or 3
	?jump0:
		add.w	d0,d0		
		move.w	syp_m(a0),d1	
		add.w	(a2,d0.w),d1	;基本縦位置にオフセットを加える。
		cmp.w	yposi(a0),d1	
		bgt.b	?end
		move.l	s_actwkadr(a0),a1		;シーソーについた。
		moveq	#2,d1			;
		tst.w	xspeed(a0)		;どちらを向いているのか。
		bmi.b	?jump			;左
		moveq	#0,d1			;右
	?jump:					;
		move.w	#$0000,userflag(a0)	;分裂しない。

	fall_down_common:
		move.b	d1,sisoo_flag(a1)	;sisoo_fjagを統一する。
		move.b	d1,sisoo_flag(a0)	;
		cmp.b	patno(a1),d1		;パターンナンバーと比較。
		beq.b	?jump1			;同じならば問題はない。

		bclr.b	#cd_rideon,cddat(a1)	;ソニックは乗っていたのか？？
		beq.b	?jump1			;いなかった。
		clr.b	r_no1(a1)		;本体のアクションを操作。①
		move.b	#word,r_no0(a1)		;			 ②

		lea	playerwk,a2		;ソニックを打ち上げる。
		move.w	yspeed(a0),yspeed(a2)	;自分のＹスピードを反転して
		neg.w	yspeed(a2)		;ソニックに入れてやる。
		cmpi.b	#01,patno(a1)		;今は水平か？
		bne.s	?pass0
		asr	yspeed(a2)
	?pass0:
		bset.b	#cd_jump,cddat(a2)	;ソニックはジャンプ中だ。
		bclr.b	#cd_rideon,cddat(a2)	;ソニックは何にも乗っていない。
		clr.b	jumpflag(a2)		;jumpflagをクリア。
		move.l	a0,-(sp)
		lea	(a2),a0
		jsr	ballset			;ここでボールにしてやる。
		movea.l	(sp)+,a0
		move.b	#word,r_no0(a2)		;アクションのモードを変更。
		move.w	#$cc,d0			;サウンド。
		jsr	soundset		;
	?jump1:
		clr.w	xspeed(a0)		;スピードを０クリア。
		clr.w	yspeed(a0)		;
		addq.b	#word,r_no0(a0)		;ウエイトに変更。
	?jump2:
		bra	blink_sball
	sballtbl:
		dc.w	-$08,-$1c,-$2f,-$1c,-$08
	special_colision0:
		dc.b	-$30/2.and.$ff,$30
		dc.b	-$30/2.and.$ff,$30
	special_colision1:
		dc.b	$10/2,-$10
		dc.b	$10/2,-$10
;-------------------------------
;
;	爆発。			r_no0 == word * 4
;

	b4sb_bomb:
		move.b	#yarare2_act,(a0)	;actno
		clr.b	r_no0(a0)
		cmpi.w	#"SP",userflag(a0)
		beq.s	?bullet
		rts
	?bullet:
		move.w	syp_m(a0),yposi(a0)
		moveq	#4-1,d1
		lea	speedtbl(pc),a2
	?loop:
		jsr	actwkchk
		bne.s	?worknai		;z=0:ok	z=1:no
	?jump3:
		move.b	#b4sball_act,(a1)	;
		move.b	#word*5,r_no0(a1)	;
		move.l	#minipat,patbase(a1)	;
		move.b	#03,sprpri(a1)		;
		move.w	#$0518,sproffset(a1)	;オフセットデータ。
		move.w	xposi(a0),xposi(a1)	;
		move.w	yposi(a0),yposi(a1)	;
		move.w	(a2)+,xspeed(a1)	;
		move.w	(a2)+,yspeed(a1)	;
		move.b	#24+$80,colino(a1)	;
		ori.b	#af_scra,actflg(a1)	;スクロールに乗る。
		bset.b	#af_screen,actflg(a1)	;画面内にいる。

		move.b	#$18/2,sprhsize(a1)
	?worknai:
		dbra	d1,?loop
		rts
	speedtbl:	;飛び散るスピード。
		dc.w	-$100,-$340,-$0a0,-$240
		dc.w	$0100,-$340,$0a0,-$240

;-------------------------------
;
;	爆発後の球。			r_no0 == word * 5
;
	b4sb_mini:
		jsr	speedset2	
		move.w	xposi(a0),sxp_m(a0)	;
		move.w	yposi(a0),syp_m(a0)	;
		addi.w	#$18,yspeed(a0)	
		moveq	#04,d0			;強引なパターンチェンジ。
		and.w	systemtimer+2,d0	;
		lsr.w	#02,d0			;
		move.b	d0,patno(a0)		;
		tst.b	actflg(a0)	
		bpl.w	erase_status	
		rts
;------------------------------------------------------------------------------
minipat:
	dc.w	mini0-minipat
	dc.w	mini1-minipat
mini0:	; B11              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01
	dc.b	$fc,$00,$00,$27,$fc
mini1:	; B12              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01
	dc.b	$fc,$00,$00,$28,$fc

