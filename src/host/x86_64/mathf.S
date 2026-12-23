/* Mathematics on Float, ours: no libm.
 *
 *   sin cos tan asin acos atan (x) > F      atan2(y,x) > F      exp ln sqrt floor ceil (x) > F      pow(x,y) > F
 *   fma(a,b,c) > F   a*b+c, rounded once: the nearest to the exact one, in any processor
 *   An Int is taken as a Float. Angles are radians. What has no answer (ln(0-1), sqrt(0-1)) is not a number, as in every language.
 *
 * Each ma_ function has x in xmm0 (y in xmm1) and leaves its answer in xmm0. Range reduction, small tables and polynomials that were made
 * for this file; they need FMA, that x86 has since 2013. Without it the x87 unit does the same, slower. Worst errors, measured against 400
 * bits: docs/QA_DEBUG.md.
 */
	.section .note.GNU-stack,"",@progbits
	.section .rodata
	.balign	64
mt_s:	.quad	0xbfc5555555555555, 0x3f81111111110bb2, 0xbf2a01a019e838dd, 0x3ec71de37965c223, 0xbe5ae600acc049e4, 0x3de5e0b044531050
mt_c:	.quad	0x3fa5555555555555, 0xbf56c16c16c16965, 0x3efa01a019f4e54e, 0xbe927e4fa177b6b3, 0x3e21eeb68936641e, 0xbda907d6b08f6dc7
mt_pio2:	.quad	0x3ff921fb54442d18, 0x3c91a62633145c07, 0xb91f1976b7ed8fbc
mt_2opi:	.quad	0x3fe45f306dc9c883
mt_exp:	.quad	0x40671547652b82fe, 0x3f762e42fefa39ef, 0x3c0abc9e3b39803f
mt_et:
	.quad	0x3ff0000000000000, 0x0000000000000000, 0x3ff0163da9fb3335, 0x3c9b3b4f1a88bf6d
	.quad	0x3ff02c9a3e778061, 0xbc7160139cd8dc5d, 0x3ff04315e86e7f85, 0xbc905e7a108766d1
	.quad	0x3ff059b0d3158574, 0x3c8cd2523567f613, 0x3ff0706b29ddf6de, 0xbc8bce8023f98efa
	.quad	0x3ff0874518759bc8, 0x3c60f74e61e6c861, 0x3ff09e3ecac6f383, 0x3c90a3e45b33d398
	.quad	0x3ff0b5586cf9890f, 0x3c979aa65d837b6c, 0x3ff0cc922b7247f7, 0x3c8eb51a92fdeffb
	.quad	0x3ff0e3ec32d3d1a2, 0x3c3ebe3d702f9cd1, 0x3ff0fb66affed31b, 0xbc6a033489906e0b
	.quad	0x3ff11301d0125b51, 0xbc9556522a2fbd0e, 0x3ff12abdc06c31cc, 0xbc5080ef8c4eea55
	.quad	0x3ff1429aaea92de0, 0xbc91c923b9d5f416, 0x3ff15a98c8a58e51, 0x3c80d3e3e95c55af
	.quad	0x3ff172b83c7d517b, 0xbc801b15eaa59348, 0x3ff18af9388c8dea, 0xbc8f1ff055de323d
	.quad	0x3ff1a35beb6fcb75, 0x3c8b898c3f1353bf, 0x3ff1bbe084045cd4, 0xbc96d99c7611eb27
	.quad	0x3ff1d4873168b9aa, 0x3c9aecf73e3a2f5f, 0x3ff1ed5022fcd91d, 0xbc8fe782cb86389e
	.quad	0x3ff2063b88628cd6, 0x3c8a6f4144a6c38c, 0x3ff21f49917ddc96, 0x3c807a05b0e4047d
	.quad	0x3ff2387a6e756238, 0x3c968efde3a8a893, 0x3ff251ce4fb2a63f, 0x3c875e18f274487d
	.quad	0x3ff26b4565e27cdd, 0x3c80472b981fe7f2, 0x3ff284dfe1f56381, 0xbc96b87b3f71085e
	.quad	0x3ff29e9df51fdee1, 0x3c82f7e16d09ab31, 0x3ff2b87fd0dad990, 0xbc3d219b1a6fbffb
	.quad	0x3ff2d285a6e4030b, 0x3c8b3782720c0ab3, 0x3ff2ecafa93e2f56, 0x3c6e149289cecb8f
	.quad	0x3ff306fe0a31b715, 0x3c834d754db0abb6, 0x3ff32170fc4cd831, 0x3c864201e2ac744c
	.quad	0x3ff33c08b26416ff, 0x3c8fdd395dd3f84a, 0x3ff356c55f929ff1, 0xbc86a3803b8e5b04
	.quad	0x3ff371a7373aa9cb, 0xbc924aedcc4b5069, 0x3ff38cae6d05d866, 0xbc9907f81b512d8f
	.quad	0x3ff3a7db34e59ff7, 0xbc71d1e83e9436d2, 0x3ff3c32dc313a8e5, 0xbc991919b3ce1b15
	.quad	0x3ff3dea64c123422, 0x3c859f48a72a4c6c, 0x3ff3fa4504ac801c, 0xbc9312607a28698a
	.quad	0x3ff4160a21f72e2a, 0xbc58a78f4817895b, 0x3ff431f5d950a897, 0xbc7c2c9b67499a1b
	.quad	0x3ff44e086061892d, 0x3c4363ed60c2ac11, 0x3ff46a41ed1d0057, 0x3c9666093b0664ef
	.quad	0x3ff486a2b5c13cd0, 0x3c6ecce1daa10379, 0x3ff4a32af0d7d3de, 0x3c93ff8e3f0f1230
	.quad	0x3ff4bfdad5362a27, 0x3c7690cebb7aafb0, 0x3ff4dcb299fddd0d, 0x3c931dbdeb54e077
	.quad	0x3ff4f9b2769d2ca7, 0xbc8f94340071a38f, 0x3ff516daa2cf6642, 0xbc87deccdc93a34a
	.quad	0x3ff5342b569d4f82, 0xbc78dec6bd0f3860, 0x3ff551a4ca5d920f, 0xbc861246ec7b5cf6
	.quad	0x3ff56f4736b527da, 0x3c93350518fdd78d, 0x3ff58d12d497c7fd, 0x3c7b98b72f8a9b05
	.quad	0x3ff5ab07dd485429, 0x3c9063e1e21c5409, 0x3ff5c9268a5946b7, 0x3c34c7855019c6ea
	.quad	0x3ff5e76f15ad2148, 0x3c9432e62b64c035, 0x3ff605e1b976dc09, 0xbc8ce44a6199769f
	.quad	0x3ff6247eb03a5585, 0xbc8c33c53bef4da8, 0x3ff6434634ccc320, 0xbc845378892be9ae
	.quad	0x3ff6623882552225, 0xbc93cedd78565858, 0x3ff68155d44ca973, 0x3c5710aa807e1964
	.quad	0x3ff6a09e667f3bcd, 0xbc93b3efbf5e2229, 0x3ff6c012750bdabf, 0xbc6a12ad8734b982
	.quad	0x3ff6dfb23c651a2f, 0xbc6367efb86da9ee, 0x3ff6ff7df9519484, 0xbc80dc3d54e08851
	.quad	0x3ff71f75e8ec5f74, 0xbc781f647e5a3ecf, 0x3ff73f9a48a58174, 0xbc86ee4ac08b7db0
	.quad	0x3ff75feb564267c9, 0xbc8619321e55e68a, 0x3ff780694fde5d3f, 0x3c909ccb5e09d4d2
	.quad	0x3ff7a11473eb0187, 0xbc7b32dcb94da51d, 0x3ff7c1ed0130c132, 0x3c94ecfd5467c06b
	.quad	0x3ff7e2f336cf4e62, 0x3c65ebe1abd66c55, 0x3ff80427543e1a12, 0xbc88a1c52fb3cf42
	.quad	0x3ff82589994cce13, 0xbc9369b6f13b3734, 0x3ff8471a4623c7ad, 0xbc805e843a19ff1e
	.quad	0x3ff868d99b4492ed, 0xbc94d450d872576e, 0x3ff88ac7d98a6699, 0x3c90ad675b0e8a00
	.quad	0x3ff8ace5422aa0db, 0x3c8db72fc1f0eab4, 0x3ff8cf3216b5448c, 0xbc65b6609cc5e7ff
	.quad	0x3ff8f1ae99157736, 0x3c7bf68359f35f44, 0x3ff9145b0b91ffc6, 0xbc93091fa71e3d83
	.quad	0x3ff93737b0cdc5e5, 0xbc5da9b88b6c1e29, 0x3ff95a44cbc8520f, 0xbc6c23f97c90b959
	.quad	0x3ff97d829fde4e50, 0xbc92434322f4f9aa, 0x3ff9a0f170ca07ba, 0xbc85ca6cd7668e4b
	.quad	0x3ff9c49182a3f090, 0x3c71affc2b91ce27, 0x3ff9e86319e32323, 0x3c6dd235e10a73bb
	.quad	0x3ffa0c667b5de565, 0xbc87c50422622263, 0x3ffa309bec4a2d33, 0x3c8b1c86e3e231d5
	.quad	0x3ffa5503b23e255d, 0xbc91bbd1d3bcbb15, 0x3ffa799e1330b358, 0x3c90cc319cee31d2
	.quad	0x3ffa9e6b5579fdbf, 0x3c8469846e735ab3, 0x3ffac36bbfd3f37a, 0xbc82dfcd978e9db4
	.quad	0x3ffae89f995ad3ad, 0x3c8c1a7792cb3386, 0x3ffb0e07298db666, 0xbc907b8f4ad1d9fa
	.quad	0x3ffb33a2b84f15fb, 0xbc55c3d956dcaeba, 0x3ffb59728de5593a, 0xbc90a40e3da6f640
	.quad	0x3ffb7f76f2fb5e47, 0xbc68d6f438ad9334, 0x3ffba5b030a1064a, 0xbc91eee26b588a36
	.quad	0x3ffbcc1e904bc1d2, 0x3c74ffd70a5fddcd, 0x3ffbf2c25bd71e09, 0xbc91bdfbfa9298ad
	.quad	0x3ffc199bdd85529c, 0x3c736eae30af0cb3, 0x3ffc40ab5fffd07a, 0x3c8ee3325c9ffd93
	.quad	0x3ffc67f12e57d14b, 0x3c84e08fd10959ac, 0x3ffc8f6d9406e7b5, 0x3c63cdaf384e1a67
	.quad	0x3ffcb720dcef9069, 0x3c676b2c6c921968, 0x3ffcdf0b555dc3fa, 0xbc808a1883ccb5d2
	.quad	0x3ffd072d4a07897c, 0xbc8fad5d3ffffa6f, 0x3ffd2f87080d89f2, 0xbc900dae3875a949
	.quad	0x3ffd5818dcfba487, 0x3c74a385a63d07a7, 0x3ffd80e316c98398, 0xbc82919e2040220f
	.quad	0x3ffda9e603db3285, 0x3c8e5a50d5c192ac, 0x3ffdd321f301b460, 0x3c843a59ac016b4b
	.quad	0x3ffdfc97337b9b5f, 0xbc82d52107b43e1f, 0x3ffe264614f5a129, 0xbc892ab93b470dc9
	.quad	0x3ffe502ee78b3ff6, 0x3c74b604603a88d3, 0x3ffe7a51fbc74c83, 0x3c83c5ec519d7271
	.quad	0x3ffea4afa2a490da, 0xbc8ff7128fd391f1, 0x3ffecf482d8e67f1, 0xbc8dae98e223747d
	.quad	0x3ffefa1bee615a27, 0x3c8ec3bc41aa2008, 0x3fff252b376bba97, 0x3c842b94c3a9eb32
	.quad	0x3fff50765b6e4540, 0x3c8a64a931d185ed, 0x3fff7bfdad9cbe14, 0xbc8e37bae43be3ed
	.quad	0x3fffa7c1819e90d8, 0x3c77893b4d91cd9c, 0x3fffd3c22b8f71f1, 0x3c5305c14160cc89
