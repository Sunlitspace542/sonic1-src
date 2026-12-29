# Sonic the Hedgehog Source Code (Ported to Win32 2500AD 68k)

This repository contains the Sonic the Hedgehog source code, ported to a more recent version of 2500AD 68k, with revisional changes merged.  
When configured correctly (see below), this codebase will produce identical ROMs for REV00 (USA), REV01 (JPN), and the unreleased post-final contest version based on REV00, dated 1991-06-13.  

## Usage
`SRC\CONFIG.LIB` contains the revision configuration.  
`REV_JPN` in `CONFIG.LIB` and `VER` in `build.bat` should match. (e.g. `REV_JPN`=0, `VER`=`USA`; `REV_JPN`=1, `VER`=`JPN`)  
To assemble, run `BUILD.BAT`.  
All unassembled code (excluding old build scripts and artifacts) is retained in an `apocrypha` directory in the directory the files originated in.  
Note that the majority of the code in here uses the SHIFT-JIS (CP932) encoding.  

## Thanks to:
- Hidden Palace, for releasing the [source code](https://hiddenpalace.org/Assets/Sonic_Compilation/Source_Code)!
- Clownacy, for [accurate-kosinski](https://github.com/Clownacy/accurate-kosinski), used to identically compress the Z80 PCM driver blob
- AVG594, for uploading a Windows copy of 2500AD for 68k to [archive.org](https://archive.org/details/2500ad-x68k).
- Herb Johnson, for [AZ80](https://www.retrotechnology.com/restore/az80.html), used to assemble the Z80 portion of the sound driver
- mrhappyasthma, for [Sega-Genesis-Checksum-Utility](https://github.com/mrhappyasthma/Sega-Genesis-Checksum-Utility/), used here slightly modified
- SEGA and Sonic Team, for making the game in the first place

## TODO
- Use a makefile instead of a batch to speed up assembly
- See if anything can be done about automatically adjusting the data segment address with the config instead of having to edit two files