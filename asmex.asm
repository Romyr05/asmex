;
; file: asmex.asm
; asmex driver and output: reads the input lines, calls the matcher on each
; line, prints matching lines and the final count.
;
; See docs/TRD.md for the program flow and data layout.
;
; Usage:  ./asmex [-v] [-c] [-n] [-i] PATTERN [FILE]
;   ./asmex 'ca*t' tests/inputs/sample.txt
;   ./asmex -nv 'ca*t' tests/inputs/sample.txt
;   ./asmex 'ca*t' < tests/inputs/sample.txt     (no FILE: standard input)
;   ./asmex 'ca*t'                 type lines, Ctrl-D to finish
; driver.c reads the arguments. If there is a FILE it reopens it as standard
; input, so this file only ever reads standard input. It passes the flags
; and the pattern (lowercased already for -i) to asm_main.
;

%include "asm_io.inc"

%define BUFSIZE 1024            ; bytes per buffer, including the 0 terminator
%define NEWLINE 10
%define EOF     -1              ; what read_char returns at end of input

; Flag bits in asm_main's 1st argument (same values as in driver.c).
%define FLAG_V  1               ; -v: select the lines that do NOT match
%define FLAG_C  2               ; -c: print only "Matches: N", no lines
%define FLAG_N  4               ; -n: print "N:" (line number) before each line
%define FLAG_I  8               ; -i: ignore case

segment .data
matches_msg     db  "Matches: ", 0

segment .bss
        global  count           ; driver.c reads it for the exit status
flags           resd 1          ; flag bits (asm_main's 1st argument)
pattern         resd 1          ; address of the pattern (asm_main's 2nd argument)
line            resb BUFSIZE    ; the current input line, 0-terminated, no newline
lower           resb BUFSIZE    ; -i: lowercase copy of line, what match sees
lineno          resd 1          ; number of the current line, from 1 (for -n)
count           resd 1          ; number of selected lines so far

segment .text
        global  _asm_main
        extern  match           ; int match(char *re, char *text), match.asm

_asm_main:                        ; entry from driver.c: run the whole search, return 0
        enter   0,0               ; setup routine
        pusha

;
; code is put in the text segment, but do not modify the code
; before this comment.
;

        ; asm_main(int flags, char *pattern), from the command line.
        ; pusha above did not move ebp, so [ebp+8] is still the 1st argument.
        mov     eax, [ebp+8]
        mov     [flags], eax
        mov     eax, [ebp+12]     ; keep the pattern's address
        mov     [pattern], eax

next_line:                        ; loop start: read the next input line into line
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


try_match:                        ; a line was read: number it, pick the text to match
        inc     dword [lineno]    ; this line's number (first line = 1)

        ; ebx = the text match sees: the line itself, or with -i its
        ; lowercase copy (driver.c lowercased the pattern already).
        ; match must preserve ebx (cdecl), and pusha saved ours for C.
        mov     ebx, line
        test    dword [flags], FLAG_I
        jz      call_match
        push    dword line        ; 2nd argument: src
        push    dword lower       ; 1st argument: dst
        call    lowercase
        add     esp, 8
        mov     ebx, lower

call_match:                       ; call match(pattern, text): eax = 1 if it matches
        ; match(pattern, text): cdecl, so the arguments are pushed right to left.
        push    ebx               ; 2nd argument: text
        push    dword [pattern]   ; 1st argument: re (the address kept above)
        call    match
        add     esp, 8            ; caller removes the 2 arguments

        ; eax = 1 if the line matches, 0 if not. -v selects the other
        ; lines: xor with 1 turns 1 into 0 and 0 into 1.
        test    dword [flags], FLAG_V
        jz      check_selected
        xor     eax, 1
check_selected:                   ; eax = 1: selected, so count it and print it (unless -c)
        cmp     eax, 0
        je      no_match          ; not selected
        inc     dword [count]     ; one more selected line

        test    dword [flags], FLAG_C
        jnz     no_match          ; -c: count it, print nothing

        test    dword [flags], FLAG_N
        jz      print_line
        mov     eax, [lineno]     ; -n: "12:" before the line
        call    print_int
        mov     eax, ':'
        call    print_char
print_line:                       ; print the original line and a newline
        mov     eax, line         ; the original line, also with -i
        call    print_string
        call    print_nl

no_match:                         ; line done: back to next_line, or to report at EOF
        ; esi = EOF flag saved after read_line. 0 means the line ended at a newline, 
        ; loop again and if esi = 1: go to report
        cmp     esi, 0
        je      next_line
        jmp     report

report:                           ; after the last line: print "Matches: N", return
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
read_line:                        ; read one line of stdin into buf, without the newline
        enter   0,0
        push    ebx               ; cdecl: ebx and edi must be preserved
        push    edi
        mov     edi, [ebp+8]
        xor     ebx, ebx          ; bytes read = 0
        xor     ecx, ecx          ; bytes kept = 0
        xor     edx, edx          ; ended at EOF = 0
read_next:                        ; read one byte: stop at newline/EOF, keep at most 1023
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
read_eof:                         ; input ended: edx = 1, then fall into read_done
        mov     edx, 1
read_done:                        ; 0-terminate buf, return eax = bytes read
        mov     byte [edi+ecx], 0 ; 0 terminator
        mov     eax, ebx
        pop     edi
        pop     ebx
        leave
        ret

;------------------------------------------------------------------------------
; lowercase(char *dst, char *src)
;   [ebp+8] = dst, [ebp+12] = src
; Copies src into dst, 0 terminator included, turning A-Z into a-z (-i).
; Every other byte is copied as it is, as grep -i does with LC_ALL=C.
; Uses:    esi = src, edi = dst, al = current byte
;------------------------------------------------------------------------------
lowercase:                        ; copy src into dst, turning A-Z into a-z
        enter   0,0
        push    esi               ; cdecl: esi and edi must be preserved
        push    edi
        mov     edi, [ebp+8]
        mov     esi, [ebp+12]
lower_next:                       ; load the next byte; if it is A-Z, make it lowercase
        mov     al, [esi]
        cmp     al, 'A'
        jb      lower_store       ; unsigned: below 'A', keep it
        cmp     al, 'Z'
        ja      lower_store       ; above 'Z' (bytes 128-255 too), keep it
        add     al, 'a' - 'A'     ; A-Z -> a-z
lower_store:                      ; store the byte; stop once the 0 terminator is copied
        mov     [edi], al
        inc     esi
        inc     edi
        cmp     al, 0
        jne     lower_next        ; the 0 terminator was copied: done
        pop     edi
        pop     esi
        leave
        ret
