
demo.plain:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: ff010113     	addi	sp, sp, -0x10
   1115c: 00800693     	li	a3, 0x8
   11160: 00810593     	addi	a1, sp, 0x8
   11164: 00800613     	li	a2, 0x8
   11168: 03f00893     	li	a7, 0x3f
   1116c: 00000513     	li	a0, 0x0
   11170: 00000073     	ecall
   11174: 02d51c63     	bne	a0, a3, 0x111ac <_start+0x54>
   11178: 00c12503     	lw	a0, 0xc(sp)
   1117c: 02a05263     	blez	a0, 0x111a0 <_start+0x48>
   11180: 00812583     	lw	a1, 0x8(sp)
   11184: 00058e63     	beqz	a1, 0x111a0 <_start+0x48>
   11188: 0005861b     	sext.w	a2, a1
   1118c: 00064463     	bltz	a2, 0x11194 <_start+0x3c>
   11190: 00058513     	mv	a0, a1
   11194: 0005051b     	sext.w	a0, a0
   11198: 02a04063     	bgtz	a0, 0x111b8 <_start+0x60>
   1119c: c0001073     	unimp
   111a0: 00200513     	li	a0, 0x2
   111a4: 05e00893     	li	a7, 0x5e
   111a8: 00000073     	ecall
   111ac: 00200513     	li	a0, 0x2
   111b0: 05e00893     	li	a7, 0x5e
   111b4: 00000073     	ecall
   111b8: 05e00893     	li	a7, 0x5e
   111bc: 00000513     	li	a0, 0x0
   111c0: 00000073     	ecall
