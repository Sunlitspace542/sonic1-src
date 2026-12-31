# Sonic the Hedgehog Source Code (Ported to Win32 2500AD 68k)

This repository contains the Sonic the Hedgehog source code, ported to a more recent version of 2500AD 68k, with revisional changes merged.  
When configured correctly (see below), this codebase will produce identical ROMs for REV00 (USA), REV01 (JPN), REVXB (Sonic Mega Collection), and the unreleased post-final contest version based on REV00, dated 1991-06-13.  

## Usage
Make sure you have Python 3.xx installed.  
`REV` in `SRC\Makefile` is the main revision switch for REV00 (USA), REV01 (JPN), or REVXB.  
`SRC\CONFIG.LIB` contains the game configuration. Don't touch `REVISION` as it is managed by the makefile.  
To assemble, run `BUILD.BAT`. The version setting and/or number of jobs can also be passed to `BUILD.BAT` on the command line, e.g. `build "REV=USA" -j2`  or `build -j2`, etc.  
`CLEAN.BAT` clears all build artifacts.  
  
All unassembled code (excluding old build scripts and build artifacts) is retained in an `apocrypha` directory in the directory the files originated in.  

## Thanks to:
- Hidden Palace, for releasing the [source code](https://hiddenpalace.org/Assets/Sonic_Compilation/Source_Code)!
- Clownacy, for [accurate-kosinski](https://github.com/Clownacy/accurate-kosinski), used to identically compress the Z80 PCM driver blob
- AVG594, for uploading a Windows copy of 2500AD for 68k to [archive.org](https://archive.org/details/2500ad-x68k).
- Herb Johnson, for [AZ80](https://www.retrotechnology.com/restore/az80.html), used to assemble the Z80 portion of the sound driver
- mrhappyasthma, for [Sega-Genesis-Checksum-Utility](https://github.com/mrhappyasthma/Sega-Genesis-Checksum-Utility/), used here slightly modified
- SEGA and Sonic Team, for making the game in the first place
