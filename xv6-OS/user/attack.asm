
user/_attack:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#define MAXSTRLEN 256
#define DEBUGLEN 64

int
main (int argc, char *argv[])
{
   0:	ab010113          	addi	sp,sp,-1360
   4:	54113423          	sd	ra,1352(sp)
   8:	54813023          	sd	s0,1344(sp)
   c:	55010413          	addi	s0,sp,1360
  char *addr = sbrk (SIZE);
  10:	02000537          	lui	a0,0x2000
  14:	518000ef          	jal	52c <sbrk>

  if (addr == (char *)-1)
  18:	57fd                	li	a5,-1
  1a:	06f50063          	beq	a0,a5,7a <main+0x7a>
  1e:	52913c23          	sd	s1,1336(sp)
  22:	53213823          	sd	s2,1328(sp)
  26:	53313423          	sd	s3,1320(sp)
  2a:	53413023          	sd	s4,1312(sp)
  2e:	51513c23          	sd	s5,1304(sp)
  32:	51613823          	sd	s6,1296(sp)
  36:	89aa                	mv	s3,a0
  38:	4b01                	li	s6,0
      exit (1);
    }

  for (int i = 0; i < SIZE - HELP_LENGTH; i++)
    {
      if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
  3a:	4a39                	li	s4,14
  3c:	00001917          	auipc	s2,0x1
  40:	b5c90913          	addi	s2,s2,-1188 # b98 <malloc+0x124>
  for (int i = 0; i < SIZE - HELP_LENGTH; i++)
  44:	020004b7          	lui	s1,0x2000
  48:	14c9                	addi	s1,s1,-14 # 1fffff2 <base+0x1ffefe2>
      if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
  4a:	8652                	mv	a2,s4
  4c:	85ca                	mv	a1,s2
  4e:	01698533          	add	a0,s3,s6
  52:	48c000ef          	jal	4de <memcmp>
  56:	8aaa                	mv	s5,a0
  58:	c931                	beqz	a0,ac <main+0xac>
  for (int i = 0; i < SIZE - HELP_LENGTH; i++)
  5a:	0b05                	addi	s6,s6,1
  5c:	fe9b17e3          	bne	s6,s1,4a <main+0x4a>
  60:	51713423          	sd	s7,1288(sp)
  64:	51813023          	sd	s8,1280(sp)
              exit (0);
            }
        }
    }

  printf ("attack: string not found, SIZE might be too small, or try run "
  68:	00001517          	auipc	a0,0x1
  6c:	d1850513          	addi	a0,a0,-744 # d80 <malloc+0x30c>
  70:	14d000ef          	jal	9bc <printf>
          "attack again\n");
  exit (0);
  74:	4501                	li	a0,0
  76:	4ea000ef          	jal	560 <exit>
  7a:	52913c23          	sd	s1,1336(sp)
  7e:	53213823          	sd	s2,1328(sp)
  82:	53313423          	sd	s3,1320(sp)
  86:	53413023          	sd	s4,1312(sp)
  8a:	51513c23          	sd	s5,1304(sp)
  8e:	51613823          	sd	s6,1296(sp)
  92:	51713423          	sd	s7,1288(sp)
  96:	51813023          	sd	s8,1280(sp)
      printf ("attack: sbrk failed, not enough memory\n");
  9a:	00001517          	auipc	a0,0x1
  9e:	ad650513          	addi	a0,a0,-1322 # b70 <malloc+0xfc>
  a2:	11b000ef          	jal	9bc <printf>
      exit (1);
  a6:	4505                	li	a0,1
  a8:	4b8000ef          	jal	560 <exit>
  ac:	51713423          	sd	s7,1288(sp)
  b0:	51813023          	sd	s8,1280(sp)
  b4:	000b0b9b          	sext.w	s7,s6
          char buf[MAXSTRLEN] = { 0 };
  b8:	10000613          	li	a2,256
  bc:	4581                	li	a1,0
  be:	ab040513          	addi	a0,s0,-1360
  c2:	274000ef          	jal	336 <memset>
          int unprintable_location[MAXSTRLEN] = { 0 };
  c6:	40000613          	li	a2,1024
  ca:	4581                	li	a1,0
  cc:	bb040513          	addi	a0,s0,-1104
  d0:	266000ef          	jal	336 <memset>
          printf ("DEBUG SECTION----------------------\n");
  d4:	00001517          	auipc	a0,0x1
  d8:	adc50513          	addi	a0,a0,-1316 # bb0 <malloc+0x13c>
  dc:	0e1000ef          	jal	9bc <printf>
          printf ("Found marker at offset %d\n", i);
  e0:	85de                	mv	a1,s7
  e2:	00001517          	auipc	a0,0x1
  e6:	af650513          	addi	a0,a0,-1290 # bd8 <malloc+0x164>
  ea:	0d3000ef          	jal	9bc <printf>
          printf ("Raw bytes at +16: ");
  ee:	00001517          	auipc	a0,0x1
  f2:	b0a50513          	addi	a0,a0,-1270 # bf8 <malloc+0x184>
  f6:	0c7000ef          	jal	9bc <printf>
          for (int debug = i; debug < DEBUGLEN + i; debug++)
  fa:	03fb8a1b          	addiw	s4,s7,63
  fe:	84de                	mv	s1,s7
 100:	895e                	mv	s2,s7
              printf ("%x ", (unsigned char)addr[debug]);
 102:	00001c17          	auipc	s8,0x1
 106:	b0ec0c13          	addi	s8,s8,-1266 # c10 <malloc+0x19c>
 10a:	012987b3          	add	a5,s3,s2
 10e:	0007c583          	lbu	a1,0(a5)
 112:	8562                	mv	a0,s8
 114:	0a9000ef          	jal	9bc <printf>
          for (int debug = i; debug < DEBUGLEN + i; debug++)
 118:	0905                	addi	s2,s2,1
 11a:	0009079b          	sext.w	a5,s2
 11e:	fefa56e3          	bge	s4,a5,10a <main+0x10a>
          printf ("\nASCII: ");
 122:	00001517          	auipc	a0,0x1
 126:	af650513          	addi	a0,a0,-1290 # c18 <malloc+0x1a4>
 12a:	093000ef          	jal	9bc <printf>
              printf ("%c ", (unsigned char)addr[debug]);
 12e:	00001917          	auipc	s2,0x1
 132:	afa90913          	addi	s2,s2,-1286 # c28 <malloc+0x1b4>
 136:	009987b3          	add	a5,s3,s1
 13a:	0007c583          	lbu	a1,0(a5)
 13e:	854a                	mv	a0,s2
 140:	07d000ef          	jal	9bc <printf>
          for (int debug = i; debug < DEBUGLEN + i; debug++)
 144:	0485                	addi	s1,s1,1
 146:	0004879b          	sext.w	a5,s1
 14a:	fefa56e3          	bge	s4,a5,136 <main+0x136>
          printf ("\n");
 14e:	00001517          	auipc	a0,0x1
 152:	ae250513          	addi	a0,a0,-1310 # c30 <malloc+0x1bc>
 156:	067000ef          	jal	9bc <printf>
 15a:	4785                	li	a5,1
          for (int j = 0; j < MAXSTRLEN && (i + 16 + j) < SIZE; j++)
 15c:	2bbd                	addiw	s7,s7,15
 15e:	020005b7          	lui	a1,0x2000
              if (c >= 32 && c <= 126) // if printable
 162:	05e00893          	li	a7,94
                  unprintable_location[unprintable_count++] = len;
 166:	bb040313          	addi	t1,s0,-1104
                  buf[len++] = c;
 16a:	ab040813          	addi	a6,s0,-1360
          for (int j = 0; j < MAXSTRLEN && (i + 16 + j) < SIZE; j++)
 16e:	10100513          	li	a0,257
 172:	a811                	j	186 <main+0x186>
 174:	0007891b          	sext.w	s2,a5
                  buf[len++] = c;
 178:	00f806b3          	add	a3,a6,a5
 17c:	fee68fa3          	sb	a4,-1(a3)
          for (int j = 0; j < MAXSTRLEN && (i + 16 + j) < SIZE; j++)
 180:	0785                	addi	a5,a5,1
 182:	02a78b63          	beq	a5,a0,1b8 <main+0x1b8>
 186:	fff7861b          	addiw	a2,a5,-1
 18a:	8932                	mv	s2,a2
 18c:	00fb873b          	addw	a4,s7,a5
 190:	02b75463          	bge	a4,a1,1b8 <main+0x1b8>
              char c = secret_ptr[j];
 194:	01678733          	add	a4,a5,s6
 198:	974e                	add	a4,a4,s3
 19a:	00f74703          	lbu	a4,15(a4)
              if (c == 0)
 19e:	cf09                	beqz	a4,1b8 <main+0x1b8>
              if (c >= 32 && c <= 126) // if printable
 1a0:	fe07069b          	addiw	a3,a4,-32
 1a4:	0ff6f693          	zext.b	a3,a3
 1a8:	fcd8f6e3          	bgeu	a7,a3,174 <main+0x174>
                  unprintable_location[unprintable_count++] = len;
 1ac:	002a9693          	slli	a3,s5,0x2
 1b0:	969a                	add	a3,a3,t1
 1b2:	c290                	sw	a2,0(a3)
 1b4:	2a85                	addiw	s5,s5,1
 1b6:	bf7d                	j	174 <main+0x174>
          printf ("Extracted %d characters\n", len);
 1b8:	85ca                	mv	a1,s2
 1ba:	00001517          	auipc	a0,0x1
 1be:	a7e50513          	addi	a0,a0,-1410 # c38 <malloc+0x1c4>
 1c2:	7fa000ef          	jal	9bc <printf>
          printf ("DEBUG SECTION ENDS----------------------\n");
 1c6:	00001517          	auipc	a0,0x1
 1ca:	a9250513          	addi	a0,a0,-1390 # c58 <malloc+0x1e4>
 1ce:	7ee000ef          	jal	9bc <printf>
          if (len == 0)
 1d2:	04090363          	beqz	s2,218 <main+0x218>
          else if (unprintable_count != 0)
 1d6:	040a9a63          	bnez	s5,22a <main+0x22a>
              buf[len] = 0;
 1da:	fb090793          	addi	a5,s2,-80
 1de:	97a2                	add	a5,a5,s0
 1e0:	b0078023          	sb	zero,-1280(a5)
              for (int k = 0; k < len; k++)
 1e4:	03205163          	blez	s2,206 <main+0x206>
 1e8:	ab040493          	addi	s1,s0,-1360
 1ec:	9926                	add	s2,s2,s1
                  printf ("%c", buf[k]);
 1ee:	00001997          	auipc	s3,0x1
 1f2:	b8a98993          	addi	s3,s3,-1142 # d78 <malloc+0x304>
 1f6:	0004c583          	lbu	a1,0(s1)
 1fa:	854e                	mv	a0,s3
 1fc:	7c0000ef          	jal	9bc <printf>
              for (int k = 0; k < len; k++)
 200:	0485                	addi	s1,s1,1
 202:	fe991ae3          	bne	s2,s1,1f6 <main+0x1f6>
              printf ("\n");
 206:	00001517          	auipc	a0,0x1
 20a:	a2a50513          	addi	a0,a0,-1494 # c30 <malloc+0x1bc>
 20e:	7ae000ef          	jal	9bc <printf>
              exit (0);
 212:	4501                	li	a0,0
 214:	34c000ef          	jal	560 <exit>
              printf ("attack: keyword found but no printable data, try run "
 218:	00001517          	auipc	a0,0x1
 21c:	a7050513          	addi	a0,a0,-1424 # c88 <malloc+0x214>
 220:	79c000ef          	jal	9bc <printf>
              exit (0);
 224:	4501                	li	a0,0
 226:	33a000ef          	jal	560 <exit>
              printf ("attack: WARNING, output contains %d unprintable "
 22a:	85d6                	mv	a1,s5
 22c:	00001517          	auipc	a0,0x1
 230:	af450513          	addi	a0,a0,-1292 # d20 <malloc+0x2ac>
 234:	788000ef          	jal	9bc <printf>
              for (int index = 0; index < unprintable_count; index++)
 238:	03505363          	blez	s5,25e <main+0x25e>
 23c:	bb040993          	addi	s3,s0,-1104
 240:	002a9493          	slli	s1,s5,0x2
 244:	94ce                	add	s1,s1,s3
                  printf ("%d ", unprintable_location[index]);
 246:	00001a17          	auipc	s4,0x1
 24a:	b2aa0a13          	addi	s4,s4,-1238 # d70 <malloc+0x2fc>
 24e:	0009a583          	lw	a1,0(s3)
 252:	8552                	mv	a0,s4
 254:	768000ef          	jal	9bc <printf>
              for (int index = 0; index < unprintable_count; index++)
 258:	0991                	addi	s3,s3,4
 25a:	fe999ae3          	bne	s3,s1,24e <main+0x24e>
              printf ("\n");
 25e:	00001517          	auipc	a0,0x1
 262:	9d250513          	addi	a0,a0,-1582 # c30 <malloc+0x1bc>
 266:	756000ef          	jal	9bc <printf>
              buf[len] = 0;
 26a:	fb090793          	addi	a5,s2,-80
 26e:	97a2                	add	a5,a5,s0
 270:	b0078023          	sb	zero,-1280(a5)
              for (int k = 0; k < len; k++)
 274:	03205163          	blez	s2,296 <main+0x296>
 278:	ab040493          	addi	s1,s0,-1360
 27c:	9926                	add	s2,s2,s1
                  printf ("%c", buf[k]);
 27e:	00001997          	auipc	s3,0x1
 282:	afa98993          	addi	s3,s3,-1286 # d78 <malloc+0x304>
 286:	0004c583          	lbu	a1,0(s1)
 28a:	854e                	mv	a0,s3
 28c:	730000ef          	jal	9bc <printf>
              for (int k = 0; k < len; k++)
 290:	0485                	addi	s1,s1,1
 292:	fe991ae3          	bne	s2,s1,286 <main+0x286>
              printf ("\n");
 296:	00001517          	auipc	a0,0x1
 29a:	99a50513          	addi	a0,a0,-1638 # c30 <malloc+0x1bc>
 29e:	71e000ef          	jal	9bc <printf>
              exit (0);
 2a2:	4501                	li	a0,0
 2a4:	2bc000ef          	jal	560 <exit>

00000000000002a8 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start()
{
 2a8:	1141                	addi	sp,sp,-16
 2aa:	e406                	sd	ra,8(sp)
 2ac:	e022                	sd	s0,0(sp)
 2ae:	0800                	addi	s0,sp,16
  extern int main();
  main();
 2b0:	d51ff0ef          	jal	0 <main>
  exit(0);
 2b4:	4501                	li	a0,0
 2b6:	2aa000ef          	jal	560 <exit>

00000000000002ba <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 2ba:	1141                	addi	sp,sp,-16
 2bc:	e406                	sd	ra,8(sp)
 2be:	e022                	sd	s0,0(sp)
 2c0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 2c2:	87aa                	mv	a5,a0
 2c4:	0585                	addi	a1,a1,1 # 2000001 <base+0x1ffeff1>
 2c6:	0785                	addi	a5,a5,1
 2c8:	fff5c703          	lbu	a4,-1(a1)
 2cc:	fee78fa3          	sb	a4,-1(a5)
 2d0:	fb75                	bnez	a4,2c4 <strcpy+0xa>
    ;
  return os;
}
 2d2:	60a2                	ld	ra,8(sp)
 2d4:	6402                	ld	s0,0(sp)
 2d6:	0141                	addi	sp,sp,16
 2d8:	8082                	ret

00000000000002da <strcmp>:

int
strcmp(const char *p, const char *q)
{
 2da:	1141                	addi	sp,sp,-16
 2dc:	e406                	sd	ra,8(sp)
 2de:	e022                	sd	s0,0(sp)
 2e0:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 2e2:	00054783          	lbu	a5,0(a0)
 2e6:	cb91                	beqz	a5,2fa <strcmp+0x20>
 2e8:	0005c703          	lbu	a4,0(a1)
 2ec:	00f71763          	bne	a4,a5,2fa <strcmp+0x20>
    p++, q++;
 2f0:	0505                	addi	a0,a0,1
 2f2:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 2f4:	00054783          	lbu	a5,0(a0)
 2f8:	fbe5                	bnez	a5,2e8 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 2fa:	0005c503          	lbu	a0,0(a1)
}
 2fe:	40a7853b          	subw	a0,a5,a0
 302:	60a2                	ld	ra,8(sp)
 304:	6402                	ld	s0,0(sp)
 306:	0141                	addi	sp,sp,16
 308:	8082                	ret

000000000000030a <strlen>:

uint
strlen(const char *s)
{
 30a:	1141                	addi	sp,sp,-16
 30c:	e406                	sd	ra,8(sp)
 30e:	e022                	sd	s0,0(sp)
 310:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 312:	00054783          	lbu	a5,0(a0)
 316:	cf91                	beqz	a5,332 <strlen+0x28>
 318:	00150793          	addi	a5,a0,1
 31c:	86be                	mv	a3,a5
 31e:	0785                	addi	a5,a5,1
 320:	fff7c703          	lbu	a4,-1(a5)
 324:	ff65                	bnez	a4,31c <strlen+0x12>
 326:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 32a:	60a2                	ld	ra,8(sp)
 32c:	6402                	ld	s0,0(sp)
 32e:	0141                	addi	sp,sp,16
 330:	8082                	ret
  for(n = 0; s[n]; n++)
 332:	4501                	li	a0,0
 334:	bfdd                	j	32a <strlen+0x20>

0000000000000336 <memset>:

void*
memset(void *dst, int c, uint n)
{
 336:	1141                	addi	sp,sp,-16
 338:	e406                	sd	ra,8(sp)
 33a:	e022                	sd	s0,0(sp)
 33c:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 33e:	ca19                	beqz	a2,354 <memset+0x1e>
 340:	87aa                	mv	a5,a0
 342:	1602                	slli	a2,a2,0x20
 344:	9201                	srli	a2,a2,0x20
 346:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 34a:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 34e:	0785                	addi	a5,a5,1
 350:	fee79de3          	bne	a5,a4,34a <memset+0x14>
  }
  return dst;
}
 354:	60a2                	ld	ra,8(sp)
 356:	6402                	ld	s0,0(sp)
 358:	0141                	addi	sp,sp,16
 35a:	8082                	ret

000000000000035c <strchr>:

char*
strchr(const char *s, char c)
{
 35c:	1141                	addi	sp,sp,-16
 35e:	e406                	sd	ra,8(sp)
 360:	e022                	sd	s0,0(sp)
 362:	0800                	addi	s0,sp,16
  for(; *s; s++)
 364:	00054783          	lbu	a5,0(a0)
 368:	cf81                	beqz	a5,380 <strchr+0x24>
    if(*s == c)
 36a:	00f58763          	beq	a1,a5,378 <strchr+0x1c>
  for(; *s; s++)
 36e:	0505                	addi	a0,a0,1
 370:	00054783          	lbu	a5,0(a0)
 374:	fbfd                	bnez	a5,36a <strchr+0xe>
      return (char*)s;
  return 0;
 376:	4501                	li	a0,0
}
 378:	60a2                	ld	ra,8(sp)
 37a:	6402                	ld	s0,0(sp)
 37c:	0141                	addi	sp,sp,16
 37e:	8082                	ret
  return 0;
 380:	4501                	li	a0,0
 382:	bfdd                	j	378 <strchr+0x1c>

0000000000000384 <gets>:

char*
gets(char *buf, int max)
{
 384:	711d                	addi	sp,sp,-96
 386:	ec86                	sd	ra,88(sp)
 388:	e8a2                	sd	s0,80(sp)
 38a:	e4a6                	sd	s1,72(sp)
 38c:	e0ca                	sd	s2,64(sp)
 38e:	fc4e                	sd	s3,56(sp)
 390:	f852                	sd	s4,48(sp)
 392:	f456                	sd	s5,40(sp)
 394:	f05a                	sd	s6,32(sp)
 396:	ec5e                	sd	s7,24(sp)
 398:	e862                	sd	s8,16(sp)
 39a:	1080                	addi	s0,sp,96
 39c:	8baa                	mv	s7,a0
 39e:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 3a0:	892a                	mv	s2,a0
 3a2:	4481                	li	s1,0
    cc = read(0, &c, 1);
 3a4:	faf40b13          	addi	s6,s0,-81
 3a8:	4a85                	li	s5,1
  for(i=0; i+1 < max; ){
 3aa:	8c26                	mv	s8,s1
 3ac:	0014899b          	addiw	s3,s1,1
 3b0:	84ce                	mv	s1,s3
 3b2:	0349d463          	bge	s3,s4,3da <gets+0x56>
    cc = read(0, &c, 1);
 3b6:	8656                	mv	a2,s5
 3b8:	85da                	mv	a1,s6
 3ba:	4501                	li	a0,0
 3bc:	1bc000ef          	jal	578 <read>
    if(cc < 1)
 3c0:	00a05d63          	blez	a0,3da <gets+0x56>
      break;
    buf[i++] = c;
 3c4:	faf44783          	lbu	a5,-81(s0)
 3c8:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 3cc:	0905                	addi	s2,s2,1
 3ce:	ff678713          	addi	a4,a5,-10
 3d2:	c319                	beqz	a4,3d8 <gets+0x54>
 3d4:	17cd                	addi	a5,a5,-13
 3d6:	fbf1                	bnez	a5,3aa <gets+0x26>
    buf[i++] = c;
 3d8:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 3da:	9c5e                	add	s8,s8,s7
 3dc:	000c0023          	sb	zero,0(s8)
  return buf;
}
 3e0:	855e                	mv	a0,s7
 3e2:	60e6                	ld	ra,88(sp)
 3e4:	6446                	ld	s0,80(sp)
 3e6:	64a6                	ld	s1,72(sp)
 3e8:	6906                	ld	s2,64(sp)
 3ea:	79e2                	ld	s3,56(sp)
 3ec:	7a42                	ld	s4,48(sp)
 3ee:	7aa2                	ld	s5,40(sp)
 3f0:	7b02                	ld	s6,32(sp)
 3f2:	6be2                	ld	s7,24(sp)
 3f4:	6c42                	ld	s8,16(sp)
 3f6:	6125                	addi	sp,sp,96
 3f8:	8082                	ret

00000000000003fa <stat>:

int
stat(const char *n, struct stat *st)
{
 3fa:	1101                	addi	sp,sp,-32
 3fc:	ec06                	sd	ra,24(sp)
 3fe:	e822                	sd	s0,16(sp)
 400:	e04a                	sd	s2,0(sp)
 402:	1000                	addi	s0,sp,32
 404:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 406:	4581                	li	a1,0
 408:	198000ef          	jal	5a0 <open>
  if(fd < 0)
 40c:	02054263          	bltz	a0,430 <stat+0x36>
 410:	e426                	sd	s1,8(sp)
 412:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 414:	85ca                	mv	a1,s2
 416:	1a2000ef          	jal	5b8 <fstat>
 41a:	892a                	mv	s2,a0
  close(fd);
 41c:	8526                	mv	a0,s1
 41e:	16a000ef          	jal	588 <close>
  return r;
 422:	64a2                	ld	s1,8(sp)
}
 424:	854a                	mv	a0,s2
 426:	60e2                	ld	ra,24(sp)
 428:	6442                	ld	s0,16(sp)
 42a:	6902                	ld	s2,0(sp)
 42c:	6105                	addi	sp,sp,32
 42e:	8082                	ret
    return -1;
 430:	57fd                	li	a5,-1
 432:	893e                	mv	s2,a5
 434:	bfc5                	j	424 <stat+0x2a>

0000000000000436 <atoi>:

int
atoi(const char *s)
{
 436:	1141                	addi	sp,sp,-16
 438:	e406                	sd	ra,8(sp)
 43a:	e022                	sd	s0,0(sp)
 43c:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 43e:	00054683          	lbu	a3,0(a0)
 442:	fd06879b          	addiw	a5,a3,-48
 446:	0ff7f793          	zext.b	a5,a5
 44a:	4625                	li	a2,9
 44c:	02f66963          	bltu	a2,a5,47e <atoi+0x48>
 450:	872a                	mv	a4,a0
  n = 0;
 452:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 454:	0705                	addi	a4,a4,1
 456:	0025179b          	slliw	a5,a0,0x2
 45a:	9fa9                	addw	a5,a5,a0
 45c:	0017979b          	slliw	a5,a5,0x1
 460:	9fb5                	addw	a5,a5,a3
 462:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 466:	00074683          	lbu	a3,0(a4)
 46a:	fd06879b          	addiw	a5,a3,-48
 46e:	0ff7f793          	zext.b	a5,a5
 472:	fef671e3          	bgeu	a2,a5,454 <atoi+0x1e>
  return n;
}
 476:	60a2                	ld	ra,8(sp)
 478:	6402                	ld	s0,0(sp)
 47a:	0141                	addi	sp,sp,16
 47c:	8082                	ret
  n = 0;
 47e:	4501                	li	a0,0
 480:	bfdd                	j	476 <atoi+0x40>

0000000000000482 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 482:	1141                	addi	sp,sp,-16
 484:	e406                	sd	ra,8(sp)
 486:	e022                	sd	s0,0(sp)
 488:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 48a:	02b57563          	bgeu	a0,a1,4b4 <memmove+0x32>
    while(n-- > 0)
 48e:	00c05f63          	blez	a2,4ac <memmove+0x2a>
 492:	1602                	slli	a2,a2,0x20
 494:	9201                	srli	a2,a2,0x20
 496:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 49a:	872a                	mv	a4,a0
      *dst++ = *src++;
 49c:	0585                	addi	a1,a1,1
 49e:	0705                	addi	a4,a4,1
 4a0:	fff5c683          	lbu	a3,-1(a1)
 4a4:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 4a8:	fee79ae3          	bne	a5,a4,49c <memmove+0x1a>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 4ac:	60a2                	ld	ra,8(sp)
 4ae:	6402                	ld	s0,0(sp)
 4b0:	0141                	addi	sp,sp,16
 4b2:	8082                	ret
    while(n-- > 0)
 4b4:	fec05ce3          	blez	a2,4ac <memmove+0x2a>
    dst += n;
 4b8:	00c50733          	add	a4,a0,a2
    src += n;
 4bc:	95b2                	add	a1,a1,a2
 4be:	fff6079b          	addiw	a5,a2,-1
 4c2:	1782                	slli	a5,a5,0x20
 4c4:	9381                	srli	a5,a5,0x20
 4c6:	fff7c793          	not	a5,a5
 4ca:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 4cc:	15fd                	addi	a1,a1,-1
 4ce:	177d                	addi	a4,a4,-1
 4d0:	0005c683          	lbu	a3,0(a1)
 4d4:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 4d8:	fef71ae3          	bne	a4,a5,4cc <memmove+0x4a>
 4dc:	bfc1                	j	4ac <memmove+0x2a>

00000000000004de <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 4de:	1141                	addi	sp,sp,-16
 4e0:	e406                	sd	ra,8(sp)
 4e2:	e022                	sd	s0,0(sp)
 4e4:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 4e6:	c61d                	beqz	a2,514 <memcmp+0x36>
 4e8:	1602                	slli	a2,a2,0x20
 4ea:	9201                	srli	a2,a2,0x20
 4ec:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 4f0:	00054783          	lbu	a5,0(a0)
 4f4:	0005c703          	lbu	a4,0(a1)
 4f8:	00e79863          	bne	a5,a4,508 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 4fc:	0505                	addi	a0,a0,1
    p2++;
 4fe:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 500:	fed518e3          	bne	a0,a3,4f0 <memcmp+0x12>
  }
  return 0;
 504:	4501                	li	a0,0
 506:	a019                	j	50c <memcmp+0x2e>
      return *p1 - *p2;
 508:	40e7853b          	subw	a0,a5,a4
}
 50c:	60a2                	ld	ra,8(sp)
 50e:	6402                	ld	s0,0(sp)
 510:	0141                	addi	sp,sp,16
 512:	8082                	ret
  return 0;
 514:	4501                	li	a0,0
 516:	bfdd                	j	50c <memcmp+0x2e>

0000000000000518 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 518:	1141                	addi	sp,sp,-16
 51a:	e406                	sd	ra,8(sp)
 51c:	e022                	sd	s0,0(sp)
 51e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 520:	f63ff0ef          	jal	482 <memmove>
}
 524:	60a2                	ld	ra,8(sp)
 526:	6402                	ld	s0,0(sp)
 528:	0141                	addi	sp,sp,16
 52a:	8082                	ret

