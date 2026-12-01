
demo.ubsan:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: ff010113     	addi	sp, sp, -0x10
   1115c: 00000513     	li	a0, 0x0
   11160: 00810693     	addi	a3, sp, 0x8
   11164: 00800713     	li	a4, 0x8
   11168: 00810593     	addi	a1, sp, 0x8
   1116c: 00800613     	li	a2, 0x8
   11170: 03f00893     	li	a7, 0x3f
   11174: 00000073     	ecall
   11178: 04e51063     	bne	a0, a4, 0x111b8 <_start+0x60>
   1117c: ffc00513     	li	a0, -0x4
   11180: 04a68263     	beq	a3, a0, 0x111c4 <_start+0x6c>
   11184: 00c12503     	lw	a0, 0xc(sp)
   11188: 04a05063     	blez	a0, 0x111c8 <_start+0x70>
   1118c: 00812583     	lw	a1, 0x8(sp)
   11190: 02058c63     	beqz	a1, 0x111c8 <_start+0x70>
   11194: 0005861b     	sext.w	a2, a1
   11198: 00064463     	bltz	a2, 0x111a0 <_start+0x48>
   1119c: 00058513     	mv	a0, a1
   111a0: 0005051b     	sext.w	a0, a0
   111a4: 02a05063     	blez	a0, 0x111c4 <_start+0x6c>
   111a8: 05e00893     	li	a7, 0x5e
   111ac: 00000513     	li	a0, 0x0
   111b0: 00000073     	ecall
   111b4: c0001073     	unimp
   111b8: 00200513     	li	a0, 0x2
   111bc: 05e00893     	li	a7, 0x5e
   111c0: 00000073     	ecall
   111c4: c0001073     	unimp
   111c8: 00200513     	li	a0, 0x2
   111cc: 05e00893     	li	a7, 0x5e
   111d0: 00000073     	ecall
   111d4: c0001073     	unimp