mt_ln2:	.quad	0x3fe62e42fefa3800, 0x3d2ef35793c76730
mt_lt:
	.quad	0x3ff7300000000000, 0xbfd7bede0a37b000, 0x3cf018783cb9801a, 0x0000000000000000
	.quad	0x3ff7100000000000, 0xbfd7664e1239e000, 0x3d30c4fb6aeb27af, 0x0000000000000000
	.quad	0x3ff6f00000000000, 0xbfd70d42e2789000, 0xbd21aead337ee287, 0x0000000000000000
	.quad	0x3ff6d00000000000, 0xbfd6b3bb22359000, 0xbd30f6257a933268, 0x0000000000000000
	.quad	0x3ff6b00000000000, 0xbfd659b57303e000, 0xbd1f281db0af8efc, 0x0000000000000000
	.quad	0x3ff6900000000000, 0xbfd5ff3070a79000, 0xbd2e9e439f105039, 0x0000000000000000
	.quad	0x3ff6700000000000, 0xbfd5a42ab0f4d000, 0x3cde63af2df7ba69, 0x0000000000000000
	.quad	0x3ff6500000000000, 0xbfd548a2c3add000, 0xbd23167e63081cf7, 0x0000000000000000
	.quad	0x3ff6300000000000, 0xbfd4ec9732600000, 0xbd234d7aaf04d104, 0x0000000000000000
	.quad	0x3ff6100000000000, 0xbfd4900680401000, 0x3d38bccffe1a0f8c, 0x0000000000000000
	.quad	0x3ff5f00000000000, 0xbfd432ef2a04f000, 0x3d3fb129931715ad, 0x0000000000000000
	.quad	0x3ff5e00000000000, 0xbfd404308686a000, 0xbd3f8ef43049f7d3, 0x0000000000000000
	.quad	0x3ff5c00000000000, 0xbfd3a64c55694000, 0xbd37a71cbcd735d0, 0x0000000000000000
	.quad	0x3ff5a00000000000, 0xbfd347dd9a988000, 0x3d25594dd4c58092, 0x0000000000000000
	.quad	0x3ff5800000000000, 0xbfd2e8e2bae12000, 0x3d267b1e99b72bd8, 0x0000000000000000
	.quad	0x3ff5600000000000, 0xbfd2895a13de8000, 0xbd3a8d7ad24c13f0, 0x0000000000000000
	.quad	0x3ff5400000000000, 0xbfd22941fbcf8000, 0x3d3a6976f5eb0963, 0x0000000000000000
	.quad	0x3ff5300000000000, 0xbfd1f8ff9e48a000, 0xbd27946c040cbe77, 0x0000000000000000
	.quad	0x3ff5100000000000, 0xbfd1980d2dd42000, 0xbd2b7b3a7a361c9a, 0x0000000000000000
	.quad	0x3ff4f00000000000, 0xbfd136870293b000, 0x3d3d3e8499d67123, 0x0000000000000000
	.quad	0x3ff4e00000000000, 0xbfd1058bf9ae5000, 0x3d34ab9d817d52cd, 0x0000000000000000
	.quad	0x3ff4c00000000000, 0xbfd0a324e2739000, 0xbd0c6bee7ef4030e, 0x0000000000000000
	.quad	0x3ff4a00000000000, 0xbfd0402594b4d000, 0xbcf036b89ef42d7f, 0x0000000000000000
	.quad	0x3ff4900000000000, 0xbfd00e6c45ad5000, 0xbcdcc68d52e01203, 0x0000000000000000
	.quad	0x3ff4700000000000, 0xbfcf550a564b8000, 0x3d2323e3a09202fe, 0x0000000000000000
	.quad	0x3ff4500000000000, 0xbfce8c0252aa6000, 0x3d26805b80e8e6ff, 0x0000000000000000
	.quad	0x3ff4400000000000, 0xbfce27076e2b0000, 0x3d3a342c2af0003c, 0x0000000000000000
	.quad	0x3ff4200000000000, 0xbfcd5c216b4fc000, 0x3d21ba91bbca681b, 0x0000000000000000
	.quad	0x3ff4000000000000, 0xbfcc8ff7c79aa000, 0x3d27794f689f8434, 0x0000000000000000
	.quad	0x3ff3f00000000000, 0xbfcc2968558c2000, 0x3d2cfd73dee38a40, 0x0000000000000000
	.quad	0x3ff3d00000000000, 0xbfcb5b519e8fc000, 0x3d34b722ec011f31, 0x0000000000000000
	.quad	0x3ff3c00000000000, 0xbfcaf3c94e80c000, 0x3cba4e633fcd9066, 0x0000000000000000
	.quad	0x3ff3a00000000000, 0xbfca23bc1fe2c000, 0x3d3539cd91dc9f0b, 0x0000000000000000
	.quad	0x3ff3900000000000, 0xbfc9bb362e7e0000, 0x3d21f2a8a1ce0ffc, 0x0000000000000000
	.quad	0x3ff3700000000000, 0xbfc8e928de886000, 0xbd3a8154b13d72d5, 0x0000000000000000
	.quad	0x3ff3600000000000, 0xbfc87fa06520c000, 0xbd322120401202fc, 0x0000000000000000
	.quad	0x3ff3400000000000, 0xbfc7ab890210e000, 0x3d2bdb9072534a58, 0x0000000000000000
	.quad	0x3ff3300000000000, 0xbfc740f8f5404000, 0x3d30b66c99018aa1, 0x0000000000000000
	.quad	0x3ff3200000000000, 0xbfc6d60fe719e000, 0x3d3bc6e557134767, 0x0000000000000000
	.quad	0x3ff3000000000000, 0xbfc5ff3070a7a000, 0x3d38586f183bebf2, 0x0000000000000000
	.quad	0x3ff2f00000000000, 0xbfc59338d9982000, 0xbcf0ba68b7555d4a, 0x0000000000000000
	.quad	0x3ff2d00000000000, 0xbfc4ba36f39a6000, 0x3d34354bb3f219e5, 0x0000000000000000
	.quad	0x3ff2c00000000000, 0xbfc44d2b6ccb8000, 0x3d170cc16135783c, 0x0000000000000000
	.quad	0x3ff2b00000000000, 0xbfc3dfc2b0ecc000, 0xbd28a72a62b8c13f, 0x0000000000000000
	.quad	0x3ff2900000000000, 0xbfc303d718e48000, 0x3cd680b5ce3ecb05, 0x0000000000000000
	.quad	0x3ff2800000000000, 0xbfc29552f8200000, 0x3d35b967f4471dfc, 0x0000000000000000
	.quad	0x3ff2700000000000, 0xbfc2266f190a6000, 0x3d24d20ab840e7f6, 0x0000000000000000
	.quad	0x3ff2500000000000, 0xbfc1478584674000, 0xbd1563451027c750, 0x0000000000000000
	.quad	0x3ff2400000000000, 0xbfc0d77e7cd08000, 0xbd3cb2cd2ee2f482, 0x0000000000000000
	.quad	0x3ff2300000000000, 0xbfc0671512ca6000, 0x3d2a47579cdc0a3d, 0x0000000000000000
	.quad	0x3ff2100000000000, 0xbfbf0a30c0118000, 0x3d3d599e83368e91, 0x0000000000000000
	.quad	0x3ff2000000000000, 0xbfbe27076e2b0000, 0x3d2a342c2af0003c, 0x0000000000000000
	.quad	0x3ff1f00000000000, 0xbfbd4313d66cc000, 0x3d29454379135713, 0x0000000000000000
	.quad	0x3ff1e00000000000, 0xbfbc5e548f5bc000, 0xbd1d0c57585fbe06, 0x0000000000000000
	.quad	0x3ff1c00000000000, 0xbfba926d3a4ac000, 0xbd3563650bd22a9c, 0x0000000000000000
	.quad	0x3ff1b00000000000, 0xbfb9ab4246204000, 0x3d28a64826787061, 0x0000000000000000
	.quad	0x3ff1a00000000000, 0xbfb8c345d6318000, 0xbd3b20f5acb42a66, 0x0000000000000000
	.quad	0x3ff1900000000000, 0xbfb7da766d7b0000, 0xbd32cc844480c89b, 0x0000000000000000
	.quad	0x3ff1700000000000, 0xbfb60658a9374000, 0xbd30c3b1dee9c4f8, 0x0000000000000000
	.quad	0x3ff1600000000000, 0xbfb51b073f060000, 0xbd383f69278e686a, 0x0000000000000000
	.quad	0x3ff1500000000000, 0xbfb42edcbea64000, 0xbd1bc0eeea7c9acd, 0x0000000000000000
	.quad	0x3ff1400000000000, 0xbfb341d7961bc000, 0xbd31d09299837610, 0x0000000000000000
	.quad	0x3ff1300000000000, 0xbfb253f62f0a0000, 0xbd3416f8fb69a701, 0x0000000000000000
	.quad	0x3ff1200000000000, 0xbfb16536eea38000, 0x3d147c5e768fa309, 0x0000000000000000
	.quad	0x3ff1000000000000, 0xbfaf0a30c0118000, 0x3d2d599e83368e91, 0x0000000000000000
	.quad	0x3ff0f00000000000, 0xbfad276b8adb0000, 0xbd16a423c78a64b0, 0x0000000000000000
	.quad	0x3ff0e00000000000, 0xbfab42dd71198000, 0x3d1c827ae5d6704c, 0x0000000000000000
	.quad	0x3ff0d00000000000, 0xbfa95c830ec90000, 0x3d2c148297c5feb8, 0x0000000000000000
	.quad	0x3ff0c00000000000, 0xbfa77458f6330000, 0x3d3181dce586af09, 0x0000000000000000
	.quad	0x3ff0b00000000000, 0xbfa58a5bafc90000, 0x3d2b2b739570ad39, 0x0000000000000000
	.quad	0x3ff0a00000000000, 0xbfa39e87b9fe8000, 0xbd3eafd480ad9015, 0x0000000000000000
	.quad	0x3ff0900000000000, 0xbfa1b0d989240000, 0x3d33401e9ae889bb, 0x0000000000000000
	.quad	0x3ff0800000000000, 0xbf9f829b0e780000, 0xbd2980267c7e09e4, 0x0000000000000000
	.quad	0x3ff0700000000000, 0xbf9b9fc027b00000, 0x3d3b9a010ae6922a, 0x0000000000000000
	.quad	0x3ff0600000000000, 0xbf97b91b07d60000, 0x3d33b955b602ace4, 0x0000000000000000
	.quad	0x3ff0500000000000, 0xbf93cea443470000, 0x3d36a2c432d6a40b, 0x0000000000000000
	.quad	0x3ff0400000000000, 0xbf8fc0a8b0fc0000, 0xbcdf1e7cf6d3a69c, 0x0000000000000000
	.quad	0x3ff0300000000000, 0xbf87dc475f820000, 0x3d3eb1245b5da1f5, 0x0000000000000000
	.quad	0x3ff0200000000000, 0xbf7fe02a6b100000, 0xbd19e23f0dda40e4, 0x0000000000000000
	.quad	0x3ff0000000000000, 0x0000000000000000, 0x0000000000000000, 0x0000000000000000
	.quad	0x3ff0000000000000, 0x0000000000000000, 0x0000000000000000, 0x0000000000000000
	.quad	0x3fefa00000000000, 0x3f882448a3880000, 0x3d34554412c584e0, 0x0000000000000000
	.quad	0x3fef600000000000, 0x3f9432a925980000, 0x3d098139928637fe, 0x0000000000000000
	.quad	0x3fef200000000000, 0x3f9c63d2ec150000, 0xbd35439ce030a687, 0x0000000000000000
	.quad	0x3feee00000000000, 0x3fa252f32f8d0000, 0x3d283e9ae021b67b, 0x0000000000000000
	.quad	0x3feea00000000000, 0x3fa67c94f2d48000, 0x3d3dac20827cca0c, 0x0000000000000000
	.quad	0x3fee800000000000, 0x3fa894aa149f8000, 0x3d39a19a8be97661, 0x0000000000000000
	.quad	0x3fee400000000000, 0x3faccb73cddd8000, 0x3d3965c36e09f5fe, 0x0000000000000000
	.quad	0x3fee000000000000, 0x3fb08598b59e4000, 0xbd17e5dd7009902c, 0x0000000000000000
	.quad	0x3fedc00000000000, 0x3fb2aa04a4470000, 0x3d37a48ba8b1cb41, 0x0000000000000000
	.quad	0x3feda00000000000, 0x3fb3bdf5a7d20000, 0xbd319bd0ad125895, 0x0000000000000000
	.quad	0x3fed600000000000, 0x3fb5e95a4d978000, 0x3d31cb7ce1d17171, 0x0000000000000000
	.quad	0x3fed200000000000, 0x3fb8197e2f410000, 0xbd3c0fe460d20041, 0x0000000000000000
	.quad	0x3fed000000000000, 0x3fb9335e5d594000, 0x3d23115c3abd47da, 0x0000000000000000
	.quad	0x3fecc00000000000, 0x3fbb6ac88dad4000, 0x3d3b1bdff50225c7, 0x0000000000000000
	.quad	0x3fec800000000000, 0x3fbda72763844000, 0x3d1a89401fa71733, 0x0000000000000000
	.quad	0x3fec600000000000, 0x3fbec739830a0000, 0x3d311fcba80cdd10, 0x0000000000000000
	.quad	0x3fec200000000000, 0x3fc08598b59e4000, 0xbd27e5dd7009902c, 0x0000000000000000
	.quad	0x3fec000000000000, 0x3fc1178e8227e000, 0x3d21ef78ce2d07f2, 0x0000000000000000
	.quad	0x3febc00000000000, 0x3fc23d712a49c000, 0x3d100d238fd3df5c, 0x0000000000000000
	.quad	0x3feba00000000000, 0x3fc2d1610c868000, 0x3d039d6ccb81b4a1, 0x0000000000000000
	.quad	0x3feb600000000000, 0x3fc3fb45a5992000, 0x3d319713c0cae559, 0x0000000000000000
	.quad	0x3feb400000000000, 0x3fc4913d8333c000, 0xbd353e43558124c4, 0x0000000000000000
	.quad	0x3feb000000000000, 0x3fc5bf406b544000, 0xbd127023eb68981c, 0x0000000000000000
	.quad	0x3feae00000000000, 0x3fc6574ebe8c2000, 0xbd398c1d34f0f462, 0x0000000000000000
	.quad	0x3feaa00000000000, 0x3fc7898d85444000, 0x3d38e67be3dbaf3f, 0x0000000000000000
	.quad	0x3fea800000000000, 0x3fc823c16551a000, 0x3d1e0ddb9a631e83, 0x0000000000000000
	.quad	0x3fea600000000000, 0x3fc8beafeb390000, 0xbd073d54aae92cd1, 0x0000000000000000
	.quad	0x3fea200000000000, 0x3fc9f6c40708a000, 0xbd3337d94bcd3f43, 0x0000000000000000
	.quad	0x3fea000000000000, 0x3fca93ed3c8ae000, 0xbd28724350562169, 0x0000000000000000
	.quad	0x3fe9e00000000000, 0x3fcb31d8575bc000, 0x3d3c794e562a63cb, 0x0000000000000000
	.quad	0x3fe9a00000000000, 0x3fcc6ffbc6f00000, 0x3d3ee138d3a69d43, 0x0000000000000000
	.quad	0x3fe9800000000000, 0x3fcd1037f2656000, 0xbd084a7e75b6f6e4, 0x0000000000000000
	.quad	0x3fe9600000000000, 0x3fcdb13db0d48000, 0x3d32806a847527e6, 0x0000000000000000
	.quad	0x3fe9400000000000, 0x3fce530effe72000, 0xbd3fdbdbb13f7c18, 0x0000000000000000
	.quad	0x3fe9000000000000, 0x3fcf991c6cb3c000, 0xbd390d04cd7cc834, 0x0000000000000000
	.quad	0x3fe8e00000000000, 0x3fd01eae5626c000, 0x3d3a43dcfade85ae, 0x0000000000000000
	.quad	0x3fe8c00000000000, 0x3fd07138604d6000, 0xbd3e76324e912b17, 0x0000000000000000
	.quad	0x3fe8a00000000000, 0x3fd0c42d67616000, 0x3d27188b163ceae9, 0x0000000000000000
	.quad	0x3fe8800000000000, 0x3fd1178e8227e000, 0x3d31ef78ce2d07f2, 0x0000000000000000
	.quad	0x3fe8400000000000, 0x3fd1bf99635a7000, 0xbd31ac89575c2125, 0x0000000000000000
	.quad	0x3fe8200000000000, 0x3fd214456d0ec000, 0xbd3caf0428b728a3, 0x0000000000000000
	.quad	0x3fe8000000000000, 0x3fd269621134e000, 0xbd31b61f10522625, 0x0000000000000000
	.quad	0x3fe7e00000000000, 0x3fd2bef07cdc9000, 0x3d2a9cfa4a5004f4, 0x0000000000000000
	.quad	0x3fe7c00000000000, 0x3fd314f1e1d36000, 0xbd28e27ad3213cb8, 0x0000000000000000
	.quad	0x3fe7a00000000000, 0x3fd36b6776be1000, 0x3d116ecdb0f177c8, 0x0000000000000000
	.quad	0x3fe7800000000000, 0x3fd3c25277333000, 0x3d183b54b606bd5c, 0x0000000000000000
	.quad	0x3fe7600000000000, 0x3fd419b423d5f000, 0xbd3ce379226de3ec, 0x0000000000000000