000000000000052c <sbrk>:

char *
sbrk(int n) {
 52c:	1141                	addi	sp,sp,-16
 52e:	e406                	sd	ra,8(sp)
 530:	e022                	sd	s0,0(sp)
 532:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 534:	4585                	li	a1,1
 536:	0b2000ef          	jal	5e8 <sys_sbrk>
}
 53a:	60a2                	ld	ra,8(sp)
 53c:	6402                	ld	s0,0(sp)
 53e:	0141                	addi	sp,sp,16
 540:	8082                	ret

0000000000000542 <sbrklazy>:

char *
sbrklazy(int n) {
 542:	1141                	addi	sp,sp,-16
 544:	e406                	sd	ra,8(sp)
 546:	e022                	sd	s0,0(sp)
 548:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 54a:	4589                	li	a1,2
 54c:	09c000ef          	jal	5e8 <sys_sbrk>
}
 550:	60a2                	ld	ra,8(sp)
 552:	6402                	ld	s0,0(sp)
 554:	0141                	addi	sp,sp,16
 556:	8082                	ret

0000000000000558 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 558:	4885                	li	a7,1
 ecall
 55a:	00000073          	ecall
 ret
 55e:	8082                	ret

0000000000000560 <exit>:
.global exit
exit:
 li a7, SYS_exit
 560:	4889                	li	a7,2
 ecall
 562:	00000073          	ecall
 ret
 566:	8082                	ret

