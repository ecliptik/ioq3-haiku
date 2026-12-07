# CLAUDE.md

ioquake3 for Haiku: a fork of [ioquake/ioq3](https://github.com/ioquake/ioq3) (remote `upstream`) adding Haiku x86_64 support. Docs are in `haiku/` (`README.md`; `PLAN.md`, keep its checkboxes current; `TESTING.md`, the test VM, OpenArena data and client quirks). It started inside psdoom-plus (`~/git/psdoom`, `engines/ioq3`), which carries the same patch.

## Rules

- `haiku` = upstream `main` + our commits: rebase onto upstream, never merge it.
- Keep Haiku code commits (`code/`, `cmake/`, `misc/`) separate from project commits (`haiku/`, `CLAUDE.md`), so code commits can go upstream as they are, in ioquake3's style (tabs, C99, `#ifdef __HAIKU__` or a `HAIKU` CMake branch).
- Don't open pull requests upstream (ioq3 or HaikuPorts) without the owner's OK.
- This repo is public: never write the real tailnet name (use `example.ts.net`).
- Build on Haiku: `cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build` (binaries in `build/Release/`).
- The test VM `tv-haiku` is off by default and shared (at most two test guests at once): always stop it when done.
