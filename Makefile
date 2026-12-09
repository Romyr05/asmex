# asmex build. Adapted from the CMSC 131 bootcamp Makefile (block 8 bundle):
# the platform detection and flags are unchanged, the PROG= machinery is
# replaced by a fixed list of modules (the lab 3 multi-module pattern).
#
# Usage:
#   make              build asmex
#   make run PATTERN='ca*t'
#                     build, then run it on typed lines (Ctrl-D ends)
#   make check        build, then run ./run_tests.sh (and, on Linux/WSL,
#                     the contract test, see check-contract below)
#   make clean        delete build output
#
# Per-part tests (Linux/WSL): your part in assembly, everything else from the
# C reference in tests/ref/, run on the same cases as make check. Each one
# passes on its own, without waiting for the other parts.
#   make check-ref       all-C reference (sanity check: must always pass)
#   make check-driver    asmex.asm         (driver and output)
#   make check-match     match.asm         (match, matchhere)
#   make check-star      matchstar.asm     (matchstar)
#   make check-plus      matchplus.asm     (matchplus)
#   make check-question  matchquestion.asm (matchquestion)
#
# cdecl contract test (Linux/WSL): calls every matcher routine in assembly
# through tests/contract/shim.asm and fails if one changes ebx, esi, edi or
# ebp, unbalances the stack, or writes to its strings.
#   make check-contract
#
# On Windows the binary is called mingw32-make; Block 1 aliases it to make.

# Windows sets OS=Windows_NT, but a make built for MSYS2 or Cygwin reports OS
# as empty, so uname is asked as well before falling back to the Linux branch.
UNAME := $(shell uname -s 2>/dev/null)

ifeq ($(OS),Windows_NT)
  PLATFORM := windows
else ifneq (,$(findstring MINGW,$(UNAME)))
  PLATFORM := windows
else ifneq (,$(findstring MSYS,$(UNAME)))
  PLATFORM := windows
else ifneq (,$(findstring CYGWIN,$(UNAME)))
  PLATFORM := windows
else
  PLATFORM := $(UNAME)
endif

NASM := nasm
CC   := gcc

ifeq ($(PLATFORM),windows)
  # COFF objects, and a console (not windowed) program.
  ASFLAGS := -f win32
  LDFLAGS := -Wl,-subsystem,console
  EXE     := .exe
else
  # ELF objects. -d ELF_TYPE makes asm_io.inc/asm_io.asm drop the leading
  # underscore Windows C uses. -no-pie: the course's absolute addressing
  # cannot be linked as a position-independent executable.
  ASFLAGS := -f elf32 -d ELF_TYPE
  LDFLAGS := -no-pie
  EXE     :=
endif

CFLAGS := -m32

BIN  := asmex$(EXE)
OBJS := asmex.obj match.obj matchstar.obj matchplus.obj matchquestion.obj \
        asm_io.obj driver.o

all: $(BIN)

$(BIN): $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

%.obj: %.asm asm_io.inc
	$(NASM) $(ASFLAGS) $< -o $@

driver.o: driver.c cdecl.h
	$(CC) $(CFLAGS) -c $< -o $@

# $(value PATTERN): the text exactly as given, so make does not expand a $
# in it (as in PATTERN='end$').
run: $(BIN)
	./$(BIN) '$(value PATTERN)'

# On Linux/WSL, make check also runs the contract test after the output
# tests. It calls the routines by their ELF names, so not on Windows.
ifeq ($(PLATFORM),windows)
check: $(BIN)
	bash ./run_tests.sh
else
check: $(BIN) asmex-contract
	bash ./run_tests.sh
	./asmex-contract
endif

# Per-part tests. Each test program = the C reference (weak symbols) + at most
# one .asm file, whose routines override the C ones of the same name.
REF  := asm_io.obj driver.o tests/ref/ref_match.o tests/ref/ref_driver.o
PART := asmex-ref asmex-driver asmex-match asmex-star asmex-plus asmex-question

tests/ref/%.o: tests/ref/%.c
	$(CC) $(CFLAGS) -c $< -o $@

asmex-ref:                         $(REF)
asmex-driver:   asmex.obj          $(REF)
asmex-match:    match.obj          $(REF)
asmex-star:     matchstar.obj      $(REF)
asmex-plus:     matchplus.obj      $(REF)
asmex-question: matchquestion.obj  $(REF)
$(PART):
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

CHECKS := $(PART:asmex-%=check-%)
$(CHECKS): check-%: asmex-%
	BIN=./$< bash ./run_tests.sh

# Contract test: the real matcher objects, no C reference.
CONTRACT := tests/contract/shim.obj tests/contract/contract.o \
            match.obj matchstar.obj matchplus.obj matchquestion.obj asm_io.obj

tests/contract/shim.obj: tests/contract/shim.asm
	$(NASM) $(ASFLAGS) $< -o $@

tests/contract/contract.o: tests/contract/contract.c
	$(CC) $(CFLAGS) -c $< -o $@

asmex-contract: $(CONTRACT)
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

check-contract: asmex-contract
	./asmex-contract

# Removes only what this Makefile generates.
clean:
	rm -f $(BIN) $(PART) asmex-contract *.obj *.o tests/ref/*.o \
	      tests/contract/*.o tests/contract/*.obj .asmex.out

.PHONY: all run check clean $(CHECKS) check-contract
