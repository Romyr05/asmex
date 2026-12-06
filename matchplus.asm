;
; file: matchplus.asm
; asmex matcher: the + element (one or more), an asmex extension.
; Part of the matcher split across files; see match.asm for the calling
; convention and the pattern elements.
;
; STUB. Returns 0 ("no match") so the program links and runs.
; Translate the C in the header comment into assembly.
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
        ; TODO
        xor     eax, eax          ; stub: no match
        leave
        ret
