# Sonic the Hedgehog Makefile

.DEFAULT_GOAL := all

# Revision to build (USA,JPN,XB)
# (For other build options, see CONFIG.LIB)
REV ?= JPN

# Check selected revision
ifneq ($(filter $(REV),JPN USA XB),)
else
    $(error Invalid revision selected)
endif

# Define build tools
PYTHON = python
SED = ..\bin\sed
# Z80 assembler
Z80 = ..\bin\az80
# Kosinski compressor
LZE = ..\bin\kosinski_compress_asm
# 2500AD 68k assembler
X68K = ..\bin\x68k
# 2500AD 68k linker
L68K = ..\bin\l68k
# Symbol/binary converter
CF = ..\bin\cf
# Intel .hex to Motorola .S28 converter (Python)
HEX2SREC = ..\bin\hex_to_srec.py
# S-record tool
SREC_CAT = ..\bin\srec_cat
# Mega Drive checksum fixer (Python)
MDCKSUM = ..\bin\mdcksum.py
# ZAX event to no$sns symbol converter (Python)
EVT2NOCASH = ..\bin\evt_to_nocash.py
# Delete command
DEL = del /q

# 68k assembler flags
68KFLAGS = -q

# Segment Addresses
# Main program segment (AC.S28)
AC_ORG = 000000
# Data segment, Start differs between REV00 (USA), REV01 (JPN), and REVXB
DATA_ORG_USA = 01DC00
DATA_ORG_JPN = 01E700
DATA_ORG_XB = 01E700
# Act/data tables
TBL_ORG = 062900 # This should match TBL.ASM's org directive
ACTTBL_ORG = 06B000 # This should match ACTTBL.ASM's org directive
# Sound segment
HEGBNK_ORG = 071990 # This should match sound_top in HEGEQ.LIB
HEGVDT_ORG = 079688 # This should match voice_top in HEGVDT.ASM

# Overall size of the ROM (0x80000 = 512k)
ROM_SIZE = 0x80000

# Sources that make up HEGBNK.S28 and HEGVDT.S28
SOUND_Z80_SOURCES = \
SOUND/PCM/HEGDR.SRC

SOUND_68K_SOURCES = \
SOUND/HEGTB.ASM \
SOUND/HEGCNT.ASM \
SOUND/HEGPSG.ASM \
SOUND/HEGCMD.ASM \
SOUND/HEGPCM.ASM \
SOUND/HEGSNG81.S \
SOUND/HEGSNG82.S \
SOUND/HEGSNG83.S \
SOUND/HEGSNG84.S \
SOUND/HEGSNG85.S \
SOUND/HEGSNG86.S \
SOUND/HEGSNG87.S \
SOUND/HEGSNG88.S \
SOUND/HEGSNG89.S \
SOUND/HEGSNG8A.S \
SOUND/HEGSNG8B.S \
SOUND/HEGSNG8C.S \
SOUND/HEGSNG8D.S \
SOUND/HEGSNG8E.S \
SOUND/HEGSNG8F.S \
SOUND/HEGSNG90.S \
SOUND/HEGSNG91.S \
SOUND/HEGSNG92.S \
SOUND/HEGSNG93.S \
SOUND/HEGSETB.ASM \
SOUND/HEGSE1.S \
SOUND/HEGSE2.S \
SOUND/HEGSE3.S \
SOUND/HEGBSE.S \
SOUND/HEGVDT.ASM

# Sources that make up TBL.S28 and ACTTBL.S28
TBL_SOURCES = \
TBL.ASM \
ACTTBL.ASM

TBL_OBJECTS = $(patsubst %.ASM,%.OBJ,$(TBL_SOURCES))

DATA_SOURCES = \
DATA/DATA0.ASM \
DATA/DATA1.ASM \
DATA/DATA2.ASM \
DATA/DATA3.ASM \
DATA/DATA4.ASM \
DATA/DATA5.ASM \
DATA/DATA6.ASM

DATA_OBJECTS = $(patsubst %.ASM,%.OBJ,$(DATA_SOURCES))

MAIN_Z80_SOURCES = \
ICD_BLK4_Z80.PRG

