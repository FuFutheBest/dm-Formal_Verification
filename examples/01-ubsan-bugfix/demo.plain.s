
demo.plain:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: 02400513     	li	a0, 0x24
   1115c: 00200593     	li	a1, 0x2
   11160: 0005869b     	sext.w	a3, a1
   11164: 00069663     	bnez	a3, 0x11170 <_start+0x18>
   11168: 00000613     	li	a2, 0x0
   1116c: 01c0006f     	j	0x11188 <_start+0x30>
   11170: 0005071b     	sext.w	a4, a0
   11174: 80000637     	lui	a2, 0x80000
   11178: 00c71663     	bne	a4, a2, 0x11184 <_start+0x2c>
   1117c: fff00713     	li	a4, -0x1
   11180: 00e68463     	beq	a3, a4, 0x11188 <_start+0x30>
   11184: 02b5463b     	divw	a2, a0, a1
   11188: 0006061b     	sext.w	a2, a2
   1118c: 01200513     	li	a0, 0x12
   11190: 1ea61e63     	bne	a2, a0, 0x1138c <_start+0x234>
   11194: fd300513     	li	a0, -0x2d
   11198: 00300593     	li	a1, 0x3
   1119c: 0005869b     	sext.w	a3, a1
   111a0: 00069663     	bnez	a3, 0x111ac <_start+0x54>
   111a4: 00000613     	li	a2, 0x0
   111a8: 01c0006f     	j	0x111c4 <_start+0x6c>
   111ac: 0005071b     	sext.w	a4, a0
   111b0: 80000637     	lui	a2, 0x80000
   111b4: 00c71663     	bne	a4, a2, 0x111c0 <_start+0x68>
   111b8: fff00713     	li	a4, -0x1
   111bc: 00e68463     	beq	a3, a4, 0x111c4 <_start+0x6c>
   111c0: 02b5463b     	divw	a2, a0, a1
   111c4: 0006061b     	sext.w	a2, a2
   111c8: ff100513     	li	a0, -0xf
   111cc: 1ca61063     	bne	a2, a0, 0x1138c <_start+0x234>
   111d0: 00000513     	li	a0, 0x0
   111d4: 00a00593     	li	a1, 0xa
   111d8: 00000613     	li	a2, 0x0
   111dc: 0006069b     	sext.w	a3, a2
   111e0: 00068e63     	beqz	a3, 0x111fc <_start+0xa4>
   111e4: 0005871b     	sext.w	a4, a1
   111e8: 80000537     	lui	a0, 0x80000
   111ec: 00a71663     	bne	a4, a0, 0x111f8 <_start+0xa0>
   111f0: fff00713     	li	a4, -0x1
   111f4: 00e68463     	beq	a3, a4, 0x111fc <_start+0xa4>
   111f8: 02c5c53b     	divw	a0, a1, a2
   111fc: 0005051b     	sext.w	a0, a0
   11200: 18051663     	bnez	a0, 0x1138c <_start+0x234>
   11204: 800005b7     	lui	a1, 0x80000
   11208: fff00613     	li	a2, -0x1
   1120c: 0006071b     	sext.w	a4, a2
   11210: 80000537     	lui	a0, 0x80000
   11214: 00071663     	bnez	a4, 0x11220 <_start+0xc8>
   11218: 00000693     	li	a3, 0x0
   1121c: 01c0006f     	j	0x11238 <_start+0xe0>
   11220: 0005869b     	sext.w	a3, a1
   11224: 00a69863     	bne	a3, a0, 0x11234 <_start+0xdc>
   11228: fff00793     	li	a5, -0x1
   1122c: 800006b7     	lui	a3, 0x80000
   11230: 00f70463     	beq	a4, a5, 0x11238 <_start+0xe0>
   11234: 02c5c6bb     	divw	a3, a1, a2
   11238: 0006869b     	sext.w	a3, a3
   1123c: 14a69863     	bne	a3, a0, 0x1138c <_start+0x234>
   11240: 01100513     	li	a0, 0x11
   11244: 00500593     	li	a1, 0x5
   11248: 0005861b     	sext.w	a2, a1
   1124c: 00060c63     	beqz	a2, 0x11264 <_start+0x10c>
   11250: fff00693     	li	a3, -0x1
   11254: 00d61663     	bne	a2, a3, 0x11260 <_start+0x108>
   11258: 00000513     	li	a0, 0x0
   1125c: 0080006f     	j	0x11264 <_start+0x10c>
   11260: 02b5653b     	remw	a0, a0, a1
   11264: 0005051b     	sext.w	a0, a0
   11268: 00200593     	li	a1, 0x2
   1126c: 12b51063     	bne	a0, a1, 0x1138c <_start+0x234>
   11270: fef00513     	li	a0, -0x11
   11274: 00500593     	li	a1, 0x5
   11278: 0005861b     	sext.w	a2, a1
   1127c: 00060c63     	beqz	a2, 0x11294 <_start+0x13c>
   11280: fff00693     	li	a3, -0x1
   11284: 00d61663     	bne	a2, a3, 0x11290 <_start+0x138>
   11288: 00000513     	li	a0, 0x0
   1128c: 0080006f     	j	0x11294 <_start+0x13c>
   11290: 02b5653b     	remw	a0, a0, a1
   11294: 0005051b     	sext.w	a0, a0
   11298: ffe00593     	li	a1, -0x2
   1129c: 0eb51863     	bne	a0, a1, 0x1138c <_start+0x234>
   112a0: 00000613     	li	a2, 0x0
   112a4: 00900513     	li	a0, 0x9
   112a8: 0006069b     	sext.w	a3, a2
   112ac: 00900593     	li	a1, 0x9
   112b0: 00068c63     	beqz	a3, 0x112c8 <_start+0x170>
   112b4: fff00713     	li	a4, -0x1
   112b8: 00e69663     	bne	a3, a4, 0x112c4 <_start+0x16c>
   112bc: 00000513     	li	a0, 0x0
   112c0: 0080006f     	j	0x112c8 <_start+0x170>
   112c4: 02c5653b     	remw	a0, a0, a2
   112c8: 0005051b     	sext.w	a0, a0
   112cc: 0cb51063     	bne	a0, a1, 0x1138c <_start+0x234>
   112d0: 80000537     	lui	a0, 0x80000
   112d4: fff00593     	li	a1, -0x1
   112d8: 0005861b     	sext.w	a2, a1
   112dc: fff00693     	li	a3, -0x1
   112e0: 00060a63     	beqz	a2, 0x112f4 <_start+0x19c>
   112e4: 00d61663     	bne	a2, a3, 0x112f0 <_start+0x198>
   112e8: 00000513     	li	a0, 0x0
   112ec: 0080006f     	j	0x112f4 <_start+0x19c>
   112f0: 02b5653b     	remw	a0, a0, a1
   112f4: 0005051b     	sext.w	a0, a0
   112f8: 08051a63     	bnez	a0, 0x1138c <_start+0x234>
   112fc: ff900513     	li	a0, -0x7
   11300: 0005061b     	sext.w	a2, a0
   11304: 800005b7     	lui	a1, 0x80000
   11308: 00b61663     	bne	a2, a1, 0x11314 <_start+0x1bc>
   1130c: fff5851b     	addiw	a0, a1, -0x1
   11310: 0100006f     	j	0x11320 <_start+0x1c8>
   11314: 41f5559b     	sraiw	a1, a0, 0x1f
   11318: 00b54533     	xor	a0, a0, a1
   1131c: 40b5053b     	subw	a0, a0, a1
   11320: 0005051b     	sext.w	a0, a0
   11324: 00700593     	li	a1, 0x7
   11328: 06b51263     	bne	a0, a1, 0x1138c <_start+0x234>
   1132c: 80000637     	lui	a2, 0x80000
   11330: fff6051b     	addiw	a0, a2, -0x1
   11334: 00050593     	mv	a1, a0
   11338: 0005869b     	sext.w	a3, a1
   1133c: 00c69663     	bne	a3, a2, 0x11348 <_start+0x1f0>
   11340: 00050593     	mv	a1, a0
   11344: 0100006f     	j	0x11354 <_start+0x1fc>
   11348: 41f5d61b     	sraiw	a2, a1, 0x1f
   1134c: 00c5c5b3     	xor	a1, a1, a2
   11350: 40c585bb     	subw	a1, a1, a2
   11354: 0005859b     	sext.w	a1, a1
   11358: 02a59a63     	bne	a1, a0, 0x1138c <_start+0x234>
   1135c: 80000637     	lui	a2, 0x80000
   11360: 800005b7     	lui	a1, 0x80000
   11364: 0005869b     	sext.w	a3, a1
   11368: fff6051b     	addiw	a0, a2, -0x1
   1136c: 00c69663     	bne	a3, a2, 0x11378 <_start+0x220>
   11370: 00050593     	mv	a1, a0
   11374: 0100006f     	j	0x11384 <_start+0x22c>
   11378: 41f5d61b     	sraiw	a2, a1, 0x1f
   1137c: 00c5c5b3     	xor	a1, a1, a2
   11380: 40c585bb     	subw	a1, a1, a2
   11384: 0005859b     	sext.w	a1, a1
   11388: 00a58463     	beq	a1, a0, 0x11390 <_start+0x238>
   1138c: c0001073     	unimp
   11390: 05e00893     	li	a7, 0x5e
   11394: 00000513     	li	a0, 0x0
   11398: 00000073     	ecall
