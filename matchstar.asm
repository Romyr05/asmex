;
; file: matchstar.asm
; asmex matcher: the * element (zero or more).
; Part of the matcher split across files; see match.asm for the calling
; convention and the pattern elements.
;
; STUB. Returns 0 ("no match") so the program links and runs.
; Translate the C in the header comment into assembly.
; Test it on its own with: make check-star
;

%include "asm_io.inc"           ; for dump_regs while debugging, and the
                                ; .note.GNU-stack section on Linux

segment .text
        global  matchstar
        extern  matchhere

;------------------------------------------------------------------------------
; int matchstar(int c, char *re, char *text)
;   [ebp+8] = c, [ebp+12] = re (the pattern after "c*"), [ebp+16] = text
; Matches c* (zero or more c, where c == '.' means any char), then re.
;
;   do {                            /* a * matches zero or more instances */
;       if (matchhere(re, text))
;           return 1;
;   } while (*text != '\0' && (*text++ == c || c == '.'));
;   return 0;
;------------------------------------------------------------------------------
matchstar:
        enter   0,0
        ; TODO
        xor     eax, eax          ; stub: no match
        leave
        ret
