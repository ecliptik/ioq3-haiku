# Plan: ioquake3 for Haiku

Goal: a current ioquake3 that builds and plays on Haiku x86_64, with its Haiku support merged
upstream and packaged in HaikuPorts.

## Decisions

- **A fork of ioquake/ioq3**, branch `haiku` on top of upstream `main`. Haiku code commits are
  separate from this `haiku/` folder and `CLAUDE.md`, so that they can be sent upstream as they
  are. Rebase on upstream; don't merge it.
- **SDL2 and Mesa**, as ioquake3 uses everywhere; no Be API code unless Haiku needs it (paths,
  app signature).
- **Test data: OpenArena 0.8.8** (free). Quake III Arena itself only with the user's own data.
- **Test machine:** `tv-haiku` (Haiku R1/beta6 x86_64) on the VM host; `tv-haiku32` (x86_gcc2h) later.

## Phases

1. **Dedicated server** ✅ (2026-11-05)
   - [x] `q_platform.h` Haiku block (OS/arch strings, endianness, x86_64 JIT); sockets from
     libnetwork.
   - [x] `ioq3ded` builds on x86_64 (gcc 13) and runs OpenArena 0.8.8 with a native `qagame` and
     bots (psdoom-plus's real-signal test: 8/8).
2. **Client**
   - [ ] Build `ioquake3` with SDL2; load the GL1 and GL2 renderers (dlopen) on Mesa.
   - [ ] Play OpenArena: video modes, input (mouse grab), SDL audio, the QVM JIT for cgame/ui.
   - [ ] Optional parts: OpenAL, curl downloads, Ogg Vorbis/Opus, VoIP, Mumble.
3. **Haiku conventions**
   - [ ] Home path under `~/config/settings/ioquake3` (`find_directory`), not `~/.q3a`.
   - [ ] Data path for packages (`/boot/system/data/ioquake3`) and non-packaged installs.
   - [ ] App signature, icon (rdef) and a Deskbar entry.
4. **32-bit Haiku** (x86, gcc 13 secondary architecture), if it's cheap.
5. **Packaging**
   - [ ] HaikuPorts recipe `ioquake3` (+ maybe an OpenArena recipe on top of it, replacing the
     SDL 1.2 engine fork).
   - [ ] `.hpkg` builds from this repo.
6. **Upstream**
   - [ ] Pull request to ioquake/ioq3 with the Haiku commits (needs the owner's OK).
   - [ ] Pull request to HaikuPorts (needs the owner's OK).

## Open questions

- Does the x86_64 QVM JIT work under Haiku's memory protection (it did for the native-module
  server; cgame/ui QVMs are untested)?
- Is Haiku's Mesa (software or hardware) fast enough for the GL2 renderer?