MAIN_68K_SOURCES = \
MAIN.ASM \
INT.ASM \
IO.ASM \
COLOR.ASM \
ETC.ASM \
LOGO.ASM \
ADVA.ASM \
GAME.ASM \
SPGAME.ASM \
CONT.ASM \
ENDING.ASM \
ENDDEMO.ASM \
SCROLL.ASM \
SCRCHK.ASM \
HASHI.ASM \
BURANKO.ASM \
THASHI.ASM \
SHIMA.ASM \
BALL.ASM \
BREAK.ASM \
BGSPR.ASM \
SWITCH.ASM \
DOOR.ASM \
BUTA.ASM \
FRIEND.ASM \
KANI.ASM \
HACHI.ASM \
RING.ASM \
ITEM.ASM \
ADVASP.ASM \
FISH.ASM \
MOGURA.ASM \
YUKA.ASM \
OCHI.ASM \
TURI.ASM \
SWITCH2.ASM \
BOX.ASM \
ZONE.ASM \
TOGE.ASM \
JYAMA.ASM \
BRKABE.ASM \
ACTION.ASM \
ACTSET.ASM \
SJUMP.ASM \
KAMERE.ASM \
ARUMA.ASM \
KAGEB.ASM \
FIRE.ASM \
FBLOCK.ASM \
SIGNAL.ASM \
BOBIN.ASM \
GOLE.ASM \
YOGAN.ASM \
MUSI.ASM \
USA.ASM \
YADO.ASM \
RIDECHK.ASM \
BRYUKA.ASM \
DAI.ASM \
BAT.ASM \
DAI2.ASM \
TEKYU.ASM \
FETAMA.ASM \
ELEV.ASM \
PEDAL.ASM \
STEP.ASM \
ETCSPR.ASM \
FUN.ASM \
SISOO.ASM \
BROBO.ASM \
UNI.ASM \
YARI.ASM \
DAI3.ASM \
KAZARI.ASM \
KASSYA.ASM \
AWA.ASM \
MIZU.ASM \
PLAYER.ASM \
PLAYSUB.ASM \
FCOL.ASM \
DIRCOL.ASM \
MAWARU.ASM \
HAGURUMA.ASM \
BELT.ASM \
PATA.ASM \
NOKO.ASM \
DAI4.ASM \
YUKAE.ASM \
ELE.ASM \
BELTC.ASM \
YUKAI.ASM \
SHOOTER.ASM \
IMO.ASM \
SAVE.ASM \
BTEN.ASM \
STAFF.ASM \
BOSS1.ASM \
BOSS2.ASM \
BOSS3.ASM \
BOSS4.ASM \
BOSS5.ASM \
BOSS6.ASM \
BOSS7.ASM \
B7ETC.ASM \
MASIN.ASM \
COLI.ASM \
SPRSCR.ASM \
SPACT.ASM \
EFECT.ASM \
SCORE.ASM \
EDIT.ASM \
DEVTBL.ASM

SOUND_68K_OBJECTS = $(patsubst %.ASM,%.OBJ,$(filter %.ASM,$(SOUND_68K_SOURCES))) \
	$(patsubst %.S,%.OBJ,$(filter %.S,$(SOUND_68K_SOURCES)))
MAIN_68K_OBJECTS = $(patsubst %.ASM,%.OBJ,$(MAIN_68K_SOURCES))

