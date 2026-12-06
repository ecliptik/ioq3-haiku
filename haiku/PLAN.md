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
2. **Client** ✅ (2026-11-09; sound on emulated HDA 2026-12-06, real sound cards untested)
   - [x] Build `ioquake3` with SDL2; load the GL1 and GL2 renderers (dlopen) on Mesa. The whole
     tree builds, QVM tools included, after renaming lcc's `kill()` (Haiku's `<stdlib.h>`
     declares one). GL2 needed a fallback: Haiku's Mesa lists `GL_EXT_direct_state_access` but
     SDL can only find the GL functions libGL exports, and the EXT DSA ones aren't exported.
   - [x] Play OpenArena: map, bots, cgame/ui/qagame QVMs under the x86_64 JIT (no memory
     protection trouble), windowed 800x600 and fullscreen 1280x800, GL1 and GL2 on llvmpipe.
     Screenshots in `screenshots/`. Keyboard/mouse and joystick init are clean; mouse grab
     not tried by hand.
   - [x] SDL audio on emulated hardware (2026-12-06): tv-haiku now has QEMU's `ich9-intel-hda`
     (audio backend none, so silent on the host). Haiku's `hda` driver takes it, SDL's `haiku`
     driver opens at 22050 Hz/2 ch/512 samples, and the client plays oa_minia with a bot and
     quits cleanly with sound on; the media add-on server survives. Emulated, not a real card.
   - [ ] SDL audio on a real sound card (no Haiku machine with one on record). Without any
     sound card Haiku's mixer add-on crashes when SDL connects; `SDL_AUDIODRIVER=dummy` works.
   - [x] Optional parts: Ogg Vorbis/Opus, VoIP and Mumble build in; libcurl (base system) and
     OpenAL Soft 1.21.1 (`openal` package, tested with its null backend) load at run time.
   - [x] A fatal error no longer hangs: `Sys_Exec`'s forked child used `exit()` when no
     dialog program existed, and ran the parent's atexit handlers.
3. **Haiku conventions** ✅ (2026-12-06, except the Deskbar entry, which moves to Phase 5)
   - [x] Home path `~/config/settings/Quake3` (`find_directory(B_USER_SETTINGS_DIRECTORY)`) for
     config, data and state alike, as on macOS, instead of XDG's `~/.config`/`~/.local`. The
     plan said `ioquake3`; the code uses `HOMEPATH_NAME` (`Quake3`) as every other platform does,
     so standalone games built from ioq3 get their own name.
   - [x] Data path: `find_path(B_APP_IMAGE_SYMBOL, B_FIND_PATH_DATA_DIRECTORY, "ioquake3")`, i.e.
     `/boot/system/data/ioquake3` for a packaged binary, `.../non-packaged/data/ioquake3` (system
     or user) for non-packaged ones; a binary anywhere else (a build tree) keeps its own
     directory. Tested from `~/config/non-packaged/apps/ioquake3` (client and server) and
     `/boot/system/non-packaged/apps/ioquake3` (server); the packaged case needs an `.hpkg`.
   - [x] App signature `application/x-vnd.ioquake.ioquake3`, version and HVIF icon from
     `misc/haiku/ioquake3.rdef.in` (rc + xres + mimeset at build time). SDL's BApplication picks
     the signature up (`roster` shows it). The icon is `misc/quake3.svg` converted by
     [tools/svg2hvif.py](tools/svg2hvif.py); an upstream PR needs that tool or an Icon-O-Matic
     file alongside.
   - [ ] Deskbar entry: the HaikuPorts recipe's job (`addAppDeskbarSymlink`), see Phase 5.
   - [x] Dialogs with `alert` (`--stop` for errors, `--idea` with No/Yes for questions, the
     default button last); folders open with `open`. Tested on the abnormal-exit question
     (real alert, plus a stand-in `alert` for each answer) and the "Couldn't load default.cfg"
     error.
4. **32-bit Haiku** (x86, gcc 13 secondary architecture), if it's cheap.
5. **Packaging**
   - [ ] HaikuPorts recipe `ioquake3` (+ maybe an OpenArena recipe on top of it, replacing the
     SDL 1.2 engine fork).
   - [ ] `.hpkg` builds from this repo.
6. **Upstream**
   - [ ] Pull request to ioquake/ioq3 with the Haiku commits (needs the owner's OK).
   - [ ] Pull request to HaikuPorts (needs the owner's OK).

## Open questions

- ~~SIGTERM/SIGINT with a map loaded crashes the client on exit?~~ Fixed 2026-12-06: Haiku
  delivered the signal to the BWindow thread and `Sys_SigHandler` ran `CL_Shutdown` there
  (BGLView::UnlockGL from the wrong thread). Now a SIGTERM/SIGINT off the main thread sets a
  flag the main loop acts on (commit "unix: handle SIGTERM and SIGINT on the main thread");
  tested in-game with real and dummy audio, and on the dedicated server.

- ~~Does the x86_64 QVM JIT work under Haiku's memory protection?~~ Yes: cgame, ui and qagame
  QVMs compile and run (2026-11-09).
- Is Haiku's Mesa fast enough for the GL2 renderer? In software (llvmpipe, 2 vCPUs) GL2 runs
  at about 25 fps at 800x600, GL1 at 75; hardware Mesa drivers are untested.
- Does SDL audio work on a Haiku machine with a sound card?
