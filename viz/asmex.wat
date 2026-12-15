;; Made by viz/build.mjs from the .asm files. Do not edit by hand.
(module
  (import "env" "read_char" (func $read_char (result i32)))
  (import "env" "print_int" (func $print_int))
  (import "env" "print_char" (func $print_char))
  (import "env" "print_string" (func $print_string))
  (import "env" "print_nl" (func $print_nl))
  (memory (export "memory") 1 1)
  (global $eax (export "eax") (mut i32) (i32.const 0))
  (global $ecx (export "ecx") (mut i32) (i32.const 0))
  (global $edx (export "edx") (mut i32) (i32.const 0))
  (global $ebx (export "ebx") (mut i32) (i32.const 0))
  (global $esp (export "esp") (mut i32) (i32.const 0))
  (global $ebp (export "ebp") (mut i32) (i32.const 0))
  (global $esi (export "esi") (mut i32) (i32.const 0))
  (global $edi (export "edi") (mut i32) (i32.const 0))
  (global $eip (export "eip") (mut i32) (i32.const 0))
  (global $zf (export "zf") (mut i32) (i32.const 0))
  (global $cf (export "cf") (mut i32) (i32.const 0))
  (data (i32.const 4096) "\4d")
  (data (i32.const 4097) "\61")
  (data (i32.const 4098) "\74")
  (data (i32.const 4099) "\63")
  (data (i32.const 4100) "\68")
  (data (i32.const 4101) "\65")
  (data (i32.const 4102) "\73")
  (data (i32.const 4103) "\3a")
  (data (i32.const 4104) "\20")
  (data (i32.const 4105) "\00")

  (func $push (param $v i32)
    (global.set $esp (i32.sub (global.get $esp) (i32.const 4)))
    (i32.store (global.get $esp) (local.get $v)))
  (func $pop (result i32)
    (i32.load (global.get $esp))
    (global.set $esp (i32.add (global.get $esp) (i32.const 4))))

  ;; asmex.asm:47   enter 0,0
  (func $i0
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; asmex.asm:48   pusha
  (func $i1 (local $a i32)
    (local.set $a (global.get $esp))
    (call $push (global.get $eax))
    (call $push (global.get $ecx))
    (call $push (global.get $edx))
    (call $push (global.get $ebx))
    (call $push (local.get $a))
    (call $push (global.get $ebp))
    (call $push (global.get $esi))
    (call $push (global.get $edi)))

  ;; asmex.asm:57   mov eax, [ebp+8]
  (func $i2
    (global.set $eax (i32.load (i32.add (global.get $ebp) (i32.const 8)))))

  ;; asmex.asm:58   mov [flags], eax
  (func $i3
    (i32.store (i32.const 4106) (global.get $eax)))

  ;; asmex.asm:59   mov eax, [ebp+12]
  (func $i4
    (global.set $eax (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; asmex.asm:60   mov [pattern], eax
  (func $i5
    (i32.store (i32.const 4110) (global.get $eax)))

  ;; asmex.asm:65   push dword line
  (func $i6
    (call $push (i32.const 4114)))

  ;; asmex.asm:66   call read_line
  (func $i7
    (call $push (i32.const 8))
    (global.set $eip (i32.const 56)))

  ;; asmex.asm:67   add esp, 4
  (func $i8 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 4))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; asmex.asm:71   mov esi, edx
  (func $i9
    (global.set $esi (global.get $edx)))

  ;; asmex.asm:73   cmp edx, 0
  (func $i10 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $edx))
    (local.set $b (i32.const 0))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:74   je try_match
  (func $i11
    (if (global.get $zf) (then (global.set $eip (i32.const 14)))))

  ;; asmex.asm:76   cmp eax, 0
  (func $i12 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (i32.const 0))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:77   je report
  (func $i13
    (if (global.get $zf) (then (global.set $eip (i32.const 47)))))

  ;; asmex.asm:82   inc dword [lineno]
  (func $i14 (local $r i32)
    (local.set $r (i32.add (i32.load (i32.const 6162)) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (i32.store (i32.const 6162) (local.get $r)))

  ;; asmex.asm:87   mov ebx, line
  (func $i15
    (global.set $ebx (i32.const 4114)))

  ;; asmex.asm:88   test dword [flags], FLAG_I
  (func $i16 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load (i32.const 4106)))
    (local.set $b (i32.const 8))
    (local.set $r (i32.and (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0)))

  ;; asmex.asm:89   jz call_match
  (func $i17
    (if (global.get $zf) (then (global.set $eip (i32.const 23)))))

  ;; asmex.asm:92   push dword line
  (func $i18
    (call $push (i32.const 4114)))

  ;; asmex.asm:93   push dword lower
  (func $i19
    (call $push (i32.const 5138)))

  ;; asmex.asm:94   call lowercase
  (func $i20
    (call $push (i32.const 21))
    (global.set $eip (i32.const 81)))

  ;; asmex.asm:95   add esp, 8
  (func $i21 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; asmex.asm:96   mov ebx, lower
  (func $i22
    (global.set $ebx (i32.const 5138)))

  ;; asmex.asm:101   push ebx
  (func $i23
    (call $push (global.get $ebx)))

  ;; asmex.asm:102   push dword [pattern]
  (func $i24
    (call $push (i32.load (i32.const 4110))))

  ;; asmex.asm:103   call match
  (func $i25
    (call $push (i32.const 26))
    (global.set $eip (i32.const 101)))

  ;; asmex.asm:104   add esp, 8
  (func $i26 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; asmex.asm:109   test dword [flags], FLAG_V
  (func $i27 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load (i32.const 4106)))
    (local.set $b (i32.const 1))
    (local.set $r (i32.and (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0)))

  ;; asmex.asm:110   jz check_selected
  (func $i28
    (if (global.get $zf) (then (global.set $eip (i32.const 30)))))

  ;; asmex.asm:111   xor eax, 1
  (func $i29 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (i32.const 1))
    (local.set $r (i32.xor (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0))
    (global.set $eax (local.get $r)))

  ;; asmex.asm:116   cmp eax, 0
  (func $i30 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (i32.const 0))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:117   je no_match
  (func $i31
    (if (global.get $zf) (then (global.set $eip (i32.const 44)))))

  ;; asmex.asm:120   inc dword [count]
  (func $i32 (local $r i32)
    (local.set $r (i32.add (i32.load (i32.const 6166)) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (i32.store (i32.const 6166) (local.get $r)))

  ;; asmex.asm:123   test dword [flags], FLAG_C
  (func $i33 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load (i32.const 4106)))
    (local.set $b (i32.const 2))
    (local.set $r (i32.and (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0)))

  ;; asmex.asm:124   jnz no_match
  (func $i34
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 44)))))

  ;; asmex.asm:127   test dword [flags], FLAG_N
  (func $i35 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load (i32.const 4106)))
    (local.set $b (i32.const 4))
    (local.set $r (i32.and (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0)))

  ;; asmex.asm:128   jz print_line
  (func $i36
    (if (global.get $zf) (then (global.set $eip (i32.const 41)))))

  ;; asmex.asm:131   mov eax, [lineno]
  (func $i37
    (global.set $eax (i32.load (i32.const 6162))))

  ;; asmex.asm:132   call print_int
  (func $i38
    (call $print_int))

  ;; asmex.asm:133   mov eax, ':'
  (func $i39
    (global.set $eax (i32.const 58)))

  ;; asmex.asm:134   call print_char
  (func $i40
    (call $print_char))

  ;; asmex.asm:141   mov eax, line
  (func $i41
    (global.set $eax (i32.const 4114)))

  ;; asmex.asm:142   call print_string
  (func $i42
    (call $print_string))

  ;; asmex.asm:143   call print_nl
  (func $i43
    (call $print_nl))

  ;; asmex.asm:149   cmp esi, 0
  (func $i44 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esi))
    (local.set $b (i32.const 0))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:150   je next_line
  (func $i45
    (if (global.get $zf) (then (global.set $eip (i32.const 6)))))

  ;; asmex.asm:153   jmp report
  (func $i46
    (global.set $eip (i32.const 47)))

  ;; asmex.asm:158   mov eax, matches_msg
  (func $i47
    (global.set $eax (i32.const 4096)))

  ;; asmex.asm:159   call print_string
  (func $i48
    (call $print_string))

  ;; asmex.asm:162   mov eax, [count]
  (func $i49
    (global.set $eax (i32.load (i32.const 6166))))

  ;; asmex.asm:163   call print_int
  (func $i50
    (call $print_int))

  ;; asmex.asm:164   call print_nl
  (func $i51
    (call $print_nl))

  ;; asmex.asm:170   popa
  (func $i52
    (global.set $edi (call $pop))
    (global.set $esi (call $pop))
    (global.set $ebp (call $pop))
    (drop (call $pop))
    (global.set $ebx (call $pop))
    (global.set $edx (call $pop))
    (global.set $ecx (call $pop))
    (global.set $eax (call $pop)))

  ;; asmex.asm:171   mov eax, 0
  (func $i53
    (global.set $eax (i32.const 0)))

  ;; asmex.asm:172   leave
  (func $i54
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; asmex.asm:173   ret
  (func $i55
    (global.set $eip (call $pop)))

  ;; asmex.asm:191   enter 0,0
  (func $i56
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; asmex.asm:192   push ebx
  (func $i57
    (call $push (global.get $ebx)))

  ;; asmex.asm:193   push edi
  (func $i58
    (call $push (global.get $edi)))

  ;; asmex.asm:196   mov edi, [ebp+8]
  (func $i59
    (global.set $edi (i32.load (i32.add (global.get $ebp) (i32.const 8)))))

  ;; asmex.asm:199   xor ebx, ebx
  (func $i60 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $ebx))
    (local.set $b (global.get $ebx))
    (local.set $r (i32.xor (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0))
    (global.set $ebx (local.get $r)))

  ;; asmex.asm:200   xor ecx, ecx
  (func $i61 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $ecx))
    (local.set $b (global.get $ecx))
    (local.set $r (i32.xor (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0))
    (global.set $ecx (local.get $r)))

  ;; asmex.asm:201   xor edx, edx
  (func $i62 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $edx))
    (local.set $b (global.get $edx))
    (local.set $r (i32.xor (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0))
    (global.set $edx (local.get $r)))

  ;; asmex.asm:206   call read_char
  (func $i63
    (global.set $eax (call $read_char)))

  ;; asmex.asm:209   cmp eax, NEWLINE
  (func $i64 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (i32.const 10))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:210   je read_done
  (func $i65
    (if (global.get $zf) (then (global.set $eip (i32.const 75)))))

  ;; asmex.asm:213   cmp eax, EOF
  (func $i66 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (i32.const -1))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:214   je read_eof
  (func $i67
    (if (global.get $zf) (then (global.set $eip (i32.const 74)))))

  ;; asmex.asm:217   inc ebx
  (func $i68 (local $r i32)
    (local.set $r (i32.add (global.get $ebx) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $ebx (local.get $r)))

  ;; asmex.asm:220   cmp ecx, BUFSIZE-1
  (func $i69 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $ecx))
    (local.set $b (i32.const 1023))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:221   jae read_next
  (func $i70
    (if (i32.eqz (global.get $cf)) (then (global.set $eip (i32.const 63)))))

  ;; asmex.asm:224   mov [edi+ecx], al
  (func $i71
    (i32.store8 (i32.add (global.get $edi) (global.get $ecx)) (i32.and (global.get $eax) (i32.const 255))))

  ;; asmex.asm:225   inc ecx
  (func $i72 (local $r i32)
    (local.set $r (i32.add (global.get $ecx) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $ecx (local.get $r)))

  ;; asmex.asm:226   jmp read_next
  (func $i73
    (global.set $eip (i32.const 63)))

  ;; asmex.asm:230   mov edx, 1
  (func $i74
    (global.set $edx (i32.const 1)))

  ;; asmex.asm:235   mov byte [edi+ecx], 0
  (func $i75
    (i32.store8 (i32.add (global.get $edi) (global.get $ecx)) (i32.const 0)))

  ;; asmex.asm:238   mov eax, ebx
  (func $i76
    (global.set $eax (global.get $ebx)))

  ;; asmex.asm:241   pop edi
  (func $i77
    (global.set $edi (call $pop)))

  ;; asmex.asm:242   pop ebx
  (func $i78
    (global.set $ebx (call $pop)))

  ;; asmex.asm:243   leave
  (func $i79
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; asmex.asm:244   ret
  (func $i80
    (global.set $eip (call $pop)))

  ;; asmex.asm:255   enter 0,0
  (func $i81
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; asmex.asm:256   push esi
  (func $i82
    (call $push (global.get $esi)))

  ;; asmex.asm:257   push edi
  (func $i83
    (call $push (global.get $edi)))

  ;; asmex.asm:260   mov edi, [ebp+8]
  (func $i84
    (global.set $edi (i32.load (i32.add (global.get $ebp) (i32.const 8)))))

  ;; asmex.asm:261   mov esi, [ebp+12]
  (func $i85
    (global.set $esi (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; asmex.asm:266   mov al, [esi]
  (func $i86
    (global.set $eax (i32.or (i32.and (global.get $eax) (i32.const -256)) (i32.load8_u (global.get $esi)))))

  ;; asmex.asm:269   cmp al, 'A'
  (func $i87 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.const 65))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:270   jb lower_store
  (func $i88
    (if (global.get $cf) (then (global.set $eip (i32.const 92)))))

  ;; asmex.asm:271   cmp al, 'Z'
  (func $i89 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.const 90))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:272   ja lower_store
  (func $i90
    (if (i32.eqz (i32.or (global.get $cf) (global.get $zf))) (then (global.set $eip (i32.const 92)))))

  ;; asmex.asm:275   add al, 'a' - 'A'
  (func $i91 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.const 32))
    (local.set $r (i32.and (i32.add (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $eax (i32.or (i32.and (global.get $eax) (i32.const -256)) (local.get $r))))

  ;; asmex.asm:280   mov [edi], al
  (func $i92
    (i32.store8 (global.get $edi) (i32.and (global.get $eax) (i32.const 255))))

  ;; asmex.asm:281   inc esi
  (func $i93 (local $r i32)
    (local.set $r (i32.add (global.get $esi) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $esi (local.get $r)))

  ;; asmex.asm:282   inc edi
  (func $i94 (local $r i32)
    (local.set $r (i32.add (global.get $edi) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $edi (local.get $r)))

  ;; asmex.asm:285   cmp al, 0
  (func $i95 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.const 0))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; asmex.asm:286   jne lower_next
  (func $i96
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 86)))))

  ;; asmex.asm:289   pop edi
  (func $i97
    (global.set $edi (call $pop)))

  ;; asmex.asm:290   pop esi
  (func $i98
    (global.set $esi (call $pop)))

  ;; asmex.asm:291   leave
  (func $i99
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; asmex.asm:292   ret
  (func $i100
    (global.set $eip (call $pop)))

  ;; match.asm:52   enter 0,0
  (func $i101
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; match.asm:54   push esi
  (func $i102
    (call $push (global.get $esi)))

  ;; match.asm:55   push edi
  (func $i103
    (call $push (global.get $edi)))

  ;; match.asm:56   mov esi, [ebp+8]
  (func $i104
    (global.set $esi (i32.load (i32.add (global.get $ebp) (i32.const 8)))))

  ;; match.asm:57   mov edi, [ebp+12]
  (func $i105
    (global.set $edi (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; match.asm:60   cmp byte [esi], '^'
  (func $i106 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (global.get $esi)))
    (local.set $b (i32.const 94))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:61   jne .try_each_position
  (func $i107
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 114)))))

  ;; match.asm:62   inc esi
  (func $i108 (local $r i32)
    (local.set $r (i32.add (global.get $esi) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $esi (local.get $r)))

  ;; match.asm:63   push edi
  (func $i109
    (call $push (global.get $edi)))

  ;; match.asm:64   push esi
  (func $i110
    (call $push (global.get $esi)))

  ;; match.asm:65   call matchhere
  (func $i111
    (call $push (i32.const 112))
    (global.set $eip (i32.const 129)))

  ;; match.asm:66   add esp, 8
  (func $i112 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; match.asm:67   jmp .done
  (func $i113
    (global.set $eip (i32.const 125)))

  ;; match.asm:72   push edi
  (func $i114
    (call $push (global.get $edi)))

  ;; match.asm:73   push esi
  (func $i115
    (call $push (global.get $esi)))

  ;; match.asm:74   call matchhere
  (func $i116
    (call $push (i32.const 117))
    (global.set $eip (i32.const 129)))

  ;; match.asm:75   add esp, 8
  (func $i117 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; match.asm:76   cmp eax, 0
  (func $i118 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (i32.const 0))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:77   jne .done
  (func $i119
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 125)))))

  ;; match.asm:78   mov cl, [edi]
  (func $i120
    (global.set $ecx (i32.or (i32.and (global.get $ecx) (i32.const -256)) (i32.load8_u (global.get $edi)))))

  ;; match.asm:79   inc edi
  (func $i121 (local $r i32)
    (local.set $r (i32.add (global.get $edi) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $edi (local.get $r)))

  ;; match.asm:80   cmp cl, 0
  (func $i122 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $ecx) (i32.const 255)))
    (local.set $b (i32.const 0))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:81   jne .try_each_position
  (func $i123
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 114)))))

  ;; match.asm:84   mov eax, 0
  (func $i124
    (global.set $eax (i32.const 0)))

  ;; match.asm:89   pop edi
  (func $i125
    (global.set $edi (call $pop)))

  ;; match.asm:90   pop esi
  (func $i126
    (global.set $esi (call $pop)))

  ;; match.asm:91   leave
  (func $i127
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; match.asm:92   ret
  (func $i128
    (global.set $eip (call $pop)))

  ;; match.asm:115   enter 0,0
  (func $i129
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; match.asm:117   push esi
  (func $i130
    (call $push (global.get $esi)))

  ;; match.asm:118   push edi
  (func $i131
    (call $push (global.get $edi)))

  ;; match.asm:119   mov esi, [ebp+8]
  (func $i132
    (global.set $esi (i32.load (i32.add (global.get $ebp) (i32.const 8)))))

  ;; match.asm:120   mov edi, [ebp+12]
  (func $i133
    (global.set $edi (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; match.asm:123   mov eax, 1
  (func $i134
    (global.set $eax (i32.const 1)))

  ;; match.asm:124   cmp byte [esi], 0
  (func $i135 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (global.get $esi)))
    (local.set $b (i32.const 0))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:125   je .done
  (func $i136
    (if (global.get $zf) (then (global.set $eip (i32.const 190)))))

  ;; match.asm:128   cmp byte [esi+1], '*'
  (func $i137 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (i32.add (global.get $esi) (i32.const 1))))
    (local.set $b (i32.const 42))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:129   je .star
  (func $i138
    (if (global.get $zf) (then (global.set $eip (i32.const 167)))))

  ;; match.asm:130   cmp byte [esi+1], '+'
  (func $i139 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (i32.add (global.get $esi) (i32.const 1))))
    (local.set $b (i32.const 43))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:131   je .plus
  (func $i140
    (if (global.get $zf) (then (global.set $eip (i32.const 175)))))

  ;; match.asm:132   cmp byte [esi+1], '?'
  (func $i141 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (i32.add (global.get $esi) (i32.const 1))))
    (local.set $b (i32.const 63))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:133   je .question
  (func $i142
    (if (global.get $zf) (then (global.set $eip (i32.const 183)))))

  ;; match.asm:136   cmp byte [esi], '$'
  (func $i143 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (global.get $esi)))
    (local.set $b (i32.const 36))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:137   jne .one_char
  (func $i144
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 152)))))

  ;; match.asm:138   cmp byte [esi+1], 0
  (func $i145 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (i32.add (global.get $esi) (i32.const 1))))
    (local.set $b (i32.const 0))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:139   jne .one_char
  (func $i146
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 152)))))

  ;; match.asm:140   mov eax, 0
  (func $i147
    (global.set $eax (i32.const 0)))

  ;; match.asm:141   cmp byte [edi], 0
  (func $i148 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (global.get $edi)))
    (local.set $b (i32.const 0))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:142   jne .done
  (func $i149
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 190)))))

  ;; match.asm:143   mov eax, 1
  (func $i150
    (global.set $eax (i32.const 1)))

  ;; match.asm:144   jmp .done
  (func $i151
    (global.set $eip (i32.const 190)))

  ;; match.asm:151   mov eax, 0
  (func $i152
    (global.set $eax (i32.const 0)))

  ;; match.asm:152   mov cl, [edi]
  (func $i153
    (global.set $ecx (i32.or (i32.and (global.get $ecx) (i32.const -256)) (i32.load8_u (global.get $edi)))))

  ;; match.asm:153   cmp cl, 0
  (func $i154 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $ecx) (i32.const 255)))
    (local.set $b (i32.const 0))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:154   je .done
  (func $i155
    (if (global.get $zf) (then (global.set $eip (i32.const 190)))))

  ;; match.asm:155   cmp byte [esi], '.'
  (func $i156 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (global.get $esi)))
    (local.set $b (i32.const 46))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:156   je .next_char
  (func $i157
    (if (global.get $zf) (then (global.set $eip (i32.const 160)))))

  ;; match.asm:157   cmp byte [esi], cl
  (func $i158 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (global.get $esi)))
    (local.set $b (i32.and (global.get $ecx) (i32.const 255)))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; match.asm:158   jne .done
  (func $i159
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 190)))))

  ;; match.asm:163   inc edi
  (func $i160 (local $r i32)
    (local.set $r (i32.add (global.get $edi) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $edi (local.get $r)))

  ;; match.asm:164   inc esi
  (func $i161 (local $r i32)
    (local.set $r (i32.add (global.get $esi) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $esi (local.get $r)))

  ;; match.asm:165   push edi
  (func $i162
    (call $push (global.get $edi)))

  ;; match.asm:166   push esi
  (func $i163
    (call $push (global.get $esi)))

  ;; match.asm:167   call matchhere
  (func $i164
    (call $push (i32.const 165))
    (global.set $eip (i32.const 129)))

  ;; match.asm:168   add esp, 8
  (func $i165 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; match.asm:169   jmp .done
  (func $i166
    (global.set $eip (i32.const 190)))

  ;; match.asm:174   push edi
  (func $i167
    (call $push (global.get $edi)))

  ;; match.asm:175   lea eax, [esi+2]
  (func $i168
    (global.set $eax (i32.add (global.get $esi) (i32.const 2))))

  ;; match.asm:176   push eax
  (func $i169
    (call $push (global.get $eax)))

  ;; match.asm:177   movzx eax, byte [esi]
  (func $i170
    (global.set $eax (i32.load8_u (global.get $esi))))

  ;; match.asm:178   push eax
  (func $i171
    (call $push (global.get $eax)))

  ;; match.asm:179   call matchstar
  (func $i172
    (call $push (i32.const 173))
    (global.set $eip (i32.const 194)))

  ;; match.asm:180   add esp, 12
  (func $i173 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 12))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; match.asm:181   jmp .done
  (func $i174
    (global.set $eip (i32.const 190)))

  ;; match.asm:186   push edi
  (func $i175
    (call $push (global.get $edi)))

  ;; match.asm:187   lea eax, [esi+2]
  (func $i176
    (global.set $eax (i32.add (global.get $esi) (i32.const 2))))

  ;; match.asm:188   push eax
  (func $i177
    (call $push (global.get $eax)))

  ;; match.asm:189   movzx eax, byte [esi]
  (func $i178
    (global.set $eax (i32.load8_u (global.get $esi))))

  ;; match.asm:190   push eax
  (func $i179
    (call $push (global.get $eax)))

  ;; match.asm:191   call matchplus
  (func $i180
    (call $push (i32.const 181))
    (global.set $eip (i32.const 224)))

  ;; match.asm:192   add esp, 12
  (func $i181 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 12))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; match.asm:193   jmp .done
  (func $i182
    (global.set $eip (i32.const 190)))

  ;; match.asm:198   push edi
  (func $i183
    (call $push (global.get $edi)))

  ;; match.asm:199   lea eax, [esi+2]
  (func $i184
    (global.set $eax (i32.add (global.get $esi) (i32.const 2))))

  ;; match.asm:200   push eax
  (func $i185
    (call $push (global.get $eax)))

  ;; match.asm:201   movzx eax, byte [esi]
  (func $i186
    (global.set $eax (i32.load8_u (global.get $esi))))

  ;; match.asm:202   push eax
  (func $i187
    (call $push (global.get $eax)))

  ;; match.asm:203   call matchquestion
  (func $i188
    (call $push (i32.const 189))
    (global.set $eip (i32.const 244)))

  ;; match.asm:204   add esp, 12
  (func $i189 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 12))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; match.asm:210   pop edi
  (func $i190
    (global.set $edi (call $pop)))

  ;; match.asm:211   pop esi
  (func $i191
    (global.set $esi (call $pop)))

  ;; match.asm:212   leave
  (func $i192
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; match.asm:213   ret
  (func $i193
    (global.set $eip (call $pop)))

  ;; matchstar.asm:29   enter 0,0
  (func $i194
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; matchstar.asm:31   push ebx
  (func $i195
    (call $push (global.get $ebx)))

  ;; matchstar.asm:32   push esi
  (func $i196
    (call $push (global.get $esi)))

  ;; matchstar.asm:33   push edi
  (func $i197
    (call $push (global.get $edi)))

  ;; matchstar.asm:35   mov ebx, [ebp+8]
  (func $i198
    (global.set $ebx (i32.load (i32.add (global.get $ebp) (i32.const 8)))))

  ;; matchstar.asm:36   mov esi, [ebp+12]
  (func $i199
    (global.set $esi (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; matchstar.asm:37   mov edi, [ebp+16]
  (func $i200
    (global.set $edi (i32.load (i32.add (global.get $ebp) (i32.const 16)))))

  ;; matchstar.asm:40   push edi
  (func $i201
    (call $push (global.get $edi)))

  ;; matchstar.asm:41   push esi
  (func $i202
    (call $push (global.get $esi)))

  ;; matchstar.asm:42   call matchhere
  (func $i203
    (call $push (i32.const 204))
    (global.set $eip (i32.const 129)))

  ;; matchstar.asm:43   add esp, 8
  (func $i204 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; matchstar.asm:44   test eax, eax
  (func $i205 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (global.get $eax))
    (local.set $r (i32.and (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0)))

  ;; matchstar.asm:45   jnz .matched
  (func $i206
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 216)))))

  ;; matchstar.asm:47   mov al, [edi]
  (func $i207
    (global.set $eax (i32.or (i32.and (global.get $eax) (i32.const -256)) (i32.load8_u (global.get $edi)))))

  ;; matchstar.asm:48   test al, al
  (func $i208 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.and (global.get $eax) (i32.const 255)))
    (local.set $r (i32.and (i32.and (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0)))

  ;; matchstar.asm:49   jz .no_match
  (func $i209
    (if (global.get $zf) (then (global.set $eip (i32.const 218)))))

  ;; matchstar.asm:50   cmp ebx, '.'
  (func $i210 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $ebx))
    (local.set $b (i32.const 46))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchstar.asm:51   je .consume
  (func $i211
    (if (global.get $zf) (then (global.set $eip (i32.const 214)))))

  ;; matchstar.asm:52   cmp al, bl
  (func $i212 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.and (global.get $ebx) (i32.const 255)))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchstar.asm:53   jne .no_match
  (func $i213
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 218)))))

  ;; matchstar.asm:56   inc edi
  (func $i214 (local $r i32)
    (local.set $r (i32.add (global.get $edi) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $edi (local.get $r)))

  ;; matchstar.asm:57   jmp .try_position
  (func $i215
    (global.set $eip (i32.const 201)))

  ;; matchstar.asm:60   mov eax, 1
  (func $i216
    (global.set $eax (i32.const 1)))

  ;; matchstar.asm:61   jmp .done
  (func $i217
    (global.set $eip (i32.const 219)))

  ;; matchstar.asm:64   xor eax, eax
  (func $i218 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (global.get $eax))
    (local.set $r (i32.xor (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0))
    (global.set $eax (local.get $r)))

  ;; matchstar.asm:67   pop edi
  (func $i219
    (global.set $edi (call $pop)))

  ;; matchstar.asm:68   pop esi
  (func $i220
    (global.set $esi (call $pop)))

  ;; matchstar.asm:69   pop ebx
  (func $i221
    (global.set $ebx (call $pop)))

  ;; matchstar.asm:70   leave
  (func $i222
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; matchstar.asm:71   ret
  (func $i223
    (global.set $eip (call $pop)))

  ;; matchplus.asm:27   enter 0,0
  (func $i224
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; matchplus.asm:28   mov edx, [ebp+16]
  (func $i225
    (global.set $edx (i32.load (i32.add (global.get $ebp) (i32.const 16)))))

  ;; matchplus.asm:29   mov al, [edx]
  (func $i226
    (global.set $eax (i32.or (i32.and (global.get $eax) (i32.const -256)) (i32.load8_u (global.get $edx)))))

  ;; matchplus.asm:30   test al, al
  (func $i227 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.and (global.get $eax) (i32.const 255)))
    (local.set $r (i32.and (i32.and (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0)))

  ;; matchplus.asm:31   je .fail
  (func $i228
    (if (global.get $zf) (then (global.set $eip (i32.const 241)))))

  ;; matchplus.asm:32   cmp al, [ebp+8]
  (func $i229 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $eax) (i32.const 255)))
    (local.set $b (i32.load8_u (i32.add (global.get $ebp) (i32.const 8))))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchplus.asm:33   je .star
  (func $i230
    (if (global.get $zf) (then (global.set $eip (i32.const 233)))))

  ;; matchplus.asm:34   cmp byte [ebp+8], '.'
  (func $i231 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load8_u (i32.add (global.get $ebp) (i32.const 8))))
    (local.set $b (i32.const 46))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchplus.asm:35   jne .fail
  (func $i232
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 241)))))

  ;; matchplus.asm:38   lea eax, [edx+1]
  (func $i233
    (global.set $eax (i32.add (global.get $edx) (i32.const 1))))

  ;; matchplus.asm:39   push dword eax
  (func $i234
    (call $push (global.get $eax)))

  ;; matchplus.asm:40   push dword [ebp+12]
  (func $i235
    (call $push (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; matchplus.asm:41   push dword [ebp+8]
  (func $i236
    (call $push (i32.load (i32.add (global.get $ebp) (i32.const 8)))))

  ;; matchplus.asm:42   call matchstar
  (func $i237
    (call $push (i32.const 238))
    (global.set $eip (i32.const 194)))

  ;; matchplus.asm:43   add esp, 12
  (func $i238 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 12))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; matchplus.asm:44   leave
  (func $i239
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; matchplus.asm:45   ret
  (func $i240
    (global.set $eip (call $pop)))

  ;; matchplus.asm:48   xor eax, eax
  (func $i241 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (global.get $eax))
    (local.set $r (i32.xor (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.const 0))
    (global.set $eax (local.get $r)))

  ;; matchplus.asm:49   leave
  (func $i242
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; matchplus.asm:50   ret
  (func $i243
    (global.set $eip (call $pop)))

  ;; matchquestion.asm:27   enter 0,0
  (func $i244
    (call $push (global.get $ebp))
    (global.set $ebp (global.get $esp)))

  ;; matchquestion.asm:28   mov edx, [ebp+16]
  (func $i245
    (global.set $edx (i32.load (i32.add (global.get $ebp) (i32.const 16)))))

  ;; matchquestion.asm:32   mov cl, [edx]
  (func $i246
    (global.set $ecx (i32.or (i32.and (global.get $ecx) (i32.const -256)) (i32.load8_u (global.get $edx)))))

  ;; matchquestion.asm:33   cmp cl, 0
  (func $i247 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $ecx) (i32.const 255)))
    (local.set $b (i32.const 0))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchquestion.asm:34   je .without_c
  (func $i248
    (if (global.get $zf) (then (global.set $eip (i32.const 260)))))

  ;; matchquestion.asm:35   cmp cl, [ebp+8]
  (func $i249 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.and (global.get $ecx) (i32.const 255)))
    (local.set $b (i32.load8_u (i32.add (global.get $ebp) (i32.const 8))))
    (local.set $r (i32.and (i32.sub (local.get $a) (local.get $b)) (i32.const 255)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchquestion.asm:37   je .with_c
  (func $i250
    (if (global.get $zf) (then (global.set $eip (i32.const 253)))))

  ;; matchquestion.asm:38   cmp dword [ebp+8], '.'
  (func $i251 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (i32.load (i32.add (global.get $ebp) (i32.const 8))))
    (local.set $b (i32.const 46))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchquestion.asm:39   jne .without_c
  (func $i252
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 260)))))

  ;; matchquestion.asm:43   inc edx
  (func $i253 (local $r i32)
    (local.set $r (i32.add (global.get $edx) (i32.const 1)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $edx (local.get $r)))

  ;; matchquestion.asm:44   push edx
  (func $i254
    (call $push (global.get $edx)))

  ;; matchquestion.asm:45   push dword [ebp+12]
  (func $i255
    (call $push (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; matchquestion.asm:46   call matchhere
  (func $i256
    (call $push (i32.const 257))
    (global.set $eip (i32.const 129)))

  ;; matchquestion.asm:47   add esp, 8
  (func $i257 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; matchquestion.asm:48   cmp eax, 0
  (func $i258 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $eax))
    (local.set $b (i32.const 0))
    (local.set $r (i32.sub (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $a) (local.get $b))))

  ;; matchquestion.asm:49   jne .done
  (func $i259
    (if (i32.eqz (global.get $zf)) (then (global.set $eip (i32.const 264)))))

  ;; matchquestion.asm:54   push dword [ebp+16]
  (func $i260
    (call $push (i32.load (i32.add (global.get $ebp) (i32.const 16)))))

  ;; matchquestion.asm:55   push dword [ebp+12]
  (func $i261
    (call $push (i32.load (i32.add (global.get $ebp) (i32.const 12)))))

  ;; matchquestion.asm:56   call matchhere
  (func $i262
    (call $push (i32.const 263))
    (global.set $eip (i32.const 129)))

  ;; matchquestion.asm:57   add esp, 8
  (func $i263 (local $a i32) (local $b i32) (local $r i32)
    (local.set $a (global.get $esp))
    (local.set $b (i32.const 8))
    (local.set $r (i32.add (local.get $a) (local.get $b)))
    (global.set $zf (i32.eqz (local.get $r)))
    (global.set $cf (i32.lt_u (local.get $r) (local.get $a)))
    (global.set $esp (local.get $r)))

  ;; matchquestion.asm:61   leave
  (func $i264
    (global.set $esp (global.get $ebp))
    (global.set $ebp (call $pop)))

  ;; matchquestion.asm:62   ret
  (func $i265
    (global.set $eip (call $pop)))

  ;; The instructions by number, so that eip can select one.
  (type $instruction (func))
  (table 266 funcref)
  (elem (i32.const 0) $i0 $i1 $i2 $i3 $i4 $i5 $i6 $i7 $i8 $i9 $i10 $i11 $i12 $i13 $i14 $i15 $i16 $i17 $i18 $i19 $i20 $i21 $i22 $i23 $i24 $i25 $i26 $i27 $i28 $i29 $i30 $i31 $i32 $i33 $i34 $i35 $i36 $i37 $i38 $i39 $i40 $i41 $i42 $i43 $i44 $i45 $i46 $i47 $i48 $i49 $i50 $i51 $i52 $i53 $i54 $i55 $i56 $i57 $i58 $i59 $i60 $i61 $i62 $i63 $i64 $i65 $i66 $i67 $i68 $i69 $i70 $i71 $i72 $i73 $i74 $i75 $i76 $i77 $i78 $i79 $i80 $i81 $i82 $i83 $i84 $i85 $i86 $i87 $i88 $i89 $i90 $i91 $i92 $i93 $i94 $i95 $i96 $i97 $i98 $i99 $i100 $i101 $i102 $i103 $i104 $i105 $i106 $i107 $i108 $i109 $i110 $i111 $i112 $i113 $i114 $i115 $i116 $i117 $i118 $i119 $i120 $i121 $i122 $i123 $i124 $i125 $i126 $i127 $i128 $i129 $i130 $i131 $i132 $i133 $i134 $i135 $i136 $i137 $i138 $i139 $i140 $i141 $i142 $i143 $i144 $i145 $i146 $i147 $i148 $i149 $i150 $i151 $i152 $i153 $i154 $i155 $i156 $i157 $i158 $i159 $i160 $i161 $i162 $i163 $i164 $i165 $i166 $i167 $i168 $i169 $i170 $i171 $i172 $i173 $i174 $i175 $i176 $i177 $i178 $i179 $i180 $i181 $i182 $i183 $i184 $i185 $i186 $i187 $i188 $i189 $i190 $i191 $i192 $i193 $i194 $i195 $i196 $i197 $i198 $i199 $i200 $i201 $i202 $i203 $i204 $i205 $i206 $i207 $i208 $i209 $i210 $i211 $i212 $i213 $i214 $i215 $i216 $i217 $i218 $i219 $i220 $i221 $i222 $i223 $i224 $i225 $i226 $i227 $i228 $i229 $i230 $i231 $i232 $i233 $i234 $i235 $i236 $i237 $i238 $i239 $i240 $i241 $i242 $i243 $i244 $i245 $i246 $i247 $i248 $i249 $i250 $i251 $i252 $i253 $i254 $i255 $i256 $i257 $i258 $i259 $i260 $i261 $i262 $i263 $i264 $i265)

  ;; Run one instruction. eip moves on first, so a jump or call can replace it.
  (func $step (export "step") (local $now i32)
    (local.set $now (global.get $eip))
    (global.set $eip (i32.add (local.get $now) (i32.const 1)))
    (call_indirect (type $instruction) (local.get $now)))
  (func (export "run")
    (loop $again
      (call $step)
      (br_if $again (i32.ne (global.get $eip) (i32.const -1))))))