# Shared *.LIB include files
SHARED_INCLUDES := $(wildcard *.LIB DATA/*.LIB SOUND/*.LIB)
# Sound PCM data includes
PCM_INCLUDES := $(filter-out $(SOUND_Z80_SOURCES),$(wildcard SOUND/PCM/*.SRC SOUND/PCM/*.HHH SOUND/PCM/*.HEX))
# Main segment (AC.S28) includes
MAIN_INCLUDES := $(wildcard *.PRG MDICE.ASM)
# Data segment includes
DATA_INCLUDES := $(filter-out $(DATA_SOURCES) DATA/DATA.ASM, $(wildcard DATA/*.ASM))

.SUFFIXES: .ASM .S .SRC .PRG .OBJ .hex

.ONESHELL:

.PHONY: all setup z80pcm sound tables data icd_z80 main

%.OBJ: %.ASM $(SHARED_INCLUDES)
	@echo "Now assemble... [ $< ]"
	@pushd $(subst /,\,$(patsubst %/,%,$(dir $<))) && $(subst /,\,$(abspath $(X68K))).exe $(68KFLAGS) $(notdir $<) $(notdir $@) && popd

%.OBJ: %.S $(SHARED_INCLUDES)
	@echo "Now assemble... [ $< ]"
	@pushd $(subst /,\,$(patsubst %/,%,$(dir $<))) && $(subst /,\,$(abspath $(X68K))).exe $(68KFLAGS) $(notdir $<) $(notdir $@) && popd

# Check if the Z80 portion of ICD_BLK4 was modified and reassemble it if needed
MAIN.OBJ: icd_z80 $(MAIN_INCLUDES)
SOUND/HEGPCM.OBJ: SOUND/PCM/HEGDR.TBL
SOUND/HEGVDT.OBJ: $(PCM_INCLUDES)
$(DATA_OBJECTS): $(DATA_INCLUDES)

%.hex: %.SRC
	@echo "Now assemble... [ $< ]"
	$(Z80) $< -l $<.LST -o $@

%.hex: %.PRG
	@echo "Now assemble... [ $< ]"
	$(Z80) $< -l $<.LST -o $@

# Recipes to build the game
all: setup sound tables data main

clean:
	$(DEL) *.obj *.SYM *.evt *.equ *.s28
	$(DEL) DATA\*.obj DATA\*.SYM DATA\*.evt DATA\*.EQU DATA\*.s28
	$(DEL) SOUND\*.obj SOUND\*.SYM SOUND\*.evt SOUND\*.s28
	$(DEL) ..\sonic.md ..\sonic.sym
	$(DEL) SOUND\PCM\HEGDR.TBL SOUND\PCM\HEGDR.LST
	$(DEL) ICD_BLK4_Z80.TBL ICD_BLK4_Z80.LST

# Configure Data linker script and CONFIG.LIB for chosen revision
# Only modify these files if the makefile's and CONFIG.LIB's revision setting do not match
# so we don't accidentally rebuild everything unnecessarily
setup:
ifeq ($(REV),XB)
	@findstr /R /C:"^REVISION.*EQU.*2[	 ]*;" CONFIG.LIB >NUL || $(SED) -i -E "1s/^(REVISION[[:space:]]+EQU[[:space:]]+)[0-9]/\12/" CONFIG.LIB
	@findstr /X /C:"$(DATA_ORG_XB)" DATA\DATA.LNK >NUL || $(SED) -i "2c\$(DATA_ORG_XB)" DATA\DATA.LNK
else ifeq ($(REV),JPN)
	@findstr /R /C:"^REVISION.*EQU.*1[	 ]*;" CONFIG.LIB >NUL || $(SED) -i -E "1s/^(REVISION[[:space:]]+EQU[[:space:]]+)[0-9]/\11/" CONFIG.LIB
	@findstr /X /C:"$(DATA_ORG_JPN)" DATA\DATA.LNK >NUL || $(SED) -i "2c\$(DATA_ORG_JPN)" DATA\DATA.LNK
else #($(REV),USA)
	@findstr /R /C:"^REVISION.*EQU.*0[	 ]*;" CONFIG.LIB >NUL || $(SED) -i -E "1s/^(REVISION[[:space:]]+EQU[[:space:]]+)[0-9]/\10/" CONFIG.LIB
	@findstr /X /C:"$(DATA_ORG_USA)" DATA\DATA.LNK >NUL || $(SED) -i "2c\$(DATA_ORG_USA)" DATA\DATA.LNK
endif

# Assemble and crunch z80 PCM driver blob
z80pcm: SOUND/PCM/HEGDR.TBL

SOUND/PCM/HEGDR.TBL: $(SOUND_Z80_SOURCES) $(PCM_INCLUDES)
	@echo "Now assemble... [ HEGDR.SRC ]"
	@pushd SOUND\PCM && ..\..\$(Z80) HEGDR.SRC -l HEGDR.LST -o HEGDR.hex && popd
	@echo "Now compress... [ HEGDR.TBL ]"
	@$(SREC_CAT) SOUND\PCM\HEGDR.hex -intel -o SOUND\PCM\HEGDR.bin -binary
	@$(DEL) SOUND\PCM\HEGDR.hex
	@if exist SOUND\PCM\HEGDR.TBL $(DEL) SOUND\PCM\HEGDR.TBL
# Kosinski compressor throws a nonzero return code on success for some reason
	@$(LZE) SOUND\PCM\HEGDR.bin SOUND\PCM\HEGDR.TBL & if errorlevel 2 (exit /b 1) else (exit /b 0)
	@if not exist SOUND\PCM\HEGDR.TBL exit /b 1
	@$(DEL) SOUND\PCM\HEGDR.bin

# Assemble 68k sound blobs
sound: z80pcm $(SOUND_68K_OBJECTS)
	@pushd SOUND && ..\$(L68K) HEGBNK.LNK && ..\$(CF) -zb HEGBNK.sym HEGBNK.evt && popd
	@$(PYTHON) $(HEX2SREC) --origin 0x$(HEGBNK_ORG) SOUND/HEGBNK.hex SOUND/HEGBNK.S28
	@$(DEL) SOUND\HEGBNK.hex

	@pushd SOUND && ..\$(L68K) -c HEGVDT -s && ..\$(CF) -zb HEGVDT.sym HEGVDT.evt && popd
	@$(PYTHON) $(HEX2SREC) --origin 0x$(HEGVDT_ORG) SOUND/HEGVDT.hex SOUND/HEGVDT.S28
	@$(DEL) SOUND\HEGVDT.hex

# Assemble tables
tables: $(TBL_OBJECTS)
	@$(L68K) -c TBL -s && $(CF) -eb TBL.sym TBL.EQU
	@$(PYTHON) $(HEX2SREC) --origin 0x$(TBL_ORG) TBL.hex TBL.S28
	@$(DEL) TBL.hex

	@$(L68K) -c ACTTBL -s && $(CF) -eb ACTTBL.sym ACTTBL.EQU
	@$(PYTHON) $(HEX2SREC) --origin 0x$(ACTTBL_ORG) ACTTBL.hex ACTTBL.S28
	@$(DEL) ACTTBL.hex

# Assemble data segment
# This is a bit awkward, we have to assemble and link the data segment without DATA.ASM once,
# then assemble DATA.ASM and link the data segment again so data.equ is generated properly
data: tables $(DATA_OBJECTS)
	@pushd DATA && ..\$(L68K) DATA.LNK && ..\$(CF) -eb DATA.sym DATA.EQU && ..\$(X68K) $(68KFLAGS) DATA.ASM && ..\$(L68K) DATA.LNK && popd
	@$(PYTHON) $(HEX2SREC) --origin 0x$(DATA_ORG_$(REV)) DATA/DATA.hex DATA/DATA.S28
	@$(DEL) data\DATA.hex

# Assemble z80 portion of ICD_BLK4.PRG and convert
# to DC.B statements with cf to include inside ICD_BLK4.PRG
icd_z80: $(MAIN_Z80_SOURCES)
	$(Z80) ICD_BLK4_Z80.PRG -l ICD_BLK4_Z80.lst -O ICD_BLK4_Z80.hex
	$(CF) -D ICD_BLK4_Z80.hex ICD_BLK4_Z80.TBL
	$(DEL) ICD_BLK4_Z80.hex

# Assemble main game sources and link everything
main: icd_z80 $(MAIN_68K_OBJECTS)
	@$(L68K) AC.LNK
	@$(PYTHON) $(HEX2SREC) --origin 0x$(AC_ORG) AC.hex AC.S28
	@$(DEL) AC.hex
	@$(CF) -zb AC.sym AC.evt

# Link ROM segments together and verify/correct checksum
	@$(SREC_CAT) ac.s28 tbl.s28 acttbl.s28 DATA/data.s28 SOUND/HEGBNK.s28 SOUND/HEGVDT.s28 -O sonic_merged.srec
	@$(SREC_CAT) sonic_merged.srec -fill 0xFF 0x0 $(ROM_SIZE) -O ..\sonic.md -Binary
	@$(DEL) sonic_merged.srec
	@$(PYTHON) $(MDCKSUM) ..\sonic.md
	@$(PYTHON) $(EVT2NOCASH) AC.evt SOUND\HEGBNK.evt SOUND\HEGVDT.evt --output ..\sonic.sym