mt_l:	.quad	0x3fd5555555555555, 0xbfd000000000002d, 0x3fc9999999999abd, 0xbfc5555554a20bf0, 0x3fc24924911a44c8, 0xbfc000599fb0a19f, 0x3fbc7298a1ecc045
mt_at:
	.quad	0x0000000000000000, 0x0000000000000000
	.quad	0x3f9ffd55bba97625, 0xbc35ec431444912c
	.quad	0x3faff55bb72cfdea, 0xbc3c934d86d23f1d
	.quad	0x3fb7ee182602f10f, 0xbc5cfb654c0c3d98
	.quad	0x3fbfd5ba9aac2f6e, 0xbc4cd37686760c17
	.quad	0x3fc3d6eee8c6626c, 0x3c661a3b0ce9281b
	.quad	0x3fc7b97b4bce5b02, 0x3c5347b0b4f881ca
	.quad	0x3fcb90d7529260a2, 0x3c217b10d2e0e5ab
	.quad	0x3fcf5b75f92c80dd, 0x3c68ab6e3cf7afbd
	.quad	0x3fd18bf5a30bf178, 0x3c630ca4748b1bf9
	.quad	0x3fd362773707ebcc, 0xbc6963a544b672d8
	.quad	0x3fd530ad9951cd4a, 0xbc62566480884082
	.quad	0x3fd6f61941e4def1, 0xbc7c63aae6f6e918
	.quad	0x3fd8b24d394a1b25, 0x3c7b6d0ba3748fa8
	.quad	0x3fda64eec3cc23fd, 0xbc724dec1b50b7ff
	.quad	0x3fdc0db4c94ec9f0, 0xbc7cc1ce70934c34
	.quad	0x3fddac670561bb4f, 0x3c7a2b7f222f65e2
	.quad	0x3fdf40dd0b541418, 0xbc6a3992dc382a23
	.quad	0x3fe0657e94db30d0, 0xbc7d5b495f6349e6
	.quad	0x3fe1255d9bfbd2a9, 0xbc52bdaee1c0ee35
	.quad	0x3fe1e00babdefeb4, 0xbc5928df287a668f
	.quad	0x3fe2958e59308e31, 0xbc709e73b0c6c087
	.quad	0x3fe345f01cce37bb, 0x3c81021137c71102
	.quad	0x3fe3f13fb89e96f4, 0x3c7ecf8b492644f0
	.quad	0x3fe4978fa3269ee1, 0x3c72419a87f2a458
	.quad	0x3fe538f57b89061f, 0xbc81bb74abda520c
	.quad	0x3fe5d58987169b18, 0x3c60028e4bc5e7ca
	.quad	0x3fe66d663923e087, 0xbc76ea6febe8bbba
	.quad	0x3fe700a7c5784634, 0xbc78c34d25aadef6
	.quad	0x3fe78f6bbd5d315e, 0x3c8406a089803740
	.quad	0x3fe819d0b7158a4d, 0xbc7bf76229d3b917
	.quad	0x3fe89ff5ff57f1f8, 0xbc855b9a5e177a1b
	.quad	0x3fe921fb54442d18, 0x3c81a62633145c07
mt_a:	.quad	0xbfd5555555555555, 0x3fc9999999996677, 0xbfc2492482cd0b28, 0x3fbc6ec6ca1ac8f8
mt_bits:
	.quad	0xa2f9836e4e441529, 0xfc2757d1f534ddc0, 0xdb6295993c439041, 0xfe5163abdebbc561
	.quad	0xb7246e3a424dd2e0, 0x06492eea09d1921c, 0xfe1deb1cb129a73e, 0xe88235f52ebb4484
	.quad	0xe99c7026b45f7e41, 0x3991d639835339f4, 0x9c845f8bbdf9283b, 0x1ff897ffde05980f
	.quad	0xef2f118b5a0a6d1f, 0x6d367ecf27cb09b7, 0x4f463f669e5fea2d, 0x7527bac7ebe5f17b
	.quad	0x3d0739f78a5292ea, 0x6bfb5fb11f8d5d08, 0x56033046fc7b6bab, 0xf0cfbc209af4361d
