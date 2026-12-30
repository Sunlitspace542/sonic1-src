@echo off
cls

:: Set the revision to set where the data segment base address is (USA,JPN).
:: This should match the revision specified in CONFIG.LIB.
set "VER=JPN"

:: build tools
set az80="..\bin\az80.exe"
set lze="..\..\..\bin\kosinski_compress_asm.exe"
set x68k="..\bin\x68k.exe"
set l68k="..\bin\l68k.exe"
set srec_cat="..\bin\srec_cat.exe"
set mdcksum="..\bin\mdcksum.py"
set cf="..\bin\cf.exe"

:: Make and crunch z80 PCM driver blob
cd SRC\SOUND\PCM

echo "Now assemble... [ HEGDR.SRC ]"
..\..\%az80% HEGDR.SRC -l HEGDR.LST -o HEGDR.hex
echo "Now compress... [ HEGDR.TBL ]"
..\..\%srec_cat% HEGDR.hex -intel -o HEGDR.bin -binary
%lze% HEGDR.bin HEGDR.TBL
del /q HEGDR.hex
del /q HEGDR.bin

:: Directory is now SRC\SOUND
cd ..

:: Make 68k sound blobs
echo "Now assemble... [ HEGBNK.s28 ]"
..\%x68k% -q HEGTB.ASM
..\%x68k% -q HEGCNT.ASM
..\%x68k% -q HEGPSG.ASM
..\%x68k% -q HEGCMD.ASM
..\%x68k% -q HEGPCM.ASM
..\%x68k% -q HEGSNG81.S
..\%x68k% -q HEGSNG82.S
..\%x68k% -q HEGSNG83.S
..\%x68k% -q HEGSNG84.S
..\%x68k% -q HEGSNG85.S
..\%x68k% -q HEGSNG86.S
..\%x68k% -q HEGSNG87.S
..\%x68k% -q HEGSNG88.S
..\%x68k% -q HEGSNG89.S
..\%x68k% -q HEGSNG8A.S
..\%x68k% -q HEGSNG8B.S
..\%x68k% -q HEGSNG8C.S
..\%x68k% -q HEGSNG8D.S
..\%x68k% -q HEGSNG8E.S
..\%x68k% -q HEGSNG8F.S
..\%x68k% -q HEGSNG90.S
..\%x68k% -q HEGSNG91.S
..\%x68k% -q HEGSNG92.S
..\%x68k% -q HEGSNG93.S
..\%x68k% -q HEGSETB.ASM
..\%x68k% -q HEGSE1.S
..\%x68k% -q HEGSE2.S
..\%x68k% -q HEGSE3.S
..\%x68k% -q HEGBSE.S
echo "Now link....... [ HEGBNK.lnk ]"
..\%l68k% HEGBNK
python3 ..\..\bin\hex_to_srec.py --origin 0x071990 HEGBNK.hex HEGBNK.s28
del /q HEGBNK.hex
..\%cf% -zb HEGBNK.sym HEGBNK.evt

echo "Now assemble... [ HEGVDT.ASM ]"
..\%x68k% -q HEGVDT.ASM
echo "Now link....... [ HEGVDT.s28 ]"
..\%l68k% -c HEGVDT -s
python3 ..\..\bin\hex_to_srec.py --origin 0x079688 HEGVDT.hex HEGVDT.s28
del /q HEGVDT.hex
..\%cf% -zb HEGVDT.sym HEGVDT.evt

:: Directory is now SRC\
cd ..

:: Assemble tables
echo "Now assemble... [ acttbl.asm ]"
%x68k% -q acttbl.ASM acttbl
echo "Now link....... [ tbl.s28 ]"
%l68k% -c acttbl -s
python3 ..\bin\hex_to_srec.py --origin 0x06B000 acttbl.hex acttbl.s28
del /q acttbl.hex
%cf% -eb acttbl.sym acttbl.equ

