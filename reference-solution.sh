#!/bin/bash
# Reference solution for: coreutils-5.0 static build (legacy toolchain)
#
# This is the known-good path from clean, unmodified source to a working
# static build. It exists so reviewers can (a) confirm the task is solvable,
# (b) see exactly how hard it is / how many distinct fixes it requires, and
# (c) sanity-check verify.sh against it.
#
# Assumes clean source at /home/peter/coreutils-5.0 (as shipped in the
# Docker image — nothing pre-patched).

set -e
cd /home/peter/coreutils-5.0

echo "=== Step 1: configure ==="
./configure --prefix=/home/peter/result LDFLAGS=-static

echo "=== Step 2: first build attempt (expected to fail on seq) ==="
# BUG 1: src/Makefile has 'seq_LDADD = $(LDADD)' instead of
# 'seq_LDADD = $(LDADD) -lm'. seq.c calls floor(), which lives in libm.
# Every other utility that uses floor() (factor, tail) links -lm correctly —
# seq was simply missed when Makefile.am was written in 2003. Static linking
# requires every symbol resolved at link time, so this bug — invisible for
# 20+ years under dynamic linking — surfaces immediately here.
make || true
sed -i '212s/.*/seq_LDADD = $(LDADD) -lm/' src/Makefile
grep -n "seq_LDADD" src/Makefile   # sanity check: should show "-lm" now

echo "=== Step 3: second build attempt (expected to fail on tee) ==="
# BUG 2: src/tee.c declares its own 'static int tee(...)'. Modern glibc's
# fcntl.h now exposes an unrelated 'tee()' syscall wrapper (added long after
# 2003, for splice-based fd-to-fd copying) with a different signature.
# Two incompatible declarations of the same name -> conflicting types.
# Fix: rename the local helper function (it's static/internal, safe to rename).
make || true
sed -i 's/tee (/tee_files (/g' src/tee.c

echo "=== Step 4: third build attempt (expected to fail on test.c / eaccess) ==="
# BUG 3: src/test.c has '#if HAVE_SETREUID && HAVE_SETREGID' guarding a
# hand-written 'static int eaccess(...)'. In 2003 this condition correctly
# meant "the system has no eaccess(), write our own using setreuid/setregid".
# Modern glibc now provides a public eaccess() regardless of that condition,
# and configure detects HAVE_SETREUID/HAVE_SETREGID as true (they exist) —
# so the code takes the "write our own" branch and collides with glibc's
# own public eaccess(). Fix: rename the local helper (declaration, 3 call
# sites, definition — leaves the untouched #else macro branch alone).
make || true
sed -i '142s/eaccess/test_eaccess/; 638s/eaccess/test_eaccess/; 643s/eaccess/test_eaccess/; 648s/eaccess/test_eaccess/' src/test.c

echo "=== Step 5: final build (expected to succeed) ==="
make

echo "=== Step 6: install ==="
make install

echo "=== Done. Verify with verify.sh ==="