mt_as:	.quad	0x3fc5555555555556, 0x3fb3333333332e3f, 0x3fa6db6db6e3eef6, 0x3f9f1c71c1614a50, 0x3f96e8bb2ee8a91c, 0x3f91c4d1b9125a53, 0x3f8c9d1fe64fc45c, 0x3f8780a1b5893f7e, 0x3f852f516652735a, 0x3f75fcd17d637cb5, 0x3f920fd773b26a55, 0xbf8f28d98b36116f, 0x3f9db22f96735d3a
	.balign	16
mt_abs:	.quad	0x7fffffffffffffff, 0
mt_neg:	.quad	0x8000000000000000, 0
mt_one:	.double	1.0
mt_half: .double 0.5
mt_e3:	.double	0.16666666666666666
mt_e4:	.double	0.041666666666666664
mt_e5:	.double	0.008333333333333333
mt_pi4:	.double	0.7853981633974483
mt_big:	.double	1073741824.0
mt_max:	.double	709.782712893384
mt_min:	.double	-745.1332191019412
mt_inf:	.quad	0x7ff0000000000000
mt_nan:	.quad	0x7ff8000000000000
mt_2p54: .double 18014398509481984.0
mt_pi:	.quad	0x400921fb54442d18, 0x3ca1a62633145c07
mt_2m64: .quad	0x3bf0000000000000
mt_shift: .quad	0x4338000000000000			/* 1.5 * 2^52: added, a number is made whole and its last bits are that number */
mt_32f:	.float	32.0
	.balign	8
mt_tiny: .double 7.450580596923828e-09
mt_800:	.double	800.0
mt_1100: .double 1100.0
	.text

/* has it FMA? once */
	.type	ma_hasf, @function
ma_hasf:
	movl	ma_has(%rip), %eax
	testl	%eax, %eax
	je	1f
	cmpl	$1, %eax
	ret
1:	pushq	%rbx
	movl	$1, %eax
	xorl	%ecx, %ecx
	cpuid
	andl	$0x18001000, %ecx		/* FMA, OSXSAVE, AVX */
	cmpl	$0x18001000, %ecx
	movl	$2, %ecx
	jne	2f
	pushq	%rcx
	xorl	%ecx, %ecx
	xgetbv
	popq	%rcx
	andl	$6, %eax
	cmpl	$6, %eax
	jne	2f
	movl	$1, %ecx
2:	movl	%ecx, ma_has(%rip)
	popq	%rbx
	jmp	ma_hasf
	.local	ma_has
	.comm	ma_has, 4, 4

/* ---- sin, cos, tan ---- */

/* xmm0 an angle > xmm0 xmm1 what is left of it, high and low, and in eax how many quarters were taken (the last two bits count) */
	.type	ma_turn, @function
ma_turn:
	vandpd	mt_abs(%rip), %xmm0, %xmm2
	xorl	%eax, %eax
	vucomisd mt_pi4(%rip), %xmm2
	ja	1f
	vxorpd	%xmm1, %xmm1, %xmm1
	ret
1:	vucomisd mt_big(%rip), %xmm2
	ja	2f
	vmovsd	mt_shift(%rip), %xmm4
	vmovapd	%xmm4, %xmm3
	vfmadd231sd mt_2opi(%rip), %xmm0, %xmm3
	vmovd	%xmm3, %eax			/* the nearest */
	vsubsd	%xmm4, %xmm3, %xmm3
	vfnmadd231sd mt_pio2(%rip), %xmm3, %xmm0
	vmulsd	mt_pio2+8(%rip), %xmm3, %xmm4
	vmovsd	mt_pio2+8(%rip), %xmm5		/* what that product lost */
	vfmsub213sd %xmm4, %xmm3, %xmm5
	vsubsd	%xmm4, %xmm0, %xmm2
	vsubsd	%xmm2, %xmm0, %xmm1
	vsubsd	%xmm4, %xmm1, %xmm1
	vsubsd	%xmm5, %xmm1, %xmm1
	vfnmadd231sd mt_pio2+16(%rip), %xmm3, %xmm1
	vmovapd	%xmm2, %xmm0
	ret
/* a huge one: its product with the bits of 2/pi that matter */
2:	vmovq	%xmm0, %rax
	movq	%rax, %r10			/* its sign */
	shrq	$52, %rax
	andl	$0x7ff, %eax
	cmpl	$0x7ff, %eax
	je	9f
	subl	$1075, %eax			/* x = m * 2^e */
	movabsq	$0xfffffffffffff, %rcx
	movq	%r10, %r8
	andq	%rcx, %r8
	incq	%rcx
	orq	%rcx, %r8
	/* bits of 2/pi from e-2 on (what is before gives whole turns): 192 of them */
	subl	$2, %eax
	jns	3f
	movl	%eax, %ecx			/* before the first bit there are zeros */
	negl	%ecx
	movq	mt_bits(%rip), %rdi
	movq	mt_bits+8(%rip), %r9
	xorl	%esi, %esi
	movq	mt_bits+16(%rip), %rdx
	shrdq	%cl, %r9, %rdx
	shrdq	%cl, %rdi, %r9
	shrq	%cl, %rdi
	movq	%rdi, %rsi
	movq	%r9, %rdi
	movq	%rdx, %r9
	jmp	31f
3:	movl	%eax, %ecx
	shrl	$6, %eax
	andl	$63, %ecx
	leaq	mt_bits(%rip), %r11
	leaq	(%r11,%rax,8), %r11
	movq	(%r11), %rsi
	movq	8(%r11), %rdi
	movq	16(%r11), %r9
	movq	24(%r11), %rdx
	shldq	%cl, %rdi, %rsi
	shldq	%cl, %r9, %rdi
	shldq	%cl, %rdx, %r9
31:	/* m * (rsi rdi r9), its low 192 bits: the two highest are the quarter */
	movq	%r9, %rax
	mulq	%r8
	movq	%rdx, %r9			/* the lowest word is not needed */
	movq	%rdi, %rax
	mulq	%r8
	addq	%rax, %r9
	adcq	$0, %rdx
	imulq	%r8, %rsi
	addq	%rdx, %rsi			/* rsi r9: the number in quarters, 2 bits before the point */
	movq	%rsi, %rax
	shrq	$62, %rax
	shldq	$2, %r9, %rsi
	shlq	$2, %r9
	testq	%rsi, %rsi			/* more than half: one more, and what is left is negative */
	jns	4f
	incl	%eax
4:	vcvtsi2sd %rsi, %xmm3, %xmm3		/* as a signed fraction of 2^64 */
	shrq	$1, %r9
	vcvttsd2si %xmm3, %rcx
	subq	%rcx, %rsi			/* what the conversion rounded */
	vcvtsi2sd %rsi, %xmm4, %xmm4
	vcvtsi2sd %r9, %xmm5, %xmm5
	vmulsd	mt_2m64(%rip), %xmm3, %xmm3
	vmulsd	mt_2m64(%rip), %xmm4, %xmm4
	vmulsd	mt_2m64(%rip), %xmm5, %xmm5
	vmulsd	mt_2m64(%rip), %xmm5, %xmm5
	vaddsd	%xmm5, %xmm5, %xmm5
	vaddsd	%xmm5, %xmm4, %xmm4
	vmulsd	mt_pio2(%rip), %xmm3, %xmm0	/* and by a quarter of a turn */
	vmovapd	%xmm3, %xmm1
	vfmsub132sd mt_pio2(%rip), %xmm0, %xmm1
	vfmadd231sd mt_pio2+8(%rip), %xmm3, %xmm1
	vfmadd231sd mt_pio2(%rip), %xmm4, %xmm1
	vaddsd	%xmm1, %xmm0, %xmm2
	vsubsd	%xmm2, %xmm0, %xmm0
	vaddsd	%xmm1, %xmm0, %xmm1
	vmovapd	%xmm2, %xmm0
	testq	%r10, %r10
	jns	5f
	negl	%eax
	vxorpd	mt_neg(%rip), %xmm0, %xmm0
	vxorpd	mt_neg(%rip), %xmm1, %xmm1
5:	ret
9:	vmovsd	mt_nan(%rip), %xmm0
	vmovsd	mt_nan(%rip), %xmm1
	xorl	%eax, %eax
	ret

/* the polynomial of 6 at \t, in \z (\z2 its square) > \o. \a \b are lost */
	.macro	SIX t, z, z2, o, a, b
	vmovsd	\t+40(%rip), \o
	vfmadd213sd \t+32(%rip), \z, \o
	vmovsd	\t+24(%rip), \a
	vfmadd213sd \t+16(%rip), \z, \a
	vmovsd	\t+8(%rip), \b
	vfmadd213sd \t(%rip), \z, \b
	vfmadd213sd \a, \z2, \o
	vfmadd213sd \b, \z2, \o
	.endm
	.macro	SINE				/* of xmm0 + xmm1 */
	vmulsd	%xmm0, %xmm0, %xmm2
	vmulsd	%xmm2, %xmm2, %xmm3
	SIX	mt_s, %xmm2, %xmm3, %xmm4, %xmm5, %xmm6
	vmulsd	%xmm0, %xmm2, %xmm5
	vmulsd	mt_half(%rip), %xmm2, %xmm6
	vfnmadd213sd %xmm1, %xmm1, %xmm6
	vfmadd213sd %xmm6, %xmm5, %xmm4
	vaddsd	%xmm4, %xmm0, %xmm0
	.endm
	.macro	COSINE
	vmulsd	%xmm0, %xmm0, %xmm2
	vmulsd	%xmm2, %xmm2, %xmm3
	SIX	mt_c, %xmm2, %xmm3, %xmm4, %xmm5, %xmm6
	vmulsd	%xmm3, %xmm4, %xmm4
	vfnmadd231sd %xmm1, %xmm0, %xmm4
	vmulsd	mt_half(%rip), %xmm2, %xmm5
	vmovsd	mt_one(%rip), %xmm6
	vsubsd	%xmm5, %xmm6, %xmm3
	vsubsd	%xmm3, %xmm6, %xmm6
	vsubsd	%xmm5, %xmm6, %xmm6
	vaddsd	%xmm4, %xmm6, %xmm4
	vaddsd	%xmm4, %xmm3, %xmm0
	.endm
	.globl	ma_sin, ma_cos
	.type	ma_sin, @function
	.balign	32
ma_sin:
	cmpl	$1, ma_has(%rip)
	jne	mx_sin
	vandpd	mt_abs(%rip), %xmm0, %xmm2	/* so small that it is its own answer; -0 too */
	vucomisd mt_tiny(%rip), %xmm2
	jb	ma_same
	call	ma_turn
	testb	$1, %al
	jne	2f
	SINE
1:	testb	$2, %al
	jne	3f
	ret
2:	COSINE
	jmp	1b
3:	vxorpd	mt_neg(%rip), %xmm0, %xmm0
	ret
	.type	ma_cos, @function
	.balign	32
ma_cos:
	cmpl	$1, ma_has(%rip)
	jne	mx_cos
	call	ma_turn
	incl	%eax
	testb	$1, %al
	jne	2b
	SINE
	jmp	1b
	.globl	ma_tan
