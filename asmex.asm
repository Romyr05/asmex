;
; file: asmex.asm
; asmex driver and output: reads the pattern and the input lines, calls the
; matcher on each line, prints matching lines and the final count.
;
; STUB. Assembles, links and runs, but does nothing yet. Fill in the TODO
; steps below. See docs/TRD.md for the program flow and data layout.
;
; Usage:  first input line = pattern, every later line = text to search.
;   ./asmex                      type pattern, then lines, Ctrl-D to finish
;   printf 'ca*t\n' | cat - tests/inputs/sample.txt | ./asmex
;   ./asmex < search.txt         (any file whose first line is the pattern;
;                                 docs/USER_GUIDE.md shows how to make one)
;

%include "asm_io.inc"

%define BUFSIZE 1024            ; bytes per buffer, including the 0 terminator
%define NEWLINE 10
%define EOF     -1              ; what read_char returns at end of input

segment .data
matches_msg     db  "Matches: ", 0

segment .bss
pattern         resb BUFSIZE    ; the pattern, 0-terminated, no newline
line            resb BUFSIZE    ; the current input line, 0-terminated, no newline
count           resd 1          ; number of matching lines so far

segment .text
        global  _asm_main
        extern  match           ; int match(char *re, char *text), match.asm

_asm_main:
        enter   0,0               ; setup routine
        pusha

;
; code is put in the text segment, but do not modify the code
; before this comment.
;

        ; TODO 1. Read the pattern line into `pattern`.
        ;   Loop: call read_char (byte comes back in eax).
        ;     eax == NEWLINE or eax == EOF  -> stop
        ;     otherwise store al, advance, but never past BUFSIZE-1 bytes
        ;     (extra bytes are read and dropped: that is the truncation).
        ;   Store a 0 terminator after the last byte.
        ;   Remember whether EOF was hit: no input lines means "Matches: 0".
        ;   Tip: steps 1 and 2 read a line the same way, so one helper
        ;   routine (e.g. read_line(buf) returning a flag for EOF) can serve both.

        ; TODO 2. Main loop: read the next line into `line` (same rules as 1).
        ;   Stop when EOF is hit with no bytes read on that line.
        ;   A last line with bytes but no trailing newline must still be
        ;   matched (tests/inputs/notrailing.txt checks this).

        ; TODO 3. Call the matcher (cdecl: push args right to left).
        ;       push    dword line
        ;       push    dword pattern
        ;       call    match
        ;       add     esp, 8          ; caller removes the 2 arguments
        ;   eax != 0 -> print the line (mov eax, line / call print_string /
        ;               call print_nl) and add 1 to [count].
        ;   Then go back to TODO 2.

        ; TODO 4. After the loop: print "Matches: " then the count.
        ;       mov     eax, matches_msg
        ;       call    print_string
        ;       mov     eax, [count]
        ;       call    print_int
        ;       call    print_nl

;
; return to C driver. Do not modify the code
; after this comment.
;
        popa
        mov     eax, 0            ; return back to C
        leave
        ret

;------------------------------------------------------------------------------
; read_line(char *buf)
;   [ebp+8] = buf
; Reads one line from standard input into buf, without the newline, and
; stores a 0 after the last kept byte. Keeps at most BUFSIZE-1 bytes; the
; rest of a longer line is read and dropped (FR6).
; Returns: eax = number of bytes read (kept or dropped)
;          edx = 1 if the line ended at end of input, 0 if at a newline
; Uses:    edi = buf, ecx = bytes kept, ebx = bytes read
;          (read_char preserves every register except eax)
;------------------------------------------------------------------------------
read_line:
        enter   0,0
        push    ebx               ; cdecl: ebx and edi must be preserved
        push    edi
        mov     edi, [ebp+8]
        xor     ebx, ebx          ; bytes read = 0
        xor     ecx, ecx          ; bytes kept = 0
        xor     edx, edx          ; ended at EOF = 0
read_next:
        call    read_char         ; eax = byte (0..255), or -1 at EOF
        cmp     eax, NEWLINE
        je      read_done
        cmp     eax, EOF          ; all of eax: byte 0xFF is 255, not -1
        je      read_eof
        inc     ebx
        cmp     ecx, BUFSIZE-1
        jae     read_next         ; buffer full: drop this byte
        mov     [edi+ecx], al
        inc     ecx
        jmp     read_next
read_eof:
        mov     edx, 1
read_done:
        mov     byte [edi+ecx], 0 ; 0 terminator
        mov     eax, ebx
        pop     edi
        pop     ebx
        leave
        ret
