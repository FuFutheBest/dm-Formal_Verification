
demo.plain:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: 00200513     	li	a0, 0x2
   1115c: 00350593     	addi	a1, a0, 0x3
   11160: 02a58533     	mul	a0, a1, a0
   11164: 00a00593     	li	a1, 0xa
   11168: 00b50463     	beq	a0, a1, 0x11170 <_start+0x18>
   1116c: c0001073     	unimp
   11170: 05e00893     	li	a7, 0x5e
   11174: 00000513     	li	a0, 0x0
   11178: 00000073     	ecall