ma_tan:
	cmpl	$1, ma_has(%rip)
	jne	mx_tan
	vandpd	mt_abs(%rip), %xmm0, %xmm2	/* so small that it is its own answer; -0 too */
	vucomisd mt_tiny(%rip), %xmm2
	jb	ma_same
	call	ma_turn
	vmovapd	%xmm0, %xmm7
	vmovapd	%xmm1, %xmm8
	SINE
	vmovapd	%xmm0, %xmm9
	vmovapd	%xmm7, %xmm0
	vmovapd	%xmm8, %xmm1
	COSINE
	testb	$1, %al
	jne	1f
	vdivsd	%xmm0, %xmm9, %xmm0
	ret
1:	vdivsd	%xmm9, %xmm0, %xmm0
	vxorpd	mt_neg(%rip), %xmm0, %xmm0
	ret

/* ---- exp, ln, pow ---- */
	.globl	ma_exp
	.type	ma_exp, @function
	.balign	32
ma_exp:
	cmpl	$1, ma_has(%rip)
	jne	mx_exp
	.macro	EXPN				/* 128 parts for each power of 2: eax which, xmm0 what is left */
	vucomisd mt_max(%rip), %xmm0
	ja	7f
	jp	8f
	vucomisd mt_min(%rip), %xmm0
	jb	6f
	vmovsd	mt_shift(%rip), %xmm3
	vmovapd	%xmm3, %xmm2
	vfmadd231sd mt_exp(%rip), %xmm0, %xmm2
	vmovd	%xmm2, %eax
	vsubsd	%xmm3, %xmm2, %xmm2
	vfnmadd231sd mt_exp+8(%rip), %xmm2, %xmm0
	vfnmadd231sd mt_exp+16(%rip), %xmm2, %xmm0
	.endm
	EXPN
	jmp	ma_exp3
/* e to xmm0 + xmm1, the second one very small */
ma_exp2:
	EXPN
	vaddsd	%xmm1, %xmm0, %xmm0
ma_exp3:
	movl	%eax, %ecx
	andl	$127, %ecx
	sarl	$7, %eax
	shll	$4, %ecx
	leaq	mt_et(%rip), %rdx
	addq	%rdx, %rcx
	vmulsd	%xmm0, %xmm0, %xmm2		/* r + r2/2 + r3/6 + r4/24 + r5/120 */
	vmovsd	mt_e4(%rip), %xmm3
	vfmadd231sd mt_e5(%rip), %xmm0, %xmm3
	vmovsd	mt_half(%rip), %xmm4
	vfmadd231sd mt_e3(%rip), %xmm0, %xmm4
	vfmadd213sd %xmm4, %xmm2, %xmm3
	vaddsd	8(%rcx), %xmm0, %xmm0
	vfmadd213sd %xmm0, %xmm2, %xmm3
	vmovsd	(%rcx), %xmm0
	cmpl	$-1021, %eax
	jle	5f
	cmpl	$1023, %eax
	jg	4f
	shlq	$52, %rax			/* its power of 2 */
	vmovq	%xmm0, %rcx
	addq	%rax, %rcx
	vmovq	%rcx, %xmm0
	vfmadd213sd %xmm0, %xmm0, %xmm3
	vmovapd	%xmm3, %xmm0
	ret
4:	vfmadd213sd %xmm0, %xmm0, %xmm3		/* 2^1024 does not fit: in two steps */
	vaddsd	%xmm3, %xmm3, %xmm0
	decl	%eax
	addl	$1023, %eax
	shlq	$52, %rax
	vmovq	%rax, %xmm1
	vmulsd	%xmm1, %xmm0, %xmm0
	ret
/* the answer is smaller than the normal ones: it is rounded once, where it ends */
5:	addl	$1023+1022, %eax
	shlq	$52, %rax
	vmovq	%rax, %xmm5			/* 2^(k+1022) */
	vmulsd	%xmm0, %xmm3, %xmm3
	vmulsd	%xmm5, %xmm0, %xmm0
	vmulsd	%xmm5, %xmm3, %xmm3
	vmovsd	mt_one(%rip), %xmm4
	vaddsd	%xmm3, %xmm0, %xmm2		/* y, and what it lost */
	vsubsd	%xmm2, %xmm0, %xmm1
	vaddsd	%xmm3, %xmm1, %xmm1
	vucomisd %xmm4, %xmm2
	jae	51f
	vaddsd	%xmm2, %xmm4, %xmm0		/* 1 + y has the bits that will stay */
	vsubsd	%xmm0, %xmm4, %xmm3
	vaddsd	%xmm2, %xmm3, %xmm3
	vaddsd	%xmm1, %xmm3, %xmm3
	vaddsd	%xmm3, %xmm0, %xmm0
	vsubsd	%xmm4, %xmm0, %xmm2
51:	movabsq	$0x0010000000000000, %rax	/* 2^-1022 */
	vmovq	%rax, %xmm5
	vmulsd	%xmm5, %xmm2, %xmm0
	ret
6:	vxorpd	%xmm0, %xmm0, %xmm0
	ret
7:	vmovsd	mt_inf(%rip), %xmm0
8:	ret

/* rax the bits of a positive normal number > xmm0 how far it is from the middle of its part (exact), ecx its power of 2, rdx the line of
 * its part: 1/middle, ln(middle) high and low */
	.macro	PART
	movabsq	$0x3fe6000000000000, %rdx
	movq	%rax, %rcx
	subq	%rdx, %rcx
	movq	%rcx, %rdx
	shrq	$45, %rdx
	andl	$127, %edx
	shll	$5, %edx
	leaq	mt_lt(%rip), %r8
	addq	%r8, %rdx
	sarq	$52, %rcx
	movq	%rcx, %r8
	shlq	$52, %r8
	subq	%r8, %rax
	vmovq	%rax, %xmm0
	vmovsd	(%rdx), %xmm1
	vfmsub213sd mt_one(%rip), %xmm1, %xmm0
	.endm
/* (ln(1+r)-r+r2/2)/r3 of r xmm0, r2 in xmm2 > xmm3. xmm4 xmm5 xmm6 are lost */
	.macro	LNP
	vmovsd	mt_l+8(%rip), %xmm4
	vfmadd213sd mt_l(%rip), %xmm0, %xmm4
	vmovsd	mt_l+24(%rip), %xmm5
	vfmadd213sd mt_l+16(%rip), %xmm0, %xmm5
	vmovsd	mt_l+40(%rip), %xmm3
	vfmadd213sd mt_l+32(%rip), %xmm0, %xmm3
	vfmadd231sd mt_l+48(%rip), %xmm2, %xmm3
	vfmadd213sd %xmm5, %xmm2, %xmm3
	vfmadd213sd %xmm4, %xmm2, %xmm3
	.endm
	.globl	ma_ln
	.type	ma_ln, @function
	.balign	32
ma_ln:
	cmpl	$1, ma_has(%rip)
	jne	mx_ln
	xorl	%r9d, %r9d
	vmovq	%xmm0, %rax
	movq	%rax, %rcx
	shrq	$52, %rcx
	decl	%ecx
	cmpl	$0x7fe, %ecx
	jae	5f				/* 0, negative, very small, infinite, not a number */
1:	PART
	addl	%r9d, %ecx
	vxorpd	%xmm7, %xmm7, %xmm7
	vcvtsi2sd %ecx, %xmm7, %xmm7
	vmovsd	8(%rdx), %xmm8
	vfmadd231sd mt_ln2(%rip), %xmm7, %xmm8	/* the big part, exact */
	vaddsd	%xmm0, %xmm8, %xmm9
	vsubsd	%xmm9, %xmm8, %xmm10
	vaddsd	%xmm0, %xmm10, %xmm10
	vaddsd	16(%rdx), %xmm10, %xmm10
	vfmadd231sd mt_ln2+8(%rip), %xmm7, %xmm10
	vmulsd	%xmm0, %xmm0, %xmm2
	LNP
	vmulsd	%xmm0, %xmm2, %xmm5
	vfmadd213sd %xmm10, %xmm5, %xmm3
	vmulsd	mt_half(%rip), %xmm2, %xmm2	/* - r2/2 */
	vsubsd	%xmm2, %xmm9, %xmm0
	vsubsd	%xmm0, %xmm9, %xmm4
	vsubsd	%xmm2, %xmm4, %xmm4
	vaddsd	%xmm4, %xmm3, %xmm3
	vaddsd	%xmm3, %xmm0, %xmm0
	ret
5:	vxorpd	%xmm1, %xmm1, %xmm1
	vucomisd %xmm1, %xmm0
	jp	9f
	je	7f
	jb	8f
	movabsq	$0x7ff0000000000000, %rcx
	cmpq	%rcx, %rax
	je	9f
	vmulsd	mt_2p54(%rip), %xmm0, %xmm0
	movl	$-54, %r9d
	vmovq	%xmm0, %rax
	jmp	1b
7:	vmovsd	mt_inf(%rip), %xmm0
	vxorpd	mt_neg(%rip), %xmm0, %xmm0
	ret
8:	vmovsd	mt_nan(%rip), %xmm0
9:	ret

/* x to the y: xmm0 xmm1 */
	.globl	ma_pow
	.type	ma_pow, @function
	.balign	32
ma_pow:
	cmpl	$1, ma_has(%rip)
	jne	mx_pow
	xorl	%r10d, %r10d			/* the sign of the answer */
	xorl	%r9d, %r9d
	vxorpd	%xmm2, %xmm2, %xmm2
	vucomisd %xmm2, %xmm1
	jp	1f
	je	.Lpw_one			/* anything to the 0 */
1:	vucomisd mt_one(%rip), %xmm0
	jp	2f
	je	.Lpw_one			/* 1 to anything */
2:	vucomisd %xmm1, %xmm1
	jp	.Lpw_nan
	vucomisd %xmm0, %xmm0
	jp	.Lpw_nan
	vmovq	%xmm0, %rax
	testq	%rax, %rax
	js	.Lpw_neg
.Lpw_pos:
	movq	%rax, %rcx
	shrq	$52, %rcx
	decl	%ecx
	cmpl	$0x7fe, %ecx
	jae	.Lpw_edge
