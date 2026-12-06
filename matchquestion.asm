;
; file: matchquestion.asm
; asmex matcher: the ? element (zero or one), an asmex extension.
; Part of the matcher split across files; see match.asm for the calling
; convention and the pattern elements.
;
; STUB. Returns 0 ("no match") so the program links and runs.
; Translate the C in the header comment into assembly.
; Test it on its own with: make check-question
;

%include "asm_io.inc"           ; for dump_regs while debugging, and the
                                ; .note.GNU-stack section on Linux

segment .text
        global  matchquestion
        extern  matchhere

;------------------------------------------------------------------------------
; int matchquestion(int c, char *re, char *text)        (asmex extension)
;   [ebp+8] = c, [ebp+12] = re (the pattern after "c?"), [ebp+16] = text
; Matches c? (zero or one c), then re. Tries "one c" first, then "no c".
;
;   if (*text != '\0' && (*text == c || c == '.') && matchhere(re, text+1))
;       return 1;
;   return matchhere(re, text);
;------------------------------------------------------------------------------
matchquestion:
        enter   0,0
        ; TODO
        xor     eax, eax          ; stub: no match
        leave
        ret
