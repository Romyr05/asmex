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

        ;Read the pattern line into `pattern` (read_line is at the end of this file).
        push    dword pattern

        ; Calling of the function
        call    read_line
        add     esp, 4            ; caller removes the 1 argument

next_line:
        ; Main loop, once per input line: read the next line into `line`.
        push    dword line
        call    read_line
        add     esp, 4            ;  removes the 1 argument

        ; eax = bytes read, edx = 1 if the line ended at EOF.
        ; Keep the EOF flag in esi: match may change edx, but must preserve esi.
        mov     esi, edx

        cmp     edx, 0
        je      try_match         ; ended at a newline: a normal line

        cmp     eax, 0
        je      report            ; EOF and nothing read: no lines left


try_match:
        ; match(pattern, line): cdecl, so the arguments are pushed right to left.
        push    dword line        ; 2nd argument: text
        push    dword pattern     ; 1st argument: re
        call    match
        add     esp, 8            ; caller removes the 2 arguments

        ; eax = 1 if the line matches, 0 if not.
        cmp     eax, 0
        je      no_match

        mov     eax, line         ; print the matching line, then a newline
        call    print_string
        call    print_nl
        inc     dword [count]     ; one more matching line

no_match:
        ; esi = EOF flag saved after read_line. 0 means the line ended at a newline, 
        ; loop again and if esi = 1: go to report
        cmp     esi, 0
        je      next_line
        jmp     report

report:
        ; After the loop: print "Matches: " then the count, e.g. "Matches: 3".
        mov     eax, matches_msg  ; eax = address of the text
        call    print_string
        mov     eax, [count]      ; eax = the number stored at count
        call    print_int
        call    print_nl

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
