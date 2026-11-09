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
2. **Client** ✅ (2026-11-09, but sound is untested on real audio hardware)
   - [x] Build `ioquake3` with SDL2; load the GL1 and GL2 renderers (dlopen) on Mesa. The whole
     tree builds, QVM tools included, after renaming lcc's `kill()` (Haiku's `<stdlib.h>`
     declares one). GL2 needed a fallback: Haiku's Mesa lists `GL_EXT_direct_state_access` but
     SDL can only find the GL functions libGL exports, and the EXT DSA ones aren't exported.
   - [x] Play OpenArena: map, bots, cgame/ui/qagame QVMs under the x86_64 JIT (no memory
     protection trouble), windowed 800x600 and fullscreen 1280x800, GL1 and GL2 on llvmpipe.
     Screenshots in `screenshots/`. Keyboard/mouse and joystick init are clean; mouse grab
     not tried by hand.
   - [ ] SDL audio on real hardware. The VM has no sound card and Haiku's mixer add-on
     crashes when SDL connects there; with `SDL_AUDIODRIVER=dummy` the sound system runs.
   - [x] Optional parts: Ogg Vorbis/Opus, VoIP and Mumble build in; libcurl (base system) and
     OpenAL Soft 1.21.1 (`openal` package, tested with its null backend) load at run time.
   - [x] A fatal error no longer hangs: `Sys_Exec`'s forked child used `exit()` when no
     dialog program existed, and ran the parent's atexit handlers.
3. **Haiku conventions**
   - [ ] Home path under `~/config/settings/ioquake3` (`find_directory`), not `~/.q3a`.
   - [ ] Data path for packages (`/boot/system/data/ioquake3`) and non-packaged installs.
   - [ ] App signature, icon (rdef) and a Deskbar entry.
   - [ ] Error dialogs with Haiku's `alert` (ioquake3 only knows zenity, kdialog, xmessage).
4. **32-bit Haiku** (x86, gcc 13 secondary architecture), if it's cheap.
5. **Packaging**
   - [ ] HaikuPorts recipe `ioquake3` (+ maybe an OpenArena recipe on top of it, replacing the
     SDL 1.2 engine fork).
   - [ ] `.hpkg` builds from this repo.
6. **Upstream**
   - [ ] Pull request to ioquake/ioq3 with the Haiku commits (needs the owner's OK).
   - [ ] Pull request to HaikuPorts (needs the owner's OK).

## Open questions

- ~~Does the x86_64 QVM JIT work under Haiku's memory protection?~~ Yes: cgame, ui and qagame
  QVMs compile and run (2026-11-09).
- Is Haiku's Mesa fast enough for the GL2 renderer? In software (llvmpipe, 2 vCPUs) GL2 runs
  at about 25 fps at 800x600, GL1 at 75; hardware Mesa drivers are untested.
- Does SDL audio work on a Haiku machine with a sound card?
