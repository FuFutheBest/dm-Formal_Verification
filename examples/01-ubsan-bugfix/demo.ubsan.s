
demo.ubsan:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: 02400513     	li	a0, 0x24
   1115c: 00200593     	li	a1, 0x2
   11160: 0005861b     	sext.w	a2, a1
   11164: 00061663     	bnez	a2, 0x11170 <_start+0x18>
   11168: 00000693     	li	a3, 0x0
   1116c: 02c0006f     	j	0x11198 <_start+0x40>
   11170: 0005071b     	sext.w	a4, a0
   11174: 800006b7     	lui	a3, 0x80000
   11178: 00d71663     	bne	a4, a3, 0x11184 <_start+0x2c>
   1117c: fff00793     	li	a5, -0x1
   11180: 00f60c63     	beq	a2, a5, 0x11198 <_start+0x40>
   11184: 00d71863     	bne	a4, a3, 0x11194 <_start+0x3c>
   11188: fff00693     	li	a3, -0x1
   1118c: 00d61463     	bne	a2, a3, 0x11194 <_start+0x3c>
   11190: c0001073     	unimp
   11194: 02b546bb     	divw	a3, a0, a1
   11198: 0006869b     	sext.w	a3, a3
   1119c: 01200513     	li	a0, 0x12
   111a0: fea698e3     	bne	a3, a0, 0x11190 <_start+0x38>
   111a4: fd300513     	li	a0, -0x2d
   111a8: 00300593     	li	a1, 0x3
   111ac: 0005861b     	sext.w	a2, a1
   111b0: 00061663     	bnez	a2, 0x111bc <_start+0x64>
   111b4: 00000693     	li	a3, 0x0
   111b8: 0280006f     	j	0x111e0 <_start+0x88>
   111bc: 0005071b     	sext.w	a4, a0
   111c0: 800006b7     	lui	a3, 0x80000
   111c4: 00d71663     	bne	a4, a3, 0x111d0 <_start+0x78>
   111c8: fff00793     	li	a5, -0x1
   111cc: 00f60a63     	beq	a2, a5, 0x111e0 <_start+0x88>
   111d0: 00d71663     	bne	a4, a3, 0x111dc <_start+0x84>
   111d4: fff00693     	li	a3, -0x1
   111d8: fad60ce3     	beq	a2, a3, 0x11190 <_start+0x38>
   111dc: 02b546bb     	divw	a3, a0, a1
   111e0: 0006869b     	sext.w	a3, a3
   111e4: ff100513     	li	a0, -0xf
   111e8: faa694e3     	bne	a3, a0, 0x11190 <_start+0x38>
   111ec: 00000593     	li	a1, 0x0
   111f0: 00a00513     	li	a0, 0xa
   111f4: 00000613     	li	a2, 0x0
   111f8: 0006069b     	sext.w	a3, a2
   111fc: 02068463     	beqz	a3, 0x11224 <_start+0xcc>
   11200: 0005071b     	sext.w	a4, a0
   11204: 800005b7     	lui	a1, 0x80000
   11208: 00b71663     	bne	a4, a1, 0x11214 <_start+0xbc>
   1120c: fff00793     	li	a5, -0x1
   11210: 00f68a63     	beq	a3, a5, 0x11224 <_start+0xcc>
   11214: 00b71663     	bne	a4, a1, 0x11220 <_start+0xc8>
   11218: fff00593     	li	a1, -0x1
   1121c: f6b68ae3     	beq	a3, a1, 0x11190 <_start+0x38>
   11220: 02c545bb     	divw	a1, a0, a2
   11224: 0005859b     	sext.w	a1, a1
   11228: f60594e3     	bnez	a1, 0x11190 <_start+0x38>
   1122c: 800005b7     	lui	a1, 0x80000
   11230: fff00613     	li	a2, -0x1
   11234: 0006069b     	sext.w	a3, a2
   11238: 80000537     	lui	a0, 0x80000
   1123c: 00069663     	bnez	a3, 0x11248 <_start+0xf0>
   11240: 00000713     	li	a4, 0x0
   11244: 02c0006f     	j	0x11270 <_start+0x118>
   11248: 0005879b     	sext.w	a5, a1
   1124c: 00a79863     	bne	a5, a0, 0x1125c <_start+0x104>
   11250: fff00813     	li	a6, -0x1
   11254: 80000737     	lui	a4, 0x80000
   11258: 01068c63     	beq	a3, a6, 0x11270 <_start+0x118>
   1125c: 80000737     	lui	a4, 0x80000
   11260: 00e79663     	bne	a5, a4, 0x1126c <_start+0x114>
   11264: fff00713     	li	a4, -0x1
   11268: f2e684e3     	beq	a3, a4, 0x11190 <_start+0x38>
   1126c: 02c5c73b     	divw	a4, a1, a2
   11270: 0007071b     	sext.w	a4, a4
   11274: f0a71ee3     	bne	a4, a0, 0x11190 <_start+0x38>
   11278: 01100513     	li	a0, 0x11
   1127c: 00500593     	li	a1, 0x5
   11280: 0005861b     	sext.w	a2, a1
   11284: 00060c63     	beqz	a2, 0x1129c <_start+0x144>
   11288: fff00693     	li	a3, -0x1
   1128c: 00d61663     	bne	a2, a3, 0x11298 <_start+0x140>
   11290: 00000513     	li	a0, 0x0
   11294: 0080006f     	j	0x1129c <_start+0x144>
   11298: 02b5653b     	remw	a0, a0, a1
   1129c: 0005051b     	sext.w	a0, a0
   112a0: 00200593     	li	a1, 0x2
   112a4: eeb516e3     	bne	a0, a1, 0x11190 <_start+0x38>
   112a8: fef00513     	li	a0, -0x11
   112ac: 00500593     	li	a1, 0x5
   112b0: 0005861b     	sext.w	a2, a1
   112b4: 00060c63     	beqz	a2, 0x112cc <_start+0x174>
   112b8: fff00693     	li	a3, -0x1
   112bc: 00d61663     	bne	a2, a3, 0x112c8 <_start+0x170>
   112c0: 00000513     	li	a0, 0x0
   112c4: 0080006f     	j	0x112cc <_start+0x174>
   112c8: 02b5653b     	remw	a0, a0, a1
   112cc: 0005051b     	sext.w	a0, a0
   112d0: ffe00593     	li	a1, -0x2
   112d4: eab51ee3     	bne	a0, a1, 0x11190 <_start+0x38>
   112d8: 00000613     	li	a2, 0x0
   112dc: 00900513     	li	a0, 0x9
   112e0: 0006069b     	sext.w	a3, a2
   112e4: 00900593     	li	a1, 0x9
   112e8: 00068c63     	beqz	a3, 0x11300 <_start+0x1a8>
   112ec: fff00713     	li	a4, -0x1
   112f0: 00e69663     	bne	a3, a4, 0x112fc <_start+0x1a4>
   112f4: 00000513     	li	a0, 0x0
   112f8: 0080006f     	j	0x11300 <_start+0x1a8>
   112fc: 02c5653b     	remw	a0, a0, a2
   11300: 0005051b     	sext.w	a0, a0
   11304: e8b516e3     	bne	a0, a1, 0x11190 <_start+0x38>
   11308: 80000537     	lui	a0, 0x80000
   1130c: fff00593     	li	a1, -0x1
   11310: 0005861b     	sext.w	a2, a1
   11314: fff00693     	li	a3, -0x1
   11318: 00060a63     	beqz	a2, 0x1132c <_start+0x1d4>
   1131c: 00d61663     	bne	a2, a3, 0x11328 <_start+0x1d0>
   11320: 00000513     	li	a0, 0x0
   11324: 0080006f     	j	0x1132c <_start+0x1d4>
   11328: 02b5653b     	remw	a0, a0, a1
   1132c: 0005051b     	sext.w	a0, a0
   11330: e60510e3     	bnez	a0, 0x11190 <_start+0x38>
   11334: ff900513     	li	a0, -0x7
   11338: 0005061b     	sext.w	a2, a0
   1133c: 800005b7     	lui	a1, 0x80000
   11340: 00b61663     	bne	a2, a1, 0x1134c <_start+0x1f4>
   11344: fff5851b     	addiw	a0, a1, -0x1
   11348: 0100006f     	j	0x11358 <_start+0x200>
   1134c: 41f5559b     	sraiw	a1, a0, 0x1f
   11350: 00b54533     	xor	a0, a0, a1
   11354: 40b5053b     	subw	a0, a0, a1
   11358: 0005051b     	sext.w	a0, a0
   1135c: 00700593     	li	a1, 0x7
   11360: e2b518e3     	bne	a0, a1, 0x11190 <_start+0x38>
   11364: 80000637     	lui	a2, 0x80000
   11368: fff6051b     	addiw	a0, a2, -0x1
   1136c: 00050593     	mv	a1, a0
   11370: 0005869b     	sext.w	a3, a1
   11374: 00c69663     	bne	a3, a2, 0x11380 <_start+0x228>
   11378: 00050593     	mv	a1, a0
   1137c: 0100006f     	j	0x1138c <_start+0x234>
   11380: 41f5d61b     	sraiw	a2, a1, 0x1f
   11384: 00c5c5b3     	xor	a1, a1, a2
   11388: 40c585bb     	subw	a1, a1, a2
   1138c: 0005859b     	sext.w	a1, a1
   11390: e0a590e3     	bne	a1, a0, 0x11190 <_start+0x38>
   11394: 80000637     	lui	a2, 0x80000
   11398: 800005b7     	lui	a1, 0x80000
   1139c: 0005869b     	sext.w	a3, a1
   113a0: fff6051b     	addiw	a0, a2, -0x1
   113a4: 00c69663     	bne	a3, a2, 0x113b0 <_start+0x258>
   113a8: 00050593     	mv	a1, a0
   113ac: 0100006f     	j	0x113bc <_start+0x264>
   113b0: 41f5d61b     	sraiw	a2, a1, 0x1f
   113b4: 00c5c5b3     	xor	a1, a1, a2
   113b8: 40c585bb     	subw	a1, a1, a2
   113bc: 0005859b     	sext.w	a1, a1
   113c0: dca598e3     	bne	a1, a0, 0x11190 <_start+0x38>
   113c4: 05e00893     	li	a7, 0x5e
   113c8: 00000513     	li	a0, 0x0
   113cc: 00000073     	ecall
   113d0: c0001073     	unimp