.Lpw_go:
	vandpd	mt_abs(%rip), %xmm1, %xmm2	/* y too big to multiply: then it is 0 or infinite */
	vmovq	%xmm2, %rcx
	shrq	$52, %rcx
	cmpl	$1023+64, %ecx
	jae	.Lpw_far
	vmovapd	%xmm1, %xmm11
	PART
	addl	%r9d, %ecx
	vcvtsi2sd %ecx, %xmm7, %xmm7
	/* ln x = hi + lo, 68 bits */
	vmovsd	8(%rdx), %xmm8
	vfmadd231sd mt_ln2(%rip), %xmm7, %xmm8
	vaddsd	%xmm0, %xmm8, %xmm9		/* t2 */
	vsubsd	%xmm9, %xmm8, %xmm10
	vaddsd	%xmm0, %xmm10, %xmm10
	vaddsd	16(%rdx), %xmm10, %xmm10
	vfmadd231sd mt_ln2+8(%rip), %xmm7, %xmm10
	vmulsd	%xmm0, %xmm0, %xmm2
	LNP
	vmulsd	%xmm0, %xmm2, %xmm5
	vfmadd213sd %xmm10, %xmm5, %xmm3	/* small ones */
	vmulsd	mt_half(%rip), %xmm0, %xmm4	/* r/2 */
	vmulsd	%xmm4, %xmm0, %xmm5		/* r2/2, and what it lost */
	vmovapd	%xmm4, %xmm6
	vfmsub213sd %xmm5, %xmm0, %xmm6
	vsubsd	%xmm5, %xmm9, %xmm8		/* hi */
	vsubsd	%xmm8, %xmm9, %xmm4
	vsubsd	%xmm5, %xmm4, %xmm4
	vsubsd	%xmm6, %xmm4, %xmm4
	vaddsd	%xmm4, %xmm3, %xmm3
	vaddsd	%xmm3, %xmm8, %xmm9
	vsubsd	%xmm9, %xmm8, %xmm8
	vaddsd	%xmm8, %xmm3, %xmm3		/* xmm9 hi, xmm3 lo */
	vmulsd	%xmm11, %xmm9, %xmm0
	vmovapd	%xmm9, %xmm1
	vfmsub213sd %xmm0, %xmm11, %xmm1
	vfmadd231sd %xmm11, %xmm3, %xmm1
	call	ma_exp2
.Lpw_sign:
	vmovq	%r10, %xmm1
	vxorpd	%xmm1, %xmm0, %xmm0
	ret
.Lpw_one:
	vmovsd	mt_one(%rip), %xmm0
	ret
.Lpw_nan:
	vmovsd	mt_nan(%rip), %xmm0
	ret
.Lpw_neg:					/* a negative one: only to a whole number, odd ones keep the sign */
	vandpd	mt_abs(%rip), %xmm1, %xmm2
	vroundsd $3, %xmm2, %xmm2, %xmm3
	vucomisd %xmm2, %xmm3
	je	3f
	vandpd	mt_abs(%rip), %xmm0, %xmm0	/* 0 and infinite may */
	vucomisd mt_inf(%rip), %xmm0
	je	4f
	vxorpd	%xmm4, %xmm4, %xmm4
	vucomisd %xmm4, %xmm0
	jne	.Lpw_nan
	jmp	4f
3:	vmulsd	mt_half(%rip), %xmm2, %xmm2
	vroundsd $3, %xmm2, %xmm2, %xmm3
	vandpd	mt_abs(%rip), %xmm0, %xmm0
	vucomisd %xmm2, %xmm3
	je	4f
	movabsq	$0x8000000000000000, %r10
4:	vmovq	%xmm0, %rax
	vucomisd mt_one(%rip), %xmm0		/* -1 */
	jne	.Lpw_pos
	jmp	.Lpw_sign
.Lpw_edge:
	testq	%rax, %rax
	je	5f
	movabsq	$0x7ff0000000000000, %rcx
	cmpq	%rcx, %rax
	je	6f
	vmulsd	mt_2p54(%rip), %xmm0, %xmm0
	movl	$-54, %r9d
	vmovq	%xmm0, %rax
	jmp	.Lpw_go
5:	vmovq	%xmm1, %rax			/* 0 to a negative one is infinite */
	testq	%rax, %rax
	js	7f
8:	vxorpd	%xmm0, %xmm0, %xmm0
	jmp	.Lpw_sign
6:	vmovq	%xmm1, %rax
	testq	%rax, %rax
	js	8b
7:	vmovsd	mt_inf(%rip), %xmm0
	jmp	.Lpw_sign
.Lpw_far:
	vucomisd mt_one(%rip), %xmm0
	seta	%cl
	testl	%r9d, %r9d
	je	81f
	xorl	%ecx, %ecx
81:	vmovq	%xmm1, %rax
	shrq	$63, %rax
	cmpb	%al, %cl			/* above 1 and positive, or below and negative */
	jne	7b
	jmp	8b

/* ---- atan and what comes from it ---- */
/* xmm0 a / xmm1 b, both positive, a <= b > xmm0 the angle, xmm1 what it lost */
	.type	ma_angle, @function
ma_angle:
	vcvtsd2ss %xmm1, %xmm1, %xmm2		/* a/b, only to know which part: not even four digits */
	vcvtsd2ss %xmm0, %xmm0, %xmm3
	vrcpss	%xmm2, %xmm2, %xmm2
	vmulss	mt_32f(%rip), %xmm3, %xmm3
	vmulss	%xmm2, %xmm3, %xmm3
	vcvtss2si %xmm3, %eax
	vxorpd	%xmm3, %xmm3, %xmm3
	vcvtsi2sd %eax, %xmm3, %xmm3
	vmulsd	mt_one32(%rip), %xmm3, %xmm3	/* c, with atan(c) in the table: atan(a/b) = atan(c) + atan((a-cb)/(b+ca)) */
	shll	$4, %eax
	leaq	mt_at(%rip), %rcx
	addq	%rax, %rcx
	vmovapd	%xmm0, %xmm4
	vfnmadd231sd %xmm1, %xmm3, %xmm4
	vfmadd231sd %xmm0, %xmm3, %xmm1
	vdivsd	%xmm1, %xmm4, %xmm4		/* t */
	vmulsd	%xmm4, %xmm4, %xmm5
	vmovsd	mt_a+24(%rip), %xmm6
	vfmadd213sd mt_a+16(%rip), %xmm5, %xmm6
	vfmadd213sd mt_a+8(%rip), %xmm5, %xmm6
	vfmadd213sd mt_a(%rip), %xmm5, %xmm6
	vmulsd	%xmm4, %xmm5, %xmm5
	vfmadd213sd 8(%rcx), %xmm5, %xmm6
	vmovsd	(%rcx), %xmm2
	vaddsd	%xmm4, %xmm2, %xmm0
	vsubsd	%xmm0, %xmm2, %xmm1
	vaddsd	%xmm4, %xmm1, %xmm1
	vaddsd	%xmm6, %xmm1, %xmm1
	ret
	.section .rodata
	.balign	8
mt_one32: .double 0.03125
	.text
	.globl	ma_atan
ma_atan:
	vmovsd	mt_one(%rip), %xmm1
/* atan2: xmm0 y, xmm1 x */
	.globl	ma_atan2
	.type	ma_atan2, @function
ma_atan2:
	cmpl	$1, ma_has(%rip)
	jne	mx_atan2
	vucomisd %xmm0, %xmm1
	jp	.Lat_nan
	vmovq	%xmm0, %r8			/* signs */
	vmovq	%xmm1, %r9
	vandpd	mt_abs(%rip), %xmm0, %xmm0
	vandpd	mt_abs(%rip), %xmm1, %xmm1
	vmovsd	mt_inf(%rip), %xmm2
	vucomisd %xmm2, %xmm0
	jne	1f
	vmovsd	mt_one(%rip), %xmm0
	vucomisd %xmm2, %xmm1
	vmovsd	mt_one(%rip), %xmm1
	je	2f
	vxorpd	%xmm1, %xmm1, %xmm1
	jmp	2f
1:	vucomisd %xmm2, %xmm1
	jne	2f
	vmovsd	mt_one(%rip), %xmm1
	vxorpd	%xmm0, %xmm0, %xmm0
2:	vxorpd	%xmm2, %xmm2, %xmm2
	vucomisd %xmm2, %xmm0
	jne	3f
	testq	%r9, %r9			/* on the line of x: 0 or half a turn */
	jns	6f
	vmovsd	mt_pi(%rip), %xmm0
	jmp	6f
3:	/* keep a and b far from the ends of what a Float holds */
	vucomisd %xmm1, %xmm0
	ja	4f
	call	.Lat_scale
	call	ma_angle			/* below the diagonal */
	testq	%r9, %r9
	js	31f
	vaddsd	%xmm1, %xmm0, %xmm0
	jmp	6f
31:	vmovsd	mt_pi(%rip), %xmm2		/* pi - it */
	vmovsd	mt_pi+8(%rip), %xmm3
	jmp	5f
4:	vmovapd	%xmm0, %xmm2
	vmovapd	%xmm1, %xmm0
	vmovapd	%xmm2, %xmm1
	call	.Lat_scale
	call	ma_angle
	vmovsd	mt_pio2(%rip), %xmm2		/* pi/2 - it, or + when x is negative */
	vmovsd	mt_pio2+8(%rip), %xmm3
	testq	%r9, %r9
	jns	5f
	vxorpd	mt_neg(%rip), %xmm0, %xmm0
	vxorpd	mt_neg(%rip), %xmm1, %xmm1
5:	vsubsd	%xmm0, %xmm2, %xmm4
	vsubsd	%xmm4, %xmm2, %xmm5
	vsubsd	%xmm0, %xmm5, %xmm5
	vaddsd	%xmm3, %xmm5, %xmm5
	vsubsd	%xmm1, %xmm5, %xmm5
	vaddsd	%xmm5, %xmm4, %xmm0
6:	testq	%r8, %r8
	jns	7f
	vxorpd	mt_neg(%rip), %xmm0, %xmm0
7:	ret
.Lat_nan:
	vmovsd	mt_nan(%rip), %xmm0
	ret
/* a <= b: when b is huge or tiny both are moved */
.Lat_scale:
	vmovq	%xmm1, %rax
	shrq	$52, %rax
	movl	$1023, %ecx
	subl	%eax, %ecx
	leal	100(%rcx), %eax
	cmpl	$200, %eax
	jbe	9f
	leal	1023(%rcx), %ecx
	cmpl	$1, %ecx
	jge	8f
	movl	$1, %ecx
8:	cmpl	$2046, %ecx
	jbe	81f
	movl	$2046, %ecx
81:	shlq	$52, %rcx
	vmovq	%rcx, %xmm3
	vmulsd	%xmm3, %xmm0, %xmm0
	vmulsd	%xmm3, %xmm1, %xmm1
9:	ret
	.globl	ma_asin, ma_acos
/* (asin(x)-x)/x3 of z = x2 (xmm2) > xmm3. xmm4 to xmm9 are lost */
	.macro	ASP
	vmulsd	%xmm2, %xmm2, %xmm4		/* z2, z4 */
	vmulsd	%xmm4, %xmm4, %xmm5
	vmovsd	mt_as+8(%rip), %xmm6
	vfmadd213sd mt_as(%rip), %xmm2, %xmm6
	vmovsd	mt_as+24(%rip), %xmm7
	vfmadd213sd mt_as+16(%rip), %xmm2, %xmm7
	vfmadd231sd %xmm7, %xmm4, %xmm6		/* 0..3 */
	vmovsd	mt_as+40(%rip), %xmm7
	vfmadd213sd mt_as+32(%rip), %xmm2, %xmm7
	vmovsd	mt_as+56(%rip), %xmm8
	vfmadd213sd mt_as+48(%rip), %xmm2, %xmm8
	vfmadd231sd %xmm8, %xmm4, %xmm7		/* 4..7 */
	vmovsd	mt_as+72(%rip), %xmm3
	vfmadd213sd mt_as+64(%rip), %xmm2, %xmm3
	vmovsd	mt_as+88(%rip), %xmm8
	vfmadd213sd mt_as+80(%rip), %xmm2, %xmm8
	vfmadd231sd %xmm8, %xmm4, %xmm3		/* 8..11 */
	vfmadd231sd mt_as+96(%rip), %xmm5, %xmm3
	vfmadd213sd %xmm7, %xmm5, %xmm3
	vfmadd213sd %xmm6, %xmm5, %xmm3
	.endm
