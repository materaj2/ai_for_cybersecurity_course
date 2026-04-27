            ;-- section.0.__TEXT.__text:
            ;-- entry0:
            ;-- func.100000548:
            ;-- pc:
            ; NULL XREF from aav.0x100000020 @ +0xb0(r)
┌ 272: int main (int64_t argc);
│ `- args(sp[0x80..0x80]) vars(8:sp[0x8..0x80])
│           0x100000548      ff0302d1       sub sp, sp, 0x80           ; [00] -r-x section size 272 named 0.__TEXT.__text
│           0x10000054c      f44f06a9       stp x20, x19, [var_60h]
│           0x100000550      fd7b07a9       stp x29, x30, [var_70h]
│           0x100000554      fdc30191       add x29, sp, 0x70
│           0x100000558      28000090       adrp x8, reloc.__stack_chk_fail ; 0x100004000
│           0x10000055c      080540f9       ldr x8, [x8, 8]            ; [0x100004008:4]=1
│                                                                      ; reloc.__stack_chk_guard
│           0x100000560      080140f9       ldr x8, [x8]
│           0x100000564      a8831ef8       stur x8, [x29, -0x18]
│           0x100000568      00000090       adrp x0, sym.__mh_execute_header ; 0x100000000
│           0x10000056c      00901c91       add x0, x0, 0x724          ; 0x100000724 ; "=== Lab 15 · RE practice target ===" ; const char *s
│           0x100000570      46000094       bl sym.imp.puts            ; int puts(const char *s)
│           0x100000574      00000090       adrp x0, sym.__mh_execute_header ; 0x100000000
│           0x100000578      00b01a91       add x0, x0, 0x6ac          ; 0x1000006ac ; "Enter the password to unlock:" ; const char *format
│           0x10000057c      40000094       bl sym.imp.printf          ; int printf(const char *format)
│           0x100000580      28000090       adrp x8, reloc.__stack_chk_fail ; 0x100004000
│           0x100000584      080d40f9       ldr x8, [x8, 0x18]         ; [0x100004018:4]=3
│                                                                      ; reloc.__stdoutp
│           0x100000588      000140f9       ldr x0, [x8]               ; FILE *stream
│           0x10000058c      36000094       bl sym.imp.fflush          ; int fflush(FILE *stream)
│           0x100000590      28000090       adrp x8, reloc.__stack_chk_fail ; 0x100004000
│           0x100000594      080940f9       ldr x8, [x8, 0x10]         ; [0x100004010:4]=2
│                                                                      ; reloc.__stdinp
│           0x100000598      020140f9       ldr x2, [x8]               ; FILE *stream
│           0x10000059c      f3030091       mov x19, sp
│           0x1000005a0      e0030091       mov x0, sp                 ; char *s
│           0x1000005a4      01088052       mov w1, 0x40               ; '@'
│           0x1000005a8      32000094       bl sym.imp.fgets           ; char *fgets(char *s, int size, FILE *stream)
│       ┌─< 0x1000005ac      c00300b4       cbz x0, 0x100000624
│       │   0x1000005b0      01000090       adrp x1, sym.__mh_execute_header ; 0x100000000
│       │   0x1000005b4      212c1b91       add x1, x1, 0x6cb          ; const char *s2
│       │   0x1000005b8      e0030091       mov x0, sp                 ; const char *s1
│       │   0x1000005bc      39000094       bl sym.imp.strcspn         ; size_t strcspn(const char *s1, const char *s2)
│       │   0x1000005c0      080080d2       mov x8, 0
│       │   0x1000005c4      7f6a2038       strb wzr, [x19, x0]
│       │   0x1000005c8      bf7f3da9       stp xzr, xzr, [x29, -0x30]
│       │   0x1000005cc      bf031eb8       stur wzr, [x29, -0x20]
│       │   0x1000005d0      09000090       adrp x9, sym.__mh_execute_header ; 0x100000000
│       │   0x1000005d4      298d1e91       add x9, x9, 0x7a3
│       │   0x1000005d8      aac300d1       sub x10, x29, 0x30
│       │   ; CODE XREF from main @ 0x1000005f0(x)
│      ┌──> 0x1000005dc      2b696838       ldrb w11, [x9, x8]         ; [0x1000007a3:4]=0x17101418 ; sym._check_password.enc
│      ╎│                                                              [03] -r-x section size 20 named 3.__TEXT.__const
│      ╎│   0x1000005e0      6be50352       eor w11, w11, 0x66666666
│      ╎│   0x1000005e4      4b692838       strb w11, [x10, x8]
│      ╎│   0x1000005e8      08050091       add x8, x8, 1
│      ╎│   0x1000005ec      1f3d00f1       cmp x8, 0xf
│      └──< 0x1000005f0      61ffff54       b.ne 0x1000005dc
│       │   0x1000005f4      e0030091       mov x0, sp                 ; const char *s1
│       │   0x1000005f8      a1c300d1       sub x1, x29, 0x30          ; const char *s2
│       │   0x1000005fc      26000094       bl sym.imp.strcmp          ; int strcmp(const char *s1, const char *s2)
│       │   0x100000600      1f000071       cmp w0, 0
│       │   0x100000604      f3079f1a       cset w19, ne
│       │   0x100000608      08000090       adrp x8, sym.__mh_execute_header ; 0x100000000
│       │   0x10000060c      08011e91       add x8, x8, 0x780          ; 0x100000780 ; "Access granted! Welcome to Lab 15."
│       │   0x100000610      09000090       adrp x9, sym.__mh_execute_header ; 0x100000000
│       │   0x100000614      29251d91       add x9, x9, 0x749          ; 0x100000749 ; "Access denied. Try harder. (Hint: open me in radare2.)"
│       │   0x100000618      2011889a       csel x0, x9, x8, ne        ; const char *s
│       │   0x10000061c      1b000094       bl sym.imp.puts            ; int puts(const char *s)
│      ┌──< 0x100000620      02000014       b 0x100000628
│      ││   ; CODE XREF from main @ 0x1000005ac(x)
│      │└─> 0x100000624      33008052       mov w19, 1
│      │    ; CODE XREF from main @ 0x100000620(x)
│      └──> 0x100000628      a8835ef8       ldur x8, [x29, -0x18]
│           0x10000062c      29000090       adrp x9, reloc.__stack_chk_fail ; 0x100004000
│           0x100000630      290540f9       ldr x9, [x9, 8]            ; [0x100004008:4]=1
│                                                                      ; reloc.__stack_chk_guard
│           0x100000634      290140f9       ldr x9, [x9]
│           0x100000638      3f0108eb       cmp x9, x8
│       ┌─< 0x10000063c      c1000054       b.ne 0x100000654
│       │   0x100000640      e00313aa       mov x0, x19
│       │   0x100000644      fd7b47a9       ldp x29, x30, [var_70h]
│       │   0x100000648      f44f46a9       ldp x20, x19, [var_60h]
│       │   0x10000064c      ff030291       add sp, sp, 0x80           ; 0x178000
│       │   0x100000650      c0035fd6       ret
│       │   ; CODE XREF from main @ 0x10000063c(x)
└       └─> 0x100000654      01000094       bl sym.imp.__stack_chk_fail ; void stack_chk_fail(void)
