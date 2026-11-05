# ioquake3 for Haiku

[ioquake3](https://ioquake3.org), the maintained Quake III Arena engine, on
[Haiku](https://www.haiku-os.org/) x86_64. This repository is a fork of
[ioquake/ioq3](https://github.com/ioquake/ioq3): branch `haiku` is upstream `main` plus the
Haiku commits, kept small so that they can go upstream.

**Status:** the dedicated server builds and runs on Haiku R1/beta6 x86_64 (gcc 13). It runs
OpenArena 0.8.8 with a native game module and bots, and passes
[psdoom-plus](https://github.com/ecliptik/psdoom-plus)'s real-signal test there. The client
(SDL2 + OpenGL) is next. See [PLAN.md](PLAN.md).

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
pkgman install cmake libsdl2_devel        # the client also needs mesa_devel
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --target ioq3ded      # the dedicated server
```

The binaries end up in `build/Release/`.

## Game data

ioquake3 needs game data: your Quake III Arena `baseq3/pak0.pk3` to `pak8.pk3`, or the free
[OpenArena](https://openarena.ws) 0.8.8 (`+set com_basegame baseoa`). OpenArena is the test
game here.

## Licence

GPL-2.0-or-later, as ioquake3 (`COPYING.txt`).
