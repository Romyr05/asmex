;
; file: match.asm
; asmex matcher: decides whether a line matches a pattern. Recursive design
; from Kernighan (2007), "A regular expression matcher", in Beautiful Code.
; matchplus and matchquestion are the asmex extensions for + and ?.
;
; STUB. Every routine returns 0 ("no match") so the program links and runs.
; Translate the C in each header comment into assembly.
;
; The matcher is split into one file per owner, so each part can be tested
; on its own (make check-match, check-star, check-plus, check-question):
;   match.asm          match, matchhere
;   matchstar.asm      matchstar
;   matchplus.asm      matchplus
;   matchquestion.asm  matchquestion
; A call to a routine in the same file is fixed when the file is assembled;
; a call to an extern routine is filled in by the linker, which is what lets
; the tests link your routine against C reference versions of the others.
;
; Calling convention for every routine here: cdecl, same as in class.
;   - arguments on the stack: [ebp+8] is the 1st, [ebp+12] the 2nd, ...
;   - result in eax: 1 = match, 0 = no match
;   - the routine must leave ebx, esi, edi, ebp as it found them
;     (push them after the prologue if you use them, pop before leave)
;   - eax, ecx, edx may be changed freely
;   - the caller removes the arguments: add esp, 4*count after the call
; Strings are 0-terminated bytes. The pattern never contains the newline.
;
; Pattern elements: literal char, . (any char), * (zero or more of the
; previous element), + (one or more), ? (zero or one), ^ (start, only as the
; first pattern char), $ (end, only as the last pattern char).
;

%include "asm_io.inc"           ; for dump_regs while debugging, and the
                                ; .note.GNU-stack section on Linux

segment .text
        global  match, matchhere
        extern  matchstar, matchplus, matchquestion   ; one file each, see the top of this file

;------------------------------------------------------------------------------
; int match(char *re, char *text)
;   [ebp+8] = re, [ebp+12] = text
; Searches for re anywhere in text.
;
;   if (re[0] == '^')
;       return matchhere(re+1, text);
;   do {                            /* must look even if text is empty */
;       if (matchhere(re, text))
;           return 1;
;   } while (*text++ != '\0');
;   return 0;
;------------------------------------------------------------------------------
match:
        enter   0,0
        ; TODO
        xor     eax, eax          ; stub: no match
        leave
        ret

;------------------------------------------------------------------------------
; int matchhere(char *re, char *text)
;   [ebp+8] = re, [ebp+12] = text
; Does re match at the very start of text?
;
;   if (re[0] == '\0')
;       return 1;
;   if (re[1] == '*')
;       return matchstar(re[0], re+2, text);
;   /* asmex: the + and ? checks go here, the same shape as the * check */
;   if (re[1] == '+')
;       return matchplus(re[0], re+2, text);
;   if (re[1] == '?')
;       return matchquestion(re[0], re+2, text);
;   if (re[0] == '$' && re[1] == '\0')
;       return *text == '\0';
;   if (*text != '\0' && (re[0] == '.' || re[0] == *text))
;       return matchhere(re+1, text+1);
;   return 0;
;------------------------------------------------------------------------------
matchhere:
        enter   0,0
        ; TODO
        xor     eax, eax          ; stub: no match
        leave
        ret
