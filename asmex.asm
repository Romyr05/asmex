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

; Reads the next line of the file
next_line:                        ; loop start: read the next input line into line
        ; Main loop, once per input line: read the next line into `line`.
        push    dword line
        call    read_line         ; Produces eax and edx (how many characters and if EOF)
        add     esp, 4            ;  removes the 1 argument

        ; eax = bytes read, edx = 1 if the line ended at EOF.
        ; Keep the EOF flag in esi: match may change edx, but must preserve esi.
        mov     esi, edx

        cmp     edx, 0
        je      try_match         ; ended at a newline: a normal line

        cmp     eax, 0
        je      report            ; EOF and nothing read: no lines left


; Gets the line ready to be checekd (Checks only -i for now)
try_match:                        ; a line was read: number it, pick the text to match
        inc     dword [lineno]    ; this line's number (first line = 1)

        ; ebx = the text match sees: the line itself, or with -i its
        ; lowercase copy (driver.c lowercased the pattern already).
        ; match must preserve ebx (cdecl), and pusha saved ours for C.
        mov     ebx, line
        test    dword [flags], FLAG_I    ;Check if it has a -i 
        jz      call_match                   ; Go to here if no -i flag

        ; makes lowercase copy of the line and checks that
        push    dword line        ; 2nd argument: src   (used for actual printing)
        push    dword lower       ; 1st argument: dst   (CHecking (made to lwoercase))
        call    lowercase
        add     esp, 8
        mov     ebx, lower

; Checking if this line matches the pattern
call_match:                      
        ; match(pattern, text): cdecl, so the arguments are pushed right to left.
        push    ebx               ; 2nd argument: text
        push    dword [pattern]   ; 1st argument: re (the address kept above)
        call    match
        add     esp, 8            ; caller removes the 2 arguments

        ; eax = 1 if the line matches, 
        ; 0 if not. -v selects the other
        ; lines: xor with 1 turns 1 into 0 and 0 into 1.
        test    dword [flags], FLAG_V
        jz      check_selected          ; if no v
        xor     eax, 1                  ; only runs if v

; counts the line if it was selected and decides how to print it
check_selected:
        ; Not selected (eax = 0)? Skip this line.
        cmp     eax, 0
        je      no_match

        ; Selected: add 1 to the total shown in "Matches: N".
        inc     dword [count]

        ; -c is on? Only count the line, so skip the printing.
        test    dword [flags], FLAG_C
        jnz     no_match

        ; -n is off? Skip the line number and just print the line.
        test    dword [flags], FLAG_N
        jz      print_line

        ; -n is on: print the line number, then ":" (for example "3:").
        mov     eax, [lineno]
        call    print_int
        mov     eax, ':'
        call    print_char

        ; Falls through to print_line, which prints the line itself.

; Prints the selected line, then a newline
print_line:
        ; Always print the original line, even with -i (not the lowercase copy).
        mov     eax, line
        call    print_string
        call    print_nl

; Done with this line: go read the next one, or finish if it was the last
no_match:
        ; esi = the EOF flag saved in next_line.
        ; 0: the line ended at a newline, so there may be more lines.
        cmp     esi, 0
        je      next_line

        ; 1: the input ended with this line, so print the total.
        jmp     report

; Prints the total, for example "Matches: 3", then returns to driver.c
report:
        ; Print the text "Matches: ".
        mov     eax, matches_msg  ; eax = address of the text
        call    print_string

        ; Print the number of selected lines, then a newline.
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



; SAME AS THE LABS 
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
        ; Set up the function and save the registers cdecl says to preserve.
        enter   0,0
        push    ebx
        push    edi

        ; edi = the buffer to fill.
        mov     edi, [ebp+8]

        ; Start everything at 0 (xor of a register with itself gives 0).
        xor     ebx, ebx          ; bytes read
        xor     ecx, ecx          ; bytes kept
        xor     edx, edx          ; ended at EOF? 0 = no

; Reads one character at a time until a newline or the end of the input
read_next:
        ; Read one character: eax = byte (0..255), or -1 at EOF.
        call    read_char

        ; Newline? The line is complete.
        cmp     eax, NEWLINE
        je      read_done

        ; End of the input? Compare all of eax: byte 0xFF is 255, not -1.
        cmp     eax, EOF
        je      read_eof

        ; A normal character: count it as read.
        inc     ebx

        ; Drop this character and read the next. Buffer(1023)
        cmp     ecx, BUFSIZE-1
        jae     read_next

        ; Room left: store the character in the buffer, then read the next.
        mov     [edi+ecx], al
        inc     ecx
        jmp     read_next

; The input ended: remember that, then fall into read_done
read_eof:
        mov     edx, 1

; Finishes the line and returns to the caller
read_done:
        ; Put a 0 after the last character to mark the end of the text.
        mov     byte [edi+ecx], 0

        ; Return value: eax = bytes read (edx is already set).
        mov     eax, ebx

        ; Restore the saved registers in reverse order and return.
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
lowercase:
        ; Set up the function and save the registers cdecl says to preserve.
        enter   0,0
        push    esi
        push    edi

        ; edi = where to copy to, esi = where to copy from.
        mov     edi, [ebp+8]
        mov     esi, [ebp+12]

; Takes one character and makes it lowercase if it is A-Z
lower_next:
        ; Load the next character.
        mov     al, [esi]

        ; Not a capital letter (below 'A' or above 'Z')? Keep it as it is.
        cmp     al, 'A'
        jb      lower_store
        cmp     al, 'Z'
        ja      lower_store

        ; A capital letter: add 32 ('a' - 'A') to make it lowercase.
        add     al, 'a' - 'A'

; Stores the character and moves on to the next one
lower_store:
        ; Write the character, then move both addresses forward by 1.
        mov     [edi], al
        inc     esi
        inc     edi

        ; Not the 0 at the end of the text yet? Do the next character.
        cmp     al, 0
        jne     lower_next

        ; Restore the saved registers in reverse order and return.
        pop     edi
        pop     esi
        leave
        ret
