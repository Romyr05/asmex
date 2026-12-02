# asmex build. Adapted from the CMSC 131 bootcamp Makefile (block 8 bundle):
# the platform detection and flags are unchanged, the PROG= machinery is
# replaced by a fixed list of modules (the lab 3 multi-module pattern).
#
# Usage:
#   make              build asmex
#   make run          build, then run it (type the pattern, then lines; Ctrl-D ends)
#   make check        build, then run ./run_tests.sh
#   make clean        delete build output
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
OBJS := asmex.obj match.obj asm_io.obj driver.o

all: $(BIN)

$(BIN): $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

%.obj: %.asm asm_io.inc
	$(NASM) $(ASFLAGS) $< -o $@

driver.o: driver.c cdecl.h
	$(CC) $(CFLAGS) -c $< -o $@

run: $(BIN)
	./$(BIN)

check: $(BIN)
	bash ./run_tests.sh

# Removes only what this Makefile generates.
clean:
	rm -f $(BIN) *.obj *.o .asmex.out

.PHONY: all run check clean