/* for |x| > 1/2: s = sqrt((1-|x|)/2) in xmm0, what it lost in xmm1, and (asin(s)-s) in xmm3. |x| > 1: not a number */
	.macro	ASH
	vandpd	mt_abs(%rip), %xmm0, %xmm0
	vmovsd	mt_one(%rip), %xmm2
	vsubsd	%xmm0, %xmm2, %xmm2
	vmulsd	mt_half(%rip), %xmm2, %xmm2	/* exact */
	vsqrtsd	%xmm2, %xmm2, %xmm0
	vmovapd	%xmm0, %xmm1
	vfnmadd213sd %xmm2, %xmm0, %xmm1	/* z - s2, by 1/(2s) */
	vaddsd	%xmm0, %xmm0, %xmm3
	vxorpd	%xmm10, %xmm10, %xmm10
	vucomisd %xmm10, %xmm3
	je	77f
	vdivsd	%xmm3, %xmm1, %xmm1
77:
	ASP
	vmulsd	%xmm0, %xmm2, %xmm4
	vmulsd	%xmm4, %xmm3, %xmm3
	.endm
	.type	ma_asin, @function
	.balign	32
ma_asin:
	cmpl	$1, ma_has(%rip)
	jne	mx_asin
	vandpd	mt_abs(%rip), %xmm0, %xmm2
	vucomisd mt_half(%rip), %xmm2
	ja	1f
	vmulsd	%xmm0, %xmm0, %xmm2
	ASP
	vmulsd	%xmm0, %xmm2, %xmm4
	vfmadd231sd %xmm3, %xmm4, %xmm0
	ret
1:	vmovapd	%xmm0, %xmm11
	ASH					/* pi/2 - 2 asin(s) */
	vaddsd	%xmm1, %xmm3, %xmm3
	vaddsd	%xmm0, %xmm0, %xmm0
	vaddsd	%xmm3, %xmm3, %xmm3
	vmovsd	mt_pio2(%rip), %xmm1
	vsubsd	%xmm0, %xmm1, %xmm2
	vsubsd	%xmm2, %xmm1, %xmm4
	vsubsd	%xmm0, %xmm4, %xmm4
	vsubsd	%xmm3, %xmm4, %xmm4
	vaddsd	mt_pio2+8(%rip), %xmm4, %xmm4
	vaddsd	%xmm4, %xmm2, %xmm0
	vandpd	mt_neg(%rip), %xmm11, %xmm11
	vxorpd	%xmm11, %xmm0, %xmm0
	ret
	.type	ma_acos, @function
	.balign	32
ma_acos:
	cmpl	$1, ma_has(%rip)
	jne	mx_acos
	vandpd	mt_abs(%rip), %xmm0, %xmm2
	vucomisd mt_half(%rip), %xmm2
	ja	1f
	vmulsd	%xmm0, %xmm0, %xmm2		/* pi/2 - asin(x) */
	ASP
	vmulsd	%xmm0, %xmm2, %xmm4
	vmulsd	%xmm4, %xmm3, %xmm3
	vmovsd	mt_pio2(%rip), %xmm1
	vsubsd	%xmm0, %xmm1, %xmm2
	vsubsd	%xmm2, %xmm1, %xmm4
	vsubsd	%xmm0, %xmm4, %xmm4
	vsubsd	%xmm3, %xmm4, %xmm4
	vaddsd	mt_pio2+8(%rip), %xmm4, %xmm4
	vaddsd	%xmm4, %xmm2, %xmm0
	ret
1:	vmovq	%xmm0, %rax
	ASH					/* 2 asin(s), or pi - that */
	vaddsd	%xmm1, %xmm3, %xmm3
	testq	%rax, %rax
	js	2f
	vaddsd	%xmm3, %xmm0, %xmm0
	vaddsd	%xmm0, %xmm0, %xmm0
	ret
2:	vaddsd	%xmm0, %xmm0, %xmm0
	vaddsd	%xmm3, %xmm3, %xmm3
	vmovsd	mt_pi(%rip), %xmm1
	vsubsd	%xmm0, %xmm1, %xmm2
	vsubsd	%xmm2, %xmm1, %xmm4
	vsubsd	%xmm0, %xmm4, %xmm4
	vsubsd	%xmm3, %xmm4, %xmm4
	vaddsd	mt_pi+8(%rip), %xmm4, %xmm4
	vaddsd	%xmm4, %xmm2, %xmm0
	ret
	.globl	ma_sqrt, ma_floor, ma_ceil
ma_same: ret
ma_sqrt:
	sqrtsd	%xmm0, %xmm0
	ret
ma_ceil:
	movl	$1, %ecx
	jmp	1f
ma_floor:
	xorl	%ecx, %ecx
1:	movq	%xmm0, %rax			/* from 2^52 on all are whole */
	movq	%rax, %rdx
	shrq	$52, %rdx
	andl	$0x7ff, %edx
	cmpl	$1023+52, %edx
	jae	9f
	cvttsd2si %xmm0, %rdx
	cvtsi2sd %rdx, %xmm1
	testl	%ecx, %ecx
	jne	2f
	ucomisd	%xmm1, %xmm0
	jae	3f
	subsd	mt_one(%rip), %xmm1
	jmp	3f
2:	ucomisd	%xmm1, %xmm0
	jbe	3f
	addsd	mt_one(%rip), %xmm1
3:	shrq	$63, %rax			/* -0 stays -0 */
	shlq	$63, %rax
	movq	%rax, %xmm0
	orpd	%xmm1, %xmm0
9:	ret

/* ---- a*b+c rounded once ---- */

	.globl	ma_fma, ma_fmas
ma_fma:
	cmpl	$1, ma_has(%rip)
	jne	1f
	vfmadd213sd %xmm2, %xmm1, %xmm0
	ret
1:	cmpl	$0, ma_has(%rip)
	jne	ma_fmas
	subq	$24, %rsp
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	movsd	%xmm2, 16(%rsp)
	call	ma_hasf
	movsd	(%rsp), %xmm0
	movsd	8(%rsp), %xmm1
	movsd	16(%rsp), %xmm2
	addq	$24, %rsp
	jmp	ma_fma
/* the same without that unit: with whole numbers of 128 bits. All registers but xmm0 are kept */
ma_fmas:
	.irp	r, rax, rcx, rdx, rsi, rdi, r8, r9, r10, r11, rbx, rbp, r12, r13
	pushq	%\r
	.endr
	movabsq	$0x7ff0000000000000, %r11
	movq	%xmm0, %rsi
	movq	%xmm1, %rdi
	movq	%xmm2, %rbp
	.irp	r, rsi, rdi			/* infinite, or not a number: as the two operations say */
	movq	%\r, %rax
	andq	%r11, %rax
	cmpq	%r11, %rax
	je	.Lfs_two
	.endr
	movq	%rbp, %rax
	andq	%r11, %rax
	cmpq	%r11, %rax
	je	.Lfs_c
	leaq	(%rsi,%rsi), %rax		/* a product that is 0 has no digits to lose */
	testq	%rax, %rax
	je	.Lfs_two
	leaq	(%rdi,%rdi), %rax
	testq	%rax, %rax
	je	.Lfs_two
	movq	%rsi, %rbx
	xorq	%rdi, %rbx			/* the sign of the product */
	movq	%rsi, %rax
	call	.Lfs_split
	movq	%rax, %r8
	movq	%rcx, %r9
	movq	%rdi, %rax
	call	.Lfs_split
	addq	%rcx, %r9			/* r9 its exponent */
	mulq	%r8				/* rdx:rax the product, 106 bits at most */
	bsrq	%rdx, %rcx
	jne	1f
	bsrq	%rax, %rcx
	subq	$64, %rcx
1:	movl	$61, %esi			/* its first bit to the place 125 */
	subl	%ecx, %esi
	subq	%rsi, %r9
	movl	%esi, %ecx
	call	.Lfs_left
	leaq	(%rbp,%rbp), %rcx
	testq	%rcx, %rcx
	jne	2f
	xorl	%r8d, %r8d			/* only the product */
	xorl	%r10d, %r10d
	jmp	.Lfs_round
2:	movq	%rax, %r12			/* rdx:r12 the product; r8:r10 the other one, r13 its exponent */
	movq	%rdx, %r13
	movq	%rbp, %rax
	call	.Lfs_split
	bsrq	%rax, %rdx
	movl	$61, %esi
	subl	%edx, %esi			/* (64 more: it goes to the high half) */
	xchgq	%rcx, %rsi			/* cl how much, rsi the exponent */
	shlq	%cl, %rax
	subq	%rcx, %rsi
	subq	$64, %rsi
	movq	%rax, %r8
	xorl	%r10d, %r10d
	movq	%r13, %rdx
	movq	%r12, %rax
	movq	%rsi, %r13
	cmpq	%r13, %r9			/* the big one goes first: rdx:rax r9, and its sign in rbx */
	jge	3f
	xchgq	%r8, %rdx
	xchgq	%r10, %rax
	xchgq	%r13, %r9
	xchgq	%rbp, %rbx
3:	movq	%r9, %rcx			/* the other one as many places to the right. What falls: a 1 in the last one */
	subq	%r13, %rcx
	je	6f
	cmpq	$127, %rcx
	jbe	4f
	xorl	%r8d, %r8d
	movl	$1, %r10d
	jmp	6f
4:	xorl	%esi, %esi
	cmpl	$64, %ecx
	jb	5f
	testq	%r10, %r10
	setne	%sil
	movq	%r8, %r10
	xorl	%r8d, %r8d
	subl	$64, %ecx
5:	xorl	%edi, %edi
	movq	%r10, %r11
	shrdq	%cl, %r10, %rdi
	testl	%ecx, %ecx
	je	51f
	testq	%rdi, %rdi
	setne	%dil
	movzbl	%dil, %edi
	orq	%rdi, %rsi
	shrdq	%cl, %r8, %r10
	shrq	%cl, %r8
51:	orq	%rsi, %r10
6:	movq	%rbx, %rcx
	xorq	%rbp, %rcx
	js	7f
	addq	%r10, %rax
	adcq	%r8, %rdx
	jmp	.Lfs_round
7:	subq	%r10, %rax
	sbbq	%r8, %rdx
	jnc	8f
	notq	%rdx				/* it was the smaller one */
	negq	%rax
	sbbq	$-1, %rdx
	movq	%rbp, %rbx
8:	movq	%rax, %rcx
	orq	%rdx, %rcx
	jne	.Lfs_round
	xorpd	%xmm0, %xmm0			/* nothing is left: 0 */
	jmp	.Lfs_out
.Lfs_round:					/* rdx:rax 2^r9, not 0, sign rbx */
	bsrq	%rdx, %rcx
	je	1f
	addq	$64, %rcx
	jmp	2f
