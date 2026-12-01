
demo.ubsan:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: 00200513     	li	a0, 0x2
   1115c: 00350593     	addi	a1, a0, 0x3
   11160: 02a5c463     	blt	a1, a0, 0x11188 <_start+0x30>
   11164: 02b51633     	mulh	a2, a0, a1
   11168: 02b50533     	mul	a0, a0, a1
   1116c: 43f55593     	srai	a1, a0, 0x3f
   11170: 00b61c63     	bne	a2, a1, 0x11188 <_start+0x30>
   11174: 00a00593     	li	a1, 0xa
   11178: 00b51863     	bne	a0, a1, 0x11188 <_start+0x30>
   1117c: 05e00893     	li	a7, 0x5e
   11180: 00000513     	li	a0, 0x0
   11184: 00000073     	ecall
   11188: c0001073     	unimp