echo "Now assemble... [ tbl.asm ]"
%x68k% -q tbl.ASM tbl
echo "Now link....... [ tbl.s28 ]"
%l68k% -c tbl -s
python3 ..\bin\hex_to_srec.py --origin 0x062900 tbl.hex tbl.s28
del /q tbl.hex
%cf% -eb tbl.sym tbl.equ

:: Directory is now SRC\DATA
:: Assemble data segment
cd data
echo "Now assemble... [ data0.asm ]"
..\%x68k% -q data0.ASM
echo "Now assemble... [ data1.asm ]"
..\%x68k% -q data1.ASM
echo "Now assemble... [ data2.asm ]"
..\%x68k% -q data2.ASM
echo "Now assemble... [ data3.asm ]"
..\%x68k% -q data3.ASM
echo "Now assemble... [ data4.asm ]"
..\%x68k% -q data4.ASM
echo "Now assemble... [ data5.asm ]"
..\%x68k% -q data5.ASM
echo "Now assemble... [ data6.asm ]"
..\%x68k% -q data6.ASM
echo "Now assemble... [ data.asm ]"
..\%x68k% -q data.ASM
echo "Now link....... [ data.lnk ]"

:: Link data segment
:: Data segment start address differs between REV00 (USA) and REV01 (JPN)
:: First link refreshes DATA.EQU before DATA.ASM is assembled for the final link.
if /I "%ver%"=="USA" goto linkusadata
if /I "%ver%"=="JPN" goto linkjpndata
echo Invalid VER "%ver%". Choose USA or JPN.
exit /b 1

:linkusadata
:: For USA
..\%l68k% data.lnk
..\%cf% -eb data.sym data.equ
..\%x68k% -q data.ASM
..\%l68k% data.lnk
python3 ..\..\bin\hex_to_srec.py --origin 0x01DC00 DATA.hex DATA.s28
goto donelinkdata

:linkjpndata
:: For JPN
..\%l68k% dataJ.lnk
..\%cf% -eb data.sym data.equ
..\%x68k% -q data.ASM
..\%l68k% dataJ.lnk
python3 ..\..\bin\hex_to_srec.py --origin 0x01E700 DATA.hex DATA.s28
goto donelinkdata

:donelinkdata
del /q data.hex
..\%cf% -eb data.sym data.equ

:: Directory is now SRC\
cd ..

:: Assemble z80 portion of ICD_BLK4.PRG and convert to DC.B statements with cf to include inside ICD_BLK4.PRG
%az80% ICD_BLK4_Z80.PRG -l ICD_BLK4_Z80.lst -O ICD_BLK4_Z80.hex
%cf% -D ICD_BLK4_Z80.hex ICD_BLK4_Z80.TBL
del /q ICD_BLK4_Z80.hex