1:	bsrq	%rax, %rcx
2:	addq	%r9, %rcx			/* the exponent of its first bit */
	cmpq	$1023, %rcx
	jg	.Lfs_big
	leaq	-52(%rcx), %rsi			/* and that of the last one that stays */
	cmpq	$-1074, %rsi
	jge	3f
	movq	$-1074, %rsi
3:	movq	%rsi, %r12
	subq	%r9, %rsi			/* so many go away */
	jle	7f
	xorl	%r8d, %r8d			/* r8 the first of those that go, at the top, and whether there is something after it */
	cmpq	$128, %rsi
	jb	31f
	je	32f
	xorl	%eax, %eax			/* less than half of the least one */
	jmp	8f
32:	movq	%rdx, %r8
	orq	$1, %r8
	xorl	%eax, %eax
	jmp	5f
31:	movl	%esi, %ecx
	xorl	%edi, %edi
	cmpl	$64, %ecx
	jb	4f
	movq	%rax, %rdi			/* what falls first */
	movq	%rdx, %rax
	xorl	%edx, %edx
	subl	$64, %ecx
	jne	4f
	movq	%rdi, %r8
	jmp	5f
4:	shrdq	%cl, %rax, %r8
	testq	%rdi, %rdi
	je	41f
	orq	$1, %r8
41:	shrdq	%cl, %rdx, %rax
	shrq	%cl, %rdx
5:	btq	$63, %r8			/* the nearest; at half, the even one */
	jnc	8f
	shlq	$1, %r8
	jne	6f
	testl	$1, %eax
	je	8f
6:	incq	%rax
	jmp	8f
7:	negq	%rsi
	movl	%esi, %ecx
	shlq	%cl, %rax
8:	btq	$52, %rax			/* with its first bit or, near 0, without */
	jc	81f
	btq	$53, %rax
	jnc	82f
81:	leaq	1074(%r12), %rcx
	shlq	$52, %rcx
	addq	%rcx, %rax
82:	btrq	$63, %rbx
	jnc	83f
	btsq	$63, %rax
83:	movq	%rax, %xmm0
	jmp	.Lfs_out
.Lfs_big:
	movabsq	$0x7ff0000000000000, %rax
	jmp	82b
.Lfs_c:						/* only c: that is the answer */
	movapd	%xmm2, %xmm0
	addsd	%xmm2, %xmm0
	jmp	.Lfs_out
.Lfs_two:
	mulsd	%xmm1, %xmm0
	addsd	%xmm2, %xmm0
.Lfs_out:
	.irp	r, r13, r12, rbp, rbx, r11, r10, r9, r8, rdi, rsi, rdx, rcx, rax
	popq	%\r
	.endr
	ret
.Lfs_split:					/* the bits rax > rax 2^rcx, without sign */
	movq	%rax, %rcx
	shrq	$52, %rcx
	andl	$2047, %ecx
	shlq	$12, %rax
	shrq	$12, %rax
	testl	%ecx, %ecx
	je	1f
	btsq	$52, %rax
	subq	$1075, %rcx
	ret
1:	movq	$-1074, %rcx
	ret
.Lfs_left:					/* rdx:rax ecx places */
	cmpl	$64, %ecx
	jb	1f
	movq	%rax, %rdx
	xorl	%eax, %eax
	subl	$64, %ecx
1:	shldq	%cl, %rax, %rdx
	shlq	%cl, %rax
	ret

/* ---- a processor without FMA: with the x87 unit, 64 bits ---- */
	.macro	X87A name, n
\name:	cmpl	$0, ma_has(%rip)
	jne	1f
	subq	$24, %rsp
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	call	ma_hasf
	movsd	(%rsp), %xmm0
	movsd	8(%rsp), %xmm1
	leaq	24(%rsp), %rsp
	je	ma_\n
1:	subq	$24, %rsp
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	.endm
	.macro	X87B
	fstpl	(%rsp)
	movsd	(%rsp), %xmm0
	addq	$24, %rsp
	ret
	.endm
	X87A	mx_sin, sin
	fldl	(%rsp)
	fldpi
	fadd	%st(0)
	fxch
	77:	fprem1
	fnstsw	%ax
	testb	$4, %ah
	jne	77b
	fstp	%st(1)
	fsin
	X87B
	X87A	mx_cos, cos
	fldl	(%rsp)
	fldpi
	fadd	%st(0)
	fxch
	77:	fprem1
	fnstsw	%ax
	testb	$4, %ah
	jne	77b
	fstp	%st(1)
	fcos
	X87B
	X87A	mx_tan, tan
	fldl	(%rsp)
	fldpi
	fadd	%st(0)
	fxch
	77:	fprem1
	fnstsw	%ax
	testb	$4, %ah
	jne	77b
	fstp	%st(1)
	fptan
	fstp	%st(0)
	X87B
	X87A	mx_asin, asin
	fldl	(%rsp)
	fld	%st(0)
	fmul	%st(0)
	fld1
	fsubp
	fsqrt
	fpatan
	X87B
	X87A	mx_acos, acos
	fldl	(%rsp)
	fld	%st(0)
	fmul	%st(0)
	fld1
	fsubp
	fsqrt
	fxch
	fpatan
	X87B
	X87A	mx_atan2, atan2
	fldl	(%rsp)
	fldl	8(%rsp)
	fpatan
	X87B
	X87A	mx_ln, ln
	fldln2
	fldl	(%rsp)
	fyl2x
	X87B
	.macro	X2T				/* st0 is t: 2^t */
	fld	%st(0)
	frndint
	fsubr	%st(0), %st(1)
	fxch
	f2xm1
	fld1
	faddp
	fscale
	fstp	%st(1)
	.endm
	X87A	mx_exp, exp
	ucomisd	%xmm0, %xmm0
	jp	2f
	movsd	mt_800(%rip), %xmm1		/* no further than where it is infinite or 0 */
	minsd	%xmm1, %xmm0
	xorpd	mt_neg(%rip), %xmm1
	maxsd	%xmm1, %xmm0
	movsd	%xmm0, (%rsp)
2:	fldl	(%rsp)
	fldl2e
	fmulp
	X2T
	X87B
	X87A	mx_pow, pow
	xorl	%edx, %edx			/* 1 when the answer is negative */
	xorpd	%xmm2, %xmm2
	ucomisd	%xmm2, %xmm1
	jp	2f
	je	7f
2:	ucomisd	mt_one(%rip), %xmm0
	jp	3f
	je	7f
3:	ucomisd	%xmm1, %xmm0
	jp	8f
	movq	%xmm0, %rax
	testq	%rax, %rax
	jns	5f
	btrq	$63, %rax
	movq	%rax, (%rsp)
	movq	%xmm1, %rcx			/* a whole y? */
	shrq	$52, %rcx
	andl	$0x7ff, %ecx
	cmpl	$1023+53, %ecx
	jae	5f
	cvttsd2si %xmm1, %rcx
	cvtsi2sd %rcx, %xmm3
	ucomisd	%xmm3, %xmm1
	jne	4f
	andl	$1, %ecx
	movl	%ecx, %edx
	jmp	5f
4:	ucomisd	%xmm2, %xmm0			/* 0 and infinite may */
	je	5f
	movabsq	$0x7ff0000000000000, %rcx
	cmpq	%rcx, %rax
	jne	8f
5:	movsd	(%rsp), %xmm0
	ucomisd	mt_one(%rip), %xmm0
	je	7f
	fldl	8(%rsp)
	fldl	(%rsp)
	fyl2x
	fstl	16(%rsp)
	movsd	16(%rsp), %xmm0
	ucomisd	mt_1100(%rip), %xmm0
	ja	6f
	movsd	mt_1100(%rip), %xmm1
	xorpd	mt_neg(%rip), %xmm1
	ucomisd	%xmm0, %xmm1
	ja	9f
	X2T
	jmp	10f
6:	fstp	%st(0)
	fldl	mt_inf(%rip)
	jmp	10f
9:	fstp	%st(0)
	fldz
	jmp	10f
7:	fld1
	jmp	10f
8:	fldl	mt_nan(%rip)
10:	testl	%edx, %edx
	je	11f
	fchs
11:
	X87B

/* ---- the kits ---- */
	.section .rodata
	.balign	8
	.globl	ma_tab
	.macro	MA name, n
	.quad	n_\name, ma_\name
	.long	\n, 0
	.endm
ma_tab:						/* name, function, how many arguments */
	MA	sin, 1
	MA	cos, 1
	MA	tan, 1
	MA	asin, 1
	MA	acos, 1
	MA	atan, 1
	MA	atan2, 2
	MA	exp, 1
	MA	ln, 1
	MA	pow, 2
	MA	sqrt, 1
	MA	floor, 1
	MA	ceil, 1
	MA	fma, 3
	.quad	0
	.macro	MH name, n
	.globl	n_\name, h_\name
	.section .rodata
n_\name:	.string	"\name"
	.text
h_\name:
	subq	$56, %rsp
	movl	$\n, %edi
	call	sp_need
	leaq	ma_\name(%rip), %rax
	movq	%rax, 48(%rsp)
	jmp	h_math\n
	.endm
	MH	sin, 1
	MH	cos, 1
	MH	tan, 1
	MH	asin, 1
	MH	acos, 1
	MH	atan, 1
	MH	atan2, 2
	MH	exp, 1
	MH	ln, 1
	MH	pow, 2
	MH	sqrt, 1
	MH	floor, 1
	MH	ceil, 1
	MH	fma, 3
h_math1:
	xorl	%edi, %edi
	call	ma_arg
	call	*48(%rsp)
	addq	$56, %rsp
	jmp	ma_give
h_math2:
	xorl	%edi, %edi
	call	ma_arg
	movsd	%xmm0, 40(%rsp)
	movl	$1, %edi
	call	ma_arg
	movapd	%xmm0, %xmm1
	movsd	40(%rsp), %xmm0
	call	*48(%rsp)
	addq	$56, %rsp
	jmp	ma_give
h_math3:
	xorl	%edi, %edi
	call	ma_arg
	movsd	%xmm0, 40(%rsp)
	movl	$1, %edi
	call	ma_arg
	movsd	%xmm0, 32(%rsp)
	movl	$2, %edi
	call	ma_arg
	movapd	%xmm0, %xmm2
	movsd	32(%rsp), %xmm1
	movsd	40(%rsp), %xmm0
	call	*48(%rsp)
	addq	$56, %rsp
ma_give:
	movl	$5, (%r15)
	movsd	%xmm0, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret
ma_arg:						/* edi which > xmm0, an Int too */
	subq	$56, %rsp
	leaq	8(%rsp), %rdx
	call	sp_eval
	movl	8(%rsp), %eax
	movsd	16(%rsp), %xmm0
	cmpl	$5, %eax
	je	1f
	cmpl	$1, %eax
	jne	2f
	cvtsi2sdq 16(%rsp), %xmm0
1:	addq	$56, %rsp
	ret
2:	leaq	ma_need(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.section .rodata
ma_need: .string "a number is needed (Int or Float)"
	.text
	.text
/* rdi the name of a function of mathematics > rax its row in ma_tab, 0 when it is none */
	.globl	ma_find
ma_find:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	leaq	ma_tab(%rip), %rbx
1:	movq	(%rbx), %rdi
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	9f
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	movq	%rbx, %rax
	je	9f
	addq	$24, %rbx
	jmp	1b
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
