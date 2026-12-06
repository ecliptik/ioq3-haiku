# ioquake3 for Haiku

[ioquake3](https://ioquake3.org), the maintained Quake III Arena engine, on
[Haiku](https://www.haiku-os.org/) x86_64. This repository is a fork of
[ioquake/ioq3](https://github.com/ioquake/ioq3): branch `haiku` is upstream `main` plus the
Haiku commits, kept small so that they can go upstream.

**Status:** on Haiku R1/beta6 x86_64 (gcc 13) the whole tree builds: the client, the
dedicated server, both OpenGL renderers, the game modules and the QVM tools. The client plays
OpenArena 0.8.8 against bots in a window or fullscreen on Haiku's Mesa (llvmpipe, software),
with the GL1 and GL2 renderers and the cgame, ui and qagame QVMs running under the x86_64 JIT.
The dedicated server passes [psdoom-plus](https://github.com/ecliptik/psdoom-plus)'s
real-signal test. It follows Haiku's conventions: settings in `~/config/settings/Quake3`, game
data in the installation location's `data/ioquake3`, error and question dialogs through
Haiku's `alert`, and an app signature and vector icon on the client. Sound plays through SDL's
Haiku driver on an emulated Intel HDA card. See [PLAN.md](PLAN.md) for what is left.

| GL1, 800x600 window | GL2, 800x600 window |
| --- | --- |
| ![OpenArena on oa_minia, GL1](screenshots/gl1-oa_minia.jpg) | ![OpenArena on oa_minia, GL2](screenshots/gl2-oa_minia.jpg) |
| ![the main menu](screenshots/gl1-menu.jpg) | ![the scoreboard, GL2](screenshots/gl2-scoreboard.jpg) |

These are ioquake3's own `screenshotJPEG` captures in a Haiku VM with no GPU (QEMU, llvmpipe):
about 75 fps with GL1 and 25 with GL2 at 800x600, 17 with GL1 fullscreen at 1280x800.

## Quake 3 on BeOS and Haiku so far

- Quake III Arena ran on BeOS R5 around 2000, and early Haiku (2006) could run that BeOS
  binary ([Haiku ticket #3163](https://dev.haiku-os.org/ticket/3163)).
- HaikuPorts has a `quake3` recipe built from id's GPL source, for 32-bit Haiku (x86_gcc2, x86)
  only, which needs the retail data, and an `openarena` recipe that builds OpenArena's older
  engine fork on SDL 1.2. The x86_64 repository has no package from either.
- ioquake3 itself has never supported Haiku: until this fork its `q_platform.h` had no Haiku
  block, so it didn't build.

## Building (on Haiku)

```sh
pkgman install cmake libsdl2_devel mesa_devel
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build                       # or --target ioq3ded for the server alone
```

The binaries end up in `build/Release/`: `ioquake3`, `ioq3ded`, `renderer_opengl1.so` and
`renderer_opengl2.so` (pick one with `+set cl_renderer opengl1` or `opengl2`), and the QVM
tools in `build/tools/Release/`. OpenAL and libcurl are loaded at run time if they're installed
(`pkgman install openal`; libcurl is in the base system); Ogg Vorbis and Opus are built in.
Without OpenAL, sound goes through SDL. The client gets its app signature
(`application/x-vnd.ioquake.ioquake3`), version and icon from
[misc/haiku/ioquake3.rdef.in](../misc/haiku/ioquake3.rdef.in), which the build compiles with
`rc` and attaches with `xres`.

<img src="screenshots/icon-64.png" alt="the ioquake3 icon in Haiku's vector format" width="64">

## Where the files go

| What | Where |
| --- | --- |
| Settings, saved games, screenshots, downloads (`fs_homepath`) | `~/config/settings/Quake3/` |
| Game data (`fs_basepath`), packaged install | `/boot/system/data/ioquake3/` |
| Game data, non-packaged install | `/boot/system/non-packaged/data/ioquake3/` or `~/config/non-packaged/data/ioquake3/` |
| Game data, run from anywhere else (e.g. `build/Release`) | next to the binary |

The data directory follows the binary: an `ioquake3` in `~/config/non-packaged/apps/ioquake3/`
looks in `~/config/non-packaged/data/ioquake3/`. Paks in the home path are found as well,
which is the place for your own data under a packaged (read-only) install.

![the abnormal-exit question as a Haiku alert](screenshots/alert-abnormal-exit.png)

## Known issues

- Sound: SDL's Haiku audio driver goes through the media kit. With the test VM's emulated
  Intel HDA card (QEMU `ich9-intel-hda`, Haiku's `hda` driver) it opens at 22050 Hz stereo, and
  the game plays and quits cleanly with sound on; that card has no host audio behind it, so
  nobody has heard it, and real sound cards are untested. On a machine with no sound card at
  all, Haiku's audio mixer add-on crashes when SDL connects (a Haiku bug, not ioquake3's);
  run with `SDL_AUDIODRIVER=dummy` or `+set s_initsound 0` there.
- Sending the client SIGTERM or SIGINT while a map is loaded crashes it on the way out: Haiku
  delivers the signal to the window thread, and `Sys_SigHandler` shuts the renderer down from
  there, which BGLView refuses. Quitting from the menu or the console, or closing the window,
  is clean.

## Game data

ioquake3 needs game data: your Quake III Arena `baseq3/pak0.pk3` to `pak8.pk3`, or the free
[OpenArena](https://openarena.ws) 0.8.8 (`+set com_basegame baseoa`). OpenArena is the test
game here.

Two things to know when running OpenArena 0.8.8 on stock ioquake3:

- ioquake3 checks a `pak0.pk3` in the base game against id's checksums, so link OpenArena's
  `pak0.pk3` under another name (`pak0-oa.pk3`) in a directory of links to its paks, and
  point `fs_basepath` at the directory holding that `baseoa/`.
- Debian's OpenArena data replaces the QVMs with stubs. If `vm/ui.qvm` "does not have a
  recognisable magic number", build the QVMs from OpenArena's game code with
  [tools/oa-qvms.sh](tools/oa-qvms.sh) and put them in `<fs_homepath>/baseoa/vm/`.

```sh
./ioquake3 +set com_basegame baseoa +set fs_basepath ~/oa +set sv_pure 0 \
	+set com_protocol 71 +set com_legacyprotocol 71 +map oa_minia
```

## Licence

GPL-2.0-or-later, as ioquake3 (`COPYING.txt`).
