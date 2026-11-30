# DEBUG - GLIBC_2.34 not found

Error on the customer's Ubuntu 18.04 VM:

    ./main: /lib/x86_64-linux-gnu/libc.so.6: version `GLIBC_2.34' not found (required by ./main)

## Ranked hypotheses

1. **The binary is dynamically linked against a newer glibc than the VM has.** `file main` on the build machine shows "dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2": net/http pulls in cgo (the DNS resolver), so the binary needs libc at run time. Ubuntu 18.04 ships glibc 2.27, older than the 2.34 the build machine linked against.
2. **The binary was built on a newer OS image than the target supports.** The jenkins playground has a newer glibc than the customer's VM, so any cgo-linked build there inherits a version requirement the customer cannot meet. This is the same root cause seen from the build side, but it points at the build environment, not at the binary's flags.

## Verification (one per hypothesis)

1. On the customer VM: `ldd --version | head -1` (expect 2.27) and `ldd ./main`. Compare with `objdump -T ./main | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -1`, which prints the highest glibc symbol version the binary needs.
2. On the build machine: `ldd --version | head -1` and `file ./main`. A glibc of 2.34 or newer plus "dynamically linked" confirms the requirement comes from the build host.

## Fix

Build a static binary that does not need libc:

    CGO_ENABLED=0 go build -o main main.go

Check with `file main` (should say "statically linked") and `ldd main` (should say "not a dynamic executable"). Copy it to the VM and run it.

## Lesson

A Go binary only runs anywhere if it carries its own dependencies, so build with CGO_ENABLED=0 (or build on the oldest target OS) instead of assuming the target machine has the same libraries as the build machine.
