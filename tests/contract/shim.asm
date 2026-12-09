;
; file: tests/contract/shim.asm
; Calls one matcher routine with known values ("sentinels") in the registers
; cdecl says the callee must preserve, then reports which ones it changed.
; Used only by the contract test (make check-contract, tests/contract/contract.c).
;
; C cannot set ebx, esi, edi or ebp to chosen values before a call, so this
; part has to be assembly. See docs/TRD.md section 8.
;
; int contract_call(void *fn, int a, int b, int c)
;   Calls fn(a, b, c) and returns a bit set of cdecl violations, 0 if none:
;     1 = ebx changed, 2 = esi changed, 4 = edi changed, 8 = ebp changed,
;     16 = esp not back where it was after the call (stack unbalanced)
;   fn's own result (eax) is stored in contract_result.
;   Every routine gets three arguments. A two-argument routine (match,
;   matchhere) never reads the third, and the caller removes all three, so
;   passing one extra is harmless in cdecl.
;

%ifdef ELF_TYPE
  section .note.GNU-stack noalloc noexec nowrite progbits
%endif

%define S_EBX 0x0B0B0B0B        ; sentinels: values no routine computes by accident
%define S_ESI 0x05050505
%define S_EDI 0x0D0D0D0D
%define S_EBP 0x0E0E0E0E

segment .bss
fn_addr         resd 1          ; routine to call
esp_before      resd 1          ; esp right before the call
ebp_saved       resd 1          ; this routine's own ebp, while ebp holds S_EBP

segment .data
        global  contract_result
contract_result dd  0           ; eax returned by the routine

segment .text
        global  contract_call

contract_call:
        push    ebp
        mov     ebp, esp
        push    ebx               ; we preserve them too: C is our caller
        push    esi
        push    edi

        mov     eax, [ebp+8]
        mov     [fn_addr], eax
        push    dword [ebp+20]    ; c
        push    dword [ebp+16]    ; b
        push    dword [ebp+12]    ; a
        mov     [esp_before], esp
        mov     [ebp_saved], ebp

        mov     ebx, S_EBX
        mov     esi, S_ESI
        mov     edi, S_EDI
        mov     ebp, S_EBP
        call    [fn_addr]

        ; Compare each register with its sentinel. ecx collects the bits;
        ; the routine was allowed to change ecx, so it is free to use now.
        xor     ecx, ecx
        cmp     ebx, S_EBX
        je      .esi_ok
        or      ecx, 1
.esi_ok:
        cmp     esi, S_ESI
        je      .edi_ok
        or      ecx, 2
.edi_ok:
        cmp     edi, S_EDI
        je      .ebp_ok
        or      ecx, 4
.ebp_ok:
        cmp     ebp, S_EBP
        je      .esp_ok
        or      ecx, 8
.esp_ok:
        cmp     esp, [esp_before]
        je      .done
        or      ecx, 16
.done:
        mov     [contract_result], eax
        ; Restore our own frame from saved copies, so a broken routine
        ; cannot crash the test: it is reported instead.
        mov     ebp, [ebp_saved]
        mov     esp, [esp_before]
        add     esp, 12           ; remove the 3 arguments
        mov     eax, ecx
        pop     edi
        pop     esi
        pop     ebx
        pop     ebp
        ret
