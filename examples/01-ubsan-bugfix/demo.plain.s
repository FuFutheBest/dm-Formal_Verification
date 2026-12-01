
demo.plain:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: 02400513     	li	a0, 0x24
   1115c: 00200593     	li	a1, 0x2
   11160: 0005861b     	sext.w	a2, a1
   11164: 00061663     	bnez	a2, 0x11170 <_start+0x18>
   11168: 00000513     	li	a0, 0x0
   1116c: 0080006f     	j	0x11174 <_start+0x1c>
   11170: 02b5453b     	divw	a0, a0, a1
   11174: 0005051b     	sext.w	a0, a0
   11178: 01200593     	li	a1, 0x12
   1117c: 14b51063     	bne	a0, a1, 0x112bc <_start+0x164>
   11180: fd300513     	li	a0, -0x2d
   11184: 00300593     	li	a1, 0x3
   11188: 0005861b     	sext.w	a2, a1
   1118c: 00061663     	bnez	a2, 0x11198 <_start+0x40>
   11190: 00000513     	li	a0, 0x0
   11194: 0080006f     	j	0x1119c <_start+0x44>
   11198: 02b5453b     	divw	a0, a0, a1
   1119c: 0005051b     	sext.w	a0, a0
   111a0: ff100593     	li	a1, -0xf
   111a4: 10b51c63     	bne	a0, a1, 0x112bc <_start+0x164>
   111a8: 00000513     	li	a0, 0x0
   111ac: 00a00593     	li	a1, 0xa
   111b0: 00000613     	li	a2, 0x0
   111b4: 0006069b     	sext.w	a3, a2
   111b8: 00068463     	beqz	a3, 0x111c0 <_start+0x68>
   111bc: 02c5c53b     	divw	a0, a1, a2
   111c0: 0005051b     	sext.w	a0, a0
   111c4: 0e051c63     	bnez	a0, 0x112bc <_start+0x164>
   111c8: 800005b7     	lui	a1, 0x80000
   111cc: fff00613     	li	a2, -0x1
   111d0: 0006069b     	sext.w	a3, a2
   111d4: 80000537     	lui	a0, 0x80000
   111d8: 00069663     	bnez	a3, 0x111e4 <_start+0x8c>
   111dc: 00000593     	li	a1, 0x0
   111e0: 0080006f     	j	0x111e8 <_start+0x90>
   111e4: 02c5c5bb     	divw	a1, a1, a2
   111e8: 0005859b     	sext.w	a1, a1
   111ec: 0ca59863     	bne	a1, a0, 0x112bc <_start+0x164>
   111f0: 01100513     	li	a0, 0x11
   111f4: 00500593     	li	a1, 0x5
   111f8: 0005861b     	sext.w	a2, a1
   111fc: 00060463     	beqz	a2, 0x11204 <_start+0xac>
   11200: 02b5653b     	remw	a0, a0, a1
   11204: 0005051b     	sext.w	a0, a0
   11208: 00200593     	li	a1, 0x2
   1120c: 0ab51863     	bne	a0, a1, 0x112bc <_start+0x164>
   11210: fef00513     	li	a0, -0x11
   11214: 00500593     	li	a1, 0x5
   11218: 0005861b     	sext.w	a2, a1
   1121c: 00060463     	beqz	a2, 0x11224 <_start+0xcc>
   11220: 02b5653b     	remw	a0, a0, a1
   11224: 0005051b     	sext.w	a0, a0
   11228: ffe00593     	li	a1, -0x2
   1122c: 08b51863     	bne	a0, a1, 0x112bc <_start+0x164>
   11230: 00000593     	li	a1, 0x0
   11234: 00900513     	li	a0, 0x9
   11238: 0005869b     	sext.w	a3, a1
   1123c: 00900613     	li	a2, 0x9
   11240: 00068463     	beqz	a3, 0x11248 <_start+0xf0>
   11244: 02b5653b     	remw	a0, a0, a1
   11248: 0005051b     	sext.w	a0, a0
   1124c: 06c51863     	bne	a0, a2, 0x112bc <_start+0x164>
   11250: 80000537     	lui	a0, 0x80000
   11254: fff00593     	li	a1, -0x1
   11258: 0005861b     	sext.w	a2, a1
   1125c: 00060463     	beqz	a2, 0x11264 <_start+0x10c>
   11260: 02b5653b     	remw	a0, a0, a1
   11264: 0005051b     	sext.w	a0, a0
   11268: 04051a63     	bnez	a0, 0x112bc <_start+0x164>
   1126c: ff900513     	li	a0, -0x7
   11270: 41f5559b     	sraiw	a1, a0, 0x1f
   11274: 00b54533     	xor	a0, a0, a1
   11278: 40b5053b     	subw	a0, a0, a1
   1127c: 0005051b     	sext.w	a0, a0
   11280: 00700593     	li	a1, 0x7
   11284: 02b51c63     	bne	a0, a1, 0x112bc <_start+0x164>
   11288: 800005b7     	lui	a1, 0x80000
   1128c: fff5851b     	addiw	a0, a1, -0x1
   11290: 00050613     	mv	a2, a0
   11294: 41f6569b     	sraiw	a3, a2, 0x1f
   11298: 00d64633     	xor	a2, a2, a3
   1129c: 40d6063b     	subw	a2, a2, a3
   112a0: 0006061b     	sext.w	a2, a2
   112a4: 00a61c63     	bne	a2, a0, 0x112bc <_start+0x164>
   112a8: 41f5d61b     	sraiw	a2, a1, 0x1f
   112ac: 00c5c5b3     	xor	a1, a1, a2
   112b0: 40c585bb     	subw	a1, a1, a2
   112b4: 0005859b     	sext.w	a1, a1
   112b8: 00a58463     	beq	a1, a0, 0x112c0 <_start+0x168>
   112bc: c0001073     	unimp
   112c0: 05e00893     	li	a7, 0x5e
   112c4: 00000513     	li	a0, 0x0
   112c8: 00000073     	ecall