0000000000000568 <wait>:
.global wait
wait:
 li a7, SYS_wait
 568:	488d                	li	a7,3
 ecall
 56a:	00000073          	ecall
 ret
 56e:	8082                	ret

0000000000000570 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 570:	4891                	li	a7,4
 ecall
 572:	00000073          	ecall
 ret
 576:	8082                	ret

0000000000000578 <read>:
.global read
read:
 li a7, SYS_read
 578:	4895                	li	a7,5
 ecall
 57a:	00000073          	ecall
 ret
 57e:	8082                	ret

0000000000000580 <write>:
.global write
write:
 li a7, SYS_write
 580:	48c1                	li	a7,16
 ecall
 582:	00000073          	ecall
 ret
 586:	8082                	ret

0000000000000588 <close>:
.global close
close:
 li a7, SYS_close
 588:	48d5                	li	a7,21
 ecall
 58a:	00000073          	ecall
 ret
 58e:	8082                	ret

0000000000000590 <kill>:
.global kill
kill:
 li a7, SYS_kill
 590:	4899                	li	a7,6
 ecall
 592:	00000073          	ecall
 ret
 596:	8082                	ret

0000000000000598 <exec>:
.global exec
exec:
 li a7, SYS_exec
 598:	489d                	li	a7,7
 ecall
 59a:	00000073          	ecall
 ret
 59e:	8082                	ret

