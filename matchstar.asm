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
        
        push    ebx
        push    esi
        push    edi

        mov     ebx, [ebp+8]       ; c
        mov     esi, [ebp+12]      ; re
        mov     edi, [ebp+16]      ; current text position

.try_position:
        push    edi                ; matchhere(re, text)
        push    esi
        call    matchhere
        add     esp, 8
        test    eax, eax
        jnz     .matched

        mov     al, [edi]
        test    al, al
        jz      .no_match          ; don't consume the null terminator
        cmp     ebx, '.'
        je      .consume
        cmp     al, bl
        jne     .no_match

.consume:
        inc     edi
        jmp     .try_position

.matched:
        mov     eax, 1
        jmp     .done

.no_match:
        xor     eax, eax

.done:
        pop     edi
        pop     esi
        pop     ebx
        leave
        ret
