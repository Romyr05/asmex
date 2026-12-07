;
; file: match.asm
; asmex matcher: decides whether a line matches a pattern. Recursive design
; from Kernighan (2007), "A regular expression matcher", in Beautiful Code.
; matchplus and matchquestion are the asmex extensions for + and ?.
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
        ; save callee-saved registers
        push    esi
        push    edi
        mov     esi, [ebp+8]            ; esi = re
        mov     edi, [ebp+12]           ; edi = text

        ; if (re[0] == '^') return matchhere(re+1, text);
        cmp     byte [esi], '^'
        jne     .try_each_position      ; no ^: try every position
        inc     esi                     ; re+1, skip the ^
        push    edi                     ; text
        push    esi                     ; re+1
        call    matchhere
        add     esp, 8                  ; remove the 2 arguments
        jmp     .done                   ; eax = matchhere's result

; .try_each_position(esi = re, edi = text): jump target in match, eax = result
.try_each_position:
        ; do { if (matchhere(re, text)) return 1; } while (*text++ != '\0');
        push    edi                     ; text
        push    esi                     ; re
        call    matchhere
        add     esp, 8                  ; remove the 2 arguments
        cmp     eax, 0
        jne     .done                   ; matched here: eax = 1
        mov     cl, [edi]               ; cl = *text, read before text++
        inc     edi                     ; text++
        cmp     cl, 0
        jne     .try_each_position      ; not past the end: try the next position

        ; return 0;
        mov     eax, 0                  ; tried every position, no match

; .done(eax = result): jump target in match, restores esi, edi and returns
.done:
        ; restore callee-saved registers
        pop     edi
        pop     esi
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
        ; save callee-saved registers
        push    esi
        push    edi
        mov     esi, [ebp+8]            ; esi = re
        mov     edi, [ebp+12]           ; edi = text

        ; if (re[0] == '\0') return 1;
        mov     eax, 1
        cmp     byte [esi], 0
        je      .done                   ; end of pattern: everything matched

        ; if (re[1] == '*'), '+' or '?': hand off to that routine
        cmp     byte [esi+1], '*'
        je      .star
        cmp     byte [esi+1], '+'
        je      .plus
        cmp     byte [esi+1], '?'
        je      .question

        ; if (re[0] == '$' && re[1] == '\0') return *text == '\0';
        cmp     byte [esi], '$'
        jne     .one_char               ; not $: a plain char
        cmp     byte [esi+1], 0
        jne     .one_char               ; $ not last: a literal $
        mov     eax, 0
        cmp     byte [edi], 0
        jne     .done                   ; text left: 0
        mov     eax, 1                  ; at end of text: 1
        jmp     .done

; .one_char(esi = re, edi = text): jump target in matchhere, eax = result
.one_char:
        ; if (*text != '\0' && (re[0] == '.' || re[0] == *text))
        ;     return matchhere(re+1, text+1);
        ; return 0;
        mov     eax, 0                  ; result if any check fails
        mov     cl, [edi]               ; cl = *text
        cmp     cl, 0
        je      .done                   ; end of text: 0
        cmp     byte [esi], '.'
        je      .next_char              ; . matches any char
        cmp     byte [esi], cl
        jne     .done                   ; different char: 0

; .next_char(esi = re, edi = text): jump target in matchhere, eax = matchhere(re+1, text+1)
.next_char:
        ; return matchhere(re+1, text+1);
        inc     edi                     ; text+1
        inc     esi                     ; re+1
        push    edi                     ; text+1
        push    esi                     ; re+1
        call    matchhere
        add     esp, 8                  ; remove the 2 arguments
        jmp     .done                   ; eax = matchhere's result

; .star(esi = re, edi = text): jump target in matchhere, eax = matchstar(re[0], re+2, text)
.star:
        ; return matchstar(re[0], re+2, text);
        push    edi                     ; text
        lea     eax, [esi+2]            ; eax = re+2, the pattern after "c*"
        push    eax                     ; re+2
        movzx   eax, byte [esi]         ; eax = re[0], the char c as an int
        push    eax                     ; re[0]
        call    matchstar
        add     esp, 12                 ; remove the 3 arguments
        jmp     .done                   ; eax = matchstar's result

; .plus(esi = re, edi = text): jump target in matchhere, eax = matchplus(re[0], re+2, text)
.plus:
        ; return matchplus(re[0], re+2, text);
        push    edi                     ; text
        lea     eax, [esi+2]            ; eax = re+2, the pattern after "c+"
        push    eax                     ; re+2
        movzx   eax, byte [esi]         ; eax = re[0], the char c as an int
        push    eax                     ; re[0]
        call    matchplus
        add     esp, 12                 ; remove the 3 arguments
        jmp     .done                   ; eax = matchplus's result

; .question(esi = re, edi = text): jump target in matchhere, eax = matchquestion(re[0], re+2, text)
.question:
        ; return matchquestion(re[0], re+2, text);
        push    edi                     ; text
        lea     eax, [esi+2]            ; eax = re+2, the pattern after "c?"
        push    eax                     ; re+2
        movzx   eax, byte [esi]         ; eax = re[0], the char c as an int
        push    eax                     ; re[0]
        call    matchquestion
        add     esp, 12                 ; remove the 3 arguments
        ; fall through to .done: eax = matchquestion's result

; .done(eax = result): jump target in matchhere, restores esi, edi and returns
.done:
        ; restore callee-saved registers
        pop     edi
        pop     esi
        leave
        ret