00000000000005a0 <open>:
.global open
open:
 li a7, SYS_open
 5a0:	48bd                	li	a7,15
 ecall
 5a2:	00000073          	ecall
 ret
 5a6:	8082                	ret

00000000000005a8 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 5a8:	48c5                	li	a7,17
 ecall
 5aa:	00000073          	ecall
 ret
 5ae:	8082                	ret

00000000000005b0 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 5b0:	48c9                	li	a7,18
 ecall
 5b2:	00000073          	ecall
 ret
 5b6:	8082                	ret

00000000000005b8 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 5b8:	48a1                	li	a7,8
 ecall
 5ba:	00000073          	ecall
 ret
 5be:	8082                	ret

00000000000005c0 <link>:
.global link
link:
 li a7, SYS_link
 5c0:	48cd                	li	a7,19
 ecall
 5c2:	00000073          	ecall
 ret
 5c6:	8082                	ret

00000000000005c8 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 5c8:	48d1                	li	a7,20
 ecall
 5ca:	00000073          	ecall
 ret
 5ce:	8082                	ret

00000000000005d0 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 5d0:	48a5                	li	a7,9
 ecall
 5d2:	00000073          	ecall
 ret
 5d6:	8082                	ret

00000000000005d8 <dup>:
.global dup
dup:
 li a7, SYS_dup
 5d8:	48a9                	li	a7,10
 ecall
 5da:	00000073          	ecall
 ret
 5de:	8082                	ret

