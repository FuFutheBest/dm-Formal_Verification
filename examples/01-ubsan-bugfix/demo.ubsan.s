
demo.ubsan:	file format elf64-littleriscv

Disassembly of section .text:

0000000000011158 <_start>:
   11158: 02400513     	li	a0, 0x24
   1115c: 00200593     	li	a1, 0x2
   11160: 0005861b     	sext.w	a2, a1
   11164: 00061663     	bnez	a2, 0x11170 <_start+0x18>
   11168: 00000513     	li	a0, 0x0
   1116c: 0200006f     	j	0x1118c <_start+0x34>
   11170: 0005069b     	sext.w	a3, a0
   11174: 80000737     	lui	a4, 0x80000
   11178: 00e69863     	bne	a3, a4, 0x11188 <_start+0x30>
   1117c: fff00693     	li	a3, -0x1
   11180: 00d61463     	bne	a2, a3, 0x11188 <_start+0x30>
   11184: c0001073     	unimp
   11188: 02b5453b     	divw	a0, a0, a1
   1118c: 0005051b     	sext.w	a0, a0
   11190: 01200593     	li	a1, 0x12
   11194: feb518e3     	bne	a0, a1, 0x11184 <_start+0x2c>
   11198: fd300513     	li	a0, -0x2d
   1119c: 00300593     	li	a1, 0x3
   111a0: 0005861b     	sext.w	a2, a1
   111a4: 00061663     	bnez	a2, 0x111b0 <_start+0x58>
   111a8: 00000513     	li	a0, 0x0
   111ac: 01c0006f     	j	0x111c8 <_start+0x70>
   111b0: 0005069b     	sext.w	a3, a0
   111b4: 80000737     	lui	a4, 0x80000
   111b8: 00e69663     	bne	a3, a4, 0x111c4 <_start+0x6c>
   111bc: fff00693     	li	a3, -0x1
   111c0: fcd602e3     	beq	a2, a3, 0x11184 <_start+0x2c>
   111c4: 02b5453b     	divw	a0, a0, a1
   111c8: 0005051b     	sext.w	a0, a0
   111cc: ff100593     	li	a1, -0xf
   111d0: fab51ae3     	bne	a0, a1, 0x11184 <_start+0x2c>
   111d4: 00000593     	li	a1, 0x0
   111d8: 00a00513     	li	a0, 0xa
   111dc: 00000613     	li	a2, 0x0
   111e0: 0006069b     	sext.w	a3, a2
   111e4: 00068e63     	beqz	a3, 0x11200 <_start+0xa8>
   111e8: 0005059b     	sext.w	a1, a0
   111ec: 80000737     	lui	a4, 0x80000
   111f0: 00e59663     	bne	a1, a4, 0x111fc <_start+0xa4>
   111f4: fff00593     	li	a1, -0x1
   111f8: f8b686e3     	beq	a3, a1, 0x11184 <_start+0x2c>
   111fc: 02c545bb     	divw	a1, a0, a2
   11200: 0005859b     	sext.w	a1, a1
   11204: f80590e3     	bnez	a1, 0x11184 <_start+0x2c>
   11208: 800005b7     	lui	a1, 0x80000
   1120c: fff00613     	li	a2, -0x1
   11210: 0006069b     	sext.w	a3, a2
   11214: 80000537     	lui	a0, 0x80000
   11218: 00069663     	bnez	a3, 0x11224 <_start+0xcc>
   1121c: 00000593     	li	a1, 0x0
   11220: 0180006f     	j	0x11238 <_start+0xe0>
   11224: 0005871b     	sext.w	a4, a1
   11228: 00a71663     	bne	a4, a0, 0x11234 <_start+0xdc>
   1122c: fff00713     	li	a4, -0x1
   11230: f4e68ae3     	beq	a3, a4, 0x11184 <_start+0x2c>
   11234: 02c5c5bb     	divw	a1, a1, a2
   11238: 0005859b     	sext.w	a1, a1
   1123c: f4a594e3     	bne	a1, a0, 0x11184 <_start+0x2c>
   11240: 01100513     	li	a0, 0x11
   11244: 00500593     	li	a1, 0x5
   11248: 0005861b     	sext.w	a2, a1
   1124c: 00060e63     	beqz	a2, 0x11268 <_start+0x110>
   11250: 0005069b     	sext.w	a3, a0
   11254: 80000737     	lui	a4, 0x80000
   11258: 00e69663     	bne	a3, a4, 0x11264 <_start+0x10c>
   1125c: fff00693     	li	a3, -0x1
   11260: f2d602e3     	beq	a2, a3, 0x11184 <_start+0x2c>
   11264: 02b5653b     	remw	a0, a0, a1
   11268: 0005051b     	sext.w	a0, a0
   1126c: 00200593     	li	a1, 0x2
   11270: f0b51ae3     	bne	a0, a1, 0x11184 <_start+0x2c>
   11274: fef00513     	li	a0, -0x11
   11278: 00500593     	li	a1, 0x5
   1127c: 0005861b     	sext.w	a2, a1
   11280: 00060e63     	beqz	a2, 0x1129c <_start+0x144>
   11284: 0005069b     	sext.w	a3, a0
   11288: 80000737     	lui	a4, 0x80000
   1128c: 00e69663     	bne	a3, a4, 0x11298 <_start+0x140>
   11290: fff00693     	li	a3, -0x1
   11294: eed608e3     	beq	a2, a3, 0x11184 <_start+0x2c>
   11298: 02b5653b     	remw	a0, a0, a1
   1129c: 0005051b     	sext.w	a0, a0
   112a0: ffe00593     	li	a1, -0x2
   112a4: eeb510e3     	bne	a0, a1, 0x11184 <_start+0x2c>
   112a8: 00000593     	li	a1, 0x0
   112ac: 00900513     	li	a0, 0x9
   112b0: 0005869b     	sext.w	a3, a1
   112b4: 00900613     	li	a2, 0x9
   112b8: 00068e63     	beqz	a3, 0x112d4 <_start+0x17c>
   112bc: 0005071b     	sext.w	a4, a0
   112c0: 800007b7     	lui	a5, 0x80000
   112c4: 00f71663     	bne	a4, a5, 0x112d0 <_start+0x178>
   112c8: fff00713     	li	a4, -0x1
   112cc: eae68ce3     	beq	a3, a4, 0x11184 <_start+0x2c>
   112d0: 02b5653b     	remw	a0, a0, a1
   112d4: 0005051b     	sext.w	a0, a0
   112d8: eac516e3     	bne	a0, a2, 0x11184 <_start+0x2c>
   112dc: 80000537     	lui	a0, 0x80000
   112e0: fff00593     	li	a1, -0x1
   112e4: 0005861b     	sext.w	a2, a1
   112e8: 800006b7     	lui	a3, 0x80000
   112ec: 00060c63     	beqz	a2, 0x11304 <_start+0x1ac>
   112f0: 0005071b     	sext.w	a4, a0
   112f4: 00d71663     	bne	a4, a3, 0x11300 <_start+0x1a8>
   112f8: fff00693     	li	a3, -0x1
   112fc: e8d604e3     	beq	a2, a3, 0x11184 <_start+0x2c>
   11300: 02b5653b     	remw	a0, a0, a1
   11304: 0005051b     	sext.w	a0, a0
   11308: e6051ee3     	bnez	a0, 0x11184 <_start+0x2c>
   1130c: ff900513     	li	a0, -0x7
   11310: 0005051b     	sext.w	a0, a0
   11314: 00055a63     	bgez	a0, 0x11328 <_start+0x1d0>
   11318: 40a005b3     	neg	a1, a0
   1131c: 40a0053b     	negw	a0, a0
   11320: e6b512e3     	bne	a0, a1, 0x11184 <_start+0x2c>
   11324: 00058513     	mv	a0, a1
   11328: 0005051b     	sext.w	a0, a0
   1132c: 00700593     	li	a1, 0x7
   11330: e4b51ae3     	bne	a0, a1, 0x11184 <_start+0x2c>
   11334: 80000537     	lui	a0, 0x80000
   11338: fff5051b     	addiw	a0, a0, -0x1
   1133c: 00050593     	mv	a1, a0
   11340: 0005859b     	sext.w	a1, a1
   11344: 0005da63     	bgez	a1, 0x11358 <_start+0x200>
   11348: 40b00633     	neg	a2, a1
   1134c: 40b005bb     	negw	a1, a1
   11350: e2c59ae3     	bne	a1, a2, 0x11184 <_start+0x2c>
   11354: 00060593     	mv	a1, a2
   11358: 0005859b     	sext.w	a1, a1
   1135c: e2a594e3     	bne	a1, a0, 0x11184 <_start+0x2c>
   11360: 800005b7     	lui	a1, 0x80000
   11364: 0005859b     	sext.w	a1, a1
   11368: 80000537     	lui	a0, 0x80000
   1136c: 0005da63     	bgez	a1, 0x11380 <_start+0x228>
   11370: 40b00633     	neg	a2, a1
   11374: 40b005bb     	negw	a1, a1
   11378: e0c596e3     	bne	a1, a2, 0x11184 <_start+0x2c>
   1137c: 00060593     	mv	a1, a2
   11380: 0005859b     	sext.w	a1, a1
   11384: fff5051b     	addiw	a0, a0, -0x1
   11388: dea59ee3     	bne	a1, a0, 0x11184 <_start+0x2c>
   1138c: 05e00893     	li	a7, 0x5e
   11390: 00000513     	li	a0, 0x0
   11394: 00000073     	ecall
   11398: c0001073     	unimp
