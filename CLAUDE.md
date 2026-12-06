# CLAUDE.md

Guidance for Claude Code in this repository.

## Project

ioquake3 for Haiku: a fork of [ioquake/ioq3](https://github.com/ioquake/ioq3) (remote
`upstream`) that adds Haiku x86_64 support. The project's own docs are in `haiku/`
(`haiku/README.md`, `haiku/PLAN.md`: keep its checkboxes current). It started inside
psdoom-plus (`~/git/psdoom`, `engines/ioq3`), which carries the same patch for its tests.

## Branches and commits

- `haiku` = upstream `main` + our commits. Rebase onto upstream, never merge it.
- Keep **Haiku code commits** (anything under `code/`, `cmake/`, `misc/`) separate from
  **project commits** (`haiku/`, `CLAUDE.md`), so that the code commits can go upstream as
  they are. Code commits follow ioquake3's style (tabs, C99, `#ifdef __HAIKU__` or a
  `HAIKU` CMake branch), with a commit message upstream would accept.
- Don't open pull requests upstream (ioq3 or HaikuPorts) without the owner's OK.

## Build and test

On Haiku: `cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build`. Binaries
land in `build/Release/`.

Test VM: `tv-haiku` (Haiku R1/beta6 x86_64, user `user`) on the VM host, off by default. Control it
with `ssh -i ~/.ssh/testvm-ctl <user>@<vm-host> {status|start|stop|revert}
tv-haiku` (`example` stands for the real tailnet name; this repo is public), reach it with `ssh tv-haiku`, and **always stop it when done**. At most two test
guests may run at once (shared with psdoom-plus and geomys-haiku). Copy the tree with
`git ls-files | tar -cf - -T - | ssh tv-haiku 'tar -xf - -C ioq3-haiku'`.

Test data: OpenArena 0.8.8's paks (cached on the claude VM in
`~/.cache/psdoom-plus/openarena/baseoa`), installed in the guest under
`~/config/non-packaged/data/openarena/baseoa`. Run them with
`+set com_basegame baseoa +set fs_basepath <dir with baseoa>`; ioquake3 checks a `pak0.pk3`
in the base game against id's checksums, so link it under another name (psdoom-plus's
`psdoom-q3` links it as `pak0-oa.pk3`). Those paks are Debian's, whose `vm/*.qvm` are stubs:
for the client, build the QVMs in the guest with `haiku/tools/oa-qvms.sh` (OpenArena's
gamecode, branch `oa-0.8.8`, and the q3lcc/q3asm from `build/tools/Release`) and put them in
`<fs_homepath>/baseoa/vm/`. Run the client with `+set s_initsound 0` or
`SDL_AUDIODRIVER=dummy` if a guest has no sound card (SDL's Haiku audio path crashes Haiku's
mixer there); tv-haiku has an emulated ich9 HDA card since 2026-12-06, so sound runs as is.
Without a `+quit` a crash leaves the team suspended by debug_server: `kill -9` it. A killed
client leaves `ioq3.pid` behind, and the next start asks the abnormal-exit question in an
`alert` that blocks until answered: delete `~/config/settings/Quake3/<game>/ioq3.pid` first.
Settings, QVMs and logs now live in `~/config/settings/Quake3` (Phase 3), and a binary copied
into `~/config/non-packaged/apps/ioquake3/` finds its data in
`~/config/non-packaged/data/ioquake3/`.