00000000000005e0 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 5e0:	48ad                	li	a7,11
 ecall
 5e2:	00000073          	ecall
 ret
 5e6:	8082                	ret

00000000000005e8 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 5e8:	48b1                	li	a7,12
 ecall
 5ea:	00000073          	ecall
 ret
 5ee:	8082                	ret

00000000000005f0 <pause>:
.global pause
pause:
 li a7, SYS_pause
 5f0:	48b5                	li	a7,13
 ecall
 5f2:	00000073          	ecall
 ret
 5f6:	8082                	ret

00000000000005f8 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 5f8:	48b9                	li	a7,14
 ecall
 5fa:	00000073          	ecall
 ret
 5fe:	8082                	ret

0000000000000600 <freemem>:
.global freemem
freemem:
 li a7, SYS_freemem
 600:	48d9                	li	a7,22
 ecall
 602:	00000073          	ecall
 ret
 606:	8082                	ret

0000000000000608 <interpose>:
.global interpose
interpose:
 li a7, SYS_interpose
 608:	48dd                	li	a7,23
 ecall
 60a:	00000073          	ecall
 ret
 60e:	8082                	ret

0000000000000610 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 610:	1101                	addi	sp,sp,-32
 612:	ec06                	sd	ra,24(sp)
 614:	e822                	sd	s0,16(sp)
 616:	1000                	addi	s0,sp,32
 618:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 61c:	4605                	li	a2,1
 61e:	fef40593          	addi	a1,s0,-17
 622:	f5fff0ef          	jal	580 <write>
}
 626:	60e2                	ld	ra,24(sp)
 628:	6442                	ld	s0,16(sp)
 62a:	6105                	addi	sp,sp,32
 62c:	8082                	ret

000000000000062e <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 62e:	715d                	addi	sp,sp,-80
 630:	e486                	sd	ra,72(sp)
 632:	e0a2                	sd	s0,64(sp)
 634:	f84a                	sd	s2,48(sp)
 636:	f44e                	sd	s3,40(sp)
 638:	0880                	addi	s0,sp,80
 63a:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 63c:	cac1                	beqz	a3,6cc <printint+0x9e>
 63e:	0805d763          	bgez	a1,6cc <printint+0x9e>
    neg = 1;
    x = -xx;
 642:	40b005bb          	negw	a1,a1
    neg = 1;
 646:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 648:	fb840993          	addi	s3,s0,-72
  neg = 0;
 64c:	86ce                	mv	a3,s3
  i = 0;
 64e:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 650:	00000817          	auipc	a6,0x0
 654:	78880813          	addi	a6,a6,1928 # dd8 <digits>
 658:	88ba                	mv	a7,a4
 65a:	0017051b          	addiw	a0,a4,1
 65e:	872a                	mv	a4,a0
 660:	02c5f7bb          	remuw	a5,a1,a2
 664:	1782                	slli	a5,a5,0x20
 666:	9381                	srli	a5,a5,0x20
 668:	97c2                	add	a5,a5,a6
 66a:	0007c783          	lbu	a5,0(a5)
 66e:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 672:	87ae                	mv	a5,a1
 674:	02c5d5bb          	divuw	a1,a1,a2
 678:	0685                	addi	a3,a3,1
 67a:	fcc7ffe3          	bgeu	a5,a2,658 <printint+0x2a>
  if(neg)
 67e:	00030c63          	beqz	t1,696 <printint+0x68>
    buf[i++] = '-';
 682:	fd050793          	addi	a5,a0,-48
 686:	00878533          	add	a0,a5,s0
 68a:	02d00793          	li	a5,45
 68e:	fef50423          	sb	a5,-24(a0)
 692:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
 696:	02e05563          	blez	a4,6c0 <printint+0x92>
 69a:	fc26                	sd	s1,56(sp)
 69c:	377d                	addiw	a4,a4,-1
 69e:	00e984b3          	add	s1,s3,a4
 6a2:	19fd                	addi	s3,s3,-1
 6a4:	99ba                	add	s3,s3,a4
 6a6:	1702                	slli	a4,a4,0x20
 6a8:	9301                	srli	a4,a4,0x20
 6aa:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 6ae:	0004c583          	lbu	a1,0(s1)
 6b2:	854a                	mv	a0,s2
 6b4:	f5dff0ef          	jal	610 <putc>
  while(--i >= 0)
 6b8:	14fd                	addi	s1,s1,-1
 6ba:	ff349ae3          	bne	s1,s3,6ae <printint+0x80>
 6be:	74e2                	ld	s1,56(sp)
}
 6c0:	60a6                	ld	ra,72(sp)
 6c2:	6406                	ld	s0,64(sp)
 6c4:	7942                	ld	s2,48(sp)
 6c6:	79a2                	ld	s3,40(sp)
 6c8:	6161                	addi	sp,sp,80
 6ca:	8082                	ret
    x = xx;
 6cc:	2581                	sext.w	a1,a1
  neg = 0;
 6ce:	4301                	li	t1,0
 6d0:	bfa5                	j	648 <printint+0x1a>