:: Assemble main game program
echo "Now assemble... [ AC.s28 ]"
%x68k% -q main.ASM
%x68k% -q int.ASM
%x68k% -q io.ASM
%x68k% -q color.ASM
%x68k% -q etc.ASM
%x68k% -q logo.ASM
%x68k% -q adva.ASM
%x68k% -q game.ASM
%x68k% -q spgame.ASM
%x68k% -q cont.ASM
%x68k% -q ending.ASM
%x68k% -q enddemo.ASM
%x68k% -q scroll.ASM
%x68k% -q scrchk.ASM
%x68k% -q hashi.ASM
%x68k% -q buranko.ASM
%x68k% -q thashi.ASM
%x68k% -q shima.ASM
%x68k% -q ball.ASM
%x68k% -q break.ASM
%x68k% -q bgspr.ASM
%x68k% -q switch.ASM
%x68k% -q door.ASM
%x68k% -q buta.ASM
%x68k% -q friend.ASM
%x68k% -q kani.ASM
%x68k% -q hachi.ASM
%x68k% -q ring.ASM
%x68k% -q item.ASM
%x68k% -q advasp.ASM
%x68k% -q fish.ASM
%x68k% -q mogura.ASM
%x68k% -q yuka.ASM
%x68k% -q ochi.ASM
%x68k% -q turi.ASM
%x68k% -q switch2.ASM
%x68k% -q box.ASM
%x68k% -q zone.ASM
%x68k% -q toge.ASM
%x68k% -q jyama.ASM
%x68k% -q brkabe.ASM
%x68k% -q action.ASM
%x68k% -q actset.ASM
%x68k% -q sjump.ASM
%x68k% -q kamere.ASM
%x68k% -q aruma.ASM
%x68k% -q kageb.ASM
%x68k% -q fire.ASM
%x68k% -q fblock.ASM
%x68k% -q signal.ASM
%x68k% -q bobin.ASM
%x68k% -q gole.ASM
%x68k% -q yogan.ASM
%x68k% -q musi.ASM
%x68k% -q usa.ASM
%x68k% -q yado.ASM
%x68k% -q ridechk.ASM
%x68k% -q bryuka.ASM
%x68k% -q dai.ASM
%x68k% -q bat.ASM
%x68k% -q dai2.ASM
%x68k% -q tekyu.ASM
%x68k% -q fetama.ASM
%x68k% -q elev.ASM
%x68k% -q pedal.ASM
%x68k% -q step.ASM
%x68k% -q etcspr.ASM
%x68k% -q fun.ASM
%x68k% -q sisoo.ASM
%x68k% -q brobo.ASM
%x68k% -q uni.ASM
%x68k% -q yari.ASM
%x68k% -q dai3.ASM
%x68k% -q kazari.ASM
%x68k% -q kassya.ASM
%x68k% -q awa.ASM
%x68k% -q mizu.ASM
%x68k% -q player.ASM
%x68k% -q playsub.ASM
%x68k% -q fcol.ASM
%x68k% -q dircol.ASM
%x68k% -q mawaru.ASM
%x68k% -q haguruma.ASM
%x68k% -q belt.ASM
%x68k% -q pata.ASM
%x68k% -q noko.ASM
%x68k% -q dai4.ASM
%x68k% -q yukae.ASM
%x68k% -q ele.ASM
%x68k% -q beltc.ASM
%x68k% -q yukai.ASM
%x68k% -q shooter.ASM
%x68k% -q imo.ASM
%x68k% -q save.ASM
%x68k% -q bten.ASM
%x68k% -q staff.ASM
%x68k% -q boss1.ASM
%x68k% -q boss2.ASM
%x68k% -q boss3.ASM
%x68k% -q boss4.ASM
%x68k% -q boss5.ASM
%x68k% -q boss6.ASM
%x68k% -q boss7.ASM
%x68k% -q b7etc.ASM
%x68k% -q masin.ASM
%x68k% -q coli.ASM
%x68k% -q sprscr.ASM
%x68k% -q spact.ASM
%x68k% -q efect.ASM
%x68k% -q score.ASM
%x68k% -q edit.ASM
%x68k% -q devtbl.ASM
echo "Now link....... [ ac.lnk ]"
%l68k% ac
python3 ..\bin\hex_to_srec.py --origin 0x000000 AC.hex AC.s28
del /q ac.hex
%cf% -zb ac.sym ac.evt

if exist ..\sonic_merged.srec del /q ..\sonic_merged.srec
if exist ..\sonic.md del /q	..\sonic.md
%srec_cat% ac.s28 tbl.s28 acttbl.s28 data\data.s28 sound\HEGBNK.s28 sound\HEGVDT.s28 -O ..\sonic_merged.srec
%srec_cat% ..\sonic_merged.srec -fill 0xFF 0x0 0x80000 -O ..\sonic.md -Binary
del /q ..\sonic_merged.srec
python3 %mdcksum% ..\sonic.md
pause
exit