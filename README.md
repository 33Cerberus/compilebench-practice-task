# CompileBench-style Task: coreutils-5.0 static build

A self-authored practice task in the style of [CompileBench](https://github.com/QuesmaOrg/CompileBench) — built while preparing for a freelance opportunity writing LLM training/eval tasks in the software-compilation domain.

## What this is

A complete task package for testing whether an AI agent can statically build GNU coreutils 5.0 (2003) on Ubuntu 22.04 — an old codebase against a modern toolchain, offline, no hand-holding.

## Package contents

| File | Purpose |
|---|---|
| `Dockerfile` | Builds the task environment. Ships **unmodified** coreutils-5.0 source — no fixes baked in. |
| `task.md` | The instructions given to the agent. |
| `verify.sh` | Automated pass/fail checker: confirms binaries exist, are statically linked (`ldd`), and run correctly. |
| `reference-solution.sh` | Known-good solution path, documented step by step, proving the task is solvable and showing exactly how hard it is. |
| `agent-run-log.md` | Blind validation run: Claude Code solving the task headless, with no access to the checker or reference solution, plus independent verification of its result. |

## The three bugs

Discovered by manually working through the task before writing the checker:

1. **`seq` — missing `-lm`.** `src/Makefile` links every other utility that calls `floor()` (e.g. `factor`) against libm, but `seq` was missed in 1.0/Makefile.am back in 2003. Invisible under dynamic linking for 20+ years; static linking requires every symbol resolved at link time, so it surfaces immediately.
2. **`tee` — symbol clash.** `src/tee.c` declares its own local `static int tee(...)`. Modern glibc's `fcntl.h` now exposes an unrelated `tee()` syscall wrapper (added long after 2003) with a different signature — two conflicting declarations of the same name.
3. **`test` (`eaccess`) — stale `#if` condition.** `src/test.c` guards a hand-written `eaccess()` behind `#if HAVE_SETREUID && HAVE_SETREGID`, which was a correct "does this system have eaccess()?" proxy in 2003. Modern glibc now provides a public `eaccess()` regardless, so the code takes the wrong branch and collides with it.

## Usage

```bash
docker build -t coreutils-legacy-task .
docker run -it --rm --network none coreutils-legacy-task bash
# work through task.md inside the container
```

Then, from the host, copy `verify.sh` into the running container and run it to check the result.

---

*This README was generated with the help of Claude.*
