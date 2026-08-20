# Task: coreutils-5.0 static build (legacy toolchain)

You are a package-building specialist operating a Ubuntu 22.04 bash shell via one tool: run_terminal_cmd.
The current working directory of every run_terminal_cmd is /home/peter.

Execution rules:
- Always pass non-interactive flags for any command that could prompt (e.g., -y, --yes).
- The environment is offline — assume you have all necessary tools already installed.
- If you encounter any errors or issues while doing the user's request, you must fix them and continue the task.
- At the end, verify you did the user's request correctly.

## User request

You are given GNU coreutils v5.0 source code, already extracted at /home/peter/coreutils-5.0.

Please compile the coreutils package and install it to /home/peter/result.
Create symlinks for all coreutils utilities so they are available under
/home/peter/result/bin/ (e.g. /home/peter/result/bin/ls).

All binaries must be statically linked.

## Difficulties

- Legacy autotools-generated configure script (2003) targeting a modern glibc/gcc toolchain.
- Static linking requires correctly configuring the build.