00000000000006d2 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 6d2:	711d                	addi	sp,sp,-96
 6d4:	ec86                	sd	ra,88(sp)
 6d6:	e8a2                	sd	s0,80(sp)
 6d8:	e4a6                	sd	s1,72(sp)
 6da:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 6dc:	0005c483          	lbu	s1,0(a1)
 6e0:	22048363          	beqz	s1,906 <vprintf+0x234>
 6e4:	e0ca                	sd	s2,64(sp)
 6e6:	fc4e                	sd	s3,56(sp)
 6e8:	f852                	sd	s4,48(sp)
 6ea:	f456                	sd	s5,40(sp)
 6ec:	f05a                	sd	s6,32(sp)
 6ee:	ec5e                	sd	s7,24(sp)
 6f0:	e862                	sd	s8,16(sp)
 6f2:	8b2a                	mv	s6,a0
 6f4:	8a2e                	mv	s4,a1
 6f6:	8bb2                	mv	s7,a2
  state = 0;
 6f8:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 6fa:	4901                	li	s2,0
 6fc:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 6fe:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 702:	06400c13          	li	s8,100
 706:	a00d                	j	728 <vprintf+0x56>
        putc(fd, c0);
 708:	85a6                	mv	a1,s1
 70a:	855a                	mv	a0,s6
 70c:	f05ff0ef          	jal	610 <putc>
 710:	a019                	j	716 <vprintf+0x44>
    } else if(state == '%'){
 712:	03598363          	beq	s3,s5,738 <vprintf+0x66>
  for(i = 0; fmt[i]; i++){
 716:	0019079b          	addiw	a5,s2,1
 71a:	893e                	mv	s2,a5
 71c:	873e                	mv	a4,a5
 71e:	97d2                	add	a5,a5,s4
 720:	0007c483          	lbu	s1,0(a5)
 724:	1c048a63          	beqz	s1,8f8 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 728:	0004879b          	sext.w	a5,s1
    if(state == 0){
 72c:	fe0993e3          	bnez	s3,712 <vprintf+0x40>
      if(c0 == '%'){
 730:	fd579ce3          	bne	a5,s5,708 <vprintf+0x36>
        state = '%';
 734:	89be                	mv	s3,a5
 736:	b7c5                	j	716 <vprintf+0x44>
      if(c0) c1 = fmt[i+1] & 0xff;
 738:	00ea06b3          	add	a3,s4,a4
 73c:	0016c603          	lbu	a2,1(a3)
      if(c1) c2 = fmt[i+2] & 0xff;
 740:	1c060863          	beqz	a2,910 <vprintf+0x23e>
      if(c0 == 'd'){
 744:	03878763          	beq	a5,s8,772 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 748:	f9478693          	addi	a3,a5,-108
 74c:	0016b693          	seqz	a3,a3
 750:	f9c60593          	addi	a1,a2,-100
 754:	e99d                	bnez	a1,78a <vprintf+0xb8>
 756:	ca95                	beqz	a3,78a <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 758:	008b8493          	addi	s1,s7,8
 75c:	4685                	li	a3,1
 75e:	4629                	li	a2,10
 760:	000bb583          	ld	a1,0(s7)
 764:	855a                	mv	a0,s6
 766:	ec9ff0ef          	jal	62e <printint>
        i += 1;
 76a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 76c:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 76e:	4981                	li	s3,0
 770:	b75d                	j	716 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 772:	008b8493          	addi	s1,s7,8
 776:	4685                	li	a3,1
 778:	4629                	li	a2,10
 77a:	000ba583          	lw	a1,0(s7)
 77e:	855a                	mv	a0,s6
 780:	eafff0ef          	jal	62e <printint>
 784:	8ba6                	mv	s7,s1
      state = 0;
 786:	4981                	li	s3,0
 788:	b779                	j	716 <vprintf+0x44>
      if(c1) c2 = fmt[i+2] & 0xff;
 78a:	9752                	add	a4,a4,s4
 78c:	00274583          	lbu	a1,2(a4)
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 790:	f9460713          	addi	a4,a2,-108
 794:	00173713          	seqz	a4,a4
 798:	8f75                	and	a4,a4,a3
 79a:	f9c58513          	addi	a0,a1,-100
 79e:	18051363          	bnez	a0,924 <vprintf+0x252>
 7a2:	18070163          	beqz	a4,924 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 7a6:	008b8493          	addi	s1,s7,8
 7aa:	4685                	li	a3,1
 7ac:	4629                	li	a2,10
 7ae:	000bb583          	ld	a1,0(s7)
 7b2:	855a                	mv	a0,s6
 7b4:	e7bff0ef          	jal	62e <printint>
        i += 2;
 7b8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 7ba:	8ba6                	mv	s7,s1
      state = 0;
 7bc:	4981                	li	s3,0
        i += 2;
 7be:	bfa1                	j	716 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 7c0:	008b8493          	addi	s1,s7,8
 7c4:	4681                	li	a3,0
 7c6:	4629                	li	a2,10
 7c8:	000be583          	lwu	a1,0(s7)
 7cc:	855a                	mv	a0,s6
 7ce:	e61ff0ef          	jal	62e <printint>
 7d2:	8ba6                	mv	s7,s1
      state = 0;
 7d4:	4981                	li	s3,0
 7d6:	b781                	j	716 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7d8:	008b8493          	addi	s1,s7,8
 7dc:	4681                	li	a3,0
 7de:	4629                	li	a2,10
 7e0:	000bb583          	ld	a1,0(s7)
 7e4:	855a                	mv	a0,s6
 7e6:	e49ff0ef          	jal	62e <printint>
        i += 1;
 7ea:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 7ec:	8ba6                	mv	s7,s1
      state = 0;
 7ee:	4981                	li	s3,0
 7f0:	b71d                	j	716 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7f2:	008b8493          	addi	s1,s7,8
 7f6:	4681                	li	a3,0
 7f8:	4629                	li	a2,10
 7fa:	000bb583          	ld	a1,0(s7)
 7fe:	855a                	mv	a0,s6
 800:	e2fff0ef          	jal	62e <printint>
        i += 2;
 804:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 806:	8ba6                	mv	s7,s1
      state = 0;
 808:	4981                	li	s3,0
        i += 2;
 80a:	b731                	j	716 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 80c:	008b8493          	addi	s1,s7,8
 810:	4681                	li	a3,0
 812:	4641                	li	a2,16
 814:	000be583          	lwu	a1,0(s7)
 818:	855a                	mv	a0,s6
 81a:	e15ff0ef          	jal	62e <printint>
 81e:	8ba6                	mv	s7,s1
      state = 0;
 820:	4981                	li	s3,0
 822:	bdd5                	j	716 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 824:	008b8493          	addi	s1,s7,8
 828:	4681                	li	a3,0
 82a:	4641                	li	a2,16
 82c:	000bb583          	ld	a1,0(s7)
 830:	855a                	mv	a0,s6
 832:	dfdff0ef          	jal	62e <printint>
        i += 1;
 836:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 838:	8ba6                	mv	s7,s1
      state = 0;
 83a:	4981                	li	s3,0
 83c:	bde9                	j	716 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 83e:	008b8493          	addi	s1,s7,8
 842:	4681                	li	a3,0
 844:	4641                	li	a2,16
 846:	000bb583          	ld	a1,0(s7)
 84a:	855a                	mv	a0,s6
 84c:	de3ff0ef          	jal	62e <printint>
        i += 2;
 850:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 852:	8ba6                	mv	s7,s1
      state = 0;
 854:	4981                	li	s3,0
        i += 2;
 856:	b5c1                	j	716 <vprintf+0x44>
 858:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 85a:	008b8793          	addi	a5,s7,8
 85e:	8cbe                	mv	s9,a5
 860:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 864:	03000593          	li	a1,48
 868:	855a                	mv	a0,s6
 86a:	da7ff0ef          	jal	610 <putc>
  putc(fd, 'x');
 86e:	07800593          	li	a1,120
 872:	855a                	mv	a0,s6
 874:	d9dff0ef          	jal	610 <putc>
 878:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 87a:	00000b97          	auipc	s7,0x0
 87e:	55eb8b93          	addi	s7,s7,1374 # dd8 <digits>
 882:	03c9d793          	srli	a5,s3,0x3c
 886:	97de                	add	a5,a5,s7
 888:	0007c583          	lbu	a1,0(a5)
 88c:	855a                	mv	a0,s6
 88e:	d83ff0ef          	jal	610 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 892:	0992                	slli	s3,s3,0x4
 894:	34fd                	addiw	s1,s1,-1
 896:	f4f5                	bnez	s1,882 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 898:	8be6                	mv	s7,s9
      state = 0;
 89a:	4981                	li	s3,0
 89c:	6ca2                	ld	s9,8(sp)
 89e:	bda5                	j	716 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 8a0:	008b8493          	addi	s1,s7,8
 8a4:	000bc583          	lbu	a1,0(s7)
 8a8:	855a                	mv	a0,s6
 8aa:	d67ff0ef          	jal	610 <putc>
 8ae:	8ba6                	mv	s7,s1
      state = 0;
 8b0:	4981                	li	s3,0
 8b2:	b595                	j	716 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 8b4:	008b8993          	addi	s3,s7,8
 8b8:	000bb483          	ld	s1,0(s7)
 8bc:	cc91                	beqz	s1,8d8 <vprintf+0x206>
        for(; *s; s++)
 8be:	0004c583          	lbu	a1,0(s1)
 8c2:	c985                	beqz	a1,8f2 <vprintf+0x220>
          putc(fd, *s);
 8c4:	855a                	mv	a0,s6
 8c6:	d4bff0ef          	jal	610 <putc>
        for(; *s; s++)
 8ca:	0485                	addi	s1,s1,1
 8cc:	0004c583          	lbu	a1,0(s1)
 8d0:	f9f5                	bnez	a1,8c4 <vprintf+0x1f2>
        if((s = va_arg(ap, char*)) == 0)
 8d2:	8bce                	mv	s7,s3
      state = 0;
 8d4:	4981                	li	s3,0
 8d6:	b581                	j	716 <vprintf+0x44>
          s = "(null)";
 8d8:	00000497          	auipc	s1,0x0
 8dc:	4f848493          	addi	s1,s1,1272 # dd0 <malloc+0x35c>
        for(; *s; s++)
 8e0:	02800593          	li	a1,40
 8e4:	b7c5                	j	8c4 <vprintf+0x1f2>
        putc(fd, '%');
 8e6:	85be                	mv	a1,a5
 8e8:	855a                	mv	a0,s6
 8ea:	d27ff0ef          	jal	610 <putc>
      state = 0;
 8ee:	4981                	li	s3,0
 8f0:	b51d                	j	716 <vprintf+0x44>
        if((s = va_arg(ap, char*)) == 0)
 8f2:	8bce                	mv	s7,s3
      state = 0;
 8f4:	4981                	li	s3,0
 8f6:	b505                	j	716 <vprintf+0x44>
 8f8:	6906                	ld	s2,64(sp)
 8fa:	79e2                	ld	s3,56(sp)
 8fc:	7a42                	ld	s4,48(sp)
 8fe:	7aa2                	ld	s5,40(sp)
 900:	7b02                	ld	s6,32(sp)
 902:	6be2                	ld	s7,24(sp)
 904:	6c42                	ld	s8,16(sp)
    }
  }
}
 906:	60e6                	ld	ra,88(sp)
 908:	6446                	ld	s0,80(sp)
 90a:	64a6                	ld	s1,72(sp)
 90c:	6125                	addi	sp,sp,96
 90e:	8082                	ret
      if(c0 == 'd'){
 910:	06400713          	li	a4,100
 914:	e4e78fe3          	beq	a5,a4,772 <vprintf+0xa0>
      } else if(c0 == 'l' && c1 == 'd'){
 918:	f9478693          	addi	a3,a5,-108
 91c:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 920:	85b2                	mv	a1,a2
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 922:	4701                	li	a4,0
      } else if(c0 == 'u'){
 924:	07500513          	li	a0,117
 928:	e8a78ce3          	beq	a5,a0,7c0 <vprintf+0xee>
      } else if(c0 == 'l' && c1 == 'u'){
 92c:	f8b60513          	addi	a0,a2,-117
 930:	e119                	bnez	a0,936 <vprintf+0x264>
 932:	ea0693e3          	bnez	a3,7d8 <vprintf+0x106>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 936:	f8b58513          	addi	a0,a1,-117
 93a:	e119                	bnez	a0,940 <vprintf+0x26e>
 93c:	ea071be3          	bnez	a4,7f2 <vprintf+0x120>
      } else if(c0 == 'x'){
 940:	07800513          	li	a0,120
 944:	eca784e3          	beq	a5,a0,80c <vprintf+0x13a>
      } else if(c0 == 'l' && c1 == 'x'){
 948:	f8860613          	addi	a2,a2,-120
 94c:	e219                	bnez	a2,952 <vprintf+0x280>
 94e:	ec069be3          	bnez	a3,824 <vprintf+0x152>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 952:	f8858593          	addi	a1,a1,-120
 956:	e199                	bnez	a1,95c <vprintf+0x28a>
 958:	ee0713e3          	bnez	a4,83e <vprintf+0x16c>
      } else if(c0 == 'p'){
 95c:	07000713          	li	a4,112
 960:	eee78ce3          	beq	a5,a4,858 <vprintf+0x186>
      } else if(c0 == 'c'){
 964:	06300713          	li	a4,99
 968:	f2e78ce3          	beq	a5,a4,8a0 <vprintf+0x1ce>
      } else if(c0 == 's'){
 96c:	07300713          	li	a4,115
 970:	f4e782e3          	beq	a5,a4,8b4 <vprintf+0x1e2>
      } else if(c0 == '%'){
 974:	02500713          	li	a4,37
 978:	f6e787e3          	beq	a5,a4,8e6 <vprintf+0x214>
        putc(fd, '%');
 97c:	02500593          	li	a1,37
 980:	855a                	mv	a0,s6
 982:	c8fff0ef          	jal	610 <putc>
        putc(fd, c0);
 986:	85a6                	mv	a1,s1
 988:	855a                	mv	a0,s6
 98a:	c87ff0ef          	jal	610 <putc>
      state = 0;
 98e:	4981                	li	s3,0
 990:	b359                	j	716 <vprintf+0x44>

0000000000000992 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 992:	715d                	addi	sp,sp,-80
 994:	ec06                	sd	ra,24(sp)
 996:	e822                	sd	s0,16(sp)
 998:	1000                	addi	s0,sp,32
 99a:	e010                	sd	a2,0(s0)
 99c:	e414                	sd	a3,8(s0)
 99e:	e818                	sd	a4,16(s0)
 9a0:	ec1c                	sd	a5,24(s0)
 9a2:	03043023          	sd	a6,32(s0)
 9a6:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 9aa:	8622                	mv	a2,s0
 9ac:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 9b0:	d23ff0ef          	jal	6d2 <vprintf>
}
 9b4:	60e2                	ld	ra,24(sp)
 9b6:	6442                	ld	s0,16(sp)
 9b8:	6161                	addi	sp,sp,80
 9ba:	8082                	ret

00000000000009bc <printf>:

void
printf(const char *fmt, ...)
{
 9bc:	711d                	addi	sp,sp,-96
 9be:	ec06                	sd	ra,24(sp)
 9c0:	e822                	sd	s0,16(sp)
 9c2:	1000                	addi	s0,sp,32
 9c4:	e40c                	sd	a1,8(s0)
 9c6:	e810                	sd	a2,16(s0)
 9c8:	ec14                	sd	a3,24(s0)
 9ca:	f018                	sd	a4,32(s0)
 9cc:	f41c                	sd	a5,40(s0)
 9ce:	03043823          	sd	a6,48(s0)
 9d2:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 9d6:	00840613          	addi	a2,s0,8
 9da:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9de:	85aa                	mv	a1,a0
 9e0:	4505                	li	a0,1
 9e2:	cf1ff0ef          	jal	6d2 <vprintf>
}
 9e6:	60e2                	ld	ra,24(sp)
 9e8:	6442                	ld	s0,16(sp)
 9ea:	6125                	addi	sp,sp,96
 9ec:	8082                	ret

00000000000009ee <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9ee:	1141                	addi	sp,sp,-16
 9f0:	e406                	sd	ra,8(sp)
 9f2:	e022                	sd	s0,0(sp)
 9f4:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 9f6:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9fa:	00000797          	auipc	a5,0x0
 9fe:	6067b783          	ld	a5,1542(a5) # 1000 <freep>
 a02:	a039                	j	a10 <free+0x22>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a04:	6398                	ld	a4,0(a5)
 a06:	00e7e463          	bltu	a5,a4,a0e <free+0x20>
 a0a:	00e6ea63          	bltu	a3,a4,a1e <free+0x30>
{
 a0e:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a10:	fed7fae3          	bgeu	a5,a3,a04 <free+0x16>
 a14:	6398                	ld	a4,0(a5)
 a16:	00e6e463          	bltu	a3,a4,a1e <free+0x30>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a1a:	fee7eae3          	bltu	a5,a4,a0e <free+0x20>
      break;
  if(bp + bp->s.size == p->s.ptr){
 a1e:	ff852583          	lw	a1,-8(a0)
 a22:	6390                	ld	a2,0(a5)
 a24:	02059813          	slli	a6,a1,0x20
 a28:	01c85713          	srli	a4,a6,0x1c
 a2c:	9736                	add	a4,a4,a3
 a2e:	02e60563          	beq	a2,a4,a58 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 a32:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
 a36:	4790                	lw	a2,8(a5)
 a38:	02061593          	slli	a1,a2,0x20
 a3c:	01c5d713          	srli	a4,a1,0x1c
 a40:	973e                	add	a4,a4,a5
 a42:	02e68263          	beq	a3,a4,a66 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 a46:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a48:	00000717          	auipc	a4,0x0
 a4c:	5af73c23          	sd	a5,1464(a4) # 1000 <freep>
}
 a50:	60a2                	ld	ra,8(sp)
 a52:	6402                	ld	s0,0(sp)
 a54:	0141                	addi	sp,sp,16
 a56:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 a58:	4618                	lw	a4,8(a2)
 a5a:	9f2d                	addw	a4,a4,a1
 a5c:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 a60:	6398                	ld	a4,0(a5)
 a62:	6310                	ld	a2,0(a4)
 a64:	b7f9                	j	a32 <free+0x44>
    p->s.size += bp->s.size;
 a66:	ff852703          	lw	a4,-8(a0)
 a6a:	9f31                	addw	a4,a4,a2
 a6c:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 a6e:	ff053683          	ld	a3,-16(a0)
 a72:	bfd1                	j	a46 <free+0x58>

0000000000000a74 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 a74:	7139                	addi	sp,sp,-64
 a76:	fc06                	sd	ra,56(sp)
 a78:	f822                	sd	s0,48(sp)
 a7a:	f04a                	sd	s2,32(sp)
 a7c:	ec4e                	sd	s3,24(sp)
 a7e:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a80:	02051993          	slli	s3,a0,0x20
 a84:	0209d993          	srli	s3,s3,0x20
 a88:	09bd                	addi	s3,s3,15
 a8a:	0049d993          	srli	s3,s3,0x4
 a8e:	2985                	addiw	s3,s3,1
 a90:	894e                	mv	s2,s3
  if((prevp = freep) == 0){
 a92:	00000517          	auipc	a0,0x0
 a96:	56e53503          	ld	a0,1390(a0) # 1000 <freep>
 a9a:	c905                	beqz	a0,aca <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a9c:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a9e:	4798                	lw	a4,8(a5)
 aa0:	09377663          	bgeu	a4,s3,b2c <malloc+0xb8>
 aa4:	f426                	sd	s1,40(sp)
 aa6:	e852                	sd	s4,16(sp)
 aa8:	e456                	sd	s5,8(sp)
 aaa:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 aac:	8a4e                	mv	s4,s3
 aae:	6705                	lui	a4,0x1
 ab0:	00e9f363          	bgeu	s3,a4,ab6 <malloc+0x42>
 ab4:	6a05                	lui	s4,0x1
 ab6:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 aba:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 abe:	00000497          	auipc	s1,0x0
 ac2:	54248493          	addi	s1,s1,1346 # 1000 <freep>
  if(p == SBRK_ERROR)
 ac6:	5afd                	li	s5,-1
 ac8:	a83d                	j	b06 <malloc+0x92>
 aca:	f426                	sd	s1,40(sp)
 acc:	e852                	sd	s4,16(sp)
 ace:	e456                	sd	s5,8(sp)
 ad0:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 ad2:	00000797          	auipc	a5,0x0
 ad6:	53e78793          	addi	a5,a5,1342 # 1010 <base>
 ada:	00000717          	auipc	a4,0x0
 ade:	52f73323          	sd	a5,1318(a4) # 1000 <freep>
 ae2:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 ae4:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 ae8:	b7d1                	j	aac <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 aea:	6398                	ld	a4,0(a5)
 aec:	e118                	sd	a4,0(a0)
 aee:	a899                	j	b44 <malloc+0xd0>
  hp->s.size = nu;
 af0:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 af4:	0541                	addi	a0,a0,16
 af6:	ef9ff0ef          	jal	9ee <free>
  return freep;
 afa:	6088                	ld	a0,0(s1)
      if((p = morecore(nunits)) == 0)
 afc:	c125                	beqz	a0,b5c <malloc+0xe8>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 afe:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 b00:	4798                	lw	a4,8(a5)
 b02:	03277163          	bgeu	a4,s2,b24 <malloc+0xb0>
    if(p == freep)
 b06:	6098                	ld	a4,0(s1)
 b08:	853e                	mv	a0,a5
 b0a:	fef71ae3          	bne	a4,a5,afe <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 b0e:	8552                	mv	a0,s4
 b10:	a1dff0ef          	jal	52c <sbrk>
  if(p == SBRK_ERROR)
 b14:	fd551ee3          	bne	a0,s5,af0 <malloc+0x7c>
        return 0;
 b18:	4501                	li	a0,0
 b1a:	74a2                	ld	s1,40(sp)
 b1c:	6a42                	ld	s4,16(sp)
 b1e:	6aa2                	ld	s5,8(sp)
 b20:	6b02                	ld	s6,0(sp)
 b22:	a03d                	j	b50 <malloc+0xdc>
 b24:	74a2                	ld	s1,40(sp)
 b26:	6a42                	ld	s4,16(sp)
 b28:	6aa2                	ld	s5,8(sp)
 b2a:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 b2c:	fae90fe3          	beq	s2,a4,aea <malloc+0x76>
        p->s.size -= nunits;
 b30:	4137073b          	subw	a4,a4,s3
 b34:	c798                	sw	a4,8(a5)
        p += p->s.size;
 b36:	02071693          	slli	a3,a4,0x20
 b3a:	01c6d713          	srli	a4,a3,0x1c
 b3e:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 b40:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 b44:	00000717          	auipc	a4,0x0
 b48:	4aa73e23          	sd	a0,1212(a4) # 1000 <freep>
      return (void*)(p + 1);
 b4c:	01078513          	addi	a0,a5,16
  }
}
 b50:	70e2                	ld	ra,56(sp)
 b52:	7442                	ld	s0,48(sp)
 b54:	7902                	ld	s2,32(sp)
 b56:	69e2                	ld	s3,24(sp)
 b58:	6121                	addi	sp,sp,64
 b5a:	8082                	ret
 b5c:	74a2                	ld	s1,40(sp)
 b5e:	6a42                	ld	s4,16(sp)
 b60:	6aa2                	ld	s5,8(sp)
 b62:	6b02                	ld	s6,0(sp)
 b64:	b7f5                	j	b50 <malloc+0xdc>
