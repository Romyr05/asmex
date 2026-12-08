;
; file: matchquestion.asm
; asmex matcher: the ? element (zero or one), an asmex extension.
; Part of the matcher split across files; see match.asm for the calling
; convention and the pattern elements.
;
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
        mov     edx, [ebp+16]           ; edx = text

        ; if (*text != '\0' && (*text == c || c == '.') && matchhere(re, text+1))
        ;     return 1;
        mov     cl, [edx]               ; cl = *text
        cmp     cl, 0
        je      .without_c              ; end of text: no c to take
        cmp     cl, [ebp+8]             ; *text == c, compared as chars: match.asm
                                        ; passes c zero-extended, C sign-extended
        je      .with_c
        cmp     dword [ebp+8], '.'
        jne     .without_c              ; different char, and c is not .

; .with_c(edx = text): jump target in matchquestion, tries "one c"
.with_c:
        inc     edx                     ; text+1
        push    edx                     ; text+1
        push    dword [ebp+12]          ; re
        call    matchhere
        add     esp, 8                  ; remove the 2 arguments
        cmp     eax, 0
        jne     .done                   ; matched with one c: eax = 1

; .without_c: jump target in matchquestion, eax = matchhere(re, text)
.without_c:
        ; return matchhere(re, text);
        push    dword [ebp+16]          ; text (edx is not kept across calls)
        push    dword [ebp+12]          ; re
        call    matchhere
        add     esp, 8                  ; remove the 2 arguments

; .done(eax = result): jump target in matchquestion, returns
.done:
        leave
        ret
