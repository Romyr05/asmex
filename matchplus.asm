;
; file: matchplus.asm
; asmex matcher: the + element (one or more), an asmex extension.
; Part of the matcher split across files; see match.asm for the calling
; convention and the pattern elements.
;
; Test it on its own with: make check-plus
;

%include "asm_io.inc"           ; for dump_regs while debugging, and the
                                ; .note.GNU-stack section on Linux

segment .text
        global  matchplus
        extern  matchstar

;------------------------------------------------------------------------------
; int matchplus(int c, char *re, char *text)            (asmex extension)
;   [ebp+8] = c, [ebp+12] = re (the pattern after "c+"), [ebp+16] = text
; Matches c+ (one or more c), then re: one required c, then c*.
;
;   if (*text != '\0' && (*text == c || c == '.'))
;       return matchstar(c, re, text+1);
;   return 0;
;------------------------------------------------------------------------------
matchplus:
        enter   0,0
        mov     edx, [ebp+16]     ; edx = text
        mov     al, [edx]         ; al = *text
        test    al, al
        je      plus_fail         ; empty text: "+" needs at least one
        cmp     al, [ebp+8]       ; *text == c?
        je      plus_star
        cmp     byte [ebp+8], '.' ; c == '.' matches any character
        jne     plus_fail

plus_star:                        ; one required c matched: its c* then re
        lea     eax, [edx+1]      ; the required c is consumed
        push    dword eax         ; 3rd argument: text + 1
        push    dword [ebp+12]    ; 2nd argument: re
        push    dword [ebp+8]     ; 1st argument: c
        call    matchstar
        add     esp, 12           ; caller removes the 3 arguments
        leave
        ret

plus_fail:
        xor     eax, eax          ; no match
        leave
        ret
