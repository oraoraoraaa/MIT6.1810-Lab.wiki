
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0001b117          	auipc	sp,0x1b
    80000004:	cc010113          	addi	sp,sp,-832 # 8001acc0 <stack0>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	751040ef          	jal	80004f66 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree (void *pa)
{
    8000001c:	1101                	addi	sp,sp,-32
    8000001e:	ec06                	sd	ra,24(sp)
    80000020:	e822                	sd	s0,16(sp)
    80000022:	e426                	sd	s1,8(sp)
    80000024:	e04a                	sd	s2,0(sp)
    80000026:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000028:	00023797          	auipc	a5,0x23
    8000002c:	d7078793          	addi	a5,a5,-656 # 80022d98 <end>
    80000030:	00f53733          	sltu	a4,a0,a5
    80000034:	47c5                	li	a5,17
    80000036:	07ee                	slli	a5,a5,0x1b
    80000038:	17fd                	addi	a5,a5,-1
    8000003a:	00a7b7b3          	sltu	a5,a5,a0
    8000003e:	8fd9                	or	a5,a5,a4
    80000040:	eb95                	bnez	a5,80000074 <kfree+0x58>
    80000042:	84aa                	mv	s1,a0
    80000044:	03451793          	slli	a5,a0,0x34
    80000048:	e795                	bnez	a5,80000074 <kfree+0x58>
  memset (pa, 1, PGSIZE);
#endif

  r = (struct run *)pa;

  acquire (&kmem.lock);
    8000004a:	00008917          	auipc	s2,0x8
    8000004e:	84690913          	addi	s2,s2,-1978 # 80007890 <kmem>
    80000052:	854a                	mv	a0,s2
    80000054:	195050ef          	jal	800059e8 <acquire>
  r->next = kmem.freelist;
    80000058:	01893783          	ld	a5,24(s2)
    8000005c:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    8000005e:	00993c23          	sd	s1,24(s2)
  release (&kmem.lock);
    80000062:	854a                	mv	a0,s2
    80000064:	219050ef          	jal	80005a7c <release>
}
    80000068:	60e2                	ld	ra,24(sp)
    8000006a:	6442                	ld	s0,16(sp)
    8000006c:	64a2                	ld	s1,8(sp)
    8000006e:	6902                	ld	s2,0(sp)
    80000070:	6105                	addi	sp,sp,32
    80000072:	8082                	ret
    panic ("kfree");
    80000074:	00007517          	auipc	a0,0x7
    80000078:	f8c50513          	addi	a0,a0,-116 # 80007000 <etext>
    8000007c:	6aa050ef          	jal	80005726 <panic>

0000000080000080 <freerange>:
{
    80000080:	7179                	addi	sp,sp,-48
    80000082:	f406                	sd	ra,40(sp)
    80000084:	f022                	sd	s0,32(sp)
    80000086:	ec26                	sd	s1,24(sp)
    80000088:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP ((uint64)pa_start);
    8000008a:	6785                	lui	a5,0x1
    8000008c:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000090:	00e504b3          	add	s1,a0,a4
    80000094:	777d                	lui	a4,0xfffff
    80000096:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000098:	94be                	add	s1,s1,a5
    8000009a:	0295e263          	bltu	a1,s1,800000be <freerange+0x3e>
    8000009e:	e84a                	sd	s2,16(sp)
    800000a0:	e44e                	sd	s3,8(sp)
    800000a2:	e052                	sd	s4,0(sp)
    800000a4:	892e                	mv	s2,a1
      kfree (p);
    800000a6:	8a3a                	mv	s4,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    800000a8:	89be                	mv	s3,a5
      kfree (p);
    800000aa:	01448533          	add	a0,s1,s4
    800000ae:	f6fff0ef          	jal	8000001c <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    800000b2:	94ce                	add	s1,s1,s3
    800000b4:	fe997be3          	bgeu	s2,s1,800000aa <freerange+0x2a>
    800000b8:	6942                	ld	s2,16(sp)
    800000ba:	69a2                	ld	s3,8(sp)
    800000bc:	6a02                	ld	s4,0(sp)
}
    800000be:	70a2                	ld	ra,40(sp)
    800000c0:	7402                	ld	s0,32(sp)
    800000c2:	64e2                	ld	s1,24(sp)
    800000c4:	6145                	addi	sp,sp,48
    800000c6:	8082                	ret

00000000800000c8 <kinit>:
{
    800000c8:	1141                	addi	sp,sp,-16
    800000ca:	e406                	sd	ra,8(sp)
    800000cc:	e022                	sd	s0,0(sp)
    800000ce:	0800                	addi	s0,sp,16
  initlock (&kmem.lock, "kmem");
    800000d0:	00007597          	auipc	a1,0x7
    800000d4:	f4058593          	addi	a1,a1,-192 # 80007010 <etext+0x10>
    800000d8:	00007517          	auipc	a0,0x7
    800000dc:	7b850513          	addi	a0,a0,1976 # 80007890 <kmem>
    800000e0:	07f050ef          	jal	8000595e <initlock>
  freerange (end, (void *)PHYSTOP);
    800000e4:	45c5                	li	a1,17
    800000e6:	05ee                	slli	a1,a1,0x1b
    800000e8:	00023517          	auipc	a0,0x23
    800000ec:	cb050513          	addi	a0,a0,-848 # 80022d98 <end>
    800000f0:	f91ff0ef          	jal	80000080 <freerange>
}
    800000f4:	60a2                	ld	ra,8(sp)
    800000f6:	6402                	ld	s0,0(sp)
    800000f8:	0141                	addi	sp,sp,16
    800000fa:	8082                	ret

00000000800000fc <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc (void)
{
    800000fc:	1101                	addi	sp,sp,-32
    800000fe:	ec06                	sd	ra,24(sp)
    80000100:	e822                	sd	s0,16(sp)
    80000102:	e426                	sd	s1,8(sp)
    80000104:	1000                	addi	s0,sp,32
  struct run *r;

  acquire (&kmem.lock);
    80000106:	00007517          	auipc	a0,0x7
    8000010a:	78a50513          	addi	a0,a0,1930 # 80007890 <kmem>
    8000010e:	0db050ef          	jal	800059e8 <acquire>
  r = kmem.freelist;
    80000112:	00007497          	auipc	s1,0x7
    80000116:	7964b483          	ld	s1,1942(s1) # 800078a8 <kmem+0x18>
  if (r)
    8000011a:	c491                	beqz	s1,80000126 <kalloc+0x2a>
    {
      kmem.freelist = r->next;
    8000011c:	609c                	ld	a5,0(s1)
    8000011e:	00007717          	auipc	a4,0x7
    80000122:	78f73523          	sd	a5,1930(a4) # 800078a8 <kmem+0x18>
    }
  release (&kmem.lock);
    80000126:	00007517          	auipc	a0,0x7
    8000012a:	76a50513          	addi	a0,a0,1898 # 80007890 <kmem>
    8000012e:	14f050ef          	jal	80005a7c <release>
#ifndef LAB_SYSCALL
  if (r)
    memset ((char *)r, 5, PGSIZE); // fill with junk
#endif
  return (void *)r;
}
    80000132:	8526                	mv	a0,s1
    80000134:	60e2                	ld	ra,24(sp)
    80000136:	6442                	ld	s0,16(sp)
    80000138:	64a2                	ld	s1,8(sp)
    8000013a:	6105                	addi	sp,sp,32
    8000013c:	8082                	ret

000000008000013e <freemem>:

uint64
freemem (void)
{
    8000013e:	1101                	addi	sp,sp,-32
    80000140:	ec06                	sd	ra,24(sp)
    80000142:	e822                	sd	s0,16(sp)
    80000144:	e426                	sd	s1,8(sp)
    80000146:	1000                	addi	s0,sp,32
  uint64 count = 0;
  struct run *r;
  acquire (&kmem.lock);
    80000148:	00007517          	auipc	a0,0x7
    8000014c:	74850513          	addi	a0,a0,1864 # 80007890 <kmem>
    80000150:	099050ef          	jal	800059e8 <acquire>
  r = kmem.freelist;
    80000154:	00007797          	auipc	a5,0x7
    80000158:	7547b783          	ld	a5,1876(a5) # 800078a8 <kmem+0x18>

  while (r)
    8000015c:	c395                	beqz	a5,80000180 <freemem+0x42>
  uint64 count = 0;
    8000015e:	4481                	li	s1,0
    {
      count += PGSIZE;
    80000160:	6705                	lui	a4,0x1
    80000162:	94ba                	add	s1,s1,a4
      r = r->next;
    80000164:	639c                	ld	a5,0(a5)
  while (r)
    80000166:	fff5                	bnez	a5,80000162 <freemem+0x24>
    }
  release (&kmem.lock);
    80000168:	00007517          	auipc	a0,0x7
    8000016c:	72850513          	addi	a0,a0,1832 # 80007890 <kmem>
    80000170:	10d050ef          	jal	80005a7c <release>
  return count;
}
    80000174:	8526                	mv	a0,s1
    80000176:	60e2                	ld	ra,24(sp)
    80000178:	6442                	ld	s0,16(sp)
    8000017a:	64a2                	ld	s1,8(sp)
    8000017c:	6105                	addi	sp,sp,32
    8000017e:	8082                	ret
  uint64 count = 0;
    80000180:	4481                	li	s1,0
    80000182:	b7dd                	j	80000168 <freemem+0x2a>

0000000080000184 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000184:	1141                	addi	sp,sp,-16
    80000186:	e406                	sd	ra,8(sp)
    80000188:	e022                	sd	s0,0(sp)
    8000018a:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    8000018c:	ca19                	beqz	a2,800001a2 <memset+0x1e>
    8000018e:	87aa                	mv	a5,a0
    80000190:	1602                	slli	a2,a2,0x20
    80000192:	9201                	srli	a2,a2,0x20
    80000194:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000198:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    8000019c:	0785                	addi	a5,a5,1
    8000019e:	fee79de3          	bne	a5,a4,80000198 <memset+0x14>
  }
  return dst;
}
    800001a2:	60a2                	ld	ra,8(sp)
    800001a4:	6402                	ld	s0,0(sp)
    800001a6:	0141                	addi	sp,sp,16
    800001a8:	8082                	ret

00000000800001aa <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    800001aa:	1141                	addi	sp,sp,-16
    800001ac:	e406                	sd	ra,8(sp)
    800001ae:	e022                	sd	s0,0(sp)
    800001b0:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    800001b2:	c61d                	beqz	a2,800001e0 <memcmp+0x36>
    800001b4:	1602                	slli	a2,a2,0x20
    800001b6:	9201                	srli	a2,a2,0x20
    800001b8:	00c506b3          	add	a3,a0,a2
    if(*s1 != *s2)
    800001bc:	00054783          	lbu	a5,0(a0)
    800001c0:	0005c703          	lbu	a4,0(a1)
    800001c4:	00e79863          	bne	a5,a4,800001d4 <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    800001c8:	0505                	addi	a0,a0,1
    800001ca:	0585                	addi	a1,a1,1
  while(n-- > 0){
    800001cc:	fed518e3          	bne	a0,a3,800001bc <memcmp+0x12>
  }

  return 0;
    800001d0:	4501                	li	a0,0
    800001d2:	a019                	j	800001d8 <memcmp+0x2e>
      return *s1 - *s2;
    800001d4:	40e7853b          	subw	a0,a5,a4
}
    800001d8:	60a2                	ld	ra,8(sp)
    800001da:	6402                	ld	s0,0(sp)
    800001dc:	0141                	addi	sp,sp,16
    800001de:	8082                	ret
  return 0;
    800001e0:	4501                	li	a0,0
    800001e2:	bfdd                	j	800001d8 <memcmp+0x2e>

00000000800001e4 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    800001e4:	1141                	addi	sp,sp,-16
    800001e6:	e406                	sd	ra,8(sp)
    800001e8:	e022                	sd	s0,0(sp)
    800001ea:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    800001ec:	c205                	beqz	a2,8000020c <memmove+0x28>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    800001ee:	02a5e363          	bltu	a1,a0,80000214 <memmove+0x30>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    800001f2:	1602                	slli	a2,a2,0x20
    800001f4:	9201                	srli	a2,a2,0x20
    800001f6:	00c587b3          	add	a5,a1,a2
{
    800001fa:	872a                	mv	a4,a0
      *d++ = *s++;
    800001fc:	0585                	addi	a1,a1,1
    800001fe:	0705                	addi	a4,a4,1 # 1001 <_entry-0x7fffefff>
    80000200:	fff5c683          	lbu	a3,-1(a1)
    80000204:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000208:	feb79ae3          	bne	a5,a1,800001fc <memmove+0x18>

  return dst;
}
    8000020c:	60a2                	ld	ra,8(sp)
    8000020e:	6402                	ld	s0,0(sp)
    80000210:	0141                	addi	sp,sp,16
    80000212:	8082                	ret
  if(s < d && s + n > d){
    80000214:	02061693          	slli	a3,a2,0x20
    80000218:	9281                	srli	a3,a3,0x20
    8000021a:	00d58733          	add	a4,a1,a3
    8000021e:	fce57ae3          	bgeu	a0,a4,800001f2 <memmove+0xe>
    d += n;
    80000222:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000224:	fff6079b          	addiw	a5,a2,-1
    80000228:	1782                	slli	a5,a5,0x20
    8000022a:	9381                	srli	a5,a5,0x20
    8000022c:	fff7c793          	not	a5,a5
    80000230:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000232:	177d                	addi	a4,a4,-1
    80000234:	16fd                	addi	a3,a3,-1
    80000236:	00074603          	lbu	a2,0(a4)
    8000023a:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    8000023e:	fee79ae3          	bne	a5,a4,80000232 <memmove+0x4e>
    80000242:	b7e9                	j	8000020c <memmove+0x28>

0000000080000244 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000244:	1141                	addi	sp,sp,-16
    80000246:	e406                	sd	ra,8(sp)
    80000248:	e022                	sd	s0,0(sp)
    8000024a:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    8000024c:	f99ff0ef          	jal	800001e4 <memmove>
}
    80000250:	60a2                	ld	ra,8(sp)
    80000252:	6402                	ld	s0,0(sp)
    80000254:	0141                	addi	sp,sp,16
    80000256:	8082                	ret

0000000080000258 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000258:	1141                	addi	sp,sp,-16
    8000025a:	e406                	sd	ra,8(sp)
    8000025c:	e022                	sd	s0,0(sp)
    8000025e:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000260:	ce11                	beqz	a2,8000027c <strncmp+0x24>
    80000262:	00054783          	lbu	a5,0(a0)
    80000266:	cf89                	beqz	a5,80000280 <strncmp+0x28>
    80000268:	0005c703          	lbu	a4,0(a1)
    8000026c:	00f71a63          	bne	a4,a5,80000280 <strncmp+0x28>
    n--, p++, q++;
    80000270:	367d                	addiw	a2,a2,-1
    80000272:	0505                	addi	a0,a0,1
    80000274:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000276:	f675                	bnez	a2,80000262 <strncmp+0xa>
  if(n == 0)
    return 0;
    80000278:	4501                	li	a0,0
    8000027a:	a801                	j	8000028a <strncmp+0x32>
    8000027c:	4501                	li	a0,0
    8000027e:	a031                	j	8000028a <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000280:	00054503          	lbu	a0,0(a0)
    80000284:	0005c783          	lbu	a5,0(a1)
    80000288:	9d1d                	subw	a0,a0,a5
}
    8000028a:	60a2                	ld	ra,8(sp)
    8000028c:	6402                	ld	s0,0(sp)
    8000028e:	0141                	addi	sp,sp,16
    80000290:	8082                	ret

0000000080000292 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000292:	1141                	addi	sp,sp,-16
    80000294:	e406                	sd	ra,8(sp)
    80000296:	e022                	sd	s0,0(sp)
    80000298:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    8000029a:	87aa                	mv	a5,a0
    8000029c:	a011                	j	800002a0 <strncpy+0xe>
    8000029e:	8636                	mv	a2,a3
    800002a0:	02c05863          	blez	a2,800002d0 <strncpy+0x3e>
    800002a4:	fff6069b          	addiw	a3,a2,-1
    800002a8:	8836                	mv	a6,a3
    800002aa:	0785                	addi	a5,a5,1
    800002ac:	0005c703          	lbu	a4,0(a1)
    800002b0:	fee78fa3          	sb	a4,-1(a5)
    800002b4:	0585                	addi	a1,a1,1
    800002b6:	f765                	bnez	a4,8000029e <strncpy+0xc>
    ;
  while(n-- > 0)
    800002b8:	873e                	mv	a4,a5
    800002ba:	01005b63          	blez	a6,800002d0 <strncpy+0x3e>
    800002be:	9fb1                	addw	a5,a5,a2
    800002c0:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    800002c2:	0705                	addi	a4,a4,1
    800002c4:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    800002c8:	40e786bb          	subw	a3,a5,a4
    800002cc:	fed04be3          	bgtz	a3,800002c2 <strncpy+0x30>
  return os;
}
    800002d0:	60a2                	ld	ra,8(sp)
    800002d2:	6402                	ld	s0,0(sp)
    800002d4:	0141                	addi	sp,sp,16
    800002d6:	8082                	ret

00000000800002d8 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    800002d8:	1141                	addi	sp,sp,-16
    800002da:	e406                	sd	ra,8(sp)
    800002dc:	e022                	sd	s0,0(sp)
    800002de:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    800002e0:	02c05363          	blez	a2,80000306 <safestrcpy+0x2e>
    800002e4:	fff6069b          	addiw	a3,a2,-1
    800002e8:	1682                	slli	a3,a3,0x20
    800002ea:	9281                	srli	a3,a3,0x20
    800002ec:	96ae                	add	a3,a3,a1
    800002ee:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    800002f0:	00d58963          	beq	a1,a3,80000302 <safestrcpy+0x2a>
    800002f4:	0585                	addi	a1,a1,1
    800002f6:	0785                	addi	a5,a5,1
    800002f8:	fff5c703          	lbu	a4,-1(a1)
    800002fc:	fee78fa3          	sb	a4,-1(a5)
    80000300:	fb65                	bnez	a4,800002f0 <safestrcpy+0x18>
    ;
  *s = 0;
    80000302:	00078023          	sb	zero,0(a5)
  return os;
}
    80000306:	60a2                	ld	ra,8(sp)
    80000308:	6402                	ld	s0,0(sp)
    8000030a:	0141                	addi	sp,sp,16
    8000030c:	8082                	ret

000000008000030e <strlen>:

int
strlen(const char *s)
{
    8000030e:	1141                	addi	sp,sp,-16
    80000310:	e406                	sd	ra,8(sp)
    80000312:	e022                	sd	s0,0(sp)
    80000314:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000316:	00054783          	lbu	a5,0(a0)
    8000031a:	cf91                	beqz	a5,80000336 <strlen+0x28>
    8000031c:	00150793          	addi	a5,a0,1
    80000320:	86be                	mv	a3,a5
    80000322:	0785                	addi	a5,a5,1
    80000324:	fff7c703          	lbu	a4,-1(a5)
    80000328:	ff65                	bnez	a4,80000320 <strlen+0x12>
    8000032a:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    8000032e:	60a2                	ld	ra,8(sp)
    80000330:	6402                	ld	s0,0(sp)
    80000332:	0141                	addi	sp,sp,16
    80000334:	8082                	ret
  for(n = 0; s[n]; n++)
    80000336:	4501                	li	a0,0
    80000338:	bfdd                	j	8000032e <strlen+0x20>

000000008000033a <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    8000033a:	1141                	addi	sp,sp,-16
    8000033c:	e406                	sd	ra,8(sp)
    8000033e:	e022                	sd	s0,0(sp)
    80000340:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000342:	24f000ef          	jal	80000d90 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000346:	00007717          	auipc	a4,0x7
    8000034a:	51a70713          	addi	a4,a4,1306 # 80007860 <started>
  if(cpuid() == 0){
    8000034e:	c51d                	beqz	a0,8000037c <main+0x42>
    while(started == 0)
    80000350:	431c                	lw	a5,0(a4)
    80000352:	2781                	sext.w	a5,a5
    80000354:	dff5                	beqz	a5,80000350 <main+0x16>
      ;
    __sync_synchronize();
    80000356:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    8000035a:	237000ef          	jal	80000d90 <cpuid>
    8000035e:	85aa                	mv	a1,a0
    80000360:	00007517          	auipc	a0,0x7
    80000364:	cd850513          	addi	a0,a0,-808 # 80007038 <etext+0x38>
    80000368:	094050ef          	jal	800053fc <printf>
    kvminithart();    // turn on paging
    8000036c:	080000ef          	jal	800003ec <kvminithart>
    trapinithart();   // install kernel trap vector
    80000370:	58a010ef          	jal	800018fa <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000374:	634040ef          	jal	800049a8 <plicinithart>
  }

  scheduler();        
    80000378:	6c9000ef          	jal	80001240 <scheduler>
    consoleinit();
    8000037c:	7a7040ef          	jal	80005322 <consoleinit>
    printfinit();
    80000380:	3e2050ef          	jal	80005762 <printfinit>
    printf("\n");
    80000384:	00007517          	auipc	a0,0x7
    80000388:	c9450513          	addi	a0,a0,-876 # 80007018 <etext+0x18>
    8000038c:	070050ef          	jal	800053fc <printf>
    printf("xv6 kernel is booting\n");
    80000390:	00007517          	auipc	a0,0x7
    80000394:	c9050513          	addi	a0,a0,-880 # 80007020 <etext+0x20>
    80000398:	064050ef          	jal	800053fc <printf>
    printf("\n");
    8000039c:	00007517          	auipc	a0,0x7
    800003a0:	c7c50513          	addi	a0,a0,-900 # 80007018 <etext+0x18>
    800003a4:	058050ef          	jal	800053fc <printf>
    kinit();         // physical page allocator
    800003a8:	d21ff0ef          	jal	800000c8 <kinit>
    kvminit();       // create kernel page table
    800003ac:	2cc000ef          	jal	80000678 <kvminit>
    kvminithart();   // turn on paging
    800003b0:	03c000ef          	jal	800003ec <kvminithart>
    procinit();      // process table
    800003b4:	12f000ef          	jal	80000ce2 <procinit>
    trapinit();      // trap vectors
    800003b8:	51e010ef          	jal	800018d6 <trapinit>
    trapinithart();  // install kernel trap vector
    800003bc:	53e010ef          	jal	800018fa <trapinithart>
    plicinit();      // set up interrupt controller
    800003c0:	5ce040ef          	jal	8000498e <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    800003c4:	5e4040ef          	jal	800049a8 <plicinithart>
    binit();         // buffer cache
    800003c8:	463010ef          	jal	8000202a <binit>
    iinit();         // inode table
    800003cc:	1b4020ef          	jal	80002580 <iinit>
    fileinit();      // file table
    800003d0:	0e0030ef          	jal	800034b0 <fileinit>
    virtio_disk_init(); // emulated hard disk
    800003d4:	6c4040ef          	jal	80004a98 <virtio_disk_init>
    userinit();      // first user process
    800003d8:	4b7000ef          	jal	8000108e <userinit>
    __sync_synchronize();
    800003dc:	0330000f          	fence	rw,rw
    started = 1;
    800003e0:	4785                	li	a5,1
    800003e2:	00007717          	auipc	a4,0x7
    800003e6:	46f72f23          	sw	a5,1150(a4) # 80007860 <started>
    800003ea:	b779                	j	80000378 <main+0x3e>

00000000800003ec <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart ()
{
    800003ec:	1141                	addi	sp,sp,-16
    800003ee:	e406                	sd	ra,8(sp)
    800003f0:	e022                	sd	s0,0(sp)
    800003f2:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    800003f4:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma ();

  w_satp (MAKE_SATP (kernel_pagetable));
    800003f8:	00007797          	auipc	a5,0x7
    800003fc:	4707b783          	ld	a5,1136(a5) # 80007868 <kernel_pagetable>
    80000400:	83b1                	srli	a5,a5,0xc
    80000402:	577d                	li	a4,-1
    80000404:	177e                	slli	a4,a4,0x3f
    80000406:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000408:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    8000040c:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma ();
}
    80000410:	60a2                	ld	ra,8(sp)
    80000412:	6402                	ld	s0,0(sp)
    80000414:	0141                	addi	sp,sp,16
    80000416:	8082                	ret

0000000080000418 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk (pagetable_t pagetable, uint64 va, int alloc)
{
    80000418:	7139                	addi	sp,sp,-64
    8000041a:	fc06                	sd	ra,56(sp)
    8000041c:	f822                	sd	s0,48(sp)
    8000041e:	f426                	sd	s1,40(sp)
    80000420:	f04a                	sd	s2,32(sp)
    80000422:	ec4e                	sd	s3,24(sp)
    80000424:	e852                	sd	s4,16(sp)
    80000426:	e456                	sd	s5,8(sp)
    80000428:	e05a                	sd	s6,0(sp)
    8000042a:	0080                	addi	s0,sp,64
    8000042c:	84aa                	mv	s1,a0
    8000042e:	89ae                	mv	s3,a1
    80000430:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    80000432:	57fd                	li	a5,-1
    80000434:	83e9                	srli	a5,a5,0x1a
    80000436:	4a79                	li	s4,30
    panic ("walk");

  for (int level = 2; level > 0; level--)
    80000438:	4ab1                	li	s5,12
  if (va >= MAXVA)
    8000043a:	04b7e263          	bltu	a5,a1,8000047e <walk+0x66>
    {
      pte_t *pte = &pagetable[PX (level, va)];
    8000043e:	0149d933          	srl	s2,s3,s4
    80000442:	1ff97913          	andi	s2,s2,511
    80000446:	090e                	slli	s2,s2,0x3
    80000448:	9926                	add	s2,s2,s1
      if (*pte & PTE_V)
    8000044a:	00093483          	ld	s1,0(s2)
    8000044e:	0014f793          	andi	a5,s1,1
    80000452:	cf85                	beqz	a5,8000048a <walk+0x72>
        {
          pagetable = (pagetable_t)PTE2PA (*pte);
    80000454:	80a9                	srli	s1,s1,0xa
    80000456:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--)
    80000458:	3a5d                	addiw	s4,s4,-9
    8000045a:	ff5a12e3          	bne	s4,s5,8000043e <walk+0x26>
            return 0;
          memset (pagetable, 0, PGSIZE);
          *pte = PA2PTE (pagetable) | PTE_V;
        }
    }
  return &pagetable[PX (0, va)];
    8000045e:	00c9d513          	srli	a0,s3,0xc
    80000462:	1ff57513          	andi	a0,a0,511
    80000466:	050e                	slli	a0,a0,0x3
    80000468:	9526                	add	a0,a0,s1
}
    8000046a:	70e2                	ld	ra,56(sp)
    8000046c:	7442                	ld	s0,48(sp)
    8000046e:	74a2                	ld	s1,40(sp)
    80000470:	7902                	ld	s2,32(sp)
    80000472:	69e2                	ld	s3,24(sp)
    80000474:	6a42                	ld	s4,16(sp)
    80000476:	6aa2                	ld	s5,8(sp)
    80000478:	6b02                	ld	s6,0(sp)
    8000047a:	6121                	addi	sp,sp,64
    8000047c:	8082                	ret
    panic ("walk");
    8000047e:	00007517          	auipc	a0,0x7
    80000482:	bd250513          	addi	a0,a0,-1070 # 80007050 <etext+0x50>
    80000486:	2a0050ef          	jal	80005726 <panic>
          if (!alloc || (pagetable = (pde_t *)kalloc ()) == 0)
    8000048a:	020b0263          	beqz	s6,800004ae <walk+0x96>
    8000048e:	c6fff0ef          	jal	800000fc <kalloc>
    80000492:	84aa                	mv	s1,a0
    80000494:	d979                	beqz	a0,8000046a <walk+0x52>
          memset (pagetable, 0, PGSIZE);
    80000496:	6605                	lui	a2,0x1
    80000498:	4581                	li	a1,0
    8000049a:	cebff0ef          	jal	80000184 <memset>
          *pte = PA2PTE (pagetable) | PTE_V;
    8000049e:	00c4d793          	srli	a5,s1,0xc
    800004a2:	07aa                	slli	a5,a5,0xa
    800004a4:	0017e793          	ori	a5,a5,1
    800004a8:	00f93023          	sd	a5,0(s2)
    800004ac:	b775                	j	80000458 <walk+0x40>
            return 0;
    800004ae:	4501                	li	a0,0
    800004b0:	bf6d                	j	8000046a <walk+0x52>

00000000800004b2 <walkaddr>:
walkaddr (pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    800004b2:	57fd                	li	a5,-1
    800004b4:	83e9                	srli	a5,a5,0x1a
    800004b6:	00b7f463          	bgeu	a5,a1,800004be <walkaddr+0xc>
    return 0;
    800004ba:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA (*pte);
  return pa;
}
    800004bc:	8082                	ret
{
    800004be:	1141                	addi	sp,sp,-16
    800004c0:	e406                	sd	ra,8(sp)
    800004c2:	e022                	sd	s0,0(sp)
    800004c4:	0800                	addi	s0,sp,16
  pte = walk (pagetable, va, 0);
    800004c6:	4601                	li	a2,0
    800004c8:	f51ff0ef          	jal	80000418 <walk>
  if (pte == 0)
    800004cc:	c901                	beqz	a0,800004dc <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    800004ce:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    800004d0:	0117f693          	andi	a3,a5,17
    800004d4:	4745                	li	a4,17
    return 0;
    800004d6:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    800004d8:	00e68663          	beq	a3,a4,800004e4 <walkaddr+0x32>
}
    800004dc:	60a2                	ld	ra,8(sp)
    800004de:	6402                	ld	s0,0(sp)
    800004e0:	0141                	addi	sp,sp,16
    800004e2:	8082                	ret
  pa = PTE2PA (*pte);
    800004e4:	83a9                	srli	a5,a5,0xa
    800004e6:	00c79513          	slli	a0,a5,0xc
  return pa;
    800004ea:	bfcd                	j	800004dc <walkaddr+0x2a>

00000000800004ec <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages (pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800004ec:	715d                	addi	sp,sp,-80
    800004ee:	e486                	sd	ra,72(sp)
    800004f0:	e0a2                	sd	s0,64(sp)
    800004f2:	fc26                	sd	s1,56(sp)
    800004f4:	f84a                	sd	s2,48(sp)
    800004f6:	f44e                	sd	s3,40(sp)
    800004f8:	f052                	sd	s4,32(sp)
    800004fa:	ec56                	sd	s5,24(sp)
    800004fc:	e85a                	sd	s6,16(sp)
    800004fe:	e45e                	sd	s7,8(sp)
    80000500:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80000502:	03459793          	slli	a5,a1,0x34
    80000506:	eba1                	bnez	a5,80000556 <mappages+0x6a>
    80000508:	8a2a                	mv	s4,a0
    8000050a:	8aba                	mv	s5,a4
    panic ("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    8000050c:	03461793          	slli	a5,a2,0x34
    80000510:	eba9                	bnez	a5,80000562 <mappages+0x76>
    panic ("mappages: size not aligned");

  if (size == 0)
    80000512:	ce31                	beqz	a2,8000056e <mappages+0x82>
    panic ("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    80000514:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    80000518:	80060613          	addi	a2,a2,-2048
    8000051c:	00b60933          	add	s2,a2,a1
  a = va;
    80000520:	84ae                	mv	s1,a1
  for (;;)
    {
      if ((pte = walk (pagetable, a, 1)) == 0)
    80000522:	4b05                	li	s6,1
    80000524:	40b689b3          	sub	s3,a3,a1
      if (*pte & PTE_V)
        panic ("mappages: remap");
      *pte = PA2PTE (pa) | perm | PTE_V;
      if (a == last)
        break;
      a += PGSIZE;
    80000528:	6b85                	lui	s7,0x1
      if ((pte = walk (pagetable, a, 1)) == 0)
    8000052a:	865a                	mv	a2,s6
    8000052c:	85a6                	mv	a1,s1
    8000052e:	8552                	mv	a0,s4
    80000530:	ee9ff0ef          	jal	80000418 <walk>
    80000534:	c929                	beqz	a0,80000586 <mappages+0x9a>
      if (*pte & PTE_V)
    80000536:	611c                	ld	a5,0(a0)
    80000538:	8b85                	andi	a5,a5,1
    8000053a:	e3a1                	bnez	a5,8000057a <mappages+0x8e>
      *pte = PA2PTE (pa) | perm | PTE_V;
    8000053c:	013487b3          	add	a5,s1,s3
    80000540:	83b1                	srli	a5,a5,0xc
    80000542:	07aa                	slli	a5,a5,0xa
    80000544:	0157e7b3          	or	a5,a5,s5
    80000548:	0017e793          	ori	a5,a5,1
    8000054c:	e11c                	sd	a5,0(a0)
      if (a == last)
    8000054e:	05248863          	beq	s1,s2,8000059e <mappages+0xb2>
      a += PGSIZE;
    80000552:	94de                	add	s1,s1,s7
      if ((pte = walk (pagetable, a, 1)) == 0)
    80000554:	bfd9                	j	8000052a <mappages+0x3e>
    panic ("mappages: va not aligned");
    80000556:	00007517          	auipc	a0,0x7
    8000055a:	b0250513          	addi	a0,a0,-1278 # 80007058 <etext+0x58>
    8000055e:	1c8050ef          	jal	80005726 <panic>
    panic ("mappages: size not aligned");
    80000562:	00007517          	auipc	a0,0x7
    80000566:	b1650513          	addi	a0,a0,-1258 # 80007078 <etext+0x78>
    8000056a:	1bc050ef          	jal	80005726 <panic>
    panic ("mappages: size");
    8000056e:	00007517          	auipc	a0,0x7
    80000572:	b2a50513          	addi	a0,a0,-1238 # 80007098 <etext+0x98>
    80000576:	1b0050ef          	jal	80005726 <panic>
        panic ("mappages: remap");
    8000057a:	00007517          	auipc	a0,0x7
    8000057e:	b2e50513          	addi	a0,a0,-1234 # 800070a8 <etext+0xa8>
    80000582:	1a4050ef          	jal	80005726 <panic>
        return -1;
    80000586:	557d                	li	a0,-1
      pa += PGSIZE;
    }
  return 0;
}
    80000588:	60a6                	ld	ra,72(sp)
    8000058a:	6406                	ld	s0,64(sp)
    8000058c:	74e2                	ld	s1,56(sp)
    8000058e:	7942                	ld	s2,48(sp)
    80000590:	79a2                	ld	s3,40(sp)
    80000592:	7a02                	ld	s4,32(sp)
    80000594:	6ae2                	ld	s5,24(sp)
    80000596:	6b42                	ld	s6,16(sp)
    80000598:	6ba2                	ld	s7,8(sp)
    8000059a:	6161                	addi	sp,sp,80
    8000059c:	8082                	ret
  return 0;
    8000059e:	4501                	li	a0,0
    800005a0:	b7e5                	j	80000588 <mappages+0x9c>

00000000800005a2 <kvmmap>:
{
    800005a2:	1141                	addi	sp,sp,-16
    800005a4:	e406                	sd	ra,8(sp)
    800005a6:	e022                	sd	s0,0(sp)
    800005a8:	0800                	addi	s0,sp,16
    800005aa:	87b6                	mv	a5,a3
  if (mappages (kpgtbl, va, sz, pa, perm) != 0)
    800005ac:	86b2                	mv	a3,a2
    800005ae:	863e                	mv	a2,a5
    800005b0:	f3dff0ef          	jal	800004ec <mappages>
    800005b4:	e509                	bnez	a0,800005be <kvmmap+0x1c>
}
    800005b6:	60a2                	ld	ra,8(sp)
    800005b8:	6402                	ld	s0,0(sp)
    800005ba:	0141                	addi	sp,sp,16
    800005bc:	8082                	ret
    panic ("kvmmap");
    800005be:	00007517          	auipc	a0,0x7
    800005c2:	afa50513          	addi	a0,a0,-1286 # 800070b8 <etext+0xb8>
    800005c6:	160050ef          	jal	80005726 <panic>

00000000800005ca <kvmmake>:
{
    800005ca:	1101                	addi	sp,sp,-32
    800005cc:	ec06                	sd	ra,24(sp)
    800005ce:	e822                	sd	s0,16(sp)
    800005d0:	e426                	sd	s1,8(sp)
    800005d2:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc ();
    800005d4:	b29ff0ef          	jal	800000fc <kalloc>
    800005d8:	84aa                	mv	s1,a0
  memset (kpgtbl, 0, PGSIZE);
    800005da:	6605                	lui	a2,0x1
    800005dc:	4581                	li	a1,0
    800005de:	ba7ff0ef          	jal	80000184 <memset>
  kvmmap (kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800005e2:	4719                	li	a4,6
    800005e4:	6685                	lui	a3,0x1
    800005e6:	10000637          	lui	a2,0x10000
    800005ea:	85b2                	mv	a1,a2
    800005ec:	8526                	mv	a0,s1
    800005ee:	fb5ff0ef          	jal	800005a2 <kvmmap>
  kvmmap (kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800005f2:	4719                	li	a4,6
    800005f4:	6685                	lui	a3,0x1
    800005f6:	10001637          	lui	a2,0x10001
    800005fa:	85b2                	mv	a1,a2
    800005fc:	8526                	mv	a0,s1
    800005fe:	fa5ff0ef          	jal	800005a2 <kvmmap>
  kvmmap (kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80000602:	4719                	li	a4,6
    80000604:	040006b7          	lui	a3,0x4000
    80000608:	0c000637          	lui	a2,0xc000
    8000060c:	85b2                	mv	a1,a2
    8000060e:	8526                	mv	a0,s1
    80000610:	f93ff0ef          	jal	800005a2 <kvmmap>
  kvmmap (kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    80000614:	4729                	li	a4,10
    80000616:	80007697          	auipc	a3,0x80007
    8000061a:	9ea68693          	addi	a3,a3,-1558 # 7000 <_entry-0x7fff9000>
    8000061e:	4605                	li	a2,1
    80000620:	067e                	slli	a2,a2,0x1f
    80000622:	85b2                	mv	a1,a2
    80000624:	8526                	mv	a0,s1
    80000626:	f7dff0ef          	jal	800005a2 <kvmmap>
  kvmmap (kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    8000062a:	4719                	li	a4,6
    8000062c:	00007697          	auipc	a3,0x7
    80000630:	9d468693          	addi	a3,a3,-1580 # 80007000 <etext>
    80000634:	47c5                	li	a5,17
    80000636:	07ee                	slli	a5,a5,0x1b
    80000638:	40d786b3          	sub	a3,a5,a3
    8000063c:	00007617          	auipc	a2,0x7
    80000640:	9c460613          	addi	a2,a2,-1596 # 80007000 <etext>
    80000644:	85b2                	mv	a1,a2
    80000646:	8526                	mv	a0,s1
    80000648:	f5bff0ef          	jal	800005a2 <kvmmap>
  kvmmap (kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000064c:	4729                	li	a4,10
    8000064e:	6685                	lui	a3,0x1
    80000650:	00006617          	auipc	a2,0x6
    80000654:	9b060613          	addi	a2,a2,-1616 # 80006000 <_trampoline>
    80000658:	040005b7          	lui	a1,0x4000
    8000065c:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000065e:	05b2                	slli	a1,a1,0xc
    80000660:	8526                	mv	a0,s1
    80000662:	f41ff0ef          	jal	800005a2 <kvmmap>
  proc_mapstacks (kpgtbl);
    80000666:	8526                	mv	a0,s1
    80000668:	5de000ef          	jal	80000c46 <proc_mapstacks>
}
    8000066c:	8526                	mv	a0,s1
    8000066e:	60e2                	ld	ra,24(sp)
    80000670:	6442                	ld	s0,16(sp)
    80000672:	64a2                	ld	s1,8(sp)
    80000674:	6105                	addi	sp,sp,32
    80000676:	8082                	ret

0000000080000678 <kvminit>:
{
    80000678:	1141                	addi	sp,sp,-16
    8000067a:	e406                	sd	ra,8(sp)
    8000067c:	e022                	sd	s0,0(sp)
    8000067e:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake ();
    80000680:	f4bff0ef          	jal	800005ca <kvmmake>
    80000684:	00007797          	auipc	a5,0x7
    80000688:	1ea7b223          	sd	a0,484(a5) # 80007868 <kernel_pagetable>
}
    8000068c:	60a2                	ld	ra,8(sp)
    8000068e:	6402                	ld	s0,0(sp)
    80000690:	0141                	addi	sp,sp,16
    80000692:	8082                	ret

0000000080000694 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate ()
{
    80000694:	1101                	addi	sp,sp,-32
    80000696:	ec06                	sd	ra,24(sp)
    80000698:	e822                	sd	s0,16(sp)
    8000069a:	e426                	sd	s1,8(sp)
    8000069c:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc ();
    8000069e:	a5fff0ef          	jal	800000fc <kalloc>
    800006a2:	84aa                	mv	s1,a0
  if (pagetable == 0)
    800006a4:	c509                	beqz	a0,800006ae <uvmcreate+0x1a>
    return 0;
  memset (pagetable, 0, PGSIZE);
    800006a6:	6605                	lui	a2,0x1
    800006a8:	4581                	li	a1,0
    800006aa:	adbff0ef          	jal	80000184 <memset>
  return pagetable;
}
    800006ae:	8526                	mv	a0,s1
    800006b0:	60e2                	ld	ra,24(sp)
    800006b2:	6442                	ld	s0,16(sp)
    800006b4:	64a2                	ld	s1,8(sp)
    800006b6:	6105                	addi	sp,sp,32
    800006b8:	8082                	ret

00000000800006ba <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap (pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800006ba:	715d                	addi	sp,sp,-80
    800006bc:	e486                	sd	ra,72(sp)
    800006be:	e0a2                	sd	s0,64(sp)
    800006c0:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;
  int sz = PGSIZE;

  if ((va % PGSIZE) != 0)
    800006c2:	03459793          	slli	a5,a1,0x34
    800006c6:	e39d                	bnez	a5,800006ec <uvmunmap+0x32>
    800006c8:	f84a                	sd	s2,48(sp)
    800006ca:	f44e                	sd	s3,40(sp)
    800006cc:	f052                	sd	s4,32(sp)
    800006ce:	ec56                	sd	s5,24(sp)
    800006d0:	e85a                	sd	s6,16(sp)
    800006d2:	e45e                	sd	s7,8(sp)
    800006d4:	8a2a                	mv	s4,a0
    800006d6:	892e                	mv	s2,a1
    800006d8:	8b36                	mv	s6,a3
    panic ("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += sz)
    800006da:	0632                	slli	a2,a2,0xc
    800006dc:	00b609b3          	add	s3,a2,a1
          == 0) // leaf page table entry allocated?
        continue;
      if ((*pte & PTE_V) == 0) // has physical page been allocated?
        continue;
      sz = PGSIZE;
      if (PTE_FLAGS (*pte) == PTE_V)
    800006e0:	4b85                	li	s7,1
  for (a = va; a < va + npages * PGSIZE; a += sz)
    800006e2:	6a85                	lui	s5,0x1
    800006e4:	0735f463          	bgeu	a1,s3,8000074c <uvmunmap+0x92>
    800006e8:	fc26                	sd	s1,56(sp)
    800006ea:	a80d                	j	8000071c <uvmunmap+0x62>
    800006ec:	fc26                	sd	s1,56(sp)
    800006ee:	f84a                	sd	s2,48(sp)
    800006f0:	f44e                	sd	s3,40(sp)
    800006f2:	f052                	sd	s4,32(sp)
    800006f4:	ec56                	sd	s5,24(sp)
    800006f6:	e85a                	sd	s6,16(sp)
    800006f8:	e45e                	sd	s7,8(sp)
    panic ("uvmunmap: not aligned");
    800006fa:	00007517          	auipc	a0,0x7
    800006fe:	9c650513          	addi	a0,a0,-1594 # 800070c0 <etext+0xc0>
    80000702:	024050ef          	jal	80005726 <panic>
        panic ("uvmunmap: not a leaf");
    80000706:	00007517          	auipc	a0,0x7
    8000070a:	9d250513          	addi	a0,a0,-1582 # 800070d8 <etext+0xd8>
    8000070e:	018050ef          	jal	80005726 <panic>
      if (do_free)
        {
          uint64 pa = PTE2PA (*pte);
          kfree ((void *)pa);
        }
      *pte = 0;
    80000712:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += sz)
    80000716:	9956                	add	s2,s2,s5
    80000718:	03397963          	bgeu	s2,s3,8000074a <uvmunmap+0x90>
      if ((pte = walk (pagetable, a, 0))
    8000071c:	4601                	li	a2,0
    8000071e:	85ca                	mv	a1,s2
    80000720:	8552                	mv	a0,s4
    80000722:	cf7ff0ef          	jal	80000418 <walk>
    80000726:	84aa                	mv	s1,a0
    80000728:	d57d                	beqz	a0,80000716 <uvmunmap+0x5c>
      if ((*pte & PTE_V) == 0) // has physical page been allocated?
    8000072a:	611c                	ld	a5,0(a0)
    8000072c:	0017f713          	andi	a4,a5,1
    80000730:	d37d                	beqz	a4,80000716 <uvmunmap+0x5c>
      if (PTE_FLAGS (*pte) == PTE_V)
    80000732:	3ff7f713          	andi	a4,a5,1023
    80000736:	fd7708e3          	beq	a4,s7,80000706 <uvmunmap+0x4c>
      if (do_free)
    8000073a:	fc0b0ce3          	beqz	s6,80000712 <uvmunmap+0x58>
          uint64 pa = PTE2PA (*pte);
    8000073e:	83a9                	srli	a5,a5,0xa
          kfree ((void *)pa);
    80000740:	00c79513          	slli	a0,a5,0xc
    80000744:	8d9ff0ef          	jal	8000001c <kfree>
    80000748:	b7e9                	j	80000712 <uvmunmap+0x58>
    8000074a:	74e2                	ld	s1,56(sp)
    8000074c:	7942                	ld	s2,48(sp)
    8000074e:	79a2                	ld	s3,40(sp)
    80000750:	7a02                	ld	s4,32(sp)
    80000752:	6ae2                	ld	s5,24(sp)
    80000754:	6b42                	ld	s6,16(sp)
    80000756:	6ba2                	ld	s7,8(sp)
    }
}
    80000758:	60a6                	ld	ra,72(sp)
    8000075a:	6406                	ld	s0,64(sp)
    8000075c:	6161                	addi	sp,sp,80
    8000075e:	8082                	ret

0000000080000760 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc (pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80000760:	1101                	addi	sp,sp,-32
    80000762:	ec06                	sd	ra,24(sp)
    80000764:	e822                	sd	s0,16(sp)
    80000766:	e426                	sd	s1,8(sp)
    80000768:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    8000076a:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    8000076c:	00b67d63          	bgeu	a2,a1,80000786 <uvmdealloc+0x26>
    80000770:	84b2                	mv	s1,a2

  if (PGROUNDUP (newsz) < PGROUNDUP (oldsz))
    80000772:	6785                	lui	a5,0x1
    80000774:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80000776:	00f60733          	add	a4,a2,a5
    8000077a:	76fd                	lui	a3,0xfffff
    8000077c:	8f75                	and	a4,a4,a3
    8000077e:	97ae                	add	a5,a5,a1
    80000780:	8ff5                	and	a5,a5,a3
    80000782:	00f76863          	bltu	a4,a5,80000792 <uvmdealloc+0x32>
      int npages = (PGROUNDUP (oldsz) - PGROUNDUP (newsz)) / PGSIZE;
      uvmunmap (pagetable, PGROUNDUP (newsz), npages, 1);
    }

  return newsz;
}
    80000786:	8526                	mv	a0,s1
    80000788:	60e2                	ld	ra,24(sp)
    8000078a:	6442                	ld	s0,16(sp)
    8000078c:	64a2                	ld	s1,8(sp)
    8000078e:	6105                	addi	sp,sp,32
    80000790:	8082                	ret
      int npages = (PGROUNDUP (oldsz) - PGROUNDUP (newsz)) / PGSIZE;
    80000792:	8f99                	sub	a5,a5,a4
    80000794:	83b1                	srli	a5,a5,0xc
      uvmunmap (pagetable, PGROUNDUP (newsz), npages, 1);
    80000796:	4685                	li	a3,1
    80000798:	0007861b          	sext.w	a2,a5
    8000079c:	85ba                	mv	a1,a4
    8000079e:	f1dff0ef          	jal	800006ba <uvmunmap>
    800007a2:	b7d5                	j	80000786 <uvmdealloc+0x26>

00000000800007a4 <uvmalloc>:
  if (newsz < oldsz)
    800007a4:	08b66d63          	bltu	a2,a1,8000083e <uvmalloc+0x9a>
{
    800007a8:	715d                	addi	sp,sp,-80
    800007aa:	e486                	sd	ra,72(sp)
    800007ac:	e0a2                	sd	s0,64(sp)
    800007ae:	f84a                	sd	s2,48(sp)
    800007b0:	f052                	sd	s4,32(sp)
    800007b2:	ec56                	sd	s5,24(sp)
    800007b4:	e45e                	sd	s7,8(sp)
    800007b6:	0880                	addi	s0,sp,80
    800007b8:	8aaa                	mv	s5,a0
    800007ba:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP (oldsz);
    800007bc:	6785                	lui	a5,0x1
    800007be:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800007c0:	95be                	add	a1,a1,a5
    800007c2:	77fd                	lui	a5,0xfffff
    800007c4:	00f5f933          	and	s2,a1,a5
    800007c8:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += sz)
    800007ca:	06c97c63          	bgeu	s2,a2,80000842 <uvmalloc+0x9e>
    800007ce:	fc26                	sd	s1,56(sp)
    800007d0:	f44e                	sd	s3,40(sp)
    800007d2:	e85a                	sd	s6,16(sp)
      if (mappages (pagetable, a, sz, (uint64)mem, PTE_R | PTE_U | xperm) != 0)
    800007d4:	0126eb13          	ori	s6,a3,18
    800007d8:	6985                	lui	s3,0x1
      mem = kalloc ();
    800007da:	923ff0ef          	jal	800000fc <kalloc>
    800007de:	84aa                	mv	s1,a0
      if (mem == 0)
    800007e0:	c10d                	beqz	a0,80000802 <uvmalloc+0x5e>
      if (mappages (pagetable, a, sz, (uint64)mem, PTE_R | PTE_U | xperm) != 0)
    800007e2:	875a                	mv	a4,s6
    800007e4:	86aa                	mv	a3,a0
    800007e6:	864e                	mv	a2,s3
    800007e8:	85ca                	mv	a1,s2
    800007ea:	8556                	mv	a0,s5
    800007ec:	d01ff0ef          	jal	800004ec <mappages>
    800007f0:	e915                	bnez	a0,80000824 <uvmalloc+0x80>
  for (a = oldsz; a < newsz; a += sz)
    800007f2:	994e                	add	s2,s2,s3
    800007f4:	ff4963e3          	bltu	s2,s4,800007da <uvmalloc+0x36>
  return newsz;
    800007f8:	8552                	mv	a0,s4
    800007fa:	74e2                	ld	s1,56(sp)
    800007fc:	79a2                	ld	s3,40(sp)
    800007fe:	6b42                	ld	s6,16(sp)
    80000800:	a811                	j	80000814 <uvmalloc+0x70>
          uvmdealloc (pagetable, a, oldsz);
    80000802:	865e                	mv	a2,s7
    80000804:	85ca                	mv	a1,s2
    80000806:	8556                	mv	a0,s5
    80000808:	f59ff0ef          	jal	80000760 <uvmdealloc>
          return 0;
    8000080c:	4501                	li	a0,0
    8000080e:	74e2                	ld	s1,56(sp)
    80000810:	79a2                	ld	s3,40(sp)
    80000812:	6b42                	ld	s6,16(sp)
}
    80000814:	60a6                	ld	ra,72(sp)
    80000816:	6406                	ld	s0,64(sp)
    80000818:	7942                	ld	s2,48(sp)
    8000081a:	7a02                	ld	s4,32(sp)
    8000081c:	6ae2                	ld	s5,24(sp)
    8000081e:	6ba2                	ld	s7,8(sp)
    80000820:	6161                	addi	sp,sp,80
    80000822:	8082                	ret
          kfree (mem);
    80000824:	8526                	mv	a0,s1
    80000826:	ff6ff0ef          	jal	8000001c <kfree>
          uvmdealloc (pagetable, a, oldsz);
    8000082a:	865e                	mv	a2,s7
    8000082c:	85ca                	mv	a1,s2
    8000082e:	8556                	mv	a0,s5
    80000830:	f31ff0ef          	jal	80000760 <uvmdealloc>
          return 0;
    80000834:	4501                	li	a0,0
    80000836:	74e2                	ld	s1,56(sp)
    80000838:	79a2                	ld	s3,40(sp)
    8000083a:	6b42                	ld	s6,16(sp)
    8000083c:	bfe1                	j	80000814 <uvmalloc+0x70>
    return oldsz;
    8000083e:	852e                	mv	a0,a1
}
    80000840:	8082                	ret
  return newsz;
    80000842:	8532                	mv	a0,a2
    80000844:	bfc1                	j	80000814 <uvmalloc+0x70>

0000000080000846 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk (pagetable_t pagetable)
{
    80000846:	7179                	addi	sp,sp,-48
    80000848:	f406                	sd	ra,40(sp)
    8000084a:	f022                	sd	s0,32(sp)
    8000084c:	ec26                	sd	s1,24(sp)
    8000084e:	e84a                	sd	s2,16(sp)
    80000850:	e44e                	sd	s3,8(sp)
    80000852:	1800                	addi	s0,sp,48
    80000854:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++)
    80000856:	84aa                	mv	s1,a0
    80000858:	6905                	lui	s2,0x1
    8000085a:	992a                	add	s2,s2,a0
    8000085c:	a811                	j	80000870 <freewalk+0x2a>
          pagetable[i] = 0;
        }
      else if (pte & PTE_V)
        {
          // backtrace();
          panic ("freewalk: leaf");
    8000085e:	00007517          	auipc	a0,0x7
    80000862:	89250513          	addi	a0,a0,-1902 # 800070f0 <etext+0xf0>
    80000866:	6c1040ef          	jal	80005726 <panic>
  for (int i = 0; i < 512; i++)
    8000086a:	04a1                	addi	s1,s1,8
    8000086c:	03248163          	beq	s1,s2,8000088e <freewalk+0x48>
      pte_t pte = pagetable[i];
    80000870:	609c                	ld	a5,0(s1)
      if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0)
    80000872:	0017f713          	andi	a4,a5,1
    80000876:	db75                	beqz	a4,8000086a <freewalk+0x24>
    80000878:	00e7f713          	andi	a4,a5,14
    8000087c:	f36d                	bnez	a4,8000085e <freewalk+0x18>
          uint64 child = PTE2PA (pte);
    8000087e:	83a9                	srli	a5,a5,0xa
          freewalk ((pagetable_t)child);
    80000880:	00c79513          	slli	a0,a5,0xc
    80000884:	fc3ff0ef          	jal	80000846 <freewalk>
          pagetable[i] = 0;
    80000888:	0004b023          	sd	zero,0(s1)
        {
    8000088c:	bff9                	j	8000086a <freewalk+0x24>
        }
    }
  kfree ((void *)pagetable);
    8000088e:	854e                	mv	a0,s3
    80000890:	f8cff0ef          	jal	8000001c <kfree>
}
    80000894:	70a2                	ld	ra,40(sp)
    80000896:	7402                	ld	s0,32(sp)
    80000898:	64e2                	ld	s1,24(sp)
    8000089a:	6942                	ld	s2,16(sp)
    8000089c:	69a2                	ld	s3,8(sp)
    8000089e:	6145                	addi	sp,sp,48
    800008a0:	8082                	ret

00000000800008a2 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree (pagetable_t pagetable, uint64 sz)
{
    800008a2:	1101                	addi	sp,sp,-32
    800008a4:	ec06                	sd	ra,24(sp)
    800008a6:	e822                	sd	s0,16(sp)
    800008a8:	e426                	sd	s1,8(sp)
    800008aa:	1000                	addi	s0,sp,32
    800008ac:	84aa                	mv	s1,a0
  if (sz > 0)
    800008ae:	e989                	bnez	a1,800008c0 <uvmfree+0x1e>
    uvmunmap (pagetable, 0, PGROUNDUP (sz) / PGSIZE, 1);
  freewalk (pagetable);
    800008b0:	8526                	mv	a0,s1
    800008b2:	f95ff0ef          	jal	80000846 <freewalk>
}
    800008b6:	60e2                	ld	ra,24(sp)
    800008b8:	6442                	ld	s0,16(sp)
    800008ba:	64a2                	ld	s1,8(sp)
    800008bc:	6105                	addi	sp,sp,32
    800008be:	8082                	ret
    uvmunmap (pagetable, 0, PGROUNDUP (sz) / PGSIZE, 1);
    800008c0:	6785                	lui	a5,0x1
    800008c2:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800008c4:	95be                	add	a1,a1,a5
    800008c6:	4685                	li	a3,1
    800008c8:	00c5d613          	srli	a2,a1,0xc
    800008cc:	4581                	li	a1,0
    800008ce:	dedff0ef          	jal	800006ba <uvmunmap>
    800008d2:	bff9                	j	800008b0 <uvmfree+0xe>

00000000800008d4 <uvmcopy>:
  uint64 pa, i;
  uint flags;
  char *mem;
  int szinc = PGSIZE;

  for (i = 0; i < sz; i += szinc)
    800008d4:	ca59                	beqz	a2,8000096a <uvmcopy+0x96>
{
    800008d6:	715d                	addi	sp,sp,-80
    800008d8:	e486                	sd	ra,72(sp)
    800008da:	e0a2                	sd	s0,64(sp)
    800008dc:	fc26                	sd	s1,56(sp)
    800008de:	f84a                	sd	s2,48(sp)
    800008e0:	f44e                	sd	s3,40(sp)
    800008e2:	f052                	sd	s4,32(sp)
    800008e4:	ec56                	sd	s5,24(sp)
    800008e6:	e85a                	sd	s6,16(sp)
    800008e8:	e45e                	sd	s7,8(sp)
    800008ea:	0880                	addi	s0,sp,80
    800008ec:	8b2a                	mv	s6,a0
    800008ee:	8bae                	mv	s7,a1
    800008f0:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += szinc)
    800008f2:	4481                	li	s1,0
      szinc = PGSIZE;
      pa = PTE2PA (*pte);
      flags = PTE_FLAGS (*pte);
      if ((mem = kalloc ()) == 0)
        goto err;
      memmove (mem, (char *)pa, PGSIZE);
    800008f4:	6a05                	lui	s4,0x1
    800008f6:	a021                	j	800008fe <uvmcopy+0x2a>
  for (i = 0; i < sz; i += szinc)
    800008f8:	94d2                	add	s1,s1,s4
    800008fa:	0554fc63          	bgeu	s1,s5,80000952 <uvmcopy+0x7e>
      if ((pte = walk (old, i, 0)) == 0)
    800008fe:	4601                	li	a2,0
    80000900:	85a6                	mv	a1,s1
    80000902:	855a                	mv	a0,s6
    80000904:	b15ff0ef          	jal	80000418 <walk>
    80000908:	d965                	beqz	a0,800008f8 <uvmcopy+0x24>
      if ((*pte & PTE_V) == 0)
    8000090a:	00053983          	ld	s3,0(a0)
    8000090e:	0019f793          	andi	a5,s3,1
    80000912:	d3fd                	beqz	a5,800008f8 <uvmcopy+0x24>
      if ((mem = kalloc ()) == 0)
    80000914:	fe8ff0ef          	jal	800000fc <kalloc>
    80000918:	892a                	mv	s2,a0
    8000091a:	c11d                	beqz	a0,80000940 <uvmcopy+0x6c>
      pa = PTE2PA (*pte);
    8000091c:	00a9d593          	srli	a1,s3,0xa
      memmove (mem, (char *)pa, PGSIZE);
    80000920:	8652                	mv	a2,s4
    80000922:	05b2                	slli	a1,a1,0xc
    80000924:	8c1ff0ef          	jal	800001e4 <memmove>
      if (mappages (new, i, PGSIZE, (uint64)mem, flags) != 0)
    80000928:	3ff9f713          	andi	a4,s3,1023
    8000092c:	86ca                	mv	a3,s2
    8000092e:	8652                	mv	a2,s4
    80000930:	85a6                	mv	a1,s1
    80000932:	855e                	mv	a0,s7
    80000934:	bb9ff0ef          	jal	800004ec <mappages>
    80000938:	d161                	beqz	a0,800008f8 <uvmcopy+0x24>
        {
          kfree (mem);
    8000093a:	854a                	mv	a0,s2
    8000093c:	ee0ff0ef          	jal	8000001c <kfree>
        }
    }
  return 0;

err:
  uvmunmap (new, 0, i / PGSIZE, 1);
    80000940:	4685                	li	a3,1
    80000942:	00c4d613          	srli	a2,s1,0xc
    80000946:	4581                	li	a1,0
    80000948:	855e                	mv	a0,s7
    8000094a:	d71ff0ef          	jal	800006ba <uvmunmap>
  return -1;
    8000094e:	557d                	li	a0,-1
    80000950:	a011                	j	80000954 <uvmcopy+0x80>
  return 0;
    80000952:	4501                	li	a0,0
}
    80000954:	60a6                	ld	ra,72(sp)
    80000956:	6406                	ld	s0,64(sp)
    80000958:	74e2                	ld	s1,56(sp)
    8000095a:	7942                	ld	s2,48(sp)
    8000095c:	79a2                	ld	s3,40(sp)
    8000095e:	7a02                	ld	s4,32(sp)
    80000960:	6ae2                	ld	s5,24(sp)
    80000962:	6b42                	ld	s6,16(sp)
    80000964:	6ba2                	ld	s7,8(sp)
    80000966:	6161                	addi	sp,sp,80
    80000968:	8082                	ret
  return 0;
    8000096a:	4501                	li	a0,0
}
    8000096c:	8082                	ret

000000008000096e <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear (pagetable_t pagetable, uint64 va)
{
    8000096e:	1141                	addi	sp,sp,-16
    80000970:	e406                	sd	ra,8(sp)
    80000972:	e022                	sd	s0,0(sp)
    80000974:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk (pagetable, va, 0);
    80000976:	4601                	li	a2,0
    80000978:	aa1ff0ef          	jal	80000418 <walk>
  if (pte == 0)
    8000097c:	c901                	beqz	a0,8000098c <uvmclear+0x1e>
    panic ("uvmclear");
  *pte &= ~PTE_U;
    8000097e:	611c                	ld	a5,0(a0)
    80000980:	9bbd                	andi	a5,a5,-17
    80000982:	e11c                	sd	a5,0(a0)
}
    80000984:	60a2                	ld	ra,8(sp)
    80000986:	6402                	ld	s0,0(sp)
    80000988:	0141                	addi	sp,sp,16
    8000098a:	8082                	ret
    panic ("uvmclear");
    8000098c:	00006517          	auipc	a0,0x6
    80000990:	77450513          	addi	a0,a0,1908 # 80007100 <etext+0x100>
    80000994:	593040ef          	jal	80005726 <panic>

0000000080000998 <copyinstr>:
copyinstr (pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while (got_null == 0 && max > 0)
    80000998:	cac5                	beqz	a3,80000a48 <copyinstr+0xb0>
{
    8000099a:	715d                	addi	sp,sp,-80
    8000099c:	e486                	sd	ra,72(sp)
    8000099e:	e0a2                	sd	s0,64(sp)
    800009a0:	fc26                	sd	s1,56(sp)
    800009a2:	f84a                	sd	s2,48(sp)
    800009a4:	f44e                	sd	s3,40(sp)
    800009a6:	f052                	sd	s4,32(sp)
    800009a8:	ec56                	sd	s5,24(sp)
    800009aa:	e85a                	sd	s6,16(sp)
    800009ac:	e45e                	sd	s7,8(sp)
    800009ae:	0880                	addi	s0,sp,80
    800009b0:	8aaa                	mv	s5,a0
    800009b2:	84ae                	mv	s1,a1
    800009b4:	8bb2                	mv	s7,a2
    800009b6:	89b6                	mv	s3,a3
    {
      va0 = PGROUNDDOWN (srcva);
    800009b8:	7b7d                	lui	s6,0xfffff
      pa0 = walkaddr (pagetable, va0);
      if (pa0 == 0)
        return -1;
      n = PGSIZE - (srcva - va0);
    800009ba:	6a05                	lui	s4,0x1
    800009bc:	a82d                	j	800009f6 <copyinstr+0x5e>
      char *p = (char *)(pa0 + (srcva - va0));
      while (n > 0)
        {
          if (*p == '\0')
            {
              *dst = '\0';
    800009be:	00078023          	sb	zero,0(a5)
              got_null = 1;
    800009c2:	4785                	li	a5,1
          dst++;
        }

      srcva = va0 + PGSIZE;
    }
  if (got_null)
    800009c4:	0017c793          	xori	a5,a5,1
    800009c8:	40f0053b          	negw	a0,a5
    }
  else
    {
      return -1;
    }
}
    800009cc:	60a6                	ld	ra,72(sp)
    800009ce:	6406                	ld	s0,64(sp)
    800009d0:	74e2                	ld	s1,56(sp)
    800009d2:	7942                	ld	s2,48(sp)
    800009d4:	79a2                	ld	s3,40(sp)
    800009d6:	7a02                	ld	s4,32(sp)
    800009d8:	6ae2                	ld	s5,24(sp)
    800009da:	6b42                	ld	s6,16(sp)
    800009dc:	6ba2                	ld	s7,8(sp)
    800009de:	6161                	addi	sp,sp,80
    800009e0:	8082                	ret
    800009e2:	fff98713          	addi	a4,s3,-1 # fff <_entry-0x7ffff001>
    800009e6:	9726                	add	a4,a4,s1
          --max;
    800009e8:	40b709b3          	sub	s3,a4,a1
      srcva = va0 + PGSIZE;
    800009ec:	01490bb3          	add	s7,s2,s4
  while (got_null == 0 && max > 0)
    800009f0:	04e58463          	beq	a1,a4,80000a38 <copyinstr+0xa0>
{
    800009f4:	84be                	mv	s1,a5
      va0 = PGROUNDDOWN (srcva);
    800009f6:	016bf933          	and	s2,s7,s6
      pa0 = walkaddr (pagetable, va0);
    800009fa:	85ca                	mv	a1,s2
    800009fc:	8556                	mv	a0,s5
    800009fe:	ab5ff0ef          	jal	800004b2 <walkaddr>
      if (pa0 == 0)
    80000a02:	cd0d                	beqz	a0,80000a3c <copyinstr+0xa4>
      n = PGSIZE - (srcva - va0);
    80000a04:	417906b3          	sub	a3,s2,s7
    80000a08:	96d2                	add	a3,a3,s4
      if (n > max)
    80000a0a:	00d9f363          	bgeu	s3,a3,80000a10 <copyinstr+0x78>
    80000a0e:	86ce                	mv	a3,s3
      while (n > 0)
    80000a10:	ca85                	beqz	a3,80000a40 <copyinstr+0xa8>
      char *p = (char *)(pa0 + (srcva - va0));
    80000a12:	01750633          	add	a2,a0,s7
    80000a16:	41260633          	sub	a2,a2,s2
    80000a1a:	87a6                	mv	a5,s1
          if (*p == '\0')
    80000a1c:	8e05                	sub	a2,a2,s1
      while (n > 0)
    80000a1e:	96a6                	add	a3,a3,s1
    80000a20:	85be                	mv	a1,a5
          if (*p == '\0')
    80000a22:	00f60733          	add	a4,a2,a5
    80000a26:	00074703          	lbu	a4,0(a4)
    80000a2a:	db51                	beqz	a4,800009be <copyinstr+0x26>
              *dst = *p;
    80000a2c:	00e78023          	sb	a4,0(a5)
          dst++;
    80000a30:	0785                	addi	a5,a5,1
      while (n > 0)
    80000a32:	fed797e3          	bne	a5,a3,80000a20 <copyinstr+0x88>
    80000a36:	b775                	j	800009e2 <copyinstr+0x4a>
    80000a38:	4781                	li	a5,0
    80000a3a:	b769                	j	800009c4 <copyinstr+0x2c>
        return -1;
    80000a3c:	557d                	li	a0,-1
    80000a3e:	b779                	j	800009cc <copyinstr+0x34>
      srcva = va0 + PGSIZE;
    80000a40:	6b85                	lui	s7,0x1
    80000a42:	9bca                	add	s7,s7,s2
    80000a44:	87a6                	mv	a5,s1
    80000a46:	b77d                	j	800009f4 <copyinstr+0x5c>
  int got_null = 0;
    80000a48:	4781                	li	a5,0
  if (got_null)
    80000a4a:	0017c793          	xori	a5,a5,1
    80000a4e:	40f0053b          	negw	a0,a5
}
    80000a52:	8082                	ret

0000000080000a54 <ismapped>:
  return mem;
}

int
ismapped (pagetable_t pagetable, uint64 va)
{
    80000a54:	1141                	addi	sp,sp,-16
    80000a56:	e406                	sd	ra,8(sp)
    80000a58:	e022                	sd	s0,0(sp)
    80000a5a:	0800                	addi	s0,sp,16
  pte_t *pte = walk (pagetable, va, 0);
    80000a5c:	4601                	li	a2,0
    80000a5e:	9bbff0ef          	jal	80000418 <walk>
  if (pte == 0)
    80000a62:	c119                	beqz	a0,80000a68 <ismapped+0x14>
    {
      return 0;
    }
  if (*pte & PTE_V)
    80000a64:	6108                	ld	a0,0(a0)
    80000a66:	8905                	andi	a0,a0,1
    {
      return 1;
    }
  return 0;
}
    80000a68:	60a2                	ld	ra,8(sp)
    80000a6a:	6402                	ld	s0,0(sp)
    80000a6c:	0141                	addi	sp,sp,16
    80000a6e:	8082                	ret

0000000080000a70 <vmfault>:
{
    80000a70:	7179                	addi	sp,sp,-48
    80000a72:	f406                	sd	ra,40(sp)
    80000a74:	f022                	sd	s0,32(sp)
    80000a76:	e84a                	sd	s2,16(sp)
    80000a78:	e44e                	sd	s3,8(sp)
    80000a7a:	1800                	addi	s0,sp,48
    80000a7c:	89aa                	mv	s3,a0
    80000a7e:	892e                	mv	s2,a1
  struct proc *p = myproc ();
    80000a80:	344000ef          	jal	80000dc4 <myproc>
  if (va >= p->sz)
    80000a84:	653c                	ld	a5,72(a0)
    80000a86:	00f96a63          	bltu	s2,a5,80000a9a <vmfault+0x2a>
    return 0;
    80000a8a:	4981                	li	s3,0
}
    80000a8c:	854e                	mv	a0,s3
    80000a8e:	70a2                	ld	ra,40(sp)
    80000a90:	7402                	ld	s0,32(sp)
    80000a92:	6942                	ld	s2,16(sp)
    80000a94:	69a2                	ld	s3,8(sp)
    80000a96:	6145                	addi	sp,sp,48
    80000a98:	8082                	ret
    80000a9a:	ec26                	sd	s1,24(sp)
    80000a9c:	e052                	sd	s4,0(sp)
    80000a9e:	84aa                	mv	s1,a0
  va = PGROUNDDOWN (va);
    80000aa0:	77fd                	lui	a5,0xfffff
    80000aa2:	00f97a33          	and	s4,s2,a5
  if (ismapped (pagetable, va))
    80000aa6:	85d2                	mv	a1,s4
    80000aa8:	854e                	mv	a0,s3
    80000aaa:	fabff0ef          	jal	80000a54 <ismapped>
      return 0;
    80000aae:	4981                	li	s3,0
  if (ismapped (pagetable, va))
    80000ab0:	c501                	beqz	a0,80000ab8 <vmfault+0x48>
    80000ab2:	64e2                	ld	s1,24(sp)
    80000ab4:	6a02                	ld	s4,0(sp)
    80000ab6:	bfd9                	j	80000a8c <vmfault+0x1c>
  mem = (uint64)kalloc ();
    80000ab8:	e44ff0ef          	jal	800000fc <kalloc>
    80000abc:	892a                	mv	s2,a0
  if (mem == 0)
    80000abe:	c905                	beqz	a0,80000aee <vmfault+0x7e>
  mem = (uint64)kalloc ();
    80000ac0:	89aa                	mv	s3,a0
  memset ((void *)mem, 0, PGSIZE);
    80000ac2:	6605                	lui	a2,0x1
    80000ac4:	4581                	li	a1,0
    80000ac6:	ebeff0ef          	jal	80000184 <memset>
  if (mappages (p->pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0)
    80000aca:	4759                	li	a4,22
    80000acc:	86ca                	mv	a3,s2
    80000ace:	6605                	lui	a2,0x1
    80000ad0:	85d2                	mv	a1,s4
    80000ad2:	68a8                	ld	a0,80(s1)
    80000ad4:	a19ff0ef          	jal	800004ec <mappages>
    80000ad8:	e501                	bnez	a0,80000ae0 <vmfault+0x70>
    80000ada:	64e2                	ld	s1,24(sp)
    80000adc:	6a02                	ld	s4,0(sp)
    80000ade:	b77d                	j	80000a8c <vmfault+0x1c>
      kfree ((void *)mem);
    80000ae0:	854a                	mv	a0,s2
    80000ae2:	d3aff0ef          	jal	8000001c <kfree>
      return 0;
    80000ae6:	4981                	li	s3,0
    80000ae8:	64e2                	ld	s1,24(sp)
    80000aea:	6a02                	ld	s4,0(sp)
    80000aec:	b745                	j	80000a8c <vmfault+0x1c>
    80000aee:	64e2                	ld	s1,24(sp)
    80000af0:	6a02                	ld	s4,0(sp)
    80000af2:	bf69                	j	80000a8c <vmfault+0x1c>

0000000080000af4 <copyout>:
  while (len > 0)
    80000af4:	cad9                	beqz	a3,80000b8a <copyout+0x96>
{
    80000af6:	711d                	addi	sp,sp,-96
    80000af8:	ec86                	sd	ra,88(sp)
    80000afa:	e8a2                	sd	s0,80(sp)
    80000afc:	e4a6                	sd	s1,72(sp)
    80000afe:	e0ca                	sd	s2,64(sp)
    80000b00:	fc4e                	sd	s3,56(sp)
    80000b02:	f852                	sd	s4,48(sp)
    80000b04:	f456                	sd	s5,40(sp)
    80000b06:	f05a                	sd	s6,32(sp)
    80000b08:	ec5e                	sd	s7,24(sp)
    80000b0a:	e862                	sd	s8,16(sp)
    80000b0c:	e466                	sd	s9,8(sp)
    80000b0e:	e06a                	sd	s10,0(sp)
    80000b10:	1080                	addi	s0,sp,96
    80000b12:	8baa                	mv	s7,a0
    80000b14:	8a2e                	mv	s4,a1
    80000b16:	8b32                	mv	s6,a2
    80000b18:	8ab6                	mv	s5,a3
      va0 = PGROUNDDOWN (dstva);
    80000b1a:	7d7d                	lui	s10,0xfffff
      if (va0 >= MAXVA)
    80000b1c:	5cfd                	li	s9,-1
    80000b1e:	01acdc93          	srli	s9,s9,0x1a
      n = PGSIZE - (dstva - va0);
    80000b22:	6c05                	lui	s8,0x1
    80000b24:	a005                	j	80000b44 <copyout+0x50>
      memmove ((void *)(pa0 + (dstva - va0)), src, n);
    80000b26:	409a0533          	sub	a0,s4,s1
    80000b2a:	0009061b          	sext.w	a2,s2
    80000b2e:	85da                	mv	a1,s6
    80000b30:	954e                	add	a0,a0,s3
    80000b32:	eb2ff0ef          	jal	800001e4 <memmove>
      len -= n;
    80000b36:	412a8ab3          	sub	s5,s5,s2
      src += n;
    80000b3a:	9b4a                	add	s6,s6,s2
      dstva = va0 + PGSIZE;
    80000b3c:	01848a33          	add	s4,s1,s8
  while (len > 0)
    80000b40:	040a8363          	beqz	s5,80000b86 <copyout+0x92>
      va0 = PGROUNDDOWN (dstva);
    80000b44:	01aa74b3          	and	s1,s4,s10
      if (va0 >= MAXVA)
    80000b48:	049ce363          	bltu	s9,s1,80000b8e <copyout+0x9a>
      pa0 = walkaddr (pagetable, va0);
    80000b4c:	85a6                	mv	a1,s1
    80000b4e:	855e                	mv	a0,s7
    80000b50:	963ff0ef          	jal	800004b2 <walkaddr>
    80000b54:	89aa                	mv	s3,a0
      if (pa0 == 0)
    80000b56:	e901                	bnez	a0,80000b66 <copyout+0x72>
          if ((pa0 = vmfault (pagetable, va0, 0)) == 0)
    80000b58:	4601                	li	a2,0
    80000b5a:	85a6                	mv	a1,s1
    80000b5c:	855e                	mv	a0,s7
    80000b5e:	f13ff0ef          	jal	80000a70 <vmfault>
    80000b62:	89aa                	mv	s3,a0
    80000b64:	c521                	beqz	a0,80000bac <copyout+0xb8>
      if ((pte = walk (pagetable, va0, 0)) == 0)
    80000b66:	4601                	li	a2,0
    80000b68:	85a6                	mv	a1,s1
    80000b6a:	855e                	mv	a0,s7
    80000b6c:	8adff0ef          	jal	80000418 <walk>
    80000b70:	c121                	beqz	a0,80000bb0 <copyout+0xbc>
      if ((*pte & PTE_W) == 0)
    80000b72:	611c                	ld	a5,0(a0)
    80000b74:	8b91                	andi	a5,a5,4
    80000b76:	cf9d                	beqz	a5,80000bb4 <copyout+0xc0>
      n = PGSIZE - (dstva - va0);
    80000b78:	41448933          	sub	s2,s1,s4
    80000b7c:	9962                	add	s2,s2,s8
      if (n > len)
    80000b7e:	fb2af4e3          	bgeu	s5,s2,80000b26 <copyout+0x32>
    80000b82:	8956                	mv	s2,s5
    80000b84:	b74d                	j	80000b26 <copyout+0x32>
  return 0;
    80000b86:	4501                	li	a0,0
    80000b88:	a021                	j	80000b90 <copyout+0x9c>
    80000b8a:	4501                	li	a0,0
}
    80000b8c:	8082                	ret
        return -1;
    80000b8e:	557d                	li	a0,-1
}
    80000b90:	60e6                	ld	ra,88(sp)
    80000b92:	6446                	ld	s0,80(sp)
    80000b94:	64a6                	ld	s1,72(sp)
    80000b96:	6906                	ld	s2,64(sp)
    80000b98:	79e2                	ld	s3,56(sp)
    80000b9a:	7a42                	ld	s4,48(sp)
    80000b9c:	7aa2                	ld	s5,40(sp)
    80000b9e:	7b02                	ld	s6,32(sp)
    80000ba0:	6be2                	ld	s7,24(sp)
    80000ba2:	6c42                	ld	s8,16(sp)
    80000ba4:	6ca2                	ld	s9,8(sp)
    80000ba6:	6d02                	ld	s10,0(sp)
    80000ba8:	6125                	addi	sp,sp,96
    80000baa:	8082                	ret
              return -1;
    80000bac:	557d                	li	a0,-1
    80000bae:	b7cd                	j	80000b90 <copyout+0x9c>
          return -1;
    80000bb0:	557d                	li	a0,-1
    80000bb2:	bff9                	j	80000b90 <copyout+0x9c>
        return -1;
    80000bb4:	557d                	li	a0,-1
    80000bb6:	bfe9                	j	80000b90 <copyout+0x9c>

0000000080000bb8 <copyin>:
  while (len > 0)
    80000bb8:	c6c9                	beqz	a3,80000c42 <copyin+0x8a>
{
    80000bba:	715d                	addi	sp,sp,-80
    80000bbc:	e486                	sd	ra,72(sp)
    80000bbe:	e0a2                	sd	s0,64(sp)
    80000bc0:	fc26                	sd	s1,56(sp)
    80000bc2:	f84a                	sd	s2,48(sp)
    80000bc4:	f44e                	sd	s3,40(sp)
    80000bc6:	f052                	sd	s4,32(sp)
    80000bc8:	ec56                	sd	s5,24(sp)
    80000bca:	e85a                	sd	s6,16(sp)
    80000bcc:	e45e                	sd	s7,8(sp)
    80000bce:	e062                	sd	s8,0(sp)
    80000bd0:	0880                	addi	s0,sp,80
    80000bd2:	8baa                	mv	s7,a0
    80000bd4:	8aae                	mv	s5,a1
    80000bd6:	8932                	mv	s2,a2
    80000bd8:	8a36                	mv	s4,a3
      va0 = PGROUNDDOWN (srcva);
    80000bda:	7c7d                	lui	s8,0xfffff
      n = PGSIZE - (srcva - va0);
    80000bdc:	6b05                	lui	s6,0x1
    80000bde:	a035                	j	80000c0a <copyin+0x52>
    80000be0:	412984b3          	sub	s1,s3,s2
    80000be4:	94da                	add	s1,s1,s6
      if (n > len)
    80000be6:	009a7363          	bgeu	s4,s1,80000bec <copyin+0x34>
    80000bea:	84d2                	mv	s1,s4
      memmove (dst, (void *)(pa0 + (srcva - va0)), n);
    80000bec:	413905b3          	sub	a1,s2,s3
    80000bf0:	0004861b          	sext.w	a2,s1
    80000bf4:	95aa                	add	a1,a1,a0
    80000bf6:	8556                	mv	a0,s5
    80000bf8:	decff0ef          	jal	800001e4 <memmove>
      len -= n;
    80000bfc:	409a0a33          	sub	s4,s4,s1
      dst += n;
    80000c00:	9aa6                	add	s5,s5,s1
      srcva = va0 + PGSIZE;
    80000c02:	01698933          	add	s2,s3,s6
  while (len > 0)
    80000c06:	020a0163          	beqz	s4,80000c28 <copyin+0x70>
      va0 = PGROUNDDOWN (srcva);
    80000c0a:	018979b3          	and	s3,s2,s8
      pa0 = walkaddr (pagetable, va0);
    80000c0e:	85ce                	mv	a1,s3
    80000c10:	855e                	mv	a0,s7
    80000c12:	8a1ff0ef          	jal	800004b2 <walkaddr>
      if (pa0 == 0)
    80000c16:	f569                	bnez	a0,80000be0 <copyin+0x28>
          if ((pa0 = vmfault (pagetable, va0, 0)) == 0)
    80000c18:	4601                	li	a2,0
    80000c1a:	85ce                	mv	a1,s3
    80000c1c:	855e                	mv	a0,s7
    80000c1e:	e53ff0ef          	jal	80000a70 <vmfault>
    80000c22:	fd5d                	bnez	a0,80000be0 <copyin+0x28>
              return -1;
    80000c24:	557d                	li	a0,-1
    80000c26:	a011                	j	80000c2a <copyin+0x72>
  return 0;
    80000c28:	4501                	li	a0,0
}
    80000c2a:	60a6                	ld	ra,72(sp)
    80000c2c:	6406                	ld	s0,64(sp)
    80000c2e:	74e2                	ld	s1,56(sp)
    80000c30:	7942                	ld	s2,48(sp)
    80000c32:	79a2                	ld	s3,40(sp)
    80000c34:	7a02                	ld	s4,32(sp)
    80000c36:	6ae2                	ld	s5,24(sp)
    80000c38:	6b42                	ld	s6,16(sp)
    80000c3a:	6ba2                	ld	s7,8(sp)
    80000c3c:	6c02                	ld	s8,0(sp)
    80000c3e:	6161                	addi	sp,sp,80
    80000c40:	8082                	ret
  return 0;
    80000c42:	4501                	li	a0,0
}
    80000c44:	8082                	ret

0000000080000c46 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks (pagetable_t kpgtbl)
{
    80000c46:	715d                	addi	sp,sp,-80
    80000c48:	e486                	sd	ra,72(sp)
    80000c4a:	e0a2                	sd	s0,64(sp)
    80000c4c:	fc26                	sd	s1,56(sp)
    80000c4e:	f84a                	sd	s2,48(sp)
    80000c50:	f44e                	sd	s3,40(sp)
    80000c52:	f052                	sd	s4,32(sp)
    80000c54:	ec56                	sd	s5,24(sp)
    80000c56:	e85a                	sd	s6,16(sp)
    80000c58:	e45e                	sd	s7,8(sp)
    80000c5a:	e062                	sd	s8,0(sp)
    80000c5c:	0880                	addi	s0,sp,80
    80000c5e:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++)
    80000c60:	00007497          	auipc	s1,0x7
    80000c64:	08048493          	addi	s1,s1,128 # 80007ce0 <proc>
    {
      char *pa = kalloc ();
      if (pa == 0)
        panic ("kalloc");
      uint64 va = KSTACK ((int)(p - proc));
    80000c68:	8c26                	mv	s8,s1
    80000c6a:	421087b7          	lui	a5,0x42108
    80000c6e:	42078793          	addi	a5,a5,1056 # 42108420 <_entry-0x3def7be0>
    80000c72:	01e79993          	slli	s3,a5,0x1e
    80000c76:	99be                	add	s3,s3,a5
    80000c78:	fff9c993          	not	s3,s3
    80000c7c:	04000937          	lui	s2,0x4000
    80000c80:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80000c82:	0932                	slli	s2,s2,0xc
      kvmmap (kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000c84:	4b99                	li	s7,6
    80000c86:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++)
    80000c88:	0000fa97          	auipc	s5,0xf
    80000c8c:	c58a8a93          	addi	s5,s5,-936 # 8000f8e0 <tickslock>
      char *pa = kalloc ();
    80000c90:	c6cff0ef          	jal	800000fc <kalloc>
    80000c94:	862a                	mv	a2,a0
      if (pa == 0)
    80000c96:	c121                	beqz	a0,80000cd6 <proc_mapstacks+0x90>
      uint64 va = KSTACK ((int)(p - proc));
    80000c98:	418485b3          	sub	a1,s1,s8
    80000c9c:	8591                	srai	a1,a1,0x4
    80000c9e:	033585b3          	mul	a1,a1,s3
    80000ca2:	05b6                	slli	a1,a1,0xd
    80000ca4:	6789                	lui	a5,0x2
    80000ca6:	9dbd                	addw	a1,a1,a5
      kvmmap (kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000ca8:	875e                	mv	a4,s7
    80000caa:	86da                	mv	a3,s6
    80000cac:	40b905b3          	sub	a1,s2,a1
    80000cb0:	8552                	mv	a0,s4
    80000cb2:	8f1ff0ef          	jal	800005a2 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++)
    80000cb6:	1f048493          	addi	s1,s1,496
    80000cba:	fd549be3          	bne	s1,s5,80000c90 <proc_mapstacks+0x4a>
    }
}
    80000cbe:	60a6                	ld	ra,72(sp)
    80000cc0:	6406                	ld	s0,64(sp)
    80000cc2:	74e2                	ld	s1,56(sp)
    80000cc4:	7942                	ld	s2,48(sp)
    80000cc6:	79a2                	ld	s3,40(sp)
    80000cc8:	7a02                	ld	s4,32(sp)
    80000cca:	6ae2                	ld	s5,24(sp)
    80000ccc:	6b42                	ld	s6,16(sp)
    80000cce:	6ba2                	ld	s7,8(sp)
    80000cd0:	6c02                	ld	s8,0(sp)
    80000cd2:	6161                	addi	sp,sp,80
    80000cd4:	8082                	ret
        panic ("kalloc");
    80000cd6:	00006517          	auipc	a0,0x6
    80000cda:	43a50513          	addi	a0,a0,1082 # 80007110 <etext+0x110>
    80000cde:	249040ef          	jal	80005726 <panic>

0000000080000ce2 <procinit>:

// initialize the proc table.
void
procinit (void)
{
    80000ce2:	7139                	addi	sp,sp,-64
    80000ce4:	fc06                	sd	ra,56(sp)
    80000ce6:	f822                	sd	s0,48(sp)
    80000ce8:	f426                	sd	s1,40(sp)
    80000cea:	f04a                	sd	s2,32(sp)
    80000cec:	ec4e                	sd	s3,24(sp)
    80000cee:	e852                	sd	s4,16(sp)
    80000cf0:	e456                	sd	s5,8(sp)
    80000cf2:	e05a                	sd	s6,0(sp)
    80000cf4:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock (&pid_lock, "nextpid");
    80000cf6:	00006597          	auipc	a1,0x6
    80000cfa:	42258593          	addi	a1,a1,1058 # 80007118 <etext+0x118>
    80000cfe:	00007517          	auipc	a0,0x7
    80000d02:	bb250513          	addi	a0,a0,-1102 # 800078b0 <pid_lock>
    80000d06:	459040ef          	jal	8000595e <initlock>
  initlock (&wait_lock, "wait_lock");
    80000d0a:	00006597          	auipc	a1,0x6
    80000d0e:	41658593          	addi	a1,a1,1046 # 80007120 <etext+0x120>
    80000d12:	00007517          	auipc	a0,0x7
    80000d16:	bb650513          	addi	a0,a0,-1098 # 800078c8 <wait_lock>
    80000d1a:	445040ef          	jal	8000595e <initlock>
  for (p = proc; p < &proc[NPROC]; p++)
    80000d1e:	00007497          	auipc	s1,0x7
    80000d22:	fc248493          	addi	s1,s1,-62 # 80007ce0 <proc>
    {
      initlock (&p->lock, "proc");
    80000d26:	00006b17          	auipc	s6,0x6
    80000d2a:	40ab0b13          	addi	s6,s6,1034 # 80007130 <etext+0x130>
      p->state = UNUSED;
      p->kstack = KSTACK ((int)(p - proc));
    80000d2e:	8aa6                	mv	s5,s1
    80000d30:	421087b7          	lui	a5,0x42108
    80000d34:	42078793          	addi	a5,a5,1056 # 42108420 <_entry-0x3def7be0>
    80000d38:	01e79993          	slli	s3,a5,0x1e
    80000d3c:	99be                	add	s3,s3,a5
    80000d3e:	fff9c993          	not	s3,s3
    80000d42:	04000937          	lui	s2,0x4000
    80000d46:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80000d48:	0932                	slli	s2,s2,0xc
  for (p = proc; p < &proc[NPROC]; p++)
    80000d4a:	0000fa17          	auipc	s4,0xf
    80000d4e:	b96a0a13          	addi	s4,s4,-1130 # 8000f8e0 <tickslock>
      initlock (&p->lock, "proc");
    80000d52:	85da                	mv	a1,s6
    80000d54:	8526                	mv	a0,s1
    80000d56:	409040ef          	jal	8000595e <initlock>
      p->state = UNUSED;
    80000d5a:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK ((int)(p - proc));
    80000d5e:	415487b3          	sub	a5,s1,s5
    80000d62:	8791                	srai	a5,a5,0x4
    80000d64:	033787b3          	mul	a5,a5,s3
    80000d68:	07b6                	slli	a5,a5,0xd
    80000d6a:	6709                	lui	a4,0x2
    80000d6c:	9fb9                	addw	a5,a5,a4
    80000d6e:	40f907b3          	sub	a5,s2,a5
    80000d72:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++)
    80000d74:	1f048493          	addi	s1,s1,496
    80000d78:	fd449de3          	bne	s1,s4,80000d52 <procinit+0x70>
    }
}
    80000d7c:	70e2                	ld	ra,56(sp)
    80000d7e:	7442                	ld	s0,48(sp)
    80000d80:	74a2                	ld	s1,40(sp)
    80000d82:	7902                	ld	s2,32(sp)
    80000d84:	69e2                	ld	s3,24(sp)
    80000d86:	6a42                	ld	s4,16(sp)
    80000d88:	6aa2                	ld	s5,8(sp)
    80000d8a:	6b02                	ld	s6,0(sp)
    80000d8c:	6121                	addi	sp,sp,64
    80000d8e:	8082                	ret

0000000080000d90 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid ()
{
    80000d90:	1141                	addi	sp,sp,-16
    80000d92:	e406                	sd	ra,8(sp)
    80000d94:	e022                	sd	s0,0(sp)
    80000d96:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80000d98:	8512                	mv	a0,tp
  int id = r_tp ();
  return id;
}
    80000d9a:	2501                	sext.w	a0,a0
    80000d9c:	60a2                	ld	ra,8(sp)
    80000d9e:	6402                	ld	s0,0(sp)
    80000da0:	0141                	addi	sp,sp,16
    80000da2:	8082                	ret

0000000080000da4 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu (void)
{
    80000da4:	1141                	addi	sp,sp,-16
    80000da6:	e406                	sd	ra,8(sp)
    80000da8:	e022                	sd	s0,0(sp)
    80000daa:	0800                	addi	s0,sp,16
    80000dac:	8792                	mv	a5,tp
  int id = cpuid ();
  struct cpu *c = &cpus[id];
    80000dae:	2781                	sext.w	a5,a5
    80000db0:	079e                	slli	a5,a5,0x7
  return c;
}
    80000db2:	00007517          	auipc	a0,0x7
    80000db6:	b2e50513          	addi	a0,a0,-1234 # 800078e0 <cpus>
    80000dba:	953e                	add	a0,a0,a5
    80000dbc:	60a2                	ld	ra,8(sp)
    80000dbe:	6402                	ld	s0,0(sp)
    80000dc0:	0141                	addi	sp,sp,16
    80000dc2:	8082                	ret

0000000080000dc4 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc (void)
{
    80000dc4:	1101                	addi	sp,sp,-32
    80000dc6:	ec06                	sd	ra,24(sp)
    80000dc8:	e822                	sd	s0,16(sp)
    80000dca:	e426                	sd	s1,8(sp)
    80000dcc:	1000                	addi	s0,sp,32
  push_off ();
    80000dce:	3d7040ef          	jal	800059a4 <push_off>
    80000dd2:	8792                	mv	a5,tp
  struct cpu *c = mycpu ();
  struct proc *p = c->proc;
    80000dd4:	2781                	sext.w	a5,a5
    80000dd6:	079e                	slli	a5,a5,0x7
    80000dd8:	00007717          	auipc	a4,0x7
    80000ddc:	ad870713          	addi	a4,a4,-1320 # 800078b0 <pid_lock>
    80000de0:	97ba                	add	a5,a5,a4
    80000de2:	7b9c                	ld	a5,48(a5)
    80000de4:	84be                	mv	s1,a5
  pop_off ();
    80000de6:	447040ef          	jal	80005a2c <pop_off>
  return p;
}
    80000dea:	8526                	mv	a0,s1
    80000dec:	60e2                	ld	ra,24(sp)
    80000dee:	6442                	ld	s0,16(sp)
    80000df0:	64a2                	ld	s1,8(sp)
    80000df2:	6105                	addi	sp,sp,32
    80000df4:	8082                	ret

0000000080000df6 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret (void)
{
    80000df6:	7179                	addi	sp,sp,-48
    80000df8:	f406                	sd	ra,40(sp)
    80000dfa:	f022                	sd	s0,32(sp)
    80000dfc:	ec26                	sd	s1,24(sp)
    80000dfe:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc ();
    80000e00:	fc5ff0ef          	jal	80000dc4 <myproc>
    80000e04:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release (&p->lock);
    80000e06:	477040ef          	jal	80005a7c <release>

  if (first)
    80000e0a:	00007797          	auipc	a5,0x7
    80000e0e:	a467a783          	lw	a5,-1466(a5) # 80007850 <first.1>
    80000e12:	cf95                	beqz	a5,80000e4e <forkret+0x58>
    {
      // File system initialization must be run in the context of a
      // regular process (e.g., because it calls sleep), and thus cannot
      // be run from main().
      fsinit (ROOTDEV);
    80000e14:	4505                	li	a0,1
    80000e16:	427010ef          	jal	80002a3c <fsinit>

      first = 0;
    80000e1a:	00007797          	auipc	a5,0x7
    80000e1e:	a207ab23          	sw	zero,-1482(a5) # 80007850 <first.1>
      // ensure other cores see first=0.
      __sync_synchronize ();
    80000e22:	0330000f          	fence	rw,rw

      // We can invoke kexec() now that file system is initialized.
      // Put the return value (argc) of kexec into a0.
      p->trapframe->a0 = kexec ("/init", (char *[]){ "/init", 0 });
    80000e26:	00006797          	auipc	a5,0x6
    80000e2a:	31278793          	addi	a5,a5,786 # 80007138 <etext+0x138>
    80000e2e:	fcf43823          	sd	a5,-48(s0)
    80000e32:	fc043c23          	sd	zero,-40(s0)
    80000e36:	fd040593          	addi	a1,s0,-48
    80000e3a:	853e                	mv	a0,a5
    80000e3c:	57f020ef          	jal	80003bba <kexec>
    80000e40:	6cbc                	ld	a5,88(s1)
    80000e42:	fba8                	sd	a0,112(a5)
      if (p->trapframe->a0 == -1)
    80000e44:	6cbc                	ld	a5,88(s1)
    80000e46:	7bb8                	ld	a4,112(a5)
    80000e48:	57fd                	li	a5,-1
    80000e4a:	02f70d63          	beq	a4,a5,80000e84 <forkret+0x8e>
          panic ("exec");
        }
    }

  // return to user space, mimicing usertrap()'s return.
  prepare_return ();
    80000e4e:	2c9000ef          	jal	80001916 <prepare_return>
  uint64 satp = MAKE_SATP (p->pagetable);
    80000e52:	68a8                	ld	a0,80(s1)
    80000e54:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80000e56:	04000737          	lui	a4,0x4000
    80000e5a:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80000e5c:	0732                	slli	a4,a4,0xc
    80000e5e:	00005797          	auipc	a5,0x5
    80000e62:	23e78793          	addi	a5,a5,574 # 8000609c <userret>
    80000e66:	00005697          	auipc	a3,0x5
    80000e6a:	19a68693          	addi	a3,a3,410 # 80006000 <_trampoline>
    80000e6e:	8f95                	sub	a5,a5,a3
    80000e70:	97ba                	add	a5,a5,a4
  ((void (*) (uint64))trampoline_userret) (satp);
    80000e72:	577d                	li	a4,-1
    80000e74:	177e                	slli	a4,a4,0x3f
    80000e76:	8d59                	or	a0,a0,a4
    80000e78:	9782                	jalr	a5
}
    80000e7a:	70a2                	ld	ra,40(sp)
    80000e7c:	7402                	ld	s0,32(sp)
    80000e7e:	64e2                	ld	s1,24(sp)
    80000e80:	6145                	addi	sp,sp,48
    80000e82:	8082                	ret
          panic ("exec");
    80000e84:	00006517          	auipc	a0,0x6
    80000e88:	2bc50513          	addi	a0,a0,700 # 80007140 <etext+0x140>
    80000e8c:	09b040ef          	jal	80005726 <panic>

0000000080000e90 <allocpid>:
{
    80000e90:	1101                	addi	sp,sp,-32
    80000e92:	ec06                	sd	ra,24(sp)
    80000e94:	e822                	sd	s0,16(sp)
    80000e96:	e426                	sd	s1,8(sp)
    80000e98:	1000                	addi	s0,sp,32
  acquire (&pid_lock);
    80000e9a:	00007517          	auipc	a0,0x7
    80000e9e:	a1650513          	addi	a0,a0,-1514 # 800078b0 <pid_lock>
    80000ea2:	347040ef          	jal	800059e8 <acquire>
  pid = nextpid;
    80000ea6:	00007797          	auipc	a5,0x7
    80000eaa:	9ae78793          	addi	a5,a5,-1618 # 80007854 <nextpid>
    80000eae:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80000eb0:	0014871b          	addiw	a4,s1,1
    80000eb4:	c398                	sw	a4,0(a5)
  release (&pid_lock);
    80000eb6:	00007517          	auipc	a0,0x7
    80000eba:	9fa50513          	addi	a0,a0,-1542 # 800078b0 <pid_lock>
    80000ebe:	3bf040ef          	jal	80005a7c <release>
}
    80000ec2:	8526                	mv	a0,s1
    80000ec4:	60e2                	ld	ra,24(sp)
    80000ec6:	6442                	ld	s0,16(sp)
    80000ec8:	64a2                	ld	s1,8(sp)
    80000eca:	6105                	addi	sp,sp,32
    80000ecc:	8082                	ret

0000000080000ece <proc_pagetable>:
{
    80000ece:	1101                	addi	sp,sp,-32
    80000ed0:	ec06                	sd	ra,24(sp)
    80000ed2:	e822                	sd	s0,16(sp)
    80000ed4:	e426                	sd	s1,8(sp)
    80000ed6:	e04a                	sd	s2,0(sp)
    80000ed8:	1000                	addi	s0,sp,32
    80000eda:	892a                	mv	s2,a0
  pagetable = uvmcreate ();
    80000edc:	fb8ff0ef          	jal	80000694 <uvmcreate>
    80000ee0:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80000ee2:	cd05                	beqz	a0,80000f1a <proc_pagetable+0x4c>
  if (mappages (pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80000ee4:	4729                	li	a4,10
    80000ee6:	00005697          	auipc	a3,0x5
    80000eea:	11a68693          	addi	a3,a3,282 # 80006000 <_trampoline>
    80000eee:	6605                	lui	a2,0x1
    80000ef0:	040005b7          	lui	a1,0x4000
    80000ef4:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000ef6:	05b2                	slli	a1,a1,0xc
    80000ef8:	df4ff0ef          	jal	800004ec <mappages>
    80000efc:	02054663          	bltz	a0,80000f28 <proc_pagetable+0x5a>
  if (mappages (pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80000f00:	4719                	li	a4,6
    80000f02:	05893683          	ld	a3,88(s2)
    80000f06:	6605                	lui	a2,0x1
    80000f08:	020005b7          	lui	a1,0x2000
    80000f0c:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80000f0e:	05b6                	slli	a1,a1,0xd
    80000f10:	8526                	mv	a0,s1
    80000f12:	ddaff0ef          	jal	800004ec <mappages>
    80000f16:	00054f63          	bltz	a0,80000f34 <proc_pagetable+0x66>
}
    80000f1a:	8526                	mv	a0,s1
    80000f1c:	60e2                	ld	ra,24(sp)
    80000f1e:	6442                	ld	s0,16(sp)
    80000f20:	64a2                	ld	s1,8(sp)
    80000f22:	6902                	ld	s2,0(sp)
    80000f24:	6105                	addi	sp,sp,32
    80000f26:	8082                	ret
      uvmfree (pagetable, 0);
    80000f28:	4581                	li	a1,0
    80000f2a:	8526                	mv	a0,s1
    80000f2c:	977ff0ef          	jal	800008a2 <uvmfree>
      return 0;
    80000f30:	4481                	li	s1,0
    80000f32:	b7e5                	j	80000f1a <proc_pagetable+0x4c>
      uvmunmap (pagetable, TRAMPOLINE, 1, 0);
    80000f34:	4681                	li	a3,0
    80000f36:	4605                	li	a2,1
    80000f38:	040005b7          	lui	a1,0x4000
    80000f3c:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000f3e:	05b2                	slli	a1,a1,0xc
    80000f40:	8526                	mv	a0,s1
    80000f42:	f78ff0ef          	jal	800006ba <uvmunmap>
      uvmfree (pagetable, 0);
    80000f46:	4581                	li	a1,0
    80000f48:	8526                	mv	a0,s1
    80000f4a:	959ff0ef          	jal	800008a2 <uvmfree>
      return 0;
    80000f4e:	4481                	li	s1,0
    80000f50:	b7e9                	j	80000f1a <proc_pagetable+0x4c>

0000000080000f52 <proc_freepagetable>:
{
    80000f52:	1101                	addi	sp,sp,-32
    80000f54:	ec06                	sd	ra,24(sp)
    80000f56:	e822                	sd	s0,16(sp)
    80000f58:	e426                	sd	s1,8(sp)
    80000f5a:	e04a                	sd	s2,0(sp)
    80000f5c:	1000                	addi	s0,sp,32
    80000f5e:	84aa                	mv	s1,a0
    80000f60:	892e                	mv	s2,a1
  uvmunmap (pagetable, TRAMPOLINE, 1, 0);
    80000f62:	4681                	li	a3,0
    80000f64:	4605                	li	a2,1
    80000f66:	040005b7          	lui	a1,0x4000
    80000f6a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000f6c:	05b2                	slli	a1,a1,0xc
    80000f6e:	f4cff0ef          	jal	800006ba <uvmunmap>
  uvmunmap (pagetable, TRAPFRAME, 1, 0);
    80000f72:	4681                	li	a3,0
    80000f74:	4605                	li	a2,1
    80000f76:	020005b7          	lui	a1,0x2000
    80000f7a:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80000f7c:	05b6                	slli	a1,a1,0xd
    80000f7e:	8526                	mv	a0,s1
    80000f80:	f3aff0ef          	jal	800006ba <uvmunmap>
  uvmfree (pagetable, sz);
    80000f84:	85ca                	mv	a1,s2
    80000f86:	8526                	mv	a0,s1
    80000f88:	91bff0ef          	jal	800008a2 <uvmfree>
}
    80000f8c:	60e2                	ld	ra,24(sp)
    80000f8e:	6442                	ld	s0,16(sp)
    80000f90:	64a2                	ld	s1,8(sp)
    80000f92:	6902                	ld	s2,0(sp)
    80000f94:	6105                	addi	sp,sp,32
    80000f96:	8082                	ret

0000000080000f98 <freeproc>:
{
    80000f98:	1101                	addi	sp,sp,-32
    80000f9a:	ec06                	sd	ra,24(sp)
    80000f9c:	e822                	sd	s0,16(sp)
    80000f9e:	e426                	sd	s1,8(sp)
    80000fa0:	1000                	addi	s0,sp,32
    80000fa2:	84aa                	mv	s1,a0
  if (p->trapframe)
    80000fa4:	6d28                	ld	a0,88(a0)
    80000fa6:	c119                	beqz	a0,80000fac <freeproc+0x14>
    kfree ((void *)p->trapframe);
    80000fa8:	874ff0ef          	jal	8000001c <kfree>
  p->trapframe = 0;
    80000fac:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80000fb0:	68a8                	ld	a0,80(s1)
    80000fb2:	c501                	beqz	a0,80000fba <freeproc+0x22>
    proc_freepagetable (p->pagetable, p->sz);
    80000fb4:	64ac                	ld	a1,72(s1)
    80000fb6:	f9dff0ef          	jal	80000f52 <proc_freepagetable>
  p->pagetable = 0;
    80000fba:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80000fbe:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80000fc2:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80000fc6:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80000fca:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80000fce:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80000fd2:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80000fd6:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80000fda:	0004ac23          	sw	zero,24(s1)
}
    80000fde:	60e2                	ld	ra,24(sp)
    80000fe0:	6442                	ld	s0,16(sp)
    80000fe2:	64a2                	ld	s1,8(sp)
    80000fe4:	6105                	addi	sp,sp,32
    80000fe6:	8082                	ret

0000000080000fe8 <allocproc>:
{
    80000fe8:	1101                	addi	sp,sp,-32
    80000fea:	ec06                	sd	ra,24(sp)
    80000fec:	e822                	sd	s0,16(sp)
    80000fee:	e426                	sd	s1,8(sp)
    80000ff0:	e04a                	sd	s2,0(sp)
    80000ff2:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++)
    80000ff4:	00007497          	auipc	s1,0x7
    80000ff8:	cec48493          	addi	s1,s1,-788 # 80007ce0 <proc>
    80000ffc:	0000f917          	auipc	s2,0xf
    80001000:	8e490913          	addi	s2,s2,-1820 # 8000f8e0 <tickslock>
      acquire (&p->lock);
    80001004:	8526                	mv	a0,s1
    80001006:	1e3040ef          	jal	800059e8 <acquire>
      if (p->state == UNUSED)
    8000100a:	4c9c                	lw	a5,24(s1)
    8000100c:	cb91                	beqz	a5,80001020 <allocproc+0x38>
          release (&p->lock);
    8000100e:	8526                	mv	a0,s1
    80001010:	26d040ef          	jal	80005a7c <release>
  for (p = proc; p < &proc[NPROC]; p++)
    80001014:	1f048493          	addi	s1,s1,496
    80001018:	ff2496e3          	bne	s1,s2,80001004 <allocproc+0x1c>
  return 0;
    8000101c:	4481                	li	s1,0
    8000101e:	a089                	j	80001060 <allocproc+0x78>
  p->pid = allocpid ();
    80001020:	e71ff0ef          	jal	80000e90 <allocpid>
    80001024:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001026:	4785                	li	a5,1
    80001028:	cc9c                	sw	a5,24(s1)
  if ((p->trapframe = (struct trapframe *)kalloc ()) == 0)
    8000102a:	8d2ff0ef          	jal	800000fc <kalloc>
    8000102e:	892a                	mv	s2,a0
    80001030:	eca8                	sd	a0,88(s1)
    80001032:	cd15                	beqz	a0,8000106e <allocproc+0x86>
  p->pagetable = proc_pagetable (p);
    80001034:	8526                	mv	a0,s1
    80001036:	e99ff0ef          	jal	80000ece <proc_pagetable>
    8000103a:	892a                	mv	s2,a0
    8000103c:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0)
    8000103e:	c121                	beqz	a0,8000107e <allocproc+0x96>
  memset (&p->context, 0, sizeof (p->context));
    80001040:	07000613          	li	a2,112
    80001044:	4581                	li	a1,0
    80001046:	06048513          	addi	a0,s1,96
    8000104a:	93aff0ef          	jal	80000184 <memset>
  p->context.ra = (uint64)forkret;
    8000104e:	00000797          	auipc	a5,0x0
    80001052:	da878793          	addi	a5,a5,-600 # 80000df6 <forkret>
    80001056:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001058:	60bc                	ld	a5,64(s1)
    8000105a:	6705                	lui	a4,0x1
    8000105c:	97ba                	add	a5,a5,a4
    8000105e:	f4bc                	sd	a5,104(s1)
}
    80001060:	8526                	mv	a0,s1
    80001062:	60e2                	ld	ra,24(sp)
    80001064:	6442                	ld	s0,16(sp)
    80001066:	64a2                	ld	s1,8(sp)
    80001068:	6902                	ld	s2,0(sp)
    8000106a:	6105                	addi	sp,sp,32
    8000106c:	8082                	ret
      freeproc (p);
    8000106e:	8526                	mv	a0,s1
    80001070:	f29ff0ef          	jal	80000f98 <freeproc>
      release (&p->lock);
    80001074:	8526                	mv	a0,s1
    80001076:	207040ef          	jal	80005a7c <release>
      return 0;
    8000107a:	84ca                	mv	s1,s2
    8000107c:	b7d5                	j	80001060 <allocproc+0x78>
      freeproc (p);
    8000107e:	8526                	mv	a0,s1
    80001080:	f19ff0ef          	jal	80000f98 <freeproc>
      release (&p->lock);
    80001084:	8526                	mv	a0,s1
    80001086:	1f7040ef          	jal	80005a7c <release>
      return 0;
    8000108a:	84ca                	mv	s1,s2
    8000108c:	bfd1                	j	80001060 <allocproc+0x78>

000000008000108e <userinit>:
{
    8000108e:	1101                	addi	sp,sp,-32
    80001090:	ec06                	sd	ra,24(sp)
    80001092:	e822                	sd	s0,16(sp)
    80001094:	e426                	sd	s1,8(sp)
    80001096:	1000                	addi	s0,sp,32
  p = allocproc ();
    80001098:	f51ff0ef          	jal	80000fe8 <allocproc>
    8000109c:	84aa                	mv	s1,a0
  initproc = p;
    8000109e:	00006797          	auipc	a5,0x6
    800010a2:	7ca7b923          	sd	a0,2002(a5) # 80007870 <initproc>
  p->cwd = namei ("/");
    800010a6:	00006517          	auipc	a0,0x6
    800010aa:	0a250513          	addi	a0,a0,162 # 80007148 <etext+0x148>
    800010ae:	6c9010ef          	jal	80002f76 <namei>
    800010b2:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    800010b6:	478d                	li	a5,3
    800010b8:	cc9c                	sw	a5,24(s1)
  release (&p->lock);
    800010ba:	8526                	mv	a0,s1
    800010bc:	1c1040ef          	jal	80005a7c <release>
}
    800010c0:	60e2                	ld	ra,24(sp)
    800010c2:	6442                	ld	s0,16(sp)
    800010c4:	64a2                	ld	s1,8(sp)
    800010c6:	6105                	addi	sp,sp,32
    800010c8:	8082                	ret

00000000800010ca <growproc>:
{
    800010ca:	1101                	addi	sp,sp,-32
    800010cc:	ec06                	sd	ra,24(sp)
    800010ce:	e822                	sd	s0,16(sp)
    800010d0:	e426                	sd	s1,8(sp)
    800010d2:	e04a                	sd	s2,0(sp)
    800010d4:	1000                	addi	s0,sp,32
    800010d6:	892a                	mv	s2,a0
  struct proc *p = myproc ();
    800010d8:	cedff0ef          	jal	80000dc4 <myproc>
    800010dc:	84aa                	mv	s1,a0
  sz = p->sz;
    800010de:	652c                	ld	a1,72(a0)
  if (n > 0)
    800010e0:	01204c63          	bgtz	s2,800010f8 <growproc+0x2e>
  else if (n < 0)
    800010e4:	02094463          	bltz	s2,8000110c <growproc+0x42>
  p->sz = sz;
    800010e8:	e4ac                	sd	a1,72(s1)
  return 0;
    800010ea:	4501                	li	a0,0
}
    800010ec:	60e2                	ld	ra,24(sp)
    800010ee:	6442                	ld	s0,16(sp)
    800010f0:	64a2                	ld	s1,8(sp)
    800010f2:	6902                	ld	s2,0(sp)
    800010f4:	6105                	addi	sp,sp,32
    800010f6:	8082                	ret
      if ((sz = uvmalloc (p->pagetable, sz, sz + n, PTE_W)) == 0)
    800010f8:	4691                	li	a3,4
    800010fa:	00b90633          	add	a2,s2,a1
    800010fe:	6928                	ld	a0,80(a0)
    80001100:	ea4ff0ef          	jal	800007a4 <uvmalloc>
    80001104:	85aa                	mv	a1,a0
    80001106:	f16d                	bnez	a0,800010e8 <growproc+0x1e>
          return -1;
    80001108:	557d                	li	a0,-1
    8000110a:	b7cd                	j	800010ec <growproc+0x22>
      sz = uvmdealloc (p->pagetable, sz, sz + n);
    8000110c:	00b90633          	add	a2,s2,a1
    80001110:	6928                	ld	a0,80(a0)
    80001112:	e4eff0ef          	jal	80000760 <uvmdealloc>
    80001116:	85aa                	mv	a1,a0
    80001118:	bfc1                	j	800010e8 <growproc+0x1e>

000000008000111a <kfork>:
{
    8000111a:	7139                	addi	sp,sp,-64
    8000111c:	fc06                	sd	ra,56(sp)
    8000111e:	f822                	sd	s0,48(sp)
    80001120:	f426                	sd	s1,40(sp)
    80001122:	e456                	sd	s5,8(sp)
    80001124:	0080                	addi	s0,sp,64
  struct proc *p = myproc ();
    80001126:	c9fff0ef          	jal	80000dc4 <myproc>
    8000112a:	8aaa                	mv	s5,a0
  if ((np = allocproc ()) == 0)
    8000112c:	ebdff0ef          	jal	80000fe8 <allocproc>
    80001130:	10050663          	beqz	a0,8000123c <kfork+0x122>
    80001134:	e852                	sd	s4,16(sp)
    80001136:	8a2a                	mv	s4,a0
  if (uvmcopy (p->pagetable, np->pagetable, p->sz) < 0)
    80001138:	048ab603          	ld	a2,72(s5)
    8000113c:	692c                	ld	a1,80(a0)
    8000113e:	050ab503          	ld	a0,80(s5)
    80001142:	f92ff0ef          	jal	800008d4 <uvmcopy>
    80001146:	06054463          	bltz	a0,800011ae <kfork+0x94>
    8000114a:	f04a                	sd	s2,32(sp)
    8000114c:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    8000114e:	048ab783          	ld	a5,72(s5)
    80001152:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001156:	058ab683          	ld	a3,88(s5)
    8000115a:	87b6                	mv	a5,a3
    8000115c:	058a3703          	ld	a4,88(s4)
    80001160:	12068693          	addi	a3,a3,288
    80001164:	6388                	ld	a0,0(a5)
    80001166:	678c                	ld	a1,8(a5)
    80001168:	6b90                	ld	a2,16(a5)
    8000116a:	e308                	sd	a0,0(a4)
    8000116c:	e70c                	sd	a1,8(a4)
    8000116e:	eb10                	sd	a2,16(a4)
    80001170:	6f90                	ld	a2,24(a5)
    80001172:	ef10                	sd	a2,24(a4)
    80001174:	02078793          	addi	a5,a5,32
    80001178:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    8000117c:	fed794e3          	bne	a5,a3,80001164 <kfork+0x4a>
  np->maskedSyscall = p->maskedSyscall;
    80001180:	168aa783          	lw	a5,360(s5)
    80001184:	16fa2423          	sw	a5,360(s4)
  strncpy (np->allowedPath, p->allowedPath, MAXPATH);
    80001188:	08000613          	li	a2,128
    8000118c:	16ca8593          	addi	a1,s5,364
    80001190:	16ca0513          	addi	a0,s4,364
    80001194:	8feff0ef          	jal	80000292 <strncpy>
  np->trapframe->a0 = 0;
    80001198:	058a3783          	ld	a5,88(s4)
    8000119c:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    800011a0:	0d0a8493          	addi	s1,s5,208
    800011a4:	0d0a0913          	addi	s2,s4,208
    800011a8:	150a8993          	addi	s3,s5,336
    800011ac:	a831                	j	800011c8 <kfork+0xae>
      freeproc (np);
    800011ae:	8552                	mv	a0,s4
    800011b0:	de9ff0ef          	jal	80000f98 <freeproc>
      release (&np->lock);
    800011b4:	8552                	mv	a0,s4
    800011b6:	0c7040ef          	jal	80005a7c <release>
      return -1;
    800011ba:	54fd                	li	s1,-1
    800011bc:	6a42                	ld	s4,16(sp)
    800011be:	a885                	j	8000122e <kfork+0x114>
  for (i = 0; i < NOFILE; i++)
    800011c0:	04a1                	addi	s1,s1,8
    800011c2:	0921                	addi	s2,s2,8
    800011c4:	01348963          	beq	s1,s3,800011d6 <kfork+0xbc>
    if (p->ofile[i])
    800011c8:	6088                	ld	a0,0(s1)
    800011ca:	d97d                	beqz	a0,800011c0 <kfork+0xa6>
      np->ofile[i] = filedup (p->ofile[i]);
    800011cc:	366020ef          	jal	80003532 <filedup>
    800011d0:	00a93023          	sd	a0,0(s2)
    800011d4:	b7f5                	j	800011c0 <kfork+0xa6>
  np->cwd = idup (p->cwd);
    800011d6:	150ab503          	ld	a0,336(s5)
    800011da:	538010ef          	jal	80002712 <idup>
    800011de:	14aa3823          	sd	a0,336(s4)
  safestrcpy (np->name, p->name, sizeof (p->name));
    800011e2:	4641                	li	a2,16
    800011e4:	158a8593          	addi	a1,s5,344
    800011e8:	158a0513          	addi	a0,s4,344
    800011ec:	8ecff0ef          	jal	800002d8 <safestrcpy>
  pid = np->pid;
    800011f0:	030a2483          	lw	s1,48(s4)
  release (&np->lock);
    800011f4:	8552                	mv	a0,s4
    800011f6:	087040ef          	jal	80005a7c <release>
  acquire (&wait_lock);
    800011fa:	00006517          	auipc	a0,0x6
    800011fe:	6ce50513          	addi	a0,a0,1742 # 800078c8 <wait_lock>
    80001202:	7e6040ef          	jal	800059e8 <acquire>
  np->parent = p;
    80001206:	035a3c23          	sd	s5,56(s4)
  release (&wait_lock);
    8000120a:	00006517          	auipc	a0,0x6
    8000120e:	6be50513          	addi	a0,a0,1726 # 800078c8 <wait_lock>
    80001212:	06b040ef          	jal	80005a7c <release>
  acquire (&np->lock);
    80001216:	8552                	mv	a0,s4
    80001218:	7d0040ef          	jal	800059e8 <acquire>
  np->state = RUNNABLE;
    8000121c:	478d                	li	a5,3
    8000121e:	00fa2c23          	sw	a5,24(s4)
  release (&np->lock);
    80001222:	8552                	mv	a0,s4
    80001224:	059040ef          	jal	80005a7c <release>
  return pid;
    80001228:	7902                	ld	s2,32(sp)
    8000122a:	69e2                	ld	s3,24(sp)
    8000122c:	6a42                	ld	s4,16(sp)
}
    8000122e:	8526                	mv	a0,s1
    80001230:	70e2                	ld	ra,56(sp)
    80001232:	7442                	ld	s0,48(sp)
    80001234:	74a2                	ld	s1,40(sp)
    80001236:	6aa2                	ld	s5,8(sp)
    80001238:	6121                	addi	sp,sp,64
    8000123a:	8082                	ret
      return -1;
    8000123c:	54fd                	li	s1,-1
    8000123e:	bfc5                	j	8000122e <kfork+0x114>

0000000080001240 <scheduler>:
{
    80001240:	715d                	addi	sp,sp,-80
    80001242:	e486                	sd	ra,72(sp)
    80001244:	e0a2                	sd	s0,64(sp)
    80001246:	fc26                	sd	s1,56(sp)
    80001248:	f84a                	sd	s2,48(sp)
    8000124a:	f44e                	sd	s3,40(sp)
    8000124c:	f052                	sd	s4,32(sp)
    8000124e:	ec56                	sd	s5,24(sp)
    80001250:	e85a                	sd	s6,16(sp)
    80001252:	e45e                	sd	s7,8(sp)
    80001254:	e062                	sd	s8,0(sp)
    80001256:	0880                	addi	s0,sp,80
    80001258:	8792                	mv	a5,tp
  int id = r_tp ();
    8000125a:	2781                	sext.w	a5,a5
  c->proc = 0;
    8000125c:	00779b13          	slli	s6,a5,0x7
    80001260:	00006717          	auipc	a4,0x6
    80001264:	65070713          	addi	a4,a4,1616 # 800078b0 <pid_lock>
    80001268:	975a                	add	a4,a4,s6
    8000126a:	02073823          	sd	zero,48(a4)
              swtch (&c->context, &p->context);
    8000126e:	00006717          	auipc	a4,0x6
    80001272:	67a70713          	addi	a4,a4,1658 # 800078e8 <cpus+0x8>
    80001276:	9b3a                	add	s6,s6,a4
              p->state = RUNNING;
    80001278:	4c11                	li	s8,4
              c->proc = p;
    8000127a:	079e                	slli	a5,a5,0x7
    8000127c:	00006a17          	auipc	s4,0x6
    80001280:	634a0a13          	addi	s4,s4,1588 # 800078b0 <pid_lock>
    80001284:	9a3e                	add	s4,s4,a5
              found = 1;
    80001286:	4b85                	li	s7,1
    80001288:	a83d                	j	800012c6 <scheduler+0x86>
          release (&p->lock);
    8000128a:	8526                	mv	a0,s1
    8000128c:	7f0040ef          	jal	80005a7c <release>
      for (p = proc; p < &proc[NPROC]; p++)
    80001290:	1f048493          	addi	s1,s1,496
    80001294:	03248563          	beq	s1,s2,800012be <scheduler+0x7e>
          acquire (&p->lock);
    80001298:	8526                	mv	a0,s1
    8000129a:	74e040ef          	jal	800059e8 <acquire>
          if (p->state == RUNNABLE)
    8000129e:	4c9c                	lw	a5,24(s1)
    800012a0:	ff3795e3          	bne	a5,s3,8000128a <scheduler+0x4a>
              p->state = RUNNING;
    800012a4:	0184ac23          	sw	s8,24(s1)
              c->proc = p;
    800012a8:	029a3823          	sd	s1,48(s4)
              swtch (&c->context, &p->context);
    800012ac:	06048593          	addi	a1,s1,96
    800012b0:	855a                	mv	a0,s6
    800012b2:	5ba000ef          	jal	8000186c <swtch>
              c->proc = 0;
    800012b6:	020a3823          	sd	zero,48(s4)
              found = 1;
    800012ba:	8ade                	mv	s5,s7
    800012bc:	b7f9                	j	8000128a <scheduler+0x4a>
      if (found == 0)
    800012be:	000a9463          	bnez	s5,800012c6 <scheduler+0x86>
          asm volatile ("wfi");
    800012c2:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800012c6:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800012ca:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800012ce:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800012d2:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800012d6:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800012d8:	10079073          	csrw	sstatus,a5
      int found = 0;
    800012dc:	4a81                	li	s5,0
      for (p = proc; p < &proc[NPROC]; p++)
    800012de:	00007497          	auipc	s1,0x7
    800012e2:	a0248493          	addi	s1,s1,-1534 # 80007ce0 <proc>
          if (p->state == RUNNABLE)
    800012e6:	498d                	li	s3,3
      for (p = proc; p < &proc[NPROC]; p++)
    800012e8:	0000e917          	auipc	s2,0xe
    800012ec:	5f890913          	addi	s2,s2,1528 # 8000f8e0 <tickslock>
    800012f0:	b765                	j	80001298 <scheduler+0x58>

00000000800012f2 <sched>:
{
    800012f2:	7179                	addi	sp,sp,-48
    800012f4:	f406                	sd	ra,40(sp)
    800012f6:	f022                	sd	s0,32(sp)
    800012f8:	ec26                	sd	s1,24(sp)
    800012fa:	e84a                	sd	s2,16(sp)
    800012fc:	e44e                	sd	s3,8(sp)
    800012fe:	1800                	addi	s0,sp,48
  struct proc *p = myproc ();
    80001300:	ac5ff0ef          	jal	80000dc4 <myproc>
    80001304:	84aa                	mv	s1,a0
  if (!holding (&p->lock))
    80001306:	672040ef          	jal	80005978 <holding>
    8000130a:	c935                	beqz	a0,8000137e <sched+0x8c>
  asm volatile("mv %0, tp" : "=r" (x) );
    8000130c:	8792                	mv	a5,tp
  if (mycpu ()->noff != 1)
    8000130e:	2781                	sext.w	a5,a5
    80001310:	079e                	slli	a5,a5,0x7
    80001312:	00006717          	auipc	a4,0x6
    80001316:	59e70713          	addi	a4,a4,1438 # 800078b0 <pid_lock>
    8000131a:	97ba                	add	a5,a5,a4
    8000131c:	0a87a703          	lw	a4,168(a5)
    80001320:	4785                	li	a5,1
    80001322:	06f71463          	bne	a4,a5,8000138a <sched+0x98>
  if (p->state == RUNNING)
    80001326:	4c98                	lw	a4,24(s1)
    80001328:	4791                	li	a5,4
    8000132a:	06f70663          	beq	a4,a5,80001396 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000132e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001332:	8b89                	andi	a5,a5,2
  if (intr_get ())
    80001334:	e7bd                	bnez	a5,800013a2 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001336:	8792                	mv	a5,tp
  intena = mycpu ()->intena;
    80001338:	00006917          	auipc	s2,0x6
    8000133c:	57890913          	addi	s2,s2,1400 # 800078b0 <pid_lock>
    80001340:	2781                	sext.w	a5,a5
    80001342:	079e                	slli	a5,a5,0x7
    80001344:	97ca                	add	a5,a5,s2
    80001346:	0ac7a983          	lw	s3,172(a5)
    8000134a:	8792                	mv	a5,tp
  swtch (&p->context, &mycpu ()->context);
    8000134c:	2781                	sext.w	a5,a5
    8000134e:	079e                	slli	a5,a5,0x7
    80001350:	07a1                	addi	a5,a5,8
    80001352:	00006597          	auipc	a1,0x6
    80001356:	58e58593          	addi	a1,a1,1422 # 800078e0 <cpus>
    8000135a:	95be                	add	a1,a1,a5
    8000135c:	06048513          	addi	a0,s1,96
    80001360:	50c000ef          	jal	8000186c <swtch>
    80001364:	8792                	mv	a5,tp
  mycpu ()->intena = intena;
    80001366:	2781                	sext.w	a5,a5
    80001368:	079e                	slli	a5,a5,0x7
    8000136a:	993e                	add	s2,s2,a5
    8000136c:	0b392623          	sw	s3,172(s2)
}
    80001370:	70a2                	ld	ra,40(sp)
    80001372:	7402                	ld	s0,32(sp)
    80001374:	64e2                	ld	s1,24(sp)
    80001376:	6942                	ld	s2,16(sp)
    80001378:	69a2                	ld	s3,8(sp)
    8000137a:	6145                	addi	sp,sp,48
    8000137c:	8082                	ret
    panic ("sched p->lock");
    8000137e:	00006517          	auipc	a0,0x6
    80001382:	dd250513          	addi	a0,a0,-558 # 80007150 <etext+0x150>
    80001386:	3a0040ef          	jal	80005726 <panic>
    panic ("sched locks");
    8000138a:	00006517          	auipc	a0,0x6
    8000138e:	dd650513          	addi	a0,a0,-554 # 80007160 <etext+0x160>
    80001392:	394040ef          	jal	80005726 <panic>
    panic ("sched RUNNING");
    80001396:	00006517          	auipc	a0,0x6
    8000139a:	dda50513          	addi	a0,a0,-550 # 80007170 <etext+0x170>
    8000139e:	388040ef          	jal	80005726 <panic>
    panic ("sched interruptible");
    800013a2:	00006517          	auipc	a0,0x6
    800013a6:	dde50513          	addi	a0,a0,-546 # 80007180 <etext+0x180>
    800013aa:	37c040ef          	jal	80005726 <panic>

00000000800013ae <yield>:
{
    800013ae:	1101                	addi	sp,sp,-32
    800013b0:	ec06                	sd	ra,24(sp)
    800013b2:	e822                	sd	s0,16(sp)
    800013b4:	e426                	sd	s1,8(sp)
    800013b6:	1000                	addi	s0,sp,32
  struct proc *p = myproc ();
    800013b8:	a0dff0ef          	jal	80000dc4 <myproc>
    800013bc:	84aa                	mv	s1,a0
  acquire (&p->lock);
    800013be:	62a040ef          	jal	800059e8 <acquire>
  p->state = RUNNABLE;
    800013c2:	478d                	li	a5,3
    800013c4:	cc9c                	sw	a5,24(s1)
  sched ();
    800013c6:	f2dff0ef          	jal	800012f2 <sched>
  release (&p->lock);
    800013ca:	8526                	mv	a0,s1
    800013cc:	6b0040ef          	jal	80005a7c <release>
}
    800013d0:	60e2                	ld	ra,24(sp)
    800013d2:	6442                	ld	s0,16(sp)
    800013d4:	64a2                	ld	s1,8(sp)
    800013d6:	6105                	addi	sp,sp,32
    800013d8:	8082                	ret

00000000800013da <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep (void *chan, struct spinlock *lk)
{
    800013da:	7179                	addi	sp,sp,-48
    800013dc:	f406                	sd	ra,40(sp)
    800013de:	f022                	sd	s0,32(sp)
    800013e0:	ec26                	sd	s1,24(sp)
    800013e2:	e84a                	sd	s2,16(sp)
    800013e4:	e44e                	sd	s3,8(sp)
    800013e6:	1800                	addi	s0,sp,48
    800013e8:	89aa                	mv	s3,a0
    800013ea:	892e                	mv	s2,a1
  struct proc *p = myproc ();
    800013ec:	9d9ff0ef          	jal	80000dc4 <myproc>
    800013f0:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire (&p->lock); // DOC: sleeplock1
    800013f2:	5f6040ef          	jal	800059e8 <acquire>
  release (lk);
    800013f6:	854a                	mv	a0,s2
    800013f8:	684040ef          	jal	80005a7c <release>

  // Go to sleep.
  p->chan = chan;
    800013fc:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80001400:	4789                	li	a5,2
    80001402:	cc9c                	sw	a5,24(s1)

  sched ();
    80001404:	eefff0ef          	jal	800012f2 <sched>

  // Tidy up.
  p->chan = 0;
    80001408:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release (&p->lock);
    8000140c:	8526                	mv	a0,s1
    8000140e:	66e040ef          	jal	80005a7c <release>
  acquire (lk);
    80001412:	854a                	mv	a0,s2
    80001414:	5d4040ef          	jal	800059e8 <acquire>
}
    80001418:	70a2                	ld	ra,40(sp)
    8000141a:	7402                	ld	s0,32(sp)
    8000141c:	64e2                	ld	s1,24(sp)
    8000141e:	6942                	ld	s2,16(sp)
    80001420:	69a2                	ld	s3,8(sp)
    80001422:	6145                	addi	sp,sp,48
    80001424:	8082                	ret

0000000080001426 <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup (void *chan)
{
    80001426:	7139                	addi	sp,sp,-64
    80001428:	fc06                	sd	ra,56(sp)
    8000142a:	f822                	sd	s0,48(sp)
    8000142c:	f426                	sd	s1,40(sp)
    8000142e:	f04a                	sd	s2,32(sp)
    80001430:	ec4e                	sd	s3,24(sp)
    80001432:	e852                	sd	s4,16(sp)
    80001434:	e456                	sd	s5,8(sp)
    80001436:	0080                	addi	s0,sp,64
    80001438:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++)
    8000143a:	00007497          	auipc	s1,0x7
    8000143e:	8a648493          	addi	s1,s1,-1882 # 80007ce0 <proc>
    {
      if (p != myproc ())
        {
          acquire (&p->lock);
          if (p->state == SLEEPING && p->chan == chan)
    80001442:	4989                	li	s3,2
            {
              p->state = RUNNABLE;
    80001444:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++)
    80001446:	0000e917          	auipc	s2,0xe
    8000144a:	49a90913          	addi	s2,s2,1178 # 8000f8e0 <tickslock>
    8000144e:	a801                	j	8000145e <wakeup+0x38>
            }
          release (&p->lock);
    80001450:	8526                	mv	a0,s1
    80001452:	62a040ef          	jal	80005a7c <release>
  for (p = proc; p < &proc[NPROC]; p++)
    80001456:	1f048493          	addi	s1,s1,496
    8000145a:	03248263          	beq	s1,s2,8000147e <wakeup+0x58>
      if (p != myproc ())
    8000145e:	967ff0ef          	jal	80000dc4 <myproc>
    80001462:	fe950ae3          	beq	a0,s1,80001456 <wakeup+0x30>
          acquire (&p->lock);
    80001466:	8526                	mv	a0,s1
    80001468:	580040ef          	jal	800059e8 <acquire>
          if (p->state == SLEEPING && p->chan == chan)
    8000146c:	4c9c                	lw	a5,24(s1)
    8000146e:	ff3791e3          	bne	a5,s3,80001450 <wakeup+0x2a>
    80001472:	709c                	ld	a5,32(s1)
    80001474:	fd479ee3          	bne	a5,s4,80001450 <wakeup+0x2a>
              p->state = RUNNABLE;
    80001478:	0154ac23          	sw	s5,24(s1)
    8000147c:	bfd1                	j	80001450 <wakeup+0x2a>
        }
    }
}
    8000147e:	70e2                	ld	ra,56(sp)
    80001480:	7442                	ld	s0,48(sp)
    80001482:	74a2                	ld	s1,40(sp)
    80001484:	7902                	ld	s2,32(sp)
    80001486:	69e2                	ld	s3,24(sp)
    80001488:	6a42                	ld	s4,16(sp)
    8000148a:	6aa2                	ld	s5,8(sp)
    8000148c:	6121                	addi	sp,sp,64
    8000148e:	8082                	ret

0000000080001490 <reparent>:
{
    80001490:	7179                	addi	sp,sp,-48
    80001492:	f406                	sd	ra,40(sp)
    80001494:	f022                	sd	s0,32(sp)
    80001496:	ec26                	sd	s1,24(sp)
    80001498:	e84a                	sd	s2,16(sp)
    8000149a:	e44e                	sd	s3,8(sp)
    8000149c:	e052                	sd	s4,0(sp)
    8000149e:	1800                	addi	s0,sp,48
    800014a0:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++)
    800014a2:	00007497          	auipc	s1,0x7
    800014a6:	83e48493          	addi	s1,s1,-1986 # 80007ce0 <proc>
          pp->parent = initproc;
    800014aa:	00006a17          	auipc	s4,0x6
    800014ae:	3c6a0a13          	addi	s4,s4,966 # 80007870 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++)
    800014b2:	0000e997          	auipc	s3,0xe
    800014b6:	42e98993          	addi	s3,s3,1070 # 8000f8e0 <tickslock>
    800014ba:	a029                	j	800014c4 <reparent+0x34>
    800014bc:	1f048493          	addi	s1,s1,496
    800014c0:	01348b63          	beq	s1,s3,800014d6 <reparent+0x46>
      if (pp->parent == p)
    800014c4:	7c9c                	ld	a5,56(s1)
    800014c6:	ff279be3          	bne	a5,s2,800014bc <reparent+0x2c>
          pp->parent = initproc;
    800014ca:	000a3503          	ld	a0,0(s4)
    800014ce:	fc88                	sd	a0,56(s1)
          wakeup (initproc);
    800014d0:	f57ff0ef          	jal	80001426 <wakeup>
    800014d4:	b7e5                	j	800014bc <reparent+0x2c>
}
    800014d6:	70a2                	ld	ra,40(sp)
    800014d8:	7402                	ld	s0,32(sp)
    800014da:	64e2                	ld	s1,24(sp)
    800014dc:	6942                	ld	s2,16(sp)
    800014de:	69a2                	ld	s3,8(sp)
    800014e0:	6a02                	ld	s4,0(sp)
    800014e2:	6145                	addi	sp,sp,48
    800014e4:	8082                	ret

00000000800014e6 <kexit>:
{
    800014e6:	7179                	addi	sp,sp,-48
    800014e8:	f406                	sd	ra,40(sp)
    800014ea:	f022                	sd	s0,32(sp)
    800014ec:	ec26                	sd	s1,24(sp)
    800014ee:	e84a                	sd	s2,16(sp)
    800014f0:	e44e                	sd	s3,8(sp)
    800014f2:	e052                	sd	s4,0(sp)
    800014f4:	1800                	addi	s0,sp,48
    800014f6:	8a2a                	mv	s4,a0
  struct proc *p = myproc ();
    800014f8:	8cdff0ef          	jal	80000dc4 <myproc>
    800014fc:	89aa                	mv	s3,a0
  if (p == initproc)
    800014fe:	00006797          	auipc	a5,0x6
    80001502:	3727b783          	ld	a5,882(a5) # 80007870 <initproc>
    80001506:	0d050493          	addi	s1,a0,208
    8000150a:	15050913          	addi	s2,a0,336
    8000150e:	00a79b63          	bne	a5,a0,80001524 <kexit+0x3e>
    panic ("init exiting");
    80001512:	00006517          	auipc	a0,0x6
    80001516:	c8650513          	addi	a0,a0,-890 # 80007198 <etext+0x198>
    8000151a:	20c040ef          	jal	80005726 <panic>
  for (int fd = 0; fd < NOFILE; fd++)
    8000151e:	04a1                	addi	s1,s1,8
    80001520:	01248963          	beq	s1,s2,80001532 <kexit+0x4c>
      if (p->ofile[fd])
    80001524:	6088                	ld	a0,0(s1)
    80001526:	dd65                	beqz	a0,8000151e <kexit+0x38>
          fileclose (f);
    80001528:	050020ef          	jal	80003578 <fileclose>
          p->ofile[fd] = 0;
    8000152c:	0004b023          	sd	zero,0(s1)
    80001530:	b7fd                	j	8000151e <kexit+0x38>
  begin_op ();
    80001532:	423010ef          	jal	80003154 <begin_op>
  iput (p->cwd);
    80001536:	1509b503          	ld	a0,336(s3)
    8000153a:	390010ef          	jal	800028ca <iput>
  end_op ();
    8000153e:	487010ef          	jal	800031c4 <end_op>
  p->cwd = 0;
    80001542:	1409b823          	sd	zero,336(s3)
  acquire (&wait_lock);
    80001546:	00006517          	auipc	a0,0x6
    8000154a:	38250513          	addi	a0,a0,898 # 800078c8 <wait_lock>
    8000154e:	49a040ef          	jal	800059e8 <acquire>
  reparent (p);
    80001552:	854e                	mv	a0,s3
    80001554:	f3dff0ef          	jal	80001490 <reparent>
  wakeup (p->parent);
    80001558:	0389b503          	ld	a0,56(s3)
    8000155c:	ecbff0ef          	jal	80001426 <wakeup>
  acquire (&p->lock);
    80001560:	854e                	mv	a0,s3
    80001562:	486040ef          	jal	800059e8 <acquire>
  p->xstate = status;
    80001566:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    8000156a:	4795                	li	a5,5
    8000156c:	00f9ac23          	sw	a5,24(s3)
  release (&wait_lock);
    80001570:	00006517          	auipc	a0,0x6
    80001574:	35850513          	addi	a0,a0,856 # 800078c8 <wait_lock>
    80001578:	504040ef          	jal	80005a7c <release>
  sched ();
    8000157c:	d77ff0ef          	jal	800012f2 <sched>
  panic ("zombie exit");
    80001580:	00006517          	auipc	a0,0x6
    80001584:	c2850513          	addi	a0,a0,-984 # 800071a8 <etext+0x1a8>
    80001588:	19e040ef          	jal	80005726 <panic>

000000008000158c <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill (int pid)
{
    8000158c:	7179                	addi	sp,sp,-48
    8000158e:	f406                	sd	ra,40(sp)
    80001590:	f022                	sd	s0,32(sp)
    80001592:	ec26                	sd	s1,24(sp)
    80001594:	e84a                	sd	s2,16(sp)
    80001596:	e44e                	sd	s3,8(sp)
    80001598:	1800                	addi	s0,sp,48
    8000159a:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++)
    8000159c:	00006497          	auipc	s1,0x6
    800015a0:	74448493          	addi	s1,s1,1860 # 80007ce0 <proc>
    800015a4:	0000e997          	auipc	s3,0xe
    800015a8:	33c98993          	addi	s3,s3,828 # 8000f8e0 <tickslock>
    {
      acquire (&p->lock);
    800015ac:	8526                	mv	a0,s1
    800015ae:	43a040ef          	jal	800059e8 <acquire>
      if (p->pid == pid)
    800015b2:	589c                	lw	a5,48(s1)
    800015b4:	01278b63          	beq	a5,s2,800015ca <kkill+0x3e>
              p->state = RUNNABLE;
            }
          release (&p->lock);
          return 0;
        }
      release (&p->lock);
    800015b8:	8526                	mv	a0,s1
    800015ba:	4c2040ef          	jal	80005a7c <release>
  for (p = proc; p < &proc[NPROC]; p++)
    800015be:	1f048493          	addi	s1,s1,496
    800015c2:	ff3495e3          	bne	s1,s3,800015ac <kkill+0x20>
    }
  return -1;
    800015c6:	557d                	li	a0,-1
    800015c8:	a819                	j	800015de <kkill+0x52>
          p->killed = 1;
    800015ca:	4785                	li	a5,1
    800015cc:	d49c                	sw	a5,40(s1)
          if (p->state == SLEEPING)
    800015ce:	4c98                	lw	a4,24(s1)
    800015d0:	4789                	li	a5,2
    800015d2:	00f70d63          	beq	a4,a5,800015ec <kkill+0x60>
          release (&p->lock);
    800015d6:	8526                	mv	a0,s1
    800015d8:	4a4040ef          	jal	80005a7c <release>
          return 0;
    800015dc:	4501                	li	a0,0
}
    800015de:	70a2                	ld	ra,40(sp)
    800015e0:	7402                	ld	s0,32(sp)
    800015e2:	64e2                	ld	s1,24(sp)
    800015e4:	6942                	ld	s2,16(sp)
    800015e6:	69a2                	ld	s3,8(sp)
    800015e8:	6145                	addi	sp,sp,48
    800015ea:	8082                	ret
              p->state = RUNNABLE;
    800015ec:	478d                	li	a5,3
    800015ee:	cc9c                	sw	a5,24(s1)
    800015f0:	b7dd                	j	800015d6 <kkill+0x4a>

00000000800015f2 <setkilled>:

void
setkilled (struct proc *p)
{
    800015f2:	1101                	addi	sp,sp,-32
    800015f4:	ec06                	sd	ra,24(sp)
    800015f6:	e822                	sd	s0,16(sp)
    800015f8:	e426                	sd	s1,8(sp)
    800015fa:	1000                	addi	s0,sp,32
    800015fc:	84aa                	mv	s1,a0
  acquire (&p->lock);
    800015fe:	3ea040ef          	jal	800059e8 <acquire>
  p->killed = 1;
    80001602:	4785                	li	a5,1
    80001604:	d49c                	sw	a5,40(s1)
  release (&p->lock);
    80001606:	8526                	mv	a0,s1
    80001608:	474040ef          	jal	80005a7c <release>
}
    8000160c:	60e2                	ld	ra,24(sp)
    8000160e:	6442                	ld	s0,16(sp)
    80001610:	64a2                	ld	s1,8(sp)
    80001612:	6105                	addi	sp,sp,32
    80001614:	8082                	ret

0000000080001616 <killed>:

int
killed (struct proc *p)
{
    80001616:	1101                	addi	sp,sp,-32
    80001618:	ec06                	sd	ra,24(sp)
    8000161a:	e822                	sd	s0,16(sp)
    8000161c:	e426                	sd	s1,8(sp)
    8000161e:	e04a                	sd	s2,0(sp)
    80001620:	1000                	addi	s0,sp,32
    80001622:	84aa                	mv	s1,a0
  int k;

  acquire (&p->lock);
    80001624:	3c4040ef          	jal	800059e8 <acquire>
  k = p->killed;
    80001628:	549c                	lw	a5,40(s1)
    8000162a:	893e                	mv	s2,a5
  release (&p->lock);
    8000162c:	8526                	mv	a0,s1
    8000162e:	44e040ef          	jal	80005a7c <release>
  return k;
}
    80001632:	854a                	mv	a0,s2
    80001634:	60e2                	ld	ra,24(sp)
    80001636:	6442                	ld	s0,16(sp)
    80001638:	64a2                	ld	s1,8(sp)
    8000163a:	6902                	ld	s2,0(sp)
    8000163c:	6105                	addi	sp,sp,32
    8000163e:	8082                	ret

0000000080001640 <kwait>:
{
    80001640:	715d                	addi	sp,sp,-80
    80001642:	e486                	sd	ra,72(sp)
    80001644:	e0a2                	sd	s0,64(sp)
    80001646:	fc26                	sd	s1,56(sp)
    80001648:	f84a                	sd	s2,48(sp)
    8000164a:	f44e                	sd	s3,40(sp)
    8000164c:	f052                	sd	s4,32(sp)
    8000164e:	ec56                	sd	s5,24(sp)
    80001650:	e85a                	sd	s6,16(sp)
    80001652:	e45e                	sd	s7,8(sp)
    80001654:	0880                	addi	s0,sp,80
    80001656:	8baa                	mv	s7,a0
  struct proc *p = myproc ();
    80001658:	f6cff0ef          	jal	80000dc4 <myproc>
    8000165c:	892a                	mv	s2,a0
  acquire (&wait_lock);
    8000165e:	00006517          	auipc	a0,0x6
    80001662:	26a50513          	addi	a0,a0,618 # 800078c8 <wait_lock>
    80001666:	382040ef          	jal	800059e8 <acquire>
              if (pp->state == ZOMBIE)
    8000166a:	4a15                	li	s4,5
              havekids = 1;
    8000166c:	4a85                	li	s5,1
      for (pp = proc; pp < &proc[NPROC]; pp++)
    8000166e:	0000e997          	auipc	s3,0xe
    80001672:	27298993          	addi	s3,s3,626 # 8000f8e0 <tickslock>
      sleep (p, &wait_lock); // DOC: wait-sleep
    80001676:	00006b17          	auipc	s6,0x6
    8000167a:	252b0b13          	addi	s6,s6,594 # 800078c8 <wait_lock>
    8000167e:	a869                	j	80001718 <kwait+0xd8>
                  pid = pp->pid;
    80001680:	0304a983          	lw	s3,48(s1)
                  if (addr != 0
    80001684:	000b8c63          	beqz	s7,8000169c <kwait+0x5c>
                      && copyout (p->pagetable, addr, (char *)&pp->xstate,
    80001688:	4691                	li	a3,4
    8000168a:	02c48613          	addi	a2,s1,44
    8000168e:	85de                	mv	a1,s7
    80001690:	05093503          	ld	a0,80(s2)
    80001694:	c60ff0ef          	jal	80000af4 <copyout>
    80001698:	02054a63          	bltz	a0,800016cc <kwait+0x8c>
                  freeproc (pp);
    8000169c:	8526                	mv	a0,s1
    8000169e:	8fbff0ef          	jal	80000f98 <freeproc>
                  release (&pp->lock);
    800016a2:	8526                	mv	a0,s1
    800016a4:	3d8040ef          	jal	80005a7c <release>
                  release (&wait_lock);
    800016a8:	00006517          	auipc	a0,0x6
    800016ac:	22050513          	addi	a0,a0,544 # 800078c8 <wait_lock>
    800016b0:	3cc040ef          	jal	80005a7c <release>
}
    800016b4:	854e                	mv	a0,s3
    800016b6:	60a6                	ld	ra,72(sp)
    800016b8:	6406                	ld	s0,64(sp)
    800016ba:	74e2                	ld	s1,56(sp)
    800016bc:	7942                	ld	s2,48(sp)
    800016be:	79a2                	ld	s3,40(sp)
    800016c0:	7a02                	ld	s4,32(sp)
    800016c2:	6ae2                	ld	s5,24(sp)
    800016c4:	6b42                	ld	s6,16(sp)
    800016c6:	6ba2                	ld	s7,8(sp)
    800016c8:	6161                	addi	sp,sp,80
    800016ca:	8082                	ret
                      release (&pp->lock);
    800016cc:	8526                	mv	a0,s1
    800016ce:	3ae040ef          	jal	80005a7c <release>
                      release (&wait_lock);
    800016d2:	00006517          	auipc	a0,0x6
    800016d6:	1f650513          	addi	a0,a0,502 # 800078c8 <wait_lock>
    800016da:	3a2040ef          	jal	80005a7c <release>
                      return -1;
    800016de:	59fd                	li	s3,-1
    800016e0:	bfd1                	j	800016b4 <kwait+0x74>
      for (pp = proc; pp < &proc[NPROC]; pp++)
    800016e2:	1f048493          	addi	s1,s1,496
    800016e6:	03348063          	beq	s1,s3,80001706 <kwait+0xc6>
          if (pp->parent == p)
    800016ea:	7c9c                	ld	a5,56(s1)
    800016ec:	ff279be3          	bne	a5,s2,800016e2 <kwait+0xa2>
              acquire (&pp->lock);
    800016f0:	8526                	mv	a0,s1
    800016f2:	2f6040ef          	jal	800059e8 <acquire>
              if (pp->state == ZOMBIE)
    800016f6:	4c9c                	lw	a5,24(s1)
    800016f8:	f94784e3          	beq	a5,s4,80001680 <kwait+0x40>
              release (&pp->lock);
    800016fc:	8526                	mv	a0,s1
    800016fe:	37e040ef          	jal	80005a7c <release>
              havekids = 1;
    80001702:	8756                	mv	a4,s5
    80001704:	bff9                	j	800016e2 <kwait+0xa2>
      if (!havekids || killed (p))
    80001706:	cf19                	beqz	a4,80001724 <kwait+0xe4>
    80001708:	854a                	mv	a0,s2
    8000170a:	f0dff0ef          	jal	80001616 <killed>
    8000170e:	e919                	bnez	a0,80001724 <kwait+0xe4>
      sleep (p, &wait_lock); // DOC: wait-sleep
    80001710:	85da                	mv	a1,s6
    80001712:	854a                	mv	a0,s2
    80001714:	cc7ff0ef          	jal	800013da <sleep>
      havekids = 0;
    80001718:	4701                	li	a4,0
      for (pp = proc; pp < &proc[NPROC]; pp++)
    8000171a:	00006497          	auipc	s1,0x6
    8000171e:	5c648493          	addi	s1,s1,1478 # 80007ce0 <proc>
    80001722:	b7e1                	j	800016ea <kwait+0xaa>
          release (&wait_lock);
    80001724:	00006517          	auipc	a0,0x6
    80001728:	1a450513          	addi	a0,a0,420 # 800078c8 <wait_lock>
    8000172c:	350040ef          	jal	80005a7c <release>
          return -1;
    80001730:	59fd                	li	s3,-1
    80001732:	b749                	j	800016b4 <kwait+0x74>

0000000080001734 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout (int user_dst, uint64 dst, void *src, uint64 len)
{
    80001734:	7179                	addi	sp,sp,-48
    80001736:	f406                	sd	ra,40(sp)
    80001738:	f022                	sd	s0,32(sp)
    8000173a:	ec26                	sd	s1,24(sp)
    8000173c:	e84a                	sd	s2,16(sp)
    8000173e:	e44e                	sd	s3,8(sp)
    80001740:	e052                	sd	s4,0(sp)
    80001742:	1800                	addi	s0,sp,48
    80001744:	84aa                	mv	s1,a0
    80001746:	8a2e                	mv	s4,a1
    80001748:	89b2                	mv	s3,a2
    8000174a:	8936                	mv	s2,a3
  struct proc *p = myproc ();
    8000174c:	e78ff0ef          	jal	80000dc4 <myproc>
  if (user_dst)
    80001750:	cc99                	beqz	s1,8000176e <either_copyout+0x3a>
    {
      return copyout (p->pagetable, dst, src, len);
    80001752:	86ca                	mv	a3,s2
    80001754:	864e                	mv	a2,s3
    80001756:	85d2                	mv	a1,s4
    80001758:	6928                	ld	a0,80(a0)
    8000175a:	b9aff0ef          	jal	80000af4 <copyout>
  else
    {
      memmove ((char *)dst, src, len);
      return 0;
    }
}
    8000175e:	70a2                	ld	ra,40(sp)
    80001760:	7402                	ld	s0,32(sp)
    80001762:	64e2                	ld	s1,24(sp)
    80001764:	6942                	ld	s2,16(sp)
    80001766:	69a2                	ld	s3,8(sp)
    80001768:	6a02                	ld	s4,0(sp)
    8000176a:	6145                	addi	sp,sp,48
    8000176c:	8082                	ret
      memmove ((char *)dst, src, len);
    8000176e:	0009061b          	sext.w	a2,s2
    80001772:	85ce                	mv	a1,s3
    80001774:	8552                	mv	a0,s4
    80001776:	a6ffe0ef          	jal	800001e4 <memmove>
      return 0;
    8000177a:	8526                	mv	a0,s1
    8000177c:	b7cd                	j	8000175e <either_copyout+0x2a>

000000008000177e <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin (void *dst, int user_src, uint64 src, uint64 len)
{
    8000177e:	7179                	addi	sp,sp,-48
    80001780:	f406                	sd	ra,40(sp)
    80001782:	f022                	sd	s0,32(sp)
    80001784:	ec26                	sd	s1,24(sp)
    80001786:	e84a                	sd	s2,16(sp)
    80001788:	e44e                	sd	s3,8(sp)
    8000178a:	e052                	sd	s4,0(sp)
    8000178c:	1800                	addi	s0,sp,48
    8000178e:	8a2a                	mv	s4,a0
    80001790:	84ae                	mv	s1,a1
    80001792:	89b2                	mv	s3,a2
    80001794:	8936                	mv	s2,a3
  struct proc *p = myproc ();
    80001796:	e2eff0ef          	jal	80000dc4 <myproc>
  if (user_src)
    8000179a:	cc99                	beqz	s1,800017b8 <either_copyin+0x3a>
    {
      return copyin (p->pagetable, dst, src, len);
    8000179c:	86ca                	mv	a3,s2
    8000179e:	864e                	mv	a2,s3
    800017a0:	85d2                	mv	a1,s4
    800017a2:	6928                	ld	a0,80(a0)
    800017a4:	c14ff0ef          	jal	80000bb8 <copyin>
  else
    {
      memmove (dst, (char *)src, len);
      return 0;
    }
}
    800017a8:	70a2                	ld	ra,40(sp)
    800017aa:	7402                	ld	s0,32(sp)
    800017ac:	64e2                	ld	s1,24(sp)
    800017ae:	6942                	ld	s2,16(sp)
    800017b0:	69a2                	ld	s3,8(sp)
    800017b2:	6a02                	ld	s4,0(sp)
    800017b4:	6145                	addi	sp,sp,48
    800017b6:	8082                	ret
      memmove (dst, (char *)src, len);
    800017b8:	0009061b          	sext.w	a2,s2
    800017bc:	85ce                	mv	a1,s3
    800017be:	8552                	mv	a0,s4
    800017c0:	a25fe0ef          	jal	800001e4 <memmove>
      return 0;
    800017c4:	8526                	mv	a0,s1
    800017c6:	b7cd                	j	800017a8 <either_copyin+0x2a>

00000000800017c8 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump (void)
{
    800017c8:	715d                	addi	sp,sp,-80
    800017ca:	e486                	sd	ra,72(sp)
    800017cc:	e0a2                	sd	s0,64(sp)
    800017ce:	fc26                	sd	s1,56(sp)
    800017d0:	f84a                	sd	s2,48(sp)
    800017d2:	f44e                	sd	s3,40(sp)
    800017d4:	f052                	sd	s4,32(sp)
    800017d6:	ec56                	sd	s5,24(sp)
    800017d8:	e85a                	sd	s6,16(sp)
    800017da:	e45e                	sd	s7,8(sp)
    800017dc:	0880                	addi	s0,sp,80
      = { [UNUSED] "unused",   [USED] "used",      [SLEEPING] "sleep ",
          [RUNNABLE] "runble", [RUNNING] "run   ", [ZOMBIE] "zombie" };
  struct proc *p;
  char *state;

  printf ("\n");
    800017de:	00006517          	auipc	a0,0x6
    800017e2:	83a50513          	addi	a0,a0,-1990 # 80007018 <etext+0x18>
    800017e6:	417030ef          	jal	800053fc <printf>
  for (p = proc; p < &proc[NPROC]; p++)
    800017ea:	00006497          	auipc	s1,0x6
    800017ee:	64e48493          	addi	s1,s1,1614 # 80007e38 <proc+0x158>
    800017f2:	0000e917          	auipc	s2,0xe
    800017f6:	24690913          	addi	s2,s2,582 # 8000fa38 <bcache+0x140>
    {
      if (p->state == UNUSED)
        continue;
      if (p->state >= 0 && p->state < NELEM (states) && states[p->state])
    800017fa:	4b15                	li	s6,5
        state = states[p->state];
      else
        state = "???";
    800017fc:	00006997          	auipc	s3,0x6
    80001800:	9bc98993          	addi	s3,s3,-1604 # 800071b8 <etext+0x1b8>
      printf ("%d %s %s", p->pid, state, p->name);
    80001804:	00006a97          	auipc	s5,0x6
    80001808:	9bca8a93          	addi	s5,s5,-1604 # 800071c0 <etext+0x1c0>
      printf ("\n");
    8000180c:	00006a17          	auipc	s4,0x6
    80001810:	80ca0a13          	addi	s4,s4,-2036 # 80007018 <etext+0x18>
      if (p->state >= 0 && p->state < NELEM (states) && states[p->state])
    80001814:	00006b97          	auipc	s7,0x6
    80001818:	f14b8b93          	addi	s7,s7,-236 # 80007728 <states.0>
    8000181c:	a829                	j	80001836 <procdump+0x6e>
      printf ("%d %s %s", p->pid, state, p->name);
    8000181e:	ed86a583          	lw	a1,-296(a3)
    80001822:	8556                	mv	a0,s5
    80001824:	3d9030ef          	jal	800053fc <printf>
      printf ("\n");
    80001828:	8552                	mv	a0,s4
    8000182a:	3d3030ef          	jal	800053fc <printf>
  for (p = proc; p < &proc[NPROC]; p++)
    8000182e:	1f048493          	addi	s1,s1,496
    80001832:	03248263          	beq	s1,s2,80001856 <procdump+0x8e>
      if (p->state == UNUSED)
    80001836:	86a6                	mv	a3,s1
    80001838:	ec04a783          	lw	a5,-320(s1)
    8000183c:	dbed                	beqz	a5,8000182e <procdump+0x66>
        state = "???";
    8000183e:	864e                	mv	a2,s3
      if (p->state >= 0 && p->state < NELEM (states) && states[p->state])
    80001840:	fcfb6fe3          	bltu	s6,a5,8000181e <procdump+0x56>
    80001844:	02079713          	slli	a4,a5,0x20
    80001848:	01d75793          	srli	a5,a4,0x1d
    8000184c:	97de                	add	a5,a5,s7
    8000184e:	6390                	ld	a2,0(a5)
    80001850:	f679                	bnez	a2,8000181e <procdump+0x56>
        state = "???";
    80001852:	864e                	mv	a2,s3
    80001854:	b7e9                	j	8000181e <procdump+0x56>
    }
}
    80001856:	60a6                	ld	ra,72(sp)
    80001858:	6406                	ld	s0,64(sp)
    8000185a:	74e2                	ld	s1,56(sp)
    8000185c:	7942                	ld	s2,48(sp)
    8000185e:	79a2                	ld	s3,40(sp)
    80001860:	7a02                	ld	s4,32(sp)
    80001862:	6ae2                	ld	s5,24(sp)
    80001864:	6b42                	ld	s6,16(sp)
    80001866:	6ba2                	ld	s7,8(sp)
    80001868:	6161                	addi	sp,sp,80
    8000186a:	8082                	ret

000000008000186c <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    8000186c:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80001870:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80001874:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80001876:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80001878:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    8000187c:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80001880:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    80001884:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80001888:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    8000188c:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80001890:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80001894:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80001898:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    8000189c:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800018a0:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800018a4:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800018a8:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800018aa:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800018ac:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800018b0:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800018b4:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800018b8:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800018bc:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800018c0:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800018c4:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800018c8:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800018cc:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800018d0:	0685bd83          	ld	s11,104(a1)
        
        ret
    800018d4:	8082                	ret

00000000800018d6 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800018d6:	1141                	addi	sp,sp,-16
    800018d8:	e406                	sd	ra,8(sp)
    800018da:	e022                	sd	s0,0(sp)
    800018dc:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800018de:	00006597          	auipc	a1,0x6
    800018e2:	92258593          	addi	a1,a1,-1758 # 80007200 <etext+0x200>
    800018e6:	0000e517          	auipc	a0,0xe
    800018ea:	ffa50513          	addi	a0,a0,-6 # 8000f8e0 <tickslock>
    800018ee:	070040ef          	jal	8000595e <initlock>
}
    800018f2:	60a2                	ld	ra,8(sp)
    800018f4:	6402                	ld	s0,0(sp)
    800018f6:	0141                	addi	sp,sp,16
    800018f8:	8082                	ret

00000000800018fa <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800018fa:	1141                	addi	sp,sp,-16
    800018fc:	e406                	sd	ra,8(sp)
    800018fe:	e022                	sd	s0,0(sp)
    80001900:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001902:	00003797          	auipc	a5,0x3
    80001906:	02e78793          	addi	a5,a5,46 # 80004930 <kernelvec>
    8000190a:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    8000190e:	60a2                	ld	ra,8(sp)
    80001910:	6402                	ld	s0,0(sp)
    80001912:	0141                	addi	sp,sp,16
    80001914:	8082                	ret

0000000080001916 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80001916:	1141                	addi	sp,sp,-16
    80001918:	e406                	sd	ra,8(sp)
    8000191a:	e022                	sd	s0,0(sp)
    8000191c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000191e:	ca6ff0ef          	jal	80000dc4 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001922:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001926:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001928:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000192c:	04000737          	lui	a4,0x4000
    80001930:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001932:	0732                	slli	a4,a4,0xc
    80001934:	00004797          	auipc	a5,0x4
    80001938:	6cc78793          	addi	a5,a5,1740 # 80006000 <_trampoline>
    8000193c:	00004697          	auipc	a3,0x4
    80001940:	6c468693          	addi	a3,a3,1732 # 80006000 <_trampoline>
    80001944:	8f95                	sub	a5,a5,a3
    80001946:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001948:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000194c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    8000194e:	18002773          	csrr	a4,satp
    80001952:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80001954:	6d38                	ld	a4,88(a0)
    80001956:	613c                	ld	a5,64(a0)
    80001958:	6685                	lui	a3,0x1
    8000195a:	97b6                	add	a5,a5,a3
    8000195c:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000195e:	6d3c                	ld	a5,88(a0)
    80001960:	00000717          	auipc	a4,0x0
    80001964:	0fc70713          	addi	a4,a4,252 # 80001a5c <usertrap>
    80001968:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    8000196a:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    8000196c:	8712                	mv	a4,tp
    8000196e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001970:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80001974:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80001978:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000197c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80001980:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80001982:	6f9c                	ld	a5,24(a5)
    80001984:	14179073          	csrw	sepc,a5
}
    80001988:	60a2                	ld	ra,8(sp)
    8000198a:	6402                	ld	s0,0(sp)
    8000198c:	0141                	addi	sp,sp,16
    8000198e:	8082                	ret

0000000080001990 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80001990:	1141                	addi	sp,sp,-16
    80001992:	e406                	sd	ra,8(sp)
    80001994:	e022                	sd	s0,0(sp)
    80001996:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80001998:	bf8ff0ef          	jal	80000d90 <cpuid>
    8000199c:	cd11                	beqz	a0,800019b8 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    8000199e:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800019a2:	000f4737          	lui	a4,0xf4
    800019a6:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800019aa:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    800019ac:	14d79073          	csrw	stimecmp,a5
}
    800019b0:	60a2                	ld	ra,8(sp)
    800019b2:	6402                	ld	s0,0(sp)
    800019b4:	0141                	addi	sp,sp,16
    800019b6:	8082                	ret
    acquire(&tickslock);
    800019b8:	0000e517          	auipc	a0,0xe
    800019bc:	f2850513          	addi	a0,a0,-216 # 8000f8e0 <tickslock>
    800019c0:	028040ef          	jal	800059e8 <acquire>
    ticks++;
    800019c4:	00006717          	auipc	a4,0x6
    800019c8:	eb470713          	addi	a4,a4,-332 # 80007878 <ticks>
    800019cc:	431c                	lw	a5,0(a4)
    800019ce:	2785                	addiw	a5,a5,1
    800019d0:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800019d2:	853a                	mv	a0,a4
    800019d4:	a53ff0ef          	jal	80001426 <wakeup>
    release(&tickslock);
    800019d8:	0000e517          	auipc	a0,0xe
    800019dc:	f0850513          	addi	a0,a0,-248 # 8000f8e0 <tickslock>
    800019e0:	09c040ef          	jal	80005a7c <release>
    800019e4:	bf6d                	j	8000199e <clockintr+0xe>

00000000800019e6 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800019e6:	1101                	addi	sp,sp,-32
    800019e8:	ec06                	sd	ra,24(sp)
    800019ea:	e822                	sd	s0,16(sp)
    800019ec:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    800019ee:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    800019f2:	57fd                	li	a5,-1
    800019f4:	17fe                	slli	a5,a5,0x3f
    800019f6:	07a5                	addi	a5,a5,9
    800019f8:	00f70c63          	beq	a4,a5,80001a10 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    800019fc:	57fd                	li	a5,-1
    800019fe:	17fe                	slli	a5,a5,0x3f
    80001a00:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80001a02:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    80001a04:	04f70863          	beq	a4,a5,80001a54 <devintr+0x6e>
  }
}
    80001a08:	60e2                	ld	ra,24(sp)
    80001a0a:	6442                	ld	s0,16(sp)
    80001a0c:	6105                	addi	sp,sp,32
    80001a0e:	8082                	ret
    80001a10:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80001a12:	7cb020ef          	jal	800049dc <plic_claim>
    80001a16:	872a                	mv	a4,a0
    80001a18:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80001a1a:	47a9                	li	a5,10
    80001a1c:	00f50963          	beq	a0,a5,80001a2e <devintr+0x48>
    } else if(irq == VIRTIO0_IRQ){
    80001a20:	4785                	li	a5,1
    80001a22:	00f50963          	beq	a0,a5,80001a34 <devintr+0x4e>
    return 1;
    80001a26:	4505                	li	a0,1
    } else if(irq){
    80001a28:	eb09                	bnez	a4,80001a3a <devintr+0x54>
    80001a2a:	64a2                	ld	s1,8(sp)
    80001a2c:	bff1                	j	80001a08 <devintr+0x22>
      uartintr();
    80001a2e:	6c9030ef          	jal	800058f6 <uartintr>
    if(irq)
    80001a32:	a819                	j	80001a48 <devintr+0x62>
      virtio_disk_intr();
    80001a34:	43e030ef          	jal	80004e72 <virtio_disk_intr>
    if(irq)
    80001a38:	a801                	j	80001a48 <devintr+0x62>
      printf("unexpected interrupt irq=%d\n", irq);
    80001a3a:	85ba                	mv	a1,a4
    80001a3c:	00005517          	auipc	a0,0x5
    80001a40:	7cc50513          	addi	a0,a0,1996 # 80007208 <etext+0x208>
    80001a44:	1b9030ef          	jal	800053fc <printf>
      plic_complete(irq);
    80001a48:	8526                	mv	a0,s1
    80001a4a:	7b3020ef          	jal	800049fc <plic_complete>
    return 1;
    80001a4e:	4505                	li	a0,1
    80001a50:	64a2                	ld	s1,8(sp)
    80001a52:	bf5d                	j	80001a08 <devintr+0x22>
    clockintr();
    80001a54:	f3dff0ef          	jal	80001990 <clockintr>
    return 2;
    80001a58:	4509                	li	a0,2
    80001a5a:	b77d                	j	80001a08 <devintr+0x22>

0000000080001a5c <usertrap>:
{
    80001a5c:	1101                	addi	sp,sp,-32
    80001a5e:	ec06                	sd	ra,24(sp)
    80001a60:	e822                	sd	s0,16(sp)
    80001a62:	e426                	sd	s1,8(sp)
    80001a64:	e04a                	sd	s2,0(sp)
    80001a66:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001a68:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80001a6c:	1007f793          	andi	a5,a5,256
    80001a70:	eba5                	bnez	a5,80001ae0 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001a72:	00003797          	auipc	a5,0x3
    80001a76:	ebe78793          	addi	a5,a5,-322 # 80004930 <kernelvec>
    80001a7a:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80001a7e:	b46ff0ef          	jal	80000dc4 <myproc>
    80001a82:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80001a84:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001a86:	14102773          	csrr	a4,sepc
    80001a8a:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001a8c:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80001a90:	47a1                	li	a5,8
    80001a92:	04f70d63          	beq	a4,a5,80001aec <usertrap+0x90>
  } else if((which_dev = devintr()) != 0){
    80001a96:	f51ff0ef          	jal	800019e6 <devintr>
    80001a9a:	892a                	mv	s2,a0
    80001a9c:	e945                	bnez	a0,80001b4c <usertrap+0xf0>
    80001a9e:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13) &&
    80001aa2:	47bd                	li	a5,15
    80001aa4:	08f70863          	beq	a4,a5,80001b34 <usertrap+0xd8>
    80001aa8:	14202773          	csrr	a4,scause
    80001aac:	47b5                	li	a5,13
    80001aae:	08f70363          	beq	a4,a5,80001b34 <usertrap+0xd8>
    80001ab2:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80001ab6:	5890                	lw	a2,48(s1)
    80001ab8:	00005517          	auipc	a0,0x5
    80001abc:	79050513          	addi	a0,a0,1936 # 80007248 <etext+0x248>
    80001ac0:	13d030ef          	jal	800053fc <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001ac4:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001ac8:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80001acc:	00005517          	auipc	a0,0x5
    80001ad0:	7ac50513          	addi	a0,a0,1964 # 80007278 <etext+0x278>
    80001ad4:	129030ef          	jal	800053fc <printf>
    setkilled(p);
    80001ad8:	8526                	mv	a0,s1
    80001ada:	b19ff0ef          	jal	800015f2 <setkilled>
    80001ade:	a035                	j	80001b0a <usertrap+0xae>
    panic("usertrap: not from user mode");
    80001ae0:	00005517          	auipc	a0,0x5
    80001ae4:	74850513          	addi	a0,a0,1864 # 80007228 <etext+0x228>
    80001ae8:	43f030ef          	jal	80005726 <panic>
    if(killed(p))
    80001aec:	b2bff0ef          	jal	80001616 <killed>
    80001af0:	ed15                	bnez	a0,80001b2c <usertrap+0xd0>
    p->trapframe->epc += 4;
    80001af2:	6cb8                	ld	a4,88(s1)
    80001af4:	6f1c                	ld	a5,24(a4)
    80001af6:	0791                	addi	a5,a5,4
    80001af8:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001afa:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001afe:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001b02:	10079073          	csrw	sstatus,a5
    syscall();
    80001b06:	240000ef          	jal	80001d46 <syscall>
  if(killed(p))
    80001b0a:	8526                	mv	a0,s1
    80001b0c:	b0bff0ef          	jal	80001616 <killed>
    80001b10:	e139                	bnez	a0,80001b56 <usertrap+0xfa>
  prepare_return();
    80001b12:	e05ff0ef          	jal	80001916 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001b16:	68a8                	ld	a0,80(s1)
    80001b18:	8131                	srli	a0,a0,0xc
    80001b1a:	57fd                	li	a5,-1
    80001b1c:	17fe                	slli	a5,a5,0x3f
    80001b1e:	8d5d                	or	a0,a0,a5
}
    80001b20:	60e2                	ld	ra,24(sp)
    80001b22:	6442                	ld	s0,16(sp)
    80001b24:	64a2                	ld	s1,8(sp)
    80001b26:	6902                	ld	s2,0(sp)
    80001b28:	6105                	addi	sp,sp,32
    80001b2a:	8082                	ret
      kexit(-1);
    80001b2c:	557d                	li	a0,-1
    80001b2e:	9b9ff0ef          	jal	800014e6 <kexit>
    80001b32:	b7c1                	j	80001af2 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001b34:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001b38:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    80001b3c:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    80001b3e:	00163613          	seqz	a2,a2
    80001b42:	68a8                	ld	a0,80(s1)
    80001b44:	f2dfe0ef          	jal	80000a70 <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13) &&
    80001b48:	f169                	bnez	a0,80001b0a <usertrap+0xae>
    80001b4a:	b7a5                	j	80001ab2 <usertrap+0x56>
  if(killed(p))
    80001b4c:	8526                	mv	a0,s1
    80001b4e:	ac9ff0ef          	jal	80001616 <killed>
    80001b52:	c511                	beqz	a0,80001b5e <usertrap+0x102>
    80001b54:	a011                	j	80001b58 <usertrap+0xfc>
    80001b56:	4901                	li	s2,0
    kexit(-1);
    80001b58:	557d                	li	a0,-1
    80001b5a:	98dff0ef          	jal	800014e6 <kexit>
  if(which_dev == 2)
    80001b5e:	4789                	li	a5,2
    80001b60:	faf919e3          	bne	s2,a5,80001b12 <usertrap+0xb6>
    yield();
    80001b64:	84bff0ef          	jal	800013ae <yield>
    80001b68:	b76d                	j	80001b12 <usertrap+0xb6>

0000000080001b6a <kerneltrap>:
{
    80001b6a:	7179                	addi	sp,sp,-48
    80001b6c:	f406                	sd	ra,40(sp)
    80001b6e:	f022                	sd	s0,32(sp)
    80001b70:	ec26                	sd	s1,24(sp)
    80001b72:	e84a                	sd	s2,16(sp)
    80001b74:	e44e                	sd	s3,8(sp)
    80001b76:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001b78:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001b7c:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001b80:	142027f3          	csrr	a5,scause
    80001b84:	89be                	mv	s3,a5
  if((sstatus & SSTATUS_SPP) == 0)
    80001b86:	1004f793          	andi	a5,s1,256
    80001b8a:	c795                	beqz	a5,80001bb6 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001b8c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001b90:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80001b92:	eb85                	bnez	a5,80001bc2 <kerneltrap+0x58>
  if((which_dev = devintr()) == 0){
    80001b94:	e53ff0ef          	jal	800019e6 <devintr>
    80001b98:	c91d                	beqz	a0,80001bce <kerneltrap+0x64>
  if(which_dev == 2 && myproc() != 0)
    80001b9a:	4789                	li	a5,2
    80001b9c:	04f50a63          	beq	a0,a5,80001bf0 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80001ba0:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001ba4:	10049073          	csrw	sstatus,s1
}
    80001ba8:	70a2                	ld	ra,40(sp)
    80001baa:	7402                	ld	s0,32(sp)
    80001bac:	64e2                	ld	s1,24(sp)
    80001bae:	6942                	ld	s2,16(sp)
    80001bb0:	69a2                	ld	s3,8(sp)
    80001bb2:	6145                	addi	sp,sp,48
    80001bb4:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80001bb6:	00005517          	auipc	a0,0x5
    80001bba:	6ea50513          	addi	a0,a0,1770 # 800072a0 <etext+0x2a0>
    80001bbe:	369030ef          	jal	80005726 <panic>
    panic("kerneltrap: interrupts enabled");
    80001bc2:	00005517          	auipc	a0,0x5
    80001bc6:	70650513          	addi	a0,a0,1798 # 800072c8 <etext+0x2c8>
    80001bca:	35d030ef          	jal	80005726 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001bce:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001bd2:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    80001bd6:	85ce                	mv	a1,s3
    80001bd8:	00005517          	auipc	a0,0x5
    80001bdc:	71050513          	addi	a0,a0,1808 # 800072e8 <etext+0x2e8>
    80001be0:	01d030ef          	jal	800053fc <printf>
    panic("kerneltrap");
    80001be4:	00005517          	auipc	a0,0x5
    80001be8:	72c50513          	addi	a0,a0,1836 # 80007310 <etext+0x310>
    80001bec:	33b030ef          	jal	80005726 <panic>
  if(which_dev == 2 && myproc() != 0)
    80001bf0:	9d4ff0ef          	jal	80000dc4 <myproc>
    80001bf4:	d555                	beqz	a0,80001ba0 <kerneltrap+0x36>
    yield();
    80001bf6:	fb8ff0ef          	jal	800013ae <yield>
    80001bfa:	b75d                	j	80001ba0 <kerneltrap+0x36>

0000000080001bfc <argraw>:
  return strlen (buf);
}

static uint64
argraw (int n)
{
    80001bfc:	1101                	addi	sp,sp,-32
    80001bfe:	ec06                	sd	ra,24(sp)
    80001c00:	e822                	sd	s0,16(sp)
    80001c02:	e426                	sd	s1,8(sp)
    80001c04:	1000                	addi	s0,sp,32
    80001c06:	84aa                	mv	s1,a0
  struct proc *p = myproc ();
    80001c08:	9bcff0ef          	jal	80000dc4 <myproc>
  switch (n)
    80001c0c:	4795                	li	a5,5
    80001c0e:	0497e163          	bltu	a5,s1,80001c50 <argraw+0x54>
    80001c12:	048a                	slli	s1,s1,0x2
    80001c14:	00006717          	auipc	a4,0x6
    80001c18:	b4470713          	addi	a4,a4,-1212 # 80007758 <states.0+0x30>
    80001c1c:	94ba                	add	s1,s1,a4
    80001c1e:	409c                	lw	a5,0(s1)
    80001c20:	97ba                	add	a5,a5,a4
    80001c22:	8782                	jr	a5
    {
    case 0:
      return p->trapframe->a0;
    80001c24:	6d3c                	ld	a5,88(a0)
    80001c26:	7ba8                	ld	a0,112(a5)
    case 5:
      return p->trapframe->a5;
    }
  panic ("argraw");
  return -1;
}
    80001c28:	60e2                	ld	ra,24(sp)
    80001c2a:	6442                	ld	s0,16(sp)
    80001c2c:	64a2                	ld	s1,8(sp)
    80001c2e:	6105                	addi	sp,sp,32
    80001c30:	8082                	ret
      return p->trapframe->a1;
    80001c32:	6d3c                	ld	a5,88(a0)
    80001c34:	7fa8                	ld	a0,120(a5)
    80001c36:	bfcd                	j	80001c28 <argraw+0x2c>
      return p->trapframe->a2;
    80001c38:	6d3c                	ld	a5,88(a0)
    80001c3a:	63c8                	ld	a0,128(a5)
    80001c3c:	b7f5                	j	80001c28 <argraw+0x2c>
      return p->trapframe->a3;
    80001c3e:	6d3c                	ld	a5,88(a0)
    80001c40:	67c8                	ld	a0,136(a5)
    80001c42:	b7dd                	j	80001c28 <argraw+0x2c>
      return p->trapframe->a4;
    80001c44:	6d3c                	ld	a5,88(a0)
    80001c46:	6bc8                	ld	a0,144(a5)
    80001c48:	b7c5                	j	80001c28 <argraw+0x2c>
      return p->trapframe->a5;
    80001c4a:	6d3c                	ld	a5,88(a0)
    80001c4c:	6fc8                	ld	a0,152(a5)
    80001c4e:	bfe9                	j	80001c28 <argraw+0x2c>
  panic ("argraw");
    80001c50:	00005517          	auipc	a0,0x5
    80001c54:	6d050513          	addi	a0,a0,1744 # 80007320 <etext+0x320>
    80001c58:	2cf030ef          	jal	80005726 <panic>

0000000080001c5c <fetchaddr>:
{
    80001c5c:	1101                	addi	sp,sp,-32
    80001c5e:	ec06                	sd	ra,24(sp)
    80001c60:	e822                	sd	s0,16(sp)
    80001c62:	e426                	sd	s1,8(sp)
    80001c64:	e04a                	sd	s2,0(sp)
    80001c66:	1000                	addi	s0,sp,32
    80001c68:	84aa                	mv	s1,a0
    80001c6a:	892e                	mv	s2,a1
  struct proc *p = myproc ();
    80001c6c:	958ff0ef          	jal	80000dc4 <myproc>
  if (addr >= p->sz
    80001c70:	653c                	ld	a5,72(a0)
    80001c72:	02f4f663          	bgeu	s1,a5,80001c9e <fetchaddr+0x42>
      || addr + sizeof (uint64)
    80001c76:	00848713          	addi	a4,s1,8
    80001c7a:	02e7e463          	bltu	a5,a4,80001ca2 <fetchaddr+0x46>
  if (copyin (p->pagetable, (char *)ip, addr, sizeof (*ip)) != 0)
    80001c7e:	46a1                	li	a3,8
    80001c80:	8626                	mv	a2,s1
    80001c82:	85ca                	mv	a1,s2
    80001c84:	6928                	ld	a0,80(a0)
    80001c86:	f33fe0ef          	jal	80000bb8 <copyin>
    80001c8a:	00a03533          	snez	a0,a0
    80001c8e:	40a0053b          	negw	a0,a0
}
    80001c92:	60e2                	ld	ra,24(sp)
    80001c94:	6442                	ld	s0,16(sp)
    80001c96:	64a2                	ld	s1,8(sp)
    80001c98:	6902                	ld	s2,0(sp)
    80001c9a:	6105                	addi	sp,sp,32
    80001c9c:	8082                	ret
    return -1;
    80001c9e:	557d                	li	a0,-1
    80001ca0:	bfcd                	j	80001c92 <fetchaddr+0x36>
    80001ca2:	557d                	li	a0,-1
    80001ca4:	b7fd                	j	80001c92 <fetchaddr+0x36>

0000000080001ca6 <fetchstr>:
{
    80001ca6:	7179                	addi	sp,sp,-48
    80001ca8:	f406                	sd	ra,40(sp)
    80001caa:	f022                	sd	s0,32(sp)
    80001cac:	ec26                	sd	s1,24(sp)
    80001cae:	e84a                	sd	s2,16(sp)
    80001cb0:	e44e                	sd	s3,8(sp)
    80001cb2:	1800                	addi	s0,sp,48
    80001cb4:	89aa                	mv	s3,a0
    80001cb6:	84ae                	mv	s1,a1
    80001cb8:	8932                	mv	s2,a2
  struct proc *p = myproc ();
    80001cba:	90aff0ef          	jal	80000dc4 <myproc>
  if (copyinstr (p->pagetable, buf, addr, max) < 0)
    80001cbe:	86ca                	mv	a3,s2
    80001cc0:	864e                	mv	a2,s3
    80001cc2:	85a6                	mv	a1,s1
    80001cc4:	6928                	ld	a0,80(a0)
    80001cc6:	cd3fe0ef          	jal	80000998 <copyinstr>
    80001cca:	00054c63          	bltz	a0,80001ce2 <fetchstr+0x3c>
  return strlen (buf);
    80001cce:	8526                	mv	a0,s1
    80001cd0:	e3efe0ef          	jal	8000030e <strlen>
}
    80001cd4:	70a2                	ld	ra,40(sp)
    80001cd6:	7402                	ld	s0,32(sp)
    80001cd8:	64e2                	ld	s1,24(sp)
    80001cda:	6942                	ld	s2,16(sp)
    80001cdc:	69a2                	ld	s3,8(sp)
    80001cde:	6145                	addi	sp,sp,48
    80001ce0:	8082                	ret
    return -1;
    80001ce2:	557d                	li	a0,-1
    80001ce4:	bfc5                	j	80001cd4 <fetchstr+0x2e>

0000000080001ce6 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint (int n, int *ip)
{
    80001ce6:	1101                	addi	sp,sp,-32
    80001ce8:	ec06                	sd	ra,24(sp)
    80001cea:	e822                	sd	s0,16(sp)
    80001cec:	e426                	sd	s1,8(sp)
    80001cee:	1000                	addi	s0,sp,32
    80001cf0:	84ae                	mv	s1,a1
  *ip = argraw (n);
    80001cf2:	f0bff0ef          	jal	80001bfc <argraw>
    80001cf6:	c088                	sw	a0,0(s1)
}
    80001cf8:	60e2                	ld	ra,24(sp)
    80001cfa:	6442                	ld	s0,16(sp)
    80001cfc:	64a2                	ld	s1,8(sp)
    80001cfe:	6105                	addi	sp,sp,32
    80001d00:	8082                	ret

0000000080001d02 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr (int n, uint64 *ip)
{
    80001d02:	1101                	addi	sp,sp,-32
    80001d04:	ec06                	sd	ra,24(sp)
    80001d06:	e822                	sd	s0,16(sp)
    80001d08:	e426                	sd	s1,8(sp)
    80001d0a:	1000                	addi	s0,sp,32
    80001d0c:	84ae                	mv	s1,a1
  *ip = argraw (n);
    80001d0e:	eefff0ef          	jal	80001bfc <argraw>
    80001d12:	e088                	sd	a0,0(s1)
}
    80001d14:	60e2                	ld	ra,24(sp)
    80001d16:	6442                	ld	s0,16(sp)
    80001d18:	64a2                	ld	s1,8(sp)
    80001d1a:	6105                	addi	sp,sp,32
    80001d1c:	8082                	ret

0000000080001d1e <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr (int n, char *buf, int max)
{
    80001d1e:	1101                	addi	sp,sp,-32
    80001d20:	ec06                	sd	ra,24(sp)
    80001d22:	e822                	sd	s0,16(sp)
    80001d24:	e426                	sd	s1,8(sp)
    80001d26:	e04a                	sd	s2,0(sp)
    80001d28:	1000                	addi	s0,sp,32
    80001d2a:	892e                	mv	s2,a1
    80001d2c:	84b2                	mv	s1,a2
  *ip = argraw (n);
    80001d2e:	ecfff0ef          	jal	80001bfc <argraw>
  uint64 addr;
  argaddr (n, &addr);
  return fetchstr (addr, buf, max);
    80001d32:	8626                	mv	a2,s1
    80001d34:	85ca                	mv	a1,s2
    80001d36:	f71ff0ef          	jal	80001ca6 <fetchstr>
}
    80001d3a:	60e2                	ld	ra,24(sp)
    80001d3c:	6442                	ld	s0,16(sp)
    80001d3e:	64a2                	ld	s1,8(sp)
    80001d40:	6902                	ld	s2,0(sp)
    80001d42:	6105                	addi	sp,sp,32
    80001d44:	8082                	ret

0000000080001d46 <syscall>:
  [SYS_interpose] sys_interpose,
};

void
syscall (void)
{
    80001d46:	7135                	addi	sp,sp,-160
    80001d48:	ed06                	sd	ra,152(sp)
    80001d4a:	e922                	sd	s0,144(sp)
    80001d4c:	e526                	sd	s1,136(sp)
    80001d4e:	1100                	addi	s0,sp,160
  int num;
  struct proc *p = myproc ();
    80001d50:	874ff0ef          	jal	80000dc4 <myproc>
    80001d54:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80001d56:	6d3c                	ld	a5,88(a0)
    80001d58:	77dc                	ld	a5,168(a5)
    80001d5a:	0007869b          	sext.w	a3,a5

  if (num > 0 && num < NELEM (syscalls) && syscalls[num])
    80001d5e:	37fd                	addiw	a5,a5,-1
    80001d60:	4759                	li	a4,22
    80001d62:	06f76363          	bltu	a4,a5,80001dc8 <syscall+0x82>
    80001d66:	e14a                	sd	s2,128(sp)
    80001d68:	00369713          	slli	a4,a3,0x3
    80001d6c:	00006797          	auipc	a5,0x6
    80001d70:	a0478793          	addi	a5,a5,-1532 # 80007770 <syscalls>
    80001d74:	97ba                	add	a5,a5,a4
    80001d76:	639c                	ld	a5,0(a5)
    80001d78:	893e                	mv	s2,a5
    80001d7a:	c7b1                	beqz	a5,80001dc6 <syscall+0x80>
    {
      // Check if the requesting system call is masked
      // Check allowed path for open and exec
      if ((num == SYS_open || num == SYS_exec)
    80001d7c:	ff76f793          	andi	a5,a3,-9
    80001d80:	471d                	li	a4,7
    80001d82:	00e79863          	bne	a5,a4,80001d92 <syscall+0x4c>
          && ((p->maskedSyscall >> num) & 1))
    80001d86:	16852783          	lw	a5,360(a0)
    80001d8a:	00d7d7bb          	srlw	a5,a5,a3
    80001d8e:	8b85                	andi	a5,a5,1
    80001d90:	e791                	bnez	a5,80001d9c <syscall+0x56>
            }
        }

      // Use num to lookup the system call function for num, call it,
      // and store its return value in p->trapframe->a0
      p->trapframe->a0 = syscalls[num]();
    80001d92:	6ca4                	ld	s1,88(s1)
    80001d94:	9902                	jalr	s2
    80001d96:	f8a8                	sd	a0,112(s1)
    80001d98:	690a                	ld	s2,128(sp)
    80001d9a:	a099                	j	80001de0 <syscall+0x9a>
          argstr (0, buf, MAXPATH);
    80001d9c:	08000613          	li	a2,128
    80001da0:	f6040593          	addi	a1,s0,-160
    80001da4:	4501                	li	a0,0
    80001da6:	f79ff0ef          	jal	80001d1e <argstr>
          if (!strncmp (buf, p->allowedPath, MAXPATH))
    80001daa:	08000613          	li	a2,128
    80001dae:	16c48593          	addi	a1,s1,364
    80001db2:	f6040513          	addi	a0,s0,-160
    80001db6:	ca2fe0ef          	jal	80000258 <strncmp>
    80001dba:	dd61                	beqz	a0,80001d92 <syscall+0x4c>
              p->trapframe->a0 = -1;
    80001dbc:	6cbc                	ld	a5,88(s1)
    80001dbe:	577d                	li	a4,-1
    80001dc0:	fbb8                	sd	a4,112(a5)
              return;
    80001dc2:	690a                	ld	s2,128(sp)
    80001dc4:	a831                	j	80001de0 <syscall+0x9a>
    80001dc6:	690a                	ld	s2,128(sp)
    }
  else
    {
      printf ("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80001dc8:	15848613          	addi	a2,s1,344
    80001dcc:	588c                	lw	a1,48(s1)
    80001dce:	00005517          	auipc	a0,0x5
    80001dd2:	55a50513          	addi	a0,a0,1370 # 80007328 <etext+0x328>
    80001dd6:	626030ef          	jal	800053fc <printf>
      p->trapframe->a0 = -1;
    80001dda:	6cbc                	ld	a5,88(s1)
    80001ddc:	577d                	li	a4,-1
    80001dde:	fbb8                	sd	a4,112(a5)
    }
}
    80001de0:	60ea                	ld	ra,152(sp)
    80001de2:	644a                	ld	s0,144(sp)
    80001de4:	64aa                	ld	s1,136(sp)
    80001de6:	610d                	addi	sp,sp,160
    80001de8:	8082                	ret

0000000080001dea <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit (void)
{
    80001dea:	1101                	addi	sp,sp,-32
    80001dec:	ec06                	sd	ra,24(sp)
    80001dee:	e822                	sd	s0,16(sp)
    80001df0:	1000                	addi	s0,sp,32
  int n;
  argint (0, &n);
    80001df2:	fec40593          	addi	a1,s0,-20
    80001df6:	4501                	li	a0,0
    80001df8:	eefff0ef          	jal	80001ce6 <argint>
  kexit (n);
    80001dfc:	fec42503          	lw	a0,-20(s0)
    80001e00:	ee6ff0ef          	jal	800014e6 <kexit>
  return 0; // not reached
}
    80001e04:	4501                	li	a0,0
    80001e06:	60e2                	ld	ra,24(sp)
    80001e08:	6442                	ld	s0,16(sp)
    80001e0a:	6105                	addi	sp,sp,32
    80001e0c:	8082                	ret

0000000080001e0e <sys_getpid>:

uint64
sys_getpid (void)
{
    80001e0e:	1141                	addi	sp,sp,-16
    80001e10:	e406                	sd	ra,8(sp)
    80001e12:	e022                	sd	s0,0(sp)
    80001e14:	0800                	addi	s0,sp,16
  return myproc ()->pid;
    80001e16:	faffe0ef          	jal	80000dc4 <myproc>
}
    80001e1a:	5908                	lw	a0,48(a0)
    80001e1c:	60a2                	ld	ra,8(sp)
    80001e1e:	6402                	ld	s0,0(sp)
    80001e20:	0141                	addi	sp,sp,16
    80001e22:	8082                	ret

0000000080001e24 <sys_fork>:

uint64
sys_fork (void)
{
    80001e24:	1141                	addi	sp,sp,-16
    80001e26:	e406                	sd	ra,8(sp)
    80001e28:	e022                	sd	s0,0(sp)
    80001e2a:	0800                	addi	s0,sp,16
  return kfork ();
    80001e2c:	aeeff0ef          	jal	8000111a <kfork>
}
    80001e30:	60a2                	ld	ra,8(sp)
    80001e32:	6402                	ld	s0,0(sp)
    80001e34:	0141                	addi	sp,sp,16
    80001e36:	8082                	ret

0000000080001e38 <sys_wait>:

uint64
sys_wait (void)
{
    80001e38:	1101                	addi	sp,sp,-32
    80001e3a:	ec06                	sd	ra,24(sp)
    80001e3c:	e822                	sd	s0,16(sp)
    80001e3e:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr (0, &p);
    80001e40:	fe840593          	addi	a1,s0,-24
    80001e44:	4501                	li	a0,0
    80001e46:	ebdff0ef          	jal	80001d02 <argaddr>
  return kwait (p);
    80001e4a:	fe843503          	ld	a0,-24(s0)
    80001e4e:	ff2ff0ef          	jal	80001640 <kwait>
}
    80001e52:	60e2                	ld	ra,24(sp)
    80001e54:	6442                	ld	s0,16(sp)
    80001e56:	6105                	addi	sp,sp,32
    80001e58:	8082                	ret

0000000080001e5a <sys_sbrk>:

uint64
sys_sbrk (void)
{
    80001e5a:	7179                	addi	sp,sp,-48
    80001e5c:	f406                	sd	ra,40(sp)
    80001e5e:	f022                	sd	s0,32(sp)
    80001e60:	ec26                	sd	s1,24(sp)
    80001e62:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint (0, &n);
    80001e64:	fd840593          	addi	a1,s0,-40
    80001e68:	4501                	li	a0,0
    80001e6a:	e7dff0ef          	jal	80001ce6 <argint>
  argint (1, &t);
    80001e6e:	fdc40593          	addi	a1,s0,-36
    80001e72:	4505                	li	a0,1
    80001e74:	e73ff0ef          	jal	80001ce6 <argint>
  addr = myproc ()->sz;
    80001e78:	f4dfe0ef          	jal	80000dc4 <myproc>
    80001e7c:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0)
    80001e7e:	fdc42703          	lw	a4,-36(s0)
    80001e82:	4785                	li	a5,1
    80001e84:	02f70163          	beq	a4,a5,80001ea6 <sys_sbrk+0x4c>
    80001e88:	fd842783          	lw	a5,-40(s0)
    80001e8c:	0007cd63          	bltz	a5,80001ea6 <sys_sbrk+0x4c>
  else
    {
      // Lazily allocate memory for this process: increase its memory
      // size but don't allocate memory. If the processes uses the
      // memory, vmfault() will allocate it.
      if (addr + n < addr)
    80001e90:	97a6                	add	a5,a5,s1
    80001e92:	0297e863          	bltu	a5,s1,80001ec2 <sys_sbrk+0x68>
        return -1;
      myproc ()->sz += n;
    80001e96:	f2ffe0ef          	jal	80000dc4 <myproc>
    80001e9a:	fd842703          	lw	a4,-40(s0)
    80001e9e:	653c                	ld	a5,72(a0)
    80001ea0:	97ba                	add	a5,a5,a4
    80001ea2:	e53c                	sd	a5,72(a0)
    80001ea4:	a039                	j	80001eb2 <sys_sbrk+0x58>
      if (growproc (n) < 0)
    80001ea6:	fd842503          	lw	a0,-40(s0)
    80001eaa:	a20ff0ef          	jal	800010ca <growproc>
    80001eae:	00054863          	bltz	a0,80001ebe <sys_sbrk+0x64>
    }
  return addr;
}
    80001eb2:	8526                	mv	a0,s1
    80001eb4:	70a2                	ld	ra,40(sp)
    80001eb6:	7402                	ld	s0,32(sp)
    80001eb8:	64e2                	ld	s1,24(sp)
    80001eba:	6145                	addi	sp,sp,48
    80001ebc:	8082                	ret
          return -1;
    80001ebe:	54fd                	li	s1,-1
    80001ec0:	bfcd                	j	80001eb2 <sys_sbrk+0x58>
        return -1;
    80001ec2:	54fd                	li	s1,-1
    80001ec4:	b7fd                	j	80001eb2 <sys_sbrk+0x58>

0000000080001ec6 <sys_pause>:

uint64
sys_pause (void)
{
    80001ec6:	7139                	addi	sp,sp,-64
    80001ec8:	fc06                	sd	ra,56(sp)
    80001eca:	f822                	sd	s0,48(sp)
    80001ecc:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint (0, &n);
    80001ece:	fcc40593          	addi	a1,s0,-52
    80001ed2:	4501                	li	a0,0
    80001ed4:	e13ff0ef          	jal	80001ce6 <argint>
  if (n < 0)
    80001ed8:	fcc42783          	lw	a5,-52(s0)
    80001edc:	0607c863          	bltz	a5,80001f4c <sys_pause+0x86>
    n = 0;
  acquire (&tickslock);
    80001ee0:	0000e517          	auipc	a0,0xe
    80001ee4:	a0050513          	addi	a0,a0,-1536 # 8000f8e0 <tickslock>
    80001ee8:	301030ef          	jal	800059e8 <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n)
    80001eec:	fcc42783          	lw	a5,-52(s0)
    80001ef0:	c3b9                	beqz	a5,80001f36 <sys_pause+0x70>
    80001ef2:	f426                	sd	s1,40(sp)
    80001ef4:	f04a                	sd	s2,32(sp)
    80001ef6:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80001ef8:	00006997          	auipc	s3,0x6
    80001efc:	9809a983          	lw	s3,-1664(s3) # 80007878 <ticks>
      if (killed (myproc ()))
        {
          release (&tickslock);
          return -1;
        }
      sleep (&ticks, &tickslock);
    80001f00:	0000e917          	auipc	s2,0xe
    80001f04:	9e090913          	addi	s2,s2,-1568 # 8000f8e0 <tickslock>
    80001f08:	00006497          	auipc	s1,0x6
    80001f0c:	97048493          	addi	s1,s1,-1680 # 80007878 <ticks>
      if (killed (myproc ()))
    80001f10:	eb5fe0ef          	jal	80000dc4 <myproc>
    80001f14:	f02ff0ef          	jal	80001616 <killed>
    80001f18:	ed0d                	bnez	a0,80001f52 <sys_pause+0x8c>
      sleep (&ticks, &tickslock);
    80001f1a:	85ca                	mv	a1,s2
    80001f1c:	8526                	mv	a0,s1
    80001f1e:	cbcff0ef          	jal	800013da <sleep>
  while (ticks - ticks0 < n)
    80001f22:	409c                	lw	a5,0(s1)
    80001f24:	413787bb          	subw	a5,a5,s3
    80001f28:	fcc42703          	lw	a4,-52(s0)
    80001f2c:	fee7e2e3          	bltu	a5,a4,80001f10 <sys_pause+0x4a>
    80001f30:	74a2                	ld	s1,40(sp)
    80001f32:	7902                	ld	s2,32(sp)
    80001f34:	69e2                	ld	s3,24(sp)
    }
  release (&tickslock);
    80001f36:	0000e517          	auipc	a0,0xe
    80001f3a:	9aa50513          	addi	a0,a0,-1622 # 8000f8e0 <tickslock>
    80001f3e:	33f030ef          	jal	80005a7c <release>
  return 0;
    80001f42:	4501                	li	a0,0
}
    80001f44:	70e2                	ld	ra,56(sp)
    80001f46:	7442                	ld	s0,48(sp)
    80001f48:	6121                	addi	sp,sp,64
    80001f4a:	8082                	ret
    n = 0;
    80001f4c:	fc042623          	sw	zero,-52(s0)
    80001f50:	bf41                	j	80001ee0 <sys_pause+0x1a>
          release (&tickslock);
    80001f52:	0000e517          	auipc	a0,0xe
    80001f56:	98e50513          	addi	a0,a0,-1650 # 8000f8e0 <tickslock>
    80001f5a:	323030ef          	jal	80005a7c <release>
          return -1;
    80001f5e:	557d                	li	a0,-1
    80001f60:	74a2                	ld	s1,40(sp)
    80001f62:	7902                	ld	s2,32(sp)
    80001f64:	69e2                	ld	s3,24(sp)
    80001f66:	bff9                	j	80001f44 <sys_pause+0x7e>

0000000080001f68 <sys_kill>:

uint64
sys_kill (void)
{
    80001f68:	1101                	addi	sp,sp,-32
    80001f6a:	ec06                	sd	ra,24(sp)
    80001f6c:	e822                	sd	s0,16(sp)
    80001f6e:	1000                	addi	s0,sp,32
  int pid;

  argint (0, &pid);
    80001f70:	fec40593          	addi	a1,s0,-20
    80001f74:	4501                	li	a0,0
    80001f76:	d71ff0ef          	jal	80001ce6 <argint>
  return kkill (pid);
    80001f7a:	fec42503          	lw	a0,-20(s0)
    80001f7e:	e0eff0ef          	jal	8000158c <kkill>
}
    80001f82:	60e2                	ld	ra,24(sp)
    80001f84:	6442                	ld	s0,16(sp)
    80001f86:	6105                	addi	sp,sp,32
    80001f88:	8082                	ret

0000000080001f8a <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime (void)
{
    80001f8a:	1101                	addi	sp,sp,-32
    80001f8c:	ec06                	sd	ra,24(sp)
    80001f8e:	e822                	sd	s0,16(sp)
    80001f90:	e426                	sd	s1,8(sp)
    80001f92:	1000                	addi	s0,sp,32
  uint xticks;

  acquire (&tickslock);
    80001f94:	0000e517          	auipc	a0,0xe
    80001f98:	94c50513          	addi	a0,a0,-1716 # 8000f8e0 <tickslock>
    80001f9c:	24d030ef          	jal	800059e8 <acquire>
  xticks = ticks;
    80001fa0:	00006797          	auipc	a5,0x6
    80001fa4:	8d87a783          	lw	a5,-1832(a5) # 80007878 <ticks>
    80001fa8:	84be                	mv	s1,a5
  release (&tickslock);
    80001faa:	0000e517          	auipc	a0,0xe
    80001fae:	93650513          	addi	a0,a0,-1738 # 8000f8e0 <tickslock>
    80001fb2:	2cb030ef          	jal	80005a7c <release>
  return xticks;
}
    80001fb6:	02049513          	slli	a0,s1,0x20
    80001fba:	9101                	srli	a0,a0,0x20
    80001fbc:	60e2                	ld	ra,24(sp)
    80001fbe:	6442                	ld	s0,16(sp)
    80001fc0:	64a2                	ld	s1,8(sp)
    80001fc2:	6105                	addi	sp,sp,32
    80001fc4:	8082                	ret

0000000080001fc6 <sys_freemem>:

uint64
sys_freemem (void)
{
    80001fc6:	1141                	addi	sp,sp,-16
    80001fc8:	e406                	sd	ra,8(sp)
    80001fca:	e022                	sd	s0,0(sp)
    80001fcc:	0800                	addi	s0,sp,16
  return freemem ();
    80001fce:	970fe0ef          	jal	8000013e <freemem>
}
    80001fd2:	60a2                	ld	ra,8(sp)
    80001fd4:	6402                	ld	s0,0(sp)
    80001fd6:	0141                	addi	sp,sp,16
    80001fd8:	8082                	ret

0000000080001fda <sys_interpose>:

uint64
sys_interpose (void)
{
    80001fda:	7171                	addi	sp,sp,-176
    80001fdc:	f506                	sd	ra,168(sp)
    80001fde:	f122                	sd	s0,160(sp)
    80001fe0:	ed26                	sd	s1,152(sp)
    80001fe2:	e94a                	sd	s2,144(sp)
    80001fe4:	1900                	addi	s0,sp,176
  struct proc *p = myproc ();
    80001fe6:	ddffe0ef          	jal	80000dc4 <myproc>
    80001fea:	84aa                	mv	s1,a0
  int mask;
  char buf[MAXPATH];

  argint (0, &mask);
    80001fec:	fdc40593          	addi	a1,s0,-36
    80001ff0:	4501                	li	a0,0
    80001ff2:	cf5ff0ef          	jal	80001ce6 <argint>
  argstr (1, buf, MAXPATH);
    80001ff6:	f5840913          	addi	s2,s0,-168
    80001ffa:	08000613          	li	a2,128
    80001ffe:	85ca                	mv	a1,s2
    80002000:	4505                	li	a0,1
    80002002:	d1dff0ef          	jal	80001d1e <argstr>

  p->maskedSyscall = mask;
    80002006:	fdc42783          	lw	a5,-36(s0)
    8000200a:	16f4a423          	sw	a5,360(s1)
  strncpy (p->allowedPath, buf, MAXPATH);
    8000200e:	08000613          	li	a2,128
    80002012:	85ca                	mv	a1,s2
    80002014:	16c48513          	addi	a0,s1,364
    80002018:	a7afe0ef          	jal	80000292 <strncpy>
  return 0;
    8000201c:	4501                	li	a0,0
    8000201e:	70aa                	ld	ra,168(sp)
    80002020:	740a                	ld	s0,160(sp)
    80002022:	64ea                	ld	s1,152(sp)
    80002024:	694a                	ld	s2,144(sp)
    80002026:	614d                	addi	sp,sp,176
    80002028:	8082                	ret

000000008000202a <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    8000202a:	7179                	addi	sp,sp,-48
    8000202c:	f406                	sd	ra,40(sp)
    8000202e:	f022                	sd	s0,32(sp)
    80002030:	ec26                	sd	s1,24(sp)
    80002032:	e84a                	sd	s2,16(sp)
    80002034:	e44e                	sd	s3,8(sp)
    80002036:	e052                	sd	s4,0(sp)
    80002038:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    8000203a:	00005597          	auipc	a1,0x5
    8000203e:	30e58593          	addi	a1,a1,782 # 80007348 <etext+0x348>
    80002042:	0000e517          	auipc	a0,0xe
    80002046:	8b650513          	addi	a0,a0,-1866 # 8000f8f8 <bcache>
    8000204a:	115030ef          	jal	8000595e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    8000204e:	00016797          	auipc	a5,0x16
    80002052:	8aa78793          	addi	a5,a5,-1878 # 800178f8 <bcache+0x8000>
    80002056:	00016717          	auipc	a4,0x16
    8000205a:	b0a70713          	addi	a4,a4,-1270 # 80017b60 <bcache+0x8268>
    8000205e:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002062:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002066:	0000e497          	auipc	s1,0xe
    8000206a:	8aa48493          	addi	s1,s1,-1878 # 8000f910 <bcache+0x18>
    b->next = bcache.head.next;
    8000206e:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002070:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002072:	00005a17          	auipc	s4,0x5
    80002076:	2dea0a13          	addi	s4,s4,734 # 80007350 <etext+0x350>
    b->next = bcache.head.next;
    8000207a:	2b893783          	ld	a5,696(s2)
    8000207e:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002080:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002084:	85d2                	mv	a1,s4
    80002086:	01048513          	addi	a0,s1,16
    8000208a:	328010ef          	jal	800033b2 <initsleeplock>
    bcache.head.next->prev = b;
    8000208e:	2b893783          	ld	a5,696(s2)
    80002092:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002094:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002098:	45848493          	addi	s1,s1,1112
    8000209c:	fd349fe3          	bne	s1,s3,8000207a <binit+0x50>
  }
}
    800020a0:	70a2                	ld	ra,40(sp)
    800020a2:	7402                	ld	s0,32(sp)
    800020a4:	64e2                	ld	s1,24(sp)
    800020a6:	6942                	ld	s2,16(sp)
    800020a8:	69a2                	ld	s3,8(sp)
    800020aa:	6a02                	ld	s4,0(sp)
    800020ac:	6145                	addi	sp,sp,48
    800020ae:	8082                	ret

00000000800020b0 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    800020b0:	7179                	addi	sp,sp,-48
    800020b2:	f406                	sd	ra,40(sp)
    800020b4:	f022                	sd	s0,32(sp)
    800020b6:	ec26                	sd	s1,24(sp)
    800020b8:	e84a                	sd	s2,16(sp)
    800020ba:	e44e                	sd	s3,8(sp)
    800020bc:	1800                	addi	s0,sp,48
    800020be:	892a                	mv	s2,a0
    800020c0:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    800020c2:	0000e517          	auipc	a0,0xe
    800020c6:	83650513          	addi	a0,a0,-1994 # 8000f8f8 <bcache>
    800020ca:	11f030ef          	jal	800059e8 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    800020ce:	00016497          	auipc	s1,0x16
    800020d2:	ae24b483          	ld	s1,-1310(s1) # 80017bb0 <bcache+0x82b8>
    800020d6:	00016797          	auipc	a5,0x16
    800020da:	a8a78793          	addi	a5,a5,-1398 # 80017b60 <bcache+0x8268>
    800020de:	02f48b63          	beq	s1,a5,80002114 <bread+0x64>
    800020e2:	873e                	mv	a4,a5
    800020e4:	a021                	j	800020ec <bread+0x3c>
    800020e6:	68a4                	ld	s1,80(s1)
    800020e8:	02e48663          	beq	s1,a4,80002114 <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    800020ec:	449c                	lw	a5,8(s1)
    800020ee:	ff279ce3          	bne	a5,s2,800020e6 <bread+0x36>
    800020f2:	44dc                	lw	a5,12(s1)
    800020f4:	ff3799e3          	bne	a5,s3,800020e6 <bread+0x36>
      b->refcnt++;
    800020f8:	40bc                	lw	a5,64(s1)
    800020fa:	2785                	addiw	a5,a5,1
    800020fc:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800020fe:	0000d517          	auipc	a0,0xd
    80002102:	7fa50513          	addi	a0,a0,2042 # 8000f8f8 <bcache>
    80002106:	177030ef          	jal	80005a7c <release>
      acquiresleep(&b->lock);
    8000210a:	01048513          	addi	a0,s1,16
    8000210e:	2da010ef          	jal	800033e8 <acquiresleep>
      return b;
    80002112:	a889                	j	80002164 <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002114:	00016497          	auipc	s1,0x16
    80002118:	a944b483          	ld	s1,-1388(s1) # 80017ba8 <bcache+0x82b0>
    8000211c:	00016797          	auipc	a5,0x16
    80002120:	a4478793          	addi	a5,a5,-1468 # 80017b60 <bcache+0x8268>
    80002124:	00f48863          	beq	s1,a5,80002134 <bread+0x84>
    80002128:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    8000212a:	40bc                	lw	a5,64(s1)
    8000212c:	cb91                	beqz	a5,80002140 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    8000212e:	64a4                	ld	s1,72(s1)
    80002130:	fee49de3          	bne	s1,a4,8000212a <bread+0x7a>
  panic("bget: no buffers");
    80002134:	00005517          	auipc	a0,0x5
    80002138:	22450513          	addi	a0,a0,548 # 80007358 <etext+0x358>
    8000213c:	5ea030ef          	jal	80005726 <panic>
      b->dev = dev;
    80002140:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002144:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002148:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    8000214c:	4785                	li	a5,1
    8000214e:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002150:	0000d517          	auipc	a0,0xd
    80002154:	7a850513          	addi	a0,a0,1960 # 8000f8f8 <bcache>
    80002158:	125030ef          	jal	80005a7c <release>
      acquiresleep(&b->lock);
    8000215c:	01048513          	addi	a0,s1,16
    80002160:	288010ef          	jal	800033e8 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002164:	409c                	lw	a5,0(s1)
    80002166:	cb89                	beqz	a5,80002178 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002168:	8526                	mv	a0,s1
    8000216a:	70a2                	ld	ra,40(sp)
    8000216c:	7402                	ld	s0,32(sp)
    8000216e:	64e2                	ld	s1,24(sp)
    80002170:	6942                	ld	s2,16(sp)
    80002172:	69a2                	ld	s3,8(sp)
    80002174:	6145                	addi	sp,sp,48
    80002176:	8082                	ret
    virtio_disk_rw(b, 0);
    80002178:	4581                	li	a1,0
    8000217a:	8526                	mv	a0,s1
    8000217c:	2e5020ef          	jal	80004c60 <virtio_disk_rw>
    b->valid = 1;
    80002180:	4785                	li	a5,1
    80002182:	c09c                	sw	a5,0(s1)
  return b;
    80002184:	b7d5                	j	80002168 <bread+0xb8>

0000000080002186 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002186:	1101                	addi	sp,sp,-32
    80002188:	ec06                	sd	ra,24(sp)
    8000218a:	e822                	sd	s0,16(sp)
    8000218c:	e426                	sd	s1,8(sp)
    8000218e:	1000                	addi	s0,sp,32
    80002190:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002192:	0541                	addi	a0,a0,16
    80002194:	2d2010ef          	jal	80003466 <holdingsleep>
    80002198:	c911                	beqz	a0,800021ac <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    8000219a:	4585                	li	a1,1
    8000219c:	8526                	mv	a0,s1
    8000219e:	2c3020ef          	jal	80004c60 <virtio_disk_rw>
}
    800021a2:	60e2                	ld	ra,24(sp)
    800021a4:	6442                	ld	s0,16(sp)
    800021a6:	64a2                	ld	s1,8(sp)
    800021a8:	6105                	addi	sp,sp,32
    800021aa:	8082                	ret
    panic("bwrite");
    800021ac:	00005517          	auipc	a0,0x5
    800021b0:	1c450513          	addi	a0,a0,452 # 80007370 <etext+0x370>
    800021b4:	572030ef          	jal	80005726 <panic>

00000000800021b8 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    800021b8:	1101                	addi	sp,sp,-32
    800021ba:	ec06                	sd	ra,24(sp)
    800021bc:	e822                	sd	s0,16(sp)
    800021be:	e426                	sd	s1,8(sp)
    800021c0:	e04a                	sd	s2,0(sp)
    800021c2:	1000                	addi	s0,sp,32
    800021c4:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    800021c6:	01050913          	addi	s2,a0,16
    800021ca:	854a                	mv	a0,s2
    800021cc:	29a010ef          	jal	80003466 <holdingsleep>
    800021d0:	c125                	beqz	a0,80002230 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    800021d2:	854a                	mv	a0,s2
    800021d4:	25a010ef          	jal	8000342e <releasesleep>

  acquire(&bcache.lock);
    800021d8:	0000d517          	auipc	a0,0xd
    800021dc:	72050513          	addi	a0,a0,1824 # 8000f8f8 <bcache>
    800021e0:	009030ef          	jal	800059e8 <acquire>
  b->refcnt--;
    800021e4:	40bc                	lw	a5,64(s1)
    800021e6:	37fd                	addiw	a5,a5,-1
    800021e8:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    800021ea:	e79d                	bnez	a5,80002218 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    800021ec:	68b8                	ld	a4,80(s1)
    800021ee:	64bc                	ld	a5,72(s1)
    800021f0:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    800021f2:	68b8                	ld	a4,80(s1)
    800021f4:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800021f6:	00015797          	auipc	a5,0x15
    800021fa:	70278793          	addi	a5,a5,1794 # 800178f8 <bcache+0x8000>
    800021fe:	2b87b703          	ld	a4,696(a5)
    80002202:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002204:	00016717          	auipc	a4,0x16
    80002208:	95c70713          	addi	a4,a4,-1700 # 80017b60 <bcache+0x8268>
    8000220c:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    8000220e:	2b87b703          	ld	a4,696(a5)
    80002212:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002214:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002218:	0000d517          	auipc	a0,0xd
    8000221c:	6e050513          	addi	a0,a0,1760 # 8000f8f8 <bcache>
    80002220:	05d030ef          	jal	80005a7c <release>
}
    80002224:	60e2                	ld	ra,24(sp)
    80002226:	6442                	ld	s0,16(sp)
    80002228:	64a2                	ld	s1,8(sp)
    8000222a:	6902                	ld	s2,0(sp)
    8000222c:	6105                	addi	sp,sp,32
    8000222e:	8082                	ret
    panic("brelse");
    80002230:	00005517          	auipc	a0,0x5
    80002234:	14850513          	addi	a0,a0,328 # 80007378 <etext+0x378>
    80002238:	4ee030ef          	jal	80005726 <panic>

000000008000223c <bpin>:

void
bpin(struct buf *b) {
    8000223c:	1101                	addi	sp,sp,-32
    8000223e:	ec06                	sd	ra,24(sp)
    80002240:	e822                	sd	s0,16(sp)
    80002242:	e426                	sd	s1,8(sp)
    80002244:	1000                	addi	s0,sp,32
    80002246:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002248:	0000d517          	auipc	a0,0xd
    8000224c:	6b050513          	addi	a0,a0,1712 # 8000f8f8 <bcache>
    80002250:	798030ef          	jal	800059e8 <acquire>
  b->refcnt++;
    80002254:	40bc                	lw	a5,64(s1)
    80002256:	2785                	addiw	a5,a5,1
    80002258:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    8000225a:	0000d517          	auipc	a0,0xd
    8000225e:	69e50513          	addi	a0,a0,1694 # 8000f8f8 <bcache>
    80002262:	01b030ef          	jal	80005a7c <release>
}
    80002266:	60e2                	ld	ra,24(sp)
    80002268:	6442                	ld	s0,16(sp)
    8000226a:	64a2                	ld	s1,8(sp)
    8000226c:	6105                	addi	sp,sp,32
    8000226e:	8082                	ret

0000000080002270 <bunpin>:

void
bunpin(struct buf *b) {
    80002270:	1101                	addi	sp,sp,-32
    80002272:	ec06                	sd	ra,24(sp)
    80002274:	e822                	sd	s0,16(sp)
    80002276:	e426                	sd	s1,8(sp)
    80002278:	1000                	addi	s0,sp,32
    8000227a:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000227c:	0000d517          	auipc	a0,0xd
    80002280:	67c50513          	addi	a0,a0,1660 # 8000f8f8 <bcache>
    80002284:	764030ef          	jal	800059e8 <acquire>
  b->refcnt--;
    80002288:	40bc                	lw	a5,64(s1)
    8000228a:	37fd                	addiw	a5,a5,-1
    8000228c:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    8000228e:	0000d517          	auipc	a0,0xd
    80002292:	66a50513          	addi	a0,a0,1642 # 8000f8f8 <bcache>
    80002296:	7e6030ef          	jal	80005a7c <release>
}
    8000229a:	60e2                	ld	ra,24(sp)
    8000229c:	6442                	ld	s0,16(sp)
    8000229e:	64a2                	ld	s1,8(sp)
    800022a0:	6105                	addi	sp,sp,32
    800022a2:	8082                	ret

00000000800022a4 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800022a4:	1101                	addi	sp,sp,-32
    800022a6:	ec06                	sd	ra,24(sp)
    800022a8:	e822                	sd	s0,16(sp)
    800022aa:	e426                	sd	s1,8(sp)
    800022ac:	e04a                	sd	s2,0(sp)
    800022ae:	1000                	addi	s0,sp,32
    800022b0:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800022b2:	00d5d79b          	srliw	a5,a1,0xd
    800022b6:	00016597          	auipc	a1,0x16
    800022ba:	d1e5a583          	lw	a1,-738(a1) # 80017fd4 <sb+0x1c>
    800022be:	9dbd                	addw	a1,a1,a5
    800022c0:	df1ff0ef          	jal	800020b0 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800022c4:	0074f713          	andi	a4,s1,7
    800022c8:	4785                	li	a5,1
    800022ca:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    800022ce:	14ce                	slli	s1,s1,0x33
  if((bp->data[bi/8] & m) == 0)
    800022d0:	90d9                	srli	s1,s1,0x36
    800022d2:	00950733          	add	a4,a0,s1
    800022d6:	05874703          	lbu	a4,88(a4)
    800022da:	00e7f6b3          	and	a3,a5,a4
    800022de:	c29d                	beqz	a3,80002304 <bfree+0x60>
    800022e0:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    800022e2:	94aa                	add	s1,s1,a0
    800022e4:	fff7c793          	not	a5,a5
    800022e8:	8f7d                	and	a4,a4,a5
    800022ea:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    800022ee:	000010ef          	jal	800032ee <log_write>
  brelse(bp);
    800022f2:	854a                	mv	a0,s2
    800022f4:	ec5ff0ef          	jal	800021b8 <brelse>
}
    800022f8:	60e2                	ld	ra,24(sp)
    800022fa:	6442                	ld	s0,16(sp)
    800022fc:	64a2                	ld	s1,8(sp)
    800022fe:	6902                	ld	s2,0(sp)
    80002300:	6105                	addi	sp,sp,32
    80002302:	8082                	ret
    panic("freeing free block");
    80002304:	00005517          	auipc	a0,0x5
    80002308:	07c50513          	addi	a0,a0,124 # 80007380 <etext+0x380>
    8000230c:	41a030ef          	jal	80005726 <panic>

0000000080002310 <balloc>:
{
    80002310:	715d                	addi	sp,sp,-80
    80002312:	e486                	sd	ra,72(sp)
    80002314:	e0a2                	sd	s0,64(sp)
    80002316:	fc26                	sd	s1,56(sp)
    80002318:	0880                	addi	s0,sp,80
  for(b = 0; b < sb.size; b += BPB){
    8000231a:	00016797          	auipc	a5,0x16
    8000231e:	ca27a783          	lw	a5,-862(a5) # 80017fbc <sb+0x4>
    80002322:	0e078263          	beqz	a5,80002406 <balloc+0xf6>
    80002326:	f84a                	sd	s2,48(sp)
    80002328:	f44e                	sd	s3,40(sp)
    8000232a:	f052                	sd	s4,32(sp)
    8000232c:	ec56                	sd	s5,24(sp)
    8000232e:	e85a                	sd	s6,16(sp)
    80002330:	e45e                	sd	s7,8(sp)
    80002332:	e062                	sd	s8,0(sp)
    80002334:	8baa                	mv	s7,a0
    80002336:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002338:	00016b17          	auipc	s6,0x16
    8000233c:	c80b0b13          	addi	s6,s6,-896 # 80017fb8 <sb>
      m = 1 << (bi % 8);
    80002340:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002342:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002344:	6c09                	lui	s8,0x2
    80002346:	a09d                	j	800023ac <balloc+0x9c>
        bp->data[bi/8] |= m;  // Mark block in use.
    80002348:	97ca                	add	a5,a5,s2
    8000234a:	8e55                	or	a2,a2,a3
    8000234c:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002350:	854a                	mv	a0,s2
    80002352:	79d000ef          	jal	800032ee <log_write>
        brelse(bp);
    80002356:	854a                	mv	a0,s2
    80002358:	e61ff0ef          	jal	800021b8 <brelse>
  bp = bread(dev, bno);
    8000235c:	85a6                	mv	a1,s1
    8000235e:	855e                	mv	a0,s7
    80002360:	d51ff0ef          	jal	800020b0 <bread>
    80002364:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002366:	40000613          	li	a2,1024
    8000236a:	4581                	li	a1,0
    8000236c:	05850513          	addi	a0,a0,88
    80002370:	e15fd0ef          	jal	80000184 <memset>
  log_write(bp);
    80002374:	854a                	mv	a0,s2
    80002376:	779000ef          	jal	800032ee <log_write>
  brelse(bp);
    8000237a:	854a                	mv	a0,s2
    8000237c:	e3dff0ef          	jal	800021b8 <brelse>
}
    80002380:	7942                	ld	s2,48(sp)
    80002382:	79a2                	ld	s3,40(sp)
    80002384:	7a02                	ld	s4,32(sp)
    80002386:	6ae2                	ld	s5,24(sp)
    80002388:	6b42                	ld	s6,16(sp)
    8000238a:	6ba2                	ld	s7,8(sp)
    8000238c:	6c02                	ld	s8,0(sp)
}
    8000238e:	8526                	mv	a0,s1
    80002390:	60a6                	ld	ra,72(sp)
    80002392:	6406                	ld	s0,64(sp)
    80002394:	74e2                	ld	s1,56(sp)
    80002396:	6161                	addi	sp,sp,80
    80002398:	8082                	ret
    brelse(bp);
    8000239a:	854a                	mv	a0,s2
    8000239c:	e1dff0ef          	jal	800021b8 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800023a0:	015c0abb          	addw	s5,s8,s5
    800023a4:	004b2783          	lw	a5,4(s6)
    800023a8:	04faf863          	bgeu	s5,a5,800023f8 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800023ac:	40dad59b          	sraiw	a1,s5,0xd
    800023b0:	01cb2783          	lw	a5,28(s6)
    800023b4:	9dbd                	addw	a1,a1,a5
    800023b6:	855e                	mv	a0,s7
    800023b8:	cf9ff0ef          	jal	800020b0 <bread>
    800023bc:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800023be:	004b2503          	lw	a0,4(s6)
    800023c2:	84d6                	mv	s1,s5
    800023c4:	4701                	li	a4,0
    800023c6:	fca4fae3          	bgeu	s1,a0,8000239a <balloc+0x8a>
      m = 1 << (bi % 8);
    800023ca:	00777693          	andi	a3,a4,7
    800023ce:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    800023d2:	41f7579b          	sraiw	a5,a4,0x1f
    800023d6:	01d7d79b          	srliw	a5,a5,0x1d
    800023da:	9fb9                	addw	a5,a5,a4
    800023dc:	4037d79b          	sraiw	a5,a5,0x3
    800023e0:	00f90633          	add	a2,s2,a5
    800023e4:	05864603          	lbu	a2,88(a2)
    800023e8:	00c6f5b3          	and	a1,a3,a2
    800023ec:	ddb1                	beqz	a1,80002348 <balloc+0x38>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800023ee:	2705                	addiw	a4,a4,1
    800023f0:	2485                	addiw	s1,s1,1
    800023f2:	fd471ae3          	bne	a4,s4,800023c6 <balloc+0xb6>
    800023f6:	b755                	j	8000239a <balloc+0x8a>
    800023f8:	7942                	ld	s2,48(sp)
    800023fa:	79a2                	ld	s3,40(sp)
    800023fc:	7a02                	ld	s4,32(sp)
    800023fe:	6ae2                	ld	s5,24(sp)
    80002400:	6b42                	ld	s6,16(sp)
    80002402:	6ba2                	ld	s7,8(sp)
    80002404:	6c02                	ld	s8,0(sp)
  printf("balloc: out of blocks\n");
    80002406:	00005517          	auipc	a0,0x5
    8000240a:	f9250513          	addi	a0,a0,-110 # 80007398 <etext+0x398>
    8000240e:	7ef020ef          	jal	800053fc <printf>
  return 0;
    80002412:	4481                	li	s1,0
    80002414:	bfad                	j	8000238e <balloc+0x7e>

0000000080002416 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002416:	7179                	addi	sp,sp,-48
    80002418:	f406                	sd	ra,40(sp)
    8000241a:	f022                	sd	s0,32(sp)
    8000241c:	ec26                	sd	s1,24(sp)
    8000241e:	e84a                	sd	s2,16(sp)
    80002420:	e44e                	sd	s3,8(sp)
    80002422:	1800                	addi	s0,sp,48
    80002424:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80002426:	47ad                	li	a5,11
    80002428:	02b7e363          	bltu	a5,a1,8000244e <bmap+0x38>
    if((addr = ip->addrs[bn]) == 0){
    8000242c:	02059793          	slli	a5,a1,0x20
    80002430:	01e7d593          	srli	a1,a5,0x1e
    80002434:	00b509b3          	add	s3,a0,a1
    80002438:	0509a483          	lw	s1,80(s3)
    8000243c:	e0b5                	bnez	s1,800024a0 <bmap+0x8a>
      addr = balloc(ip->dev);
    8000243e:	4108                	lw	a0,0(a0)
    80002440:	ed1ff0ef          	jal	80002310 <balloc>
    80002444:	84aa                	mv	s1,a0
      if(addr == 0)
    80002446:	cd29                	beqz	a0,800024a0 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80002448:	04a9a823          	sw	a0,80(s3)
    8000244c:	a891                	j	800024a0 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    8000244e:	ff45879b          	addiw	a5,a1,-12
    80002452:	873e                	mv	a4,a5
    80002454:	89be                	mv	s3,a5

  if(bn < NINDIRECT){
    80002456:	0ff00793          	li	a5,255
    8000245a:	06e7e763          	bltu	a5,a4,800024c8 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    8000245e:	08052483          	lw	s1,128(a0)
    80002462:	e891                	bnez	s1,80002476 <bmap+0x60>
      addr = balloc(ip->dev);
    80002464:	4108                	lw	a0,0(a0)
    80002466:	eabff0ef          	jal	80002310 <balloc>
    8000246a:	84aa                	mv	s1,a0
      if(addr == 0)
    8000246c:	c915                	beqz	a0,800024a0 <bmap+0x8a>
    8000246e:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002470:	08a92023          	sw	a0,128(s2)
    80002474:	a011                	j	80002478 <bmap+0x62>
    80002476:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80002478:	85a6                	mv	a1,s1
    8000247a:	00092503          	lw	a0,0(s2)
    8000247e:	c33ff0ef          	jal	800020b0 <bread>
    80002482:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80002484:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80002488:	02099713          	slli	a4,s3,0x20
    8000248c:	01e75593          	srli	a1,a4,0x1e
    80002490:	97ae                	add	a5,a5,a1
    80002492:	89be                	mv	s3,a5
    80002494:	4384                	lw	s1,0(a5)
    80002496:	cc89                	beqz	s1,800024b0 <bmap+0x9a>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80002498:	8552                	mv	a0,s4
    8000249a:	d1fff0ef          	jal	800021b8 <brelse>
    return addr;
    8000249e:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800024a0:	8526                	mv	a0,s1
    800024a2:	70a2                	ld	ra,40(sp)
    800024a4:	7402                	ld	s0,32(sp)
    800024a6:	64e2                	ld	s1,24(sp)
    800024a8:	6942                	ld	s2,16(sp)
    800024aa:	69a2                	ld	s3,8(sp)
    800024ac:	6145                	addi	sp,sp,48
    800024ae:	8082                	ret
      addr = balloc(ip->dev);
    800024b0:	00092503          	lw	a0,0(s2)
    800024b4:	e5dff0ef          	jal	80002310 <balloc>
    800024b8:	84aa                	mv	s1,a0
      if(addr){
    800024ba:	dd79                	beqz	a0,80002498 <bmap+0x82>
        a[bn] = addr;
    800024bc:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800024c0:	8552                	mv	a0,s4
    800024c2:	62d000ef          	jal	800032ee <log_write>
    800024c6:	bfc9                	j	80002498 <bmap+0x82>
    800024c8:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800024ca:	00005517          	auipc	a0,0x5
    800024ce:	ee650513          	addi	a0,a0,-282 # 800073b0 <etext+0x3b0>
    800024d2:	254030ef          	jal	80005726 <panic>

00000000800024d6 <iget>:
{
    800024d6:	7179                	addi	sp,sp,-48
    800024d8:	f406                	sd	ra,40(sp)
    800024da:	f022                	sd	s0,32(sp)
    800024dc:	ec26                	sd	s1,24(sp)
    800024de:	e84a                	sd	s2,16(sp)
    800024e0:	e44e                	sd	s3,8(sp)
    800024e2:	e052                	sd	s4,0(sp)
    800024e4:	1800                	addi	s0,sp,48
    800024e6:	892a                	mv	s2,a0
    800024e8:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800024ea:	00016517          	auipc	a0,0x16
    800024ee:	aee50513          	addi	a0,a0,-1298 # 80017fd8 <itable>
    800024f2:	4f6030ef          	jal	800059e8 <acquire>
  empty = 0;
    800024f6:	4981                	li	s3,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800024f8:	00016497          	auipc	s1,0x16
    800024fc:	af848493          	addi	s1,s1,-1288 # 80017ff0 <itable+0x18>
    80002500:	00017697          	auipc	a3,0x17
    80002504:	58068693          	addi	a3,a3,1408 # 80019a80 <log>
    80002508:	a809                	j	8000251a <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    8000250a:	e781                	bnez	a5,80002512 <iget+0x3c>
    8000250c:	00099363          	bnez	s3,80002512 <iget+0x3c>
      empty = ip;
    80002510:	89a6                	mv	s3,s1
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002512:	08848493          	addi	s1,s1,136
    80002516:	02d48563          	beq	s1,a3,80002540 <iget+0x6a>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000251a:	449c                	lw	a5,8(s1)
    8000251c:	fef057e3          	blez	a5,8000250a <iget+0x34>
    80002520:	4098                	lw	a4,0(s1)
    80002522:	ff2718e3          	bne	a4,s2,80002512 <iget+0x3c>
    80002526:	40d8                	lw	a4,4(s1)
    80002528:	ff4715e3          	bne	a4,s4,80002512 <iget+0x3c>
      ip->ref++;
    8000252c:	2785                	addiw	a5,a5,1
    8000252e:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80002530:	00016517          	auipc	a0,0x16
    80002534:	aa850513          	addi	a0,a0,-1368 # 80017fd8 <itable>
    80002538:	544030ef          	jal	80005a7c <release>
      return ip;
    8000253c:	89a6                	mv	s3,s1
    8000253e:	a015                	j	80002562 <iget+0x8c>
  if(empty == 0)
    80002540:	02098a63          	beqz	s3,80002574 <iget+0x9e>
  ip->dev = dev;
    80002544:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    80002548:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    8000254c:	4785                	li	a5,1
    8000254e:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    80002552:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    80002556:	00016517          	auipc	a0,0x16
    8000255a:	a8250513          	addi	a0,a0,-1406 # 80017fd8 <itable>
    8000255e:	51e030ef          	jal	80005a7c <release>
}
    80002562:	854e                	mv	a0,s3
    80002564:	70a2                	ld	ra,40(sp)
    80002566:	7402                	ld	s0,32(sp)
    80002568:	64e2                	ld	s1,24(sp)
    8000256a:	6942                	ld	s2,16(sp)
    8000256c:	69a2                	ld	s3,8(sp)
    8000256e:	6a02                	ld	s4,0(sp)
    80002570:	6145                	addi	sp,sp,48
    80002572:	8082                	ret
    panic("iget: no inodes");
    80002574:	00005517          	auipc	a0,0x5
    80002578:	e5450513          	addi	a0,a0,-428 # 800073c8 <etext+0x3c8>
    8000257c:	1aa030ef          	jal	80005726 <panic>

0000000080002580 <iinit>:
{
    80002580:	7179                	addi	sp,sp,-48
    80002582:	f406                	sd	ra,40(sp)
    80002584:	f022                	sd	s0,32(sp)
    80002586:	ec26                	sd	s1,24(sp)
    80002588:	e84a                	sd	s2,16(sp)
    8000258a:	e44e                	sd	s3,8(sp)
    8000258c:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    8000258e:	00005597          	auipc	a1,0x5
    80002592:	e4a58593          	addi	a1,a1,-438 # 800073d8 <etext+0x3d8>
    80002596:	00016517          	auipc	a0,0x16
    8000259a:	a4250513          	addi	a0,a0,-1470 # 80017fd8 <itable>
    8000259e:	3c0030ef          	jal	8000595e <initlock>
  for(i = 0; i < NINODE; i++) {
    800025a2:	00016497          	auipc	s1,0x16
    800025a6:	a5e48493          	addi	s1,s1,-1442 # 80018000 <itable+0x28>
    800025aa:	00017997          	auipc	s3,0x17
    800025ae:	4e698993          	addi	s3,s3,1254 # 80019a90 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800025b2:	00005917          	auipc	s2,0x5
    800025b6:	e2e90913          	addi	s2,s2,-466 # 800073e0 <etext+0x3e0>
    800025ba:	85ca                	mv	a1,s2
    800025bc:	8526                	mv	a0,s1
    800025be:	5f5000ef          	jal	800033b2 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    800025c2:	08848493          	addi	s1,s1,136
    800025c6:	ff349ae3          	bne	s1,s3,800025ba <iinit+0x3a>
}
    800025ca:	70a2                	ld	ra,40(sp)
    800025cc:	7402                	ld	s0,32(sp)
    800025ce:	64e2                	ld	s1,24(sp)
    800025d0:	6942                	ld	s2,16(sp)
    800025d2:	69a2                	ld	s3,8(sp)
    800025d4:	6145                	addi	sp,sp,48
    800025d6:	8082                	ret

00000000800025d8 <ialloc>:
{
    800025d8:	7139                	addi	sp,sp,-64
    800025da:	fc06                	sd	ra,56(sp)
    800025dc:	f822                	sd	s0,48(sp)
    800025de:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    800025e0:	00016717          	auipc	a4,0x16
    800025e4:	9e472703          	lw	a4,-1564(a4) # 80017fc4 <sb+0xc>
    800025e8:	4785                	li	a5,1
    800025ea:	06e7f063          	bgeu	a5,a4,8000264a <ialloc+0x72>
    800025ee:	f426                	sd	s1,40(sp)
    800025f0:	f04a                	sd	s2,32(sp)
    800025f2:	ec4e                	sd	s3,24(sp)
    800025f4:	e852                	sd	s4,16(sp)
    800025f6:	e456                	sd	s5,8(sp)
    800025f8:	e05a                	sd	s6,0(sp)
    800025fa:	8aaa                	mv	s5,a0
    800025fc:	8b2e                	mv	s6,a1
    800025fe:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    80002600:	00016a17          	auipc	s4,0x16
    80002604:	9b8a0a13          	addi	s4,s4,-1608 # 80017fb8 <sb>
    80002608:	00495593          	srli	a1,s2,0x4
    8000260c:	018a2783          	lw	a5,24(s4)
    80002610:	9dbd                	addw	a1,a1,a5
    80002612:	8556                	mv	a0,s5
    80002614:	a9dff0ef          	jal	800020b0 <bread>
    80002618:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    8000261a:	05850993          	addi	s3,a0,88
    8000261e:	00f97793          	andi	a5,s2,15
    80002622:	079a                	slli	a5,a5,0x6
    80002624:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80002626:	00099783          	lh	a5,0(s3)
    8000262a:	cb9d                	beqz	a5,80002660 <ialloc+0x88>
    brelse(bp);
    8000262c:	b8dff0ef          	jal	800021b8 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80002630:	0905                	addi	s2,s2,1
    80002632:	00ca2703          	lw	a4,12(s4)
    80002636:	0009079b          	sext.w	a5,s2
    8000263a:	fce7e7e3          	bltu	a5,a4,80002608 <ialloc+0x30>
    8000263e:	74a2                	ld	s1,40(sp)
    80002640:	7902                	ld	s2,32(sp)
    80002642:	69e2                	ld	s3,24(sp)
    80002644:	6a42                	ld	s4,16(sp)
    80002646:	6aa2                	ld	s5,8(sp)
    80002648:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    8000264a:	00005517          	auipc	a0,0x5
    8000264e:	d9e50513          	addi	a0,a0,-610 # 800073e8 <etext+0x3e8>
    80002652:	5ab020ef          	jal	800053fc <printf>
  return 0;
    80002656:	4501                	li	a0,0
}
    80002658:	70e2                	ld	ra,56(sp)
    8000265a:	7442                	ld	s0,48(sp)
    8000265c:	6121                	addi	sp,sp,64
    8000265e:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80002660:	04000613          	li	a2,64
    80002664:	4581                	li	a1,0
    80002666:	854e                	mv	a0,s3
    80002668:	b1dfd0ef          	jal	80000184 <memset>
      dip->type = type;
    8000266c:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80002670:	8526                	mv	a0,s1
    80002672:	47d000ef          	jal	800032ee <log_write>
      brelse(bp);
    80002676:	8526                	mv	a0,s1
    80002678:	b41ff0ef          	jal	800021b8 <brelse>
      return iget(dev, inum);
    8000267c:	0009059b          	sext.w	a1,s2
    80002680:	8556                	mv	a0,s5
    80002682:	e55ff0ef          	jal	800024d6 <iget>
    80002686:	74a2                	ld	s1,40(sp)
    80002688:	7902                	ld	s2,32(sp)
    8000268a:	69e2                	ld	s3,24(sp)
    8000268c:	6a42                	ld	s4,16(sp)
    8000268e:	6aa2                	ld	s5,8(sp)
    80002690:	6b02                	ld	s6,0(sp)
    80002692:	b7d9                	j	80002658 <ialloc+0x80>

0000000080002694 <iupdate>:
{
    80002694:	1101                	addi	sp,sp,-32
    80002696:	ec06                	sd	ra,24(sp)
    80002698:	e822                	sd	s0,16(sp)
    8000269a:	e426                	sd	s1,8(sp)
    8000269c:	e04a                	sd	s2,0(sp)
    8000269e:	1000                	addi	s0,sp,32
    800026a0:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800026a2:	415c                	lw	a5,4(a0)
    800026a4:	0047d79b          	srliw	a5,a5,0x4
    800026a8:	00016597          	auipc	a1,0x16
    800026ac:	9285a583          	lw	a1,-1752(a1) # 80017fd0 <sb+0x18>
    800026b0:	9dbd                	addw	a1,a1,a5
    800026b2:	4108                	lw	a0,0(a0)
    800026b4:	9fdff0ef          	jal	800020b0 <bread>
    800026b8:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    800026ba:	05850793          	addi	a5,a0,88
    800026be:	40d8                	lw	a4,4(s1)
    800026c0:	8b3d                	andi	a4,a4,15
    800026c2:	071a                	slli	a4,a4,0x6
    800026c4:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    800026c6:	04449703          	lh	a4,68(s1)
    800026ca:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800026ce:	04649703          	lh	a4,70(s1)
    800026d2:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800026d6:	04849703          	lh	a4,72(s1)
    800026da:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800026de:	04a49703          	lh	a4,74(s1)
    800026e2:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800026e6:	44f8                	lw	a4,76(s1)
    800026e8:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800026ea:	03400613          	li	a2,52
    800026ee:	05048593          	addi	a1,s1,80
    800026f2:	00c78513          	addi	a0,a5,12
    800026f6:	aeffd0ef          	jal	800001e4 <memmove>
  log_write(bp);
    800026fa:	854a                	mv	a0,s2
    800026fc:	3f3000ef          	jal	800032ee <log_write>
  brelse(bp);
    80002700:	854a                	mv	a0,s2
    80002702:	ab7ff0ef          	jal	800021b8 <brelse>
}
    80002706:	60e2                	ld	ra,24(sp)
    80002708:	6442                	ld	s0,16(sp)
    8000270a:	64a2                	ld	s1,8(sp)
    8000270c:	6902                	ld	s2,0(sp)
    8000270e:	6105                	addi	sp,sp,32
    80002710:	8082                	ret

0000000080002712 <idup>:
{
    80002712:	1101                	addi	sp,sp,-32
    80002714:	ec06                	sd	ra,24(sp)
    80002716:	e822                	sd	s0,16(sp)
    80002718:	e426                	sd	s1,8(sp)
    8000271a:	1000                	addi	s0,sp,32
    8000271c:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000271e:	00016517          	auipc	a0,0x16
    80002722:	8ba50513          	addi	a0,a0,-1862 # 80017fd8 <itable>
    80002726:	2c2030ef          	jal	800059e8 <acquire>
  ip->ref++;
    8000272a:	449c                	lw	a5,8(s1)
    8000272c:	2785                	addiw	a5,a5,1
    8000272e:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80002730:	00016517          	auipc	a0,0x16
    80002734:	8a850513          	addi	a0,a0,-1880 # 80017fd8 <itable>
    80002738:	344030ef          	jal	80005a7c <release>
}
    8000273c:	8526                	mv	a0,s1
    8000273e:	60e2                	ld	ra,24(sp)
    80002740:	6442                	ld	s0,16(sp)
    80002742:	64a2                	ld	s1,8(sp)
    80002744:	6105                	addi	sp,sp,32
    80002746:	8082                	ret

0000000080002748 <ilock>:
{
    80002748:	1101                	addi	sp,sp,-32
    8000274a:	ec06                	sd	ra,24(sp)
    8000274c:	e822                	sd	s0,16(sp)
    8000274e:	e426                	sd	s1,8(sp)
    80002750:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80002752:	cd19                	beqz	a0,80002770 <ilock+0x28>
    80002754:	84aa                	mv	s1,a0
    80002756:	451c                	lw	a5,8(a0)
    80002758:	00f05c63          	blez	a5,80002770 <ilock+0x28>
  acquiresleep(&ip->lock);
    8000275c:	0541                	addi	a0,a0,16
    8000275e:	48b000ef          	jal	800033e8 <acquiresleep>
  if(ip->valid == 0){
    80002762:	40bc                	lw	a5,64(s1)
    80002764:	cf89                	beqz	a5,8000277e <ilock+0x36>
}
    80002766:	60e2                	ld	ra,24(sp)
    80002768:	6442                	ld	s0,16(sp)
    8000276a:	64a2                	ld	s1,8(sp)
    8000276c:	6105                	addi	sp,sp,32
    8000276e:	8082                	ret
    80002770:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80002772:	00005517          	auipc	a0,0x5
    80002776:	c8e50513          	addi	a0,a0,-882 # 80007400 <etext+0x400>
    8000277a:	7ad020ef          	jal	80005726 <panic>
    8000277e:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80002780:	40dc                	lw	a5,4(s1)
    80002782:	0047d79b          	srliw	a5,a5,0x4
    80002786:	00016597          	auipc	a1,0x16
    8000278a:	84a5a583          	lw	a1,-1974(a1) # 80017fd0 <sb+0x18>
    8000278e:	9dbd                	addw	a1,a1,a5
    80002790:	4088                	lw	a0,0(s1)
    80002792:	91fff0ef          	jal	800020b0 <bread>
    80002796:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80002798:	05850593          	addi	a1,a0,88
    8000279c:	40dc                	lw	a5,4(s1)
    8000279e:	8bbd                	andi	a5,a5,15
    800027a0:	079a                	slli	a5,a5,0x6
    800027a2:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800027a4:	00059783          	lh	a5,0(a1)
    800027a8:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800027ac:	00259783          	lh	a5,2(a1)
    800027b0:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800027b4:	00459783          	lh	a5,4(a1)
    800027b8:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800027bc:	00659783          	lh	a5,6(a1)
    800027c0:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800027c4:	459c                	lw	a5,8(a1)
    800027c6:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    800027c8:	03400613          	li	a2,52
    800027cc:	05b1                	addi	a1,a1,12
    800027ce:	05048513          	addi	a0,s1,80
    800027d2:	a13fd0ef          	jal	800001e4 <memmove>
    brelse(bp);
    800027d6:	854a                	mv	a0,s2
    800027d8:	9e1ff0ef          	jal	800021b8 <brelse>
    ip->valid = 1;
    800027dc:	4785                	li	a5,1
    800027de:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    800027e0:	04449783          	lh	a5,68(s1)
    800027e4:	c399                	beqz	a5,800027ea <ilock+0xa2>
    800027e6:	6902                	ld	s2,0(sp)
    800027e8:	bfbd                	j	80002766 <ilock+0x1e>
      panic("ilock: no type");
    800027ea:	00005517          	auipc	a0,0x5
    800027ee:	c1e50513          	addi	a0,a0,-994 # 80007408 <etext+0x408>
    800027f2:	735020ef          	jal	80005726 <panic>

00000000800027f6 <iunlock>:
{
    800027f6:	1101                	addi	sp,sp,-32
    800027f8:	ec06                	sd	ra,24(sp)
    800027fa:	e822                	sd	s0,16(sp)
    800027fc:	e426                	sd	s1,8(sp)
    800027fe:	e04a                	sd	s2,0(sp)
    80002800:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80002802:	c505                	beqz	a0,8000282a <iunlock+0x34>
    80002804:	84aa                	mv	s1,a0
    80002806:	01050913          	addi	s2,a0,16
    8000280a:	854a                	mv	a0,s2
    8000280c:	45b000ef          	jal	80003466 <holdingsleep>
    80002810:	cd09                	beqz	a0,8000282a <iunlock+0x34>
    80002812:	449c                	lw	a5,8(s1)
    80002814:	00f05b63          	blez	a5,8000282a <iunlock+0x34>
  releasesleep(&ip->lock);
    80002818:	854a                	mv	a0,s2
    8000281a:	415000ef          	jal	8000342e <releasesleep>
}
    8000281e:	60e2                	ld	ra,24(sp)
    80002820:	6442                	ld	s0,16(sp)
    80002822:	64a2                	ld	s1,8(sp)
    80002824:	6902                	ld	s2,0(sp)
    80002826:	6105                	addi	sp,sp,32
    80002828:	8082                	ret
    panic("iunlock");
    8000282a:	00005517          	auipc	a0,0x5
    8000282e:	bee50513          	addi	a0,a0,-1042 # 80007418 <etext+0x418>
    80002832:	6f5020ef          	jal	80005726 <panic>

0000000080002836 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80002836:	7179                	addi	sp,sp,-48
    80002838:	f406                	sd	ra,40(sp)
    8000283a:	f022                	sd	s0,32(sp)
    8000283c:	ec26                	sd	s1,24(sp)
    8000283e:	e84a                	sd	s2,16(sp)
    80002840:	e44e                	sd	s3,8(sp)
    80002842:	1800                	addi	s0,sp,48
    80002844:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80002846:	05050493          	addi	s1,a0,80
    8000284a:	08050913          	addi	s2,a0,128
    8000284e:	a021                	j	80002856 <itrunc+0x20>
    80002850:	0491                	addi	s1,s1,4
    80002852:	01248b63          	beq	s1,s2,80002868 <itrunc+0x32>
    if(ip->addrs[i]){
    80002856:	408c                	lw	a1,0(s1)
    80002858:	dde5                	beqz	a1,80002850 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    8000285a:	0009a503          	lw	a0,0(s3)
    8000285e:	a47ff0ef          	jal	800022a4 <bfree>
      ip->addrs[i] = 0;
    80002862:	0004a023          	sw	zero,0(s1)
    80002866:	b7ed                	j	80002850 <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    80002868:	0809a583          	lw	a1,128(s3)
    8000286c:	ed89                	bnez	a1,80002886 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    8000286e:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80002872:	854e                	mv	a0,s3
    80002874:	e21ff0ef          	jal	80002694 <iupdate>
}
    80002878:	70a2                	ld	ra,40(sp)
    8000287a:	7402                	ld	s0,32(sp)
    8000287c:	64e2                	ld	s1,24(sp)
    8000287e:	6942                	ld	s2,16(sp)
    80002880:	69a2                	ld	s3,8(sp)
    80002882:	6145                	addi	sp,sp,48
    80002884:	8082                	ret
    80002886:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80002888:	0009a503          	lw	a0,0(s3)
    8000288c:	825ff0ef          	jal	800020b0 <bread>
    80002890:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80002892:	05850493          	addi	s1,a0,88
    80002896:	45850913          	addi	s2,a0,1112
    8000289a:	a021                	j	800028a2 <itrunc+0x6c>
    8000289c:	0491                	addi	s1,s1,4
    8000289e:	01248963          	beq	s1,s2,800028b0 <itrunc+0x7a>
      if(a[j])
    800028a2:	408c                	lw	a1,0(s1)
    800028a4:	dde5                	beqz	a1,8000289c <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800028a6:	0009a503          	lw	a0,0(s3)
    800028aa:	9fbff0ef          	jal	800022a4 <bfree>
    800028ae:	b7fd                	j	8000289c <itrunc+0x66>
    brelse(bp);
    800028b0:	8552                	mv	a0,s4
    800028b2:	907ff0ef          	jal	800021b8 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800028b6:	0809a583          	lw	a1,128(s3)
    800028ba:	0009a503          	lw	a0,0(s3)
    800028be:	9e7ff0ef          	jal	800022a4 <bfree>
    ip->addrs[NDIRECT] = 0;
    800028c2:	0809a023          	sw	zero,128(s3)
    800028c6:	6a02                	ld	s4,0(sp)
    800028c8:	b75d                	j	8000286e <itrunc+0x38>

00000000800028ca <iput>:
{
    800028ca:	1101                	addi	sp,sp,-32
    800028cc:	ec06                	sd	ra,24(sp)
    800028ce:	e822                	sd	s0,16(sp)
    800028d0:	e426                	sd	s1,8(sp)
    800028d2:	1000                	addi	s0,sp,32
    800028d4:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800028d6:	00015517          	auipc	a0,0x15
    800028da:	70250513          	addi	a0,a0,1794 # 80017fd8 <itable>
    800028de:	10a030ef          	jal	800059e8 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800028e2:	4498                	lw	a4,8(s1)
    800028e4:	4785                	li	a5,1
    800028e6:	02f70063          	beq	a4,a5,80002906 <iput+0x3c>
  ip->ref--;
    800028ea:	449c                	lw	a5,8(s1)
    800028ec:	37fd                	addiw	a5,a5,-1
    800028ee:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800028f0:	00015517          	auipc	a0,0x15
    800028f4:	6e850513          	addi	a0,a0,1768 # 80017fd8 <itable>
    800028f8:	184030ef          	jal	80005a7c <release>
}
    800028fc:	60e2                	ld	ra,24(sp)
    800028fe:	6442                	ld	s0,16(sp)
    80002900:	64a2                	ld	s1,8(sp)
    80002902:	6105                	addi	sp,sp,32
    80002904:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80002906:	40bc                	lw	a5,64(s1)
    80002908:	d3ed                	beqz	a5,800028ea <iput+0x20>
    8000290a:	04a49783          	lh	a5,74(s1)
    8000290e:	fff1                	bnez	a5,800028ea <iput+0x20>
    80002910:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    80002912:	01048793          	addi	a5,s1,16
    80002916:	893e                	mv	s2,a5
    80002918:	853e                	mv	a0,a5
    8000291a:	2cf000ef          	jal	800033e8 <acquiresleep>
    release(&itable.lock);
    8000291e:	00015517          	auipc	a0,0x15
    80002922:	6ba50513          	addi	a0,a0,1722 # 80017fd8 <itable>
    80002926:	156030ef          	jal	80005a7c <release>
    itrunc(ip);
    8000292a:	8526                	mv	a0,s1
    8000292c:	f0bff0ef          	jal	80002836 <itrunc>
    ip->type = 0;
    80002930:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80002934:	8526                	mv	a0,s1
    80002936:	d5fff0ef          	jal	80002694 <iupdate>
    ip->valid = 0;
    8000293a:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    8000293e:	854a                	mv	a0,s2
    80002940:	2ef000ef          	jal	8000342e <releasesleep>
    acquire(&itable.lock);
    80002944:	00015517          	auipc	a0,0x15
    80002948:	69450513          	addi	a0,a0,1684 # 80017fd8 <itable>
    8000294c:	09c030ef          	jal	800059e8 <acquire>
    80002950:	6902                	ld	s2,0(sp)
    80002952:	bf61                	j	800028ea <iput+0x20>

0000000080002954 <iunlockput>:
{
    80002954:	1101                	addi	sp,sp,-32
    80002956:	ec06                	sd	ra,24(sp)
    80002958:	e822                	sd	s0,16(sp)
    8000295a:	e426                	sd	s1,8(sp)
    8000295c:	1000                	addi	s0,sp,32
    8000295e:	84aa                	mv	s1,a0
  iunlock(ip);
    80002960:	e97ff0ef          	jal	800027f6 <iunlock>
  iput(ip);
    80002964:	8526                	mv	a0,s1
    80002966:	f65ff0ef          	jal	800028ca <iput>
}
    8000296a:	60e2                	ld	ra,24(sp)
    8000296c:	6442                	ld	s0,16(sp)
    8000296e:	64a2                	ld	s1,8(sp)
    80002970:	6105                	addi	sp,sp,32
    80002972:	8082                	ret

0000000080002974 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002974:	00015717          	auipc	a4,0x15
    80002978:	65072703          	lw	a4,1616(a4) # 80017fc4 <sb+0xc>
    8000297c:	4785                	li	a5,1
    8000297e:	0ae7fe63          	bgeu	a5,a4,80002a3a <ireclaim+0xc6>
{
    80002982:	7139                	addi	sp,sp,-64
    80002984:	fc06                	sd	ra,56(sp)
    80002986:	f822                	sd	s0,48(sp)
    80002988:	f426                	sd	s1,40(sp)
    8000298a:	f04a                	sd	s2,32(sp)
    8000298c:	ec4e                	sd	s3,24(sp)
    8000298e:	e852                	sd	s4,16(sp)
    80002990:	e456                	sd	s5,8(sp)
    80002992:	e05a                	sd	s6,0(sp)
    80002994:	0080                	addi	s0,sp,64
    80002996:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002998:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000299a:	00015a17          	auipc	s4,0x15
    8000299e:	61ea0a13          	addi	s4,s4,1566 # 80017fb8 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    800029a2:	00005b17          	auipc	s6,0x5
    800029a6:	a7eb0b13          	addi	s6,s6,-1410 # 80007420 <etext+0x420>
    800029aa:	a099                	j	800029f0 <ireclaim+0x7c>
    800029ac:	85ce                	mv	a1,s3
    800029ae:	855a                	mv	a0,s6
    800029b0:	24d020ef          	jal	800053fc <printf>
      ip = iget(dev, inum);
    800029b4:	85ce                	mv	a1,s3
    800029b6:	8556                	mv	a0,s5
    800029b8:	b1fff0ef          	jal	800024d6 <iget>
    800029bc:	89aa                	mv	s3,a0
    brelse(bp);
    800029be:	854a                	mv	a0,s2
    800029c0:	ff8ff0ef          	jal	800021b8 <brelse>
    if (ip) {
    800029c4:	00098f63          	beqz	s3,800029e2 <ireclaim+0x6e>
      begin_op();
    800029c8:	78c000ef          	jal	80003154 <begin_op>
      ilock(ip);
    800029cc:	854e                	mv	a0,s3
    800029ce:	d7bff0ef          	jal	80002748 <ilock>
      iunlock(ip);
    800029d2:	854e                	mv	a0,s3
    800029d4:	e23ff0ef          	jal	800027f6 <iunlock>
      iput(ip);
    800029d8:	854e                	mv	a0,s3
    800029da:	ef1ff0ef          	jal	800028ca <iput>
      end_op();
    800029de:	7e6000ef          	jal	800031c4 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800029e2:	0485                	addi	s1,s1,1
    800029e4:	00ca2703          	lw	a4,12(s4)
    800029e8:	0004879b          	sext.w	a5,s1
    800029ec:	02e7fd63          	bgeu	a5,a4,80002a26 <ireclaim+0xb2>
    800029f0:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800029f4:	0044d593          	srli	a1,s1,0x4
    800029f8:	018a2783          	lw	a5,24(s4)
    800029fc:	9dbd                	addw	a1,a1,a5
    800029fe:	8556                	mv	a0,s5
    80002a00:	eb0ff0ef          	jal	800020b0 <bread>
    80002a04:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80002a06:	05850793          	addi	a5,a0,88
    80002a0a:	00f9f713          	andi	a4,s3,15
    80002a0e:	071a                	slli	a4,a4,0x6
    80002a10:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    80002a12:	00079703          	lh	a4,0(a5)
    80002a16:	c701                	beqz	a4,80002a1e <ireclaim+0xaa>
    80002a18:	00679783          	lh	a5,6(a5)
    80002a1c:	dbc1                	beqz	a5,800029ac <ireclaim+0x38>
    brelse(bp);
    80002a1e:	854a                	mv	a0,s2
    80002a20:	f98ff0ef          	jal	800021b8 <brelse>
    if (ip) {
    80002a24:	bf7d                	j	800029e2 <ireclaim+0x6e>
}
    80002a26:	70e2                	ld	ra,56(sp)
    80002a28:	7442                	ld	s0,48(sp)
    80002a2a:	74a2                	ld	s1,40(sp)
    80002a2c:	7902                	ld	s2,32(sp)
    80002a2e:	69e2                	ld	s3,24(sp)
    80002a30:	6a42                	ld	s4,16(sp)
    80002a32:	6aa2                	ld	s5,8(sp)
    80002a34:	6b02                	ld	s6,0(sp)
    80002a36:	6121                	addi	sp,sp,64
    80002a38:	8082                	ret
    80002a3a:	8082                	ret

0000000080002a3c <fsinit>:
fsinit(int dev) {
    80002a3c:	1101                	addi	sp,sp,-32
    80002a3e:	ec06                	sd	ra,24(sp)
    80002a40:	e822                	sd	s0,16(sp)
    80002a42:	e426                	sd	s1,8(sp)
    80002a44:	e04a                	sd	s2,0(sp)
    80002a46:	1000                	addi	s0,sp,32
    80002a48:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80002a4a:	4585                	li	a1,1
    80002a4c:	e64ff0ef          	jal	800020b0 <bread>
    80002a50:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80002a52:	02000613          	li	a2,32
    80002a56:	05850593          	addi	a1,a0,88
    80002a5a:	00015517          	auipc	a0,0x15
    80002a5e:	55e50513          	addi	a0,a0,1374 # 80017fb8 <sb>
    80002a62:	f82fd0ef          	jal	800001e4 <memmove>
  brelse(bp);
    80002a66:	8526                	mv	a0,s1
    80002a68:	f50ff0ef          	jal	800021b8 <brelse>
  if(sb.magic != FSMAGIC)
    80002a6c:	00015717          	auipc	a4,0x15
    80002a70:	54c72703          	lw	a4,1356(a4) # 80017fb8 <sb>
    80002a74:	102037b7          	lui	a5,0x10203
    80002a78:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80002a7c:	02f71263          	bne	a4,a5,80002aa0 <fsinit+0x64>
  initlog(dev, &sb);
    80002a80:	00015597          	auipc	a1,0x15
    80002a84:	53858593          	addi	a1,a1,1336 # 80017fb8 <sb>
    80002a88:	854a                	mv	a0,s2
    80002a8a:	648000ef          	jal	800030d2 <initlog>
  ireclaim(dev);
    80002a8e:	854a                	mv	a0,s2
    80002a90:	ee5ff0ef          	jal	80002974 <ireclaim>
}
    80002a94:	60e2                	ld	ra,24(sp)
    80002a96:	6442                	ld	s0,16(sp)
    80002a98:	64a2                	ld	s1,8(sp)
    80002a9a:	6902                	ld	s2,0(sp)
    80002a9c:	6105                	addi	sp,sp,32
    80002a9e:	8082                	ret
    panic("invalid file system");
    80002aa0:	00005517          	auipc	a0,0x5
    80002aa4:	9a050513          	addi	a0,a0,-1632 # 80007440 <etext+0x440>
    80002aa8:	47f020ef          	jal	80005726 <panic>

0000000080002aac <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80002aac:	1141                	addi	sp,sp,-16
    80002aae:	e406                	sd	ra,8(sp)
    80002ab0:	e022                	sd	s0,0(sp)
    80002ab2:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80002ab4:	411c                	lw	a5,0(a0)
    80002ab6:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80002ab8:	415c                	lw	a5,4(a0)
    80002aba:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80002abc:	04451783          	lh	a5,68(a0)
    80002ac0:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80002ac4:	04a51783          	lh	a5,74(a0)
    80002ac8:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80002acc:	04c56783          	lwu	a5,76(a0)
    80002ad0:	e99c                	sd	a5,16(a1)
}
    80002ad2:	60a2                	ld	ra,8(sp)
    80002ad4:	6402                	ld	s0,0(sp)
    80002ad6:	0141                	addi	sp,sp,16
    80002ad8:	8082                	ret

0000000080002ada <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80002ada:	457c                	lw	a5,76(a0)
    80002adc:	0ed7e663          	bltu	a5,a3,80002bc8 <readi+0xee>
{
    80002ae0:	7159                	addi	sp,sp,-112
    80002ae2:	f486                	sd	ra,104(sp)
    80002ae4:	f0a2                	sd	s0,96(sp)
    80002ae6:	eca6                	sd	s1,88(sp)
    80002ae8:	e0d2                	sd	s4,64(sp)
    80002aea:	fc56                	sd	s5,56(sp)
    80002aec:	f85a                	sd	s6,48(sp)
    80002aee:	f45e                	sd	s7,40(sp)
    80002af0:	1880                	addi	s0,sp,112
    80002af2:	8b2a                	mv	s6,a0
    80002af4:	8bae                	mv	s7,a1
    80002af6:	8a32                	mv	s4,a2
    80002af8:	84b6                	mv	s1,a3
    80002afa:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80002afc:	9f35                	addw	a4,a4,a3
    return 0;
    80002afe:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80002b00:	0ad76b63          	bltu	a4,a3,80002bb6 <readi+0xdc>
    80002b04:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    80002b06:	00e7f463          	bgeu	a5,a4,80002b0e <readi+0x34>
    n = ip->size - off;
    80002b0a:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002b0e:	080a8b63          	beqz	s5,80002ba4 <readi+0xca>
    80002b12:	e8ca                	sd	s2,80(sp)
    80002b14:	f062                	sd	s8,32(sp)
    80002b16:	ec66                	sd	s9,24(sp)
    80002b18:	e86a                	sd	s10,16(sp)
    80002b1a:	e46e                	sd	s11,8(sp)
    80002b1c:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80002b1e:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80002b22:	5c7d                	li	s8,-1
    80002b24:	a80d                	j	80002b56 <readi+0x7c>
    80002b26:	020d1d93          	slli	s11,s10,0x20
    80002b2a:	020ddd93          	srli	s11,s11,0x20
    80002b2e:	05890613          	addi	a2,s2,88
    80002b32:	86ee                	mv	a3,s11
    80002b34:	963e                	add	a2,a2,a5
    80002b36:	85d2                	mv	a1,s4
    80002b38:	855e                	mv	a0,s7
    80002b3a:	bfbfe0ef          	jal	80001734 <either_copyout>
    80002b3e:	05850363          	beq	a0,s8,80002b84 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80002b42:	854a                	mv	a0,s2
    80002b44:	e74ff0ef          	jal	800021b8 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002b48:	013d09bb          	addw	s3,s10,s3
    80002b4c:	009d04bb          	addw	s1,s10,s1
    80002b50:	9a6e                	add	s4,s4,s11
    80002b52:	0559f363          	bgeu	s3,s5,80002b98 <readi+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80002b56:	00a4d59b          	srliw	a1,s1,0xa
    80002b5a:	855a                	mv	a0,s6
    80002b5c:	8bbff0ef          	jal	80002416 <bmap>
    80002b60:	85aa                	mv	a1,a0
    if(addr == 0)
    80002b62:	c139                	beqz	a0,80002ba8 <readi+0xce>
    bp = bread(ip->dev, addr);
    80002b64:	000b2503          	lw	a0,0(s6)
    80002b68:	d48ff0ef          	jal	800020b0 <bread>
    80002b6c:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80002b6e:	3ff4f793          	andi	a5,s1,1023
    80002b72:	40fc873b          	subw	a4,s9,a5
    80002b76:	413a86bb          	subw	a3,s5,s3
    80002b7a:	8d3a                	mv	s10,a4
    80002b7c:	fae6f5e3          	bgeu	a3,a4,80002b26 <readi+0x4c>
    80002b80:	8d36                	mv	s10,a3
    80002b82:	b755                	j	80002b26 <readi+0x4c>
      brelse(bp);
    80002b84:	854a                	mv	a0,s2
    80002b86:	e32ff0ef          	jal	800021b8 <brelse>
      tot = -1;
    80002b8a:	59fd                	li	s3,-1
      break;
    80002b8c:	6946                	ld	s2,80(sp)
    80002b8e:	7c02                	ld	s8,32(sp)
    80002b90:	6ce2                	ld	s9,24(sp)
    80002b92:	6d42                	ld	s10,16(sp)
    80002b94:	6da2                	ld	s11,8(sp)
    80002b96:	a831                	j	80002bb2 <readi+0xd8>
    80002b98:	6946                	ld	s2,80(sp)
    80002b9a:	7c02                	ld	s8,32(sp)
    80002b9c:	6ce2                	ld	s9,24(sp)
    80002b9e:	6d42                	ld	s10,16(sp)
    80002ba0:	6da2                	ld	s11,8(sp)
    80002ba2:	a801                	j	80002bb2 <readi+0xd8>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002ba4:	89d6                	mv	s3,s5
    80002ba6:	a031                	j	80002bb2 <readi+0xd8>
    80002ba8:	6946                	ld	s2,80(sp)
    80002baa:	7c02                	ld	s8,32(sp)
    80002bac:	6ce2                	ld	s9,24(sp)
    80002bae:	6d42                	ld	s10,16(sp)
    80002bb0:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80002bb2:	854e                	mv	a0,s3
    80002bb4:	69a6                	ld	s3,72(sp)
}
    80002bb6:	70a6                	ld	ra,104(sp)
    80002bb8:	7406                	ld	s0,96(sp)
    80002bba:	64e6                	ld	s1,88(sp)
    80002bbc:	6a06                	ld	s4,64(sp)
    80002bbe:	7ae2                	ld	s5,56(sp)
    80002bc0:	7b42                	ld	s6,48(sp)
    80002bc2:	7ba2                	ld	s7,40(sp)
    80002bc4:	6165                	addi	sp,sp,112
    80002bc6:	8082                	ret
    return 0;
    80002bc8:	4501                	li	a0,0
}
    80002bca:	8082                	ret

0000000080002bcc <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80002bcc:	457c                	lw	a5,76(a0)
    80002bce:	0ed7eb63          	bltu	a5,a3,80002cc4 <writei+0xf8>
{
    80002bd2:	7159                	addi	sp,sp,-112
    80002bd4:	f486                	sd	ra,104(sp)
    80002bd6:	f0a2                	sd	s0,96(sp)
    80002bd8:	e8ca                	sd	s2,80(sp)
    80002bda:	e0d2                	sd	s4,64(sp)
    80002bdc:	fc56                	sd	s5,56(sp)
    80002bde:	f85a                	sd	s6,48(sp)
    80002be0:	f45e                	sd	s7,40(sp)
    80002be2:	1880                	addi	s0,sp,112
    80002be4:	8aaa                	mv	s5,a0
    80002be6:	8bae                	mv	s7,a1
    80002be8:	8a32                	mv	s4,a2
    80002bea:	8936                	mv	s2,a3
    80002bec:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80002bee:	00e687bb          	addw	a5,a3,a4
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80002bf2:	00043737          	lui	a4,0x43
    80002bf6:	0cf76963          	bltu	a4,a5,80002cc8 <writei+0xfc>
    80002bfa:	0cd7e763          	bltu	a5,a3,80002cc8 <writei+0xfc>
    80002bfe:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80002c00:	0a0b0a63          	beqz	s6,80002cb4 <writei+0xe8>
    80002c04:	eca6                	sd	s1,88(sp)
    80002c06:	f062                	sd	s8,32(sp)
    80002c08:	ec66                	sd	s9,24(sp)
    80002c0a:	e86a                	sd	s10,16(sp)
    80002c0c:	e46e                	sd	s11,8(sp)
    80002c0e:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80002c10:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80002c14:	5c7d                	li	s8,-1
    80002c16:	a825                	j	80002c4e <writei+0x82>
    80002c18:	020d1d93          	slli	s11,s10,0x20
    80002c1c:	020ddd93          	srli	s11,s11,0x20
    80002c20:	05848513          	addi	a0,s1,88
    80002c24:	86ee                	mv	a3,s11
    80002c26:	8652                	mv	a2,s4
    80002c28:	85de                	mv	a1,s7
    80002c2a:	953e                	add	a0,a0,a5
    80002c2c:	b53fe0ef          	jal	8000177e <either_copyin>
    80002c30:	05850663          	beq	a0,s8,80002c7c <writei+0xb0>
      brelse(bp);
      break;
    }
    log_write(bp);
    80002c34:	8526                	mv	a0,s1
    80002c36:	6b8000ef          	jal	800032ee <log_write>
    brelse(bp);
    80002c3a:	8526                	mv	a0,s1
    80002c3c:	d7cff0ef          	jal	800021b8 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80002c40:	013d09bb          	addw	s3,s10,s3
    80002c44:	012d093b          	addw	s2,s10,s2
    80002c48:	9a6e                	add	s4,s4,s11
    80002c4a:	0369fc63          	bgeu	s3,s6,80002c82 <writei+0xb6>
    uint addr = bmap(ip, off/BSIZE);
    80002c4e:	00a9559b          	srliw	a1,s2,0xa
    80002c52:	8556                	mv	a0,s5
    80002c54:	fc2ff0ef          	jal	80002416 <bmap>
    80002c58:	85aa                	mv	a1,a0
    if(addr == 0)
    80002c5a:	c505                	beqz	a0,80002c82 <writei+0xb6>
    bp = bread(ip->dev, addr);
    80002c5c:	000aa503          	lw	a0,0(s5)
    80002c60:	c50ff0ef          	jal	800020b0 <bread>
    80002c64:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80002c66:	3ff97793          	andi	a5,s2,1023
    80002c6a:	40fc873b          	subw	a4,s9,a5
    80002c6e:	413b06bb          	subw	a3,s6,s3
    80002c72:	8d3a                	mv	s10,a4
    80002c74:	fae6f2e3          	bgeu	a3,a4,80002c18 <writei+0x4c>
    80002c78:	8d36                	mv	s10,a3
    80002c7a:	bf79                	j	80002c18 <writei+0x4c>
      brelse(bp);
    80002c7c:	8526                	mv	a0,s1
    80002c7e:	d3aff0ef          	jal	800021b8 <brelse>
  }

  if(off > ip->size)
    80002c82:	04caa783          	lw	a5,76(s5)
    80002c86:	0327f963          	bgeu	a5,s2,80002cb8 <writei+0xec>
    ip->size = off;
    80002c8a:	052aa623          	sw	s2,76(s5)
    80002c8e:	64e6                	ld	s1,88(sp)
    80002c90:	7c02                	ld	s8,32(sp)
    80002c92:	6ce2                	ld	s9,24(sp)
    80002c94:	6d42                	ld	s10,16(sp)
    80002c96:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80002c98:	8556                	mv	a0,s5
    80002c9a:	9fbff0ef          	jal	80002694 <iupdate>

  return tot;
    80002c9e:	854e                	mv	a0,s3
    80002ca0:	69a6                	ld	s3,72(sp)
}
    80002ca2:	70a6                	ld	ra,104(sp)
    80002ca4:	7406                	ld	s0,96(sp)
    80002ca6:	6946                	ld	s2,80(sp)
    80002ca8:	6a06                	ld	s4,64(sp)
    80002caa:	7ae2                	ld	s5,56(sp)
    80002cac:	7b42                	ld	s6,48(sp)
    80002cae:	7ba2                	ld	s7,40(sp)
    80002cb0:	6165                	addi	sp,sp,112
    80002cb2:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80002cb4:	89da                	mv	s3,s6
    80002cb6:	b7cd                	j	80002c98 <writei+0xcc>
    80002cb8:	64e6                	ld	s1,88(sp)
    80002cba:	7c02                	ld	s8,32(sp)
    80002cbc:	6ce2                	ld	s9,24(sp)
    80002cbe:	6d42                	ld	s10,16(sp)
    80002cc0:	6da2                	ld	s11,8(sp)
    80002cc2:	bfd9                	j	80002c98 <writei+0xcc>
    return -1;
    80002cc4:	557d                	li	a0,-1
}
    80002cc6:	8082                	ret
    return -1;
    80002cc8:	557d                	li	a0,-1
    80002cca:	bfe1                	j	80002ca2 <writei+0xd6>

0000000080002ccc <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80002ccc:	1141                	addi	sp,sp,-16
    80002cce:	e406                	sd	ra,8(sp)
    80002cd0:	e022                	sd	s0,0(sp)
    80002cd2:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80002cd4:	4639                	li	a2,14
    80002cd6:	d82fd0ef          	jal	80000258 <strncmp>
}
    80002cda:	60a2                	ld	ra,8(sp)
    80002cdc:	6402                	ld	s0,0(sp)
    80002cde:	0141                	addi	sp,sp,16
    80002ce0:	8082                	ret

0000000080002ce2 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80002ce2:	711d                	addi	sp,sp,-96
    80002ce4:	ec86                	sd	ra,88(sp)
    80002ce6:	e8a2                	sd	s0,80(sp)
    80002ce8:	e4a6                	sd	s1,72(sp)
    80002cea:	e0ca                	sd	s2,64(sp)
    80002cec:	fc4e                	sd	s3,56(sp)
    80002cee:	f852                	sd	s4,48(sp)
    80002cf0:	f456                	sd	s5,40(sp)
    80002cf2:	f05a                	sd	s6,32(sp)
    80002cf4:	ec5e                	sd	s7,24(sp)
    80002cf6:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80002cf8:	04451703          	lh	a4,68(a0)
    80002cfc:	4785                	li	a5,1
    80002cfe:	00f71f63          	bne	a4,a5,80002d1c <dirlookup+0x3a>
    80002d02:	892a                	mv	s2,a0
    80002d04:	8aae                	mv	s5,a1
    80002d06:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80002d08:	457c                	lw	a5,76(a0)
    80002d0a:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002d0c:	fa040a13          	addi	s4,s0,-96
    80002d10:	49c1                	li	s3,16
      panic("dirlookup read");
    if(de.inum == 0)
      continue;
    if(namecmp(name, de.name) == 0){
    80002d12:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80002d16:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002d18:	e39d                	bnez	a5,80002d3e <dirlookup+0x5c>
    80002d1a:	a8b9                	j	80002d78 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80002d1c:	00004517          	auipc	a0,0x4
    80002d20:	73c50513          	addi	a0,a0,1852 # 80007458 <etext+0x458>
    80002d24:	203020ef          	jal	80005726 <panic>
      panic("dirlookup read");
    80002d28:	00004517          	auipc	a0,0x4
    80002d2c:	74850513          	addi	a0,a0,1864 # 80007470 <etext+0x470>
    80002d30:	1f7020ef          	jal	80005726 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002d34:	24c1                	addiw	s1,s1,16
    80002d36:	04c92783          	lw	a5,76(s2)
    80002d3a:	02f4fe63          	bgeu	s1,a5,80002d76 <dirlookup+0x94>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002d3e:	874e                	mv	a4,s3
    80002d40:	86a6                	mv	a3,s1
    80002d42:	8652                	mv	a2,s4
    80002d44:	4581                	li	a1,0
    80002d46:	854a                	mv	a0,s2
    80002d48:	d93ff0ef          	jal	80002ada <readi>
    80002d4c:	fd351ee3          	bne	a0,s3,80002d28 <dirlookup+0x46>
    if(de.inum == 0)
    80002d50:	fa045783          	lhu	a5,-96(s0)
    80002d54:	d3e5                	beqz	a5,80002d34 <dirlookup+0x52>
    if(namecmp(name, de.name) == 0){
    80002d56:	85da                	mv	a1,s6
    80002d58:	8556                	mv	a0,s5
    80002d5a:	f73ff0ef          	jal	80002ccc <namecmp>
    80002d5e:	f979                	bnez	a0,80002d34 <dirlookup+0x52>
      if(poff)
    80002d60:	000b8463          	beqz	s7,80002d68 <dirlookup+0x86>
        *poff = off;
    80002d64:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80002d68:	fa045583          	lhu	a1,-96(s0)
    80002d6c:	00092503          	lw	a0,0(s2)
    80002d70:	f66ff0ef          	jal	800024d6 <iget>
    80002d74:	a011                	j	80002d78 <dirlookup+0x96>
  return 0;
    80002d76:	4501                	li	a0,0
}
    80002d78:	60e6                	ld	ra,88(sp)
    80002d7a:	6446                	ld	s0,80(sp)
    80002d7c:	64a6                	ld	s1,72(sp)
    80002d7e:	6906                	ld	s2,64(sp)
    80002d80:	79e2                	ld	s3,56(sp)
    80002d82:	7a42                	ld	s4,48(sp)
    80002d84:	7aa2                	ld	s5,40(sp)
    80002d86:	7b02                	ld	s6,32(sp)
    80002d88:	6be2                	ld	s7,24(sp)
    80002d8a:	6125                	addi	sp,sp,96
    80002d8c:	8082                	ret

0000000080002d8e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80002d8e:	711d                	addi	sp,sp,-96
    80002d90:	ec86                	sd	ra,88(sp)
    80002d92:	e8a2                	sd	s0,80(sp)
    80002d94:	e4a6                	sd	s1,72(sp)
    80002d96:	e0ca                	sd	s2,64(sp)
    80002d98:	fc4e                	sd	s3,56(sp)
    80002d9a:	f852                	sd	s4,48(sp)
    80002d9c:	f456                	sd	s5,40(sp)
    80002d9e:	f05a                	sd	s6,32(sp)
    80002da0:	ec5e                	sd	s7,24(sp)
    80002da2:	e862                	sd	s8,16(sp)
    80002da4:	e466                	sd	s9,8(sp)
    80002da6:	e06a                	sd	s10,0(sp)
    80002da8:	1080                	addi	s0,sp,96
    80002daa:	84aa                	mv	s1,a0
    80002dac:	8b2e                	mv	s6,a1
    80002dae:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80002db0:	00054703          	lbu	a4,0(a0)
    80002db4:	02f00793          	li	a5,47
    80002db8:	00f70f63          	beq	a4,a5,80002dd6 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80002dbc:	808fe0ef          	jal	80000dc4 <myproc>
    80002dc0:	15053503          	ld	a0,336(a0)
    80002dc4:	94fff0ef          	jal	80002712 <idup>
    80002dc8:	8a2a                	mv	s4,a0
  while(*path == '/')
    80002dca:	02f00993          	li	s3,47
  if(len >= DIRSIZ)
    80002dce:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80002dd0:	4cb9                	li	s9,14

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80002dd2:	4b85                	li	s7,1
    80002dd4:	a879                	j	80002e72 <namex+0xe4>
    ip = iget(ROOTDEV, ROOTINO);
    80002dd6:	4585                	li	a1,1
    80002dd8:	852e                	mv	a0,a1
    80002dda:	efcff0ef          	jal	800024d6 <iget>
    80002dde:	8a2a                	mv	s4,a0
    80002de0:	b7ed                	j	80002dca <namex+0x3c>
      iunlockput(ip);
    80002de2:	8552                	mv	a0,s4
    80002de4:	b71ff0ef          	jal	80002954 <iunlockput>
      return 0;
    80002de8:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80002dea:	8552                	mv	a0,s4
    80002dec:	60e6                	ld	ra,88(sp)
    80002dee:	6446                	ld	s0,80(sp)
    80002df0:	64a6                	ld	s1,72(sp)
    80002df2:	6906                	ld	s2,64(sp)
    80002df4:	79e2                	ld	s3,56(sp)
    80002df6:	7a42                	ld	s4,48(sp)
    80002df8:	7aa2                	ld	s5,40(sp)
    80002dfa:	7b02                	ld	s6,32(sp)
    80002dfc:	6be2                	ld	s7,24(sp)
    80002dfe:	6c42                	ld	s8,16(sp)
    80002e00:	6ca2                	ld	s9,8(sp)
    80002e02:	6d02                	ld	s10,0(sp)
    80002e04:	6125                	addi	sp,sp,96
    80002e06:	8082                	ret
      iunlock(ip);
    80002e08:	8552                	mv	a0,s4
    80002e0a:	9edff0ef          	jal	800027f6 <iunlock>
      return ip;
    80002e0e:	bff1                	j	80002dea <namex+0x5c>
      iunlockput(ip);
    80002e10:	8552                	mv	a0,s4
    80002e12:	b43ff0ef          	jal	80002954 <iunlockput>
      return 0;
    80002e16:	8a4a                	mv	s4,s2
    80002e18:	bfc9                	j	80002dea <namex+0x5c>
  len = path - s;
    80002e1a:	40990633          	sub	a2,s2,s1
    80002e1e:	00060d1b          	sext.w	s10,a2
  if(len >= DIRSIZ)
    80002e22:	09ac5463          	bge	s8,s10,80002eaa <namex+0x11c>
    memmove(name, s, DIRSIZ);
    80002e26:	8666                	mv	a2,s9
    80002e28:	85a6                	mv	a1,s1
    80002e2a:	8556                	mv	a0,s5
    80002e2c:	bb8fd0ef          	jal	800001e4 <memmove>
    80002e30:	84ca                	mv	s1,s2
  while(*path == '/')
    80002e32:	0004c783          	lbu	a5,0(s1)
    80002e36:	01379763          	bne	a5,s3,80002e44 <namex+0xb6>
    path++;
    80002e3a:	0485                	addi	s1,s1,1
  while(*path == '/')
    80002e3c:	0004c783          	lbu	a5,0(s1)
    80002e40:	ff378de3          	beq	a5,s3,80002e3a <namex+0xac>
    ilock(ip);
    80002e44:	8552                	mv	a0,s4
    80002e46:	903ff0ef          	jal	80002748 <ilock>
    if(ip->type != T_DIR){
    80002e4a:	044a1783          	lh	a5,68(s4)
    80002e4e:	f9779ae3          	bne	a5,s7,80002de2 <namex+0x54>
    if(nameiparent && *path == '\0'){
    80002e52:	000b0563          	beqz	s6,80002e5c <namex+0xce>
    80002e56:	0004c783          	lbu	a5,0(s1)
    80002e5a:	d7dd                	beqz	a5,80002e08 <namex+0x7a>
    if((next = dirlookup(ip, name, 0)) == 0){
    80002e5c:	4601                	li	a2,0
    80002e5e:	85d6                	mv	a1,s5
    80002e60:	8552                	mv	a0,s4
    80002e62:	e81ff0ef          	jal	80002ce2 <dirlookup>
    80002e66:	892a                	mv	s2,a0
    80002e68:	d545                	beqz	a0,80002e10 <namex+0x82>
    iunlockput(ip);
    80002e6a:	8552                	mv	a0,s4
    80002e6c:	ae9ff0ef          	jal	80002954 <iunlockput>
    ip = next;
    80002e70:	8a4a                	mv	s4,s2
  while(*path == '/')
    80002e72:	0004c783          	lbu	a5,0(s1)
    80002e76:	01379763          	bne	a5,s3,80002e84 <namex+0xf6>
    path++;
    80002e7a:	0485                	addi	s1,s1,1
  while(*path == '/')
    80002e7c:	0004c783          	lbu	a5,0(s1)
    80002e80:	ff378de3          	beq	a5,s3,80002e7a <namex+0xec>
  if(*path == 0)
    80002e84:	cf8d                	beqz	a5,80002ebe <namex+0x130>
  while(*path != '/' && *path != 0)
    80002e86:	0004c783          	lbu	a5,0(s1)
    80002e8a:	fd178713          	addi	a4,a5,-47
    80002e8e:	cb19                	beqz	a4,80002ea4 <namex+0x116>
    80002e90:	cb91                	beqz	a5,80002ea4 <namex+0x116>
    80002e92:	8926                	mv	s2,s1
    path++;
    80002e94:	0905                	addi	s2,s2,1
  while(*path != '/' && *path != 0)
    80002e96:	00094783          	lbu	a5,0(s2)
    80002e9a:	fd178713          	addi	a4,a5,-47
    80002e9e:	df35                	beqz	a4,80002e1a <namex+0x8c>
    80002ea0:	fbf5                	bnez	a5,80002e94 <namex+0x106>
    80002ea2:	bfa5                	j	80002e1a <namex+0x8c>
    80002ea4:	8926                	mv	s2,s1
  len = path - s;
    80002ea6:	4d01                	li	s10,0
    80002ea8:	4601                	li	a2,0
    memmove(name, s, len);
    80002eaa:	2601                	sext.w	a2,a2
    80002eac:	85a6                	mv	a1,s1
    80002eae:	8556                	mv	a0,s5
    80002eb0:	b34fd0ef          	jal	800001e4 <memmove>
    name[len] = 0;
    80002eb4:	9d56                	add	s10,s10,s5
    80002eb6:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffdc268>
    80002eba:	84ca                	mv	s1,s2
    80002ebc:	bf9d                	j	80002e32 <namex+0xa4>
  if(nameiparent){
    80002ebe:	f20b06e3          	beqz	s6,80002dea <namex+0x5c>
    iput(ip);
    80002ec2:	8552                	mv	a0,s4
    80002ec4:	a07ff0ef          	jal	800028ca <iput>
    return 0;
    80002ec8:	4a01                	li	s4,0
    80002eca:	b705                	j	80002dea <namex+0x5c>

0000000080002ecc <dirlink>:
{
    80002ecc:	715d                	addi	sp,sp,-80
    80002ece:	e486                	sd	ra,72(sp)
    80002ed0:	e0a2                	sd	s0,64(sp)
    80002ed2:	f84a                	sd	s2,48(sp)
    80002ed4:	ec56                	sd	s5,24(sp)
    80002ed6:	e85a                	sd	s6,16(sp)
    80002ed8:	0880                	addi	s0,sp,80
    80002eda:	892a                	mv	s2,a0
    80002edc:	8aae                	mv	s5,a1
    80002ede:	8b32                	mv	s6,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80002ee0:	4601                	li	a2,0
    80002ee2:	e01ff0ef          	jal	80002ce2 <dirlookup>
    80002ee6:	ed1d                	bnez	a0,80002f24 <dirlink+0x58>
    80002ee8:	fc26                	sd	s1,56(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002eea:	04c92483          	lw	s1,76(s2)
    80002eee:	c4b9                	beqz	s1,80002f3c <dirlink+0x70>
    80002ef0:	f44e                	sd	s3,40(sp)
    80002ef2:	f052                	sd	s4,32(sp)
    80002ef4:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002ef6:	fb040a13          	addi	s4,s0,-80
    80002efa:	49c1                	li	s3,16
    80002efc:	874e                	mv	a4,s3
    80002efe:	86a6                	mv	a3,s1
    80002f00:	8652                	mv	a2,s4
    80002f02:	4581                	li	a1,0
    80002f04:	854a                	mv	a0,s2
    80002f06:	bd5ff0ef          	jal	80002ada <readi>
    80002f0a:	03351163          	bne	a0,s3,80002f2c <dirlink+0x60>
    if(de.inum == 0)
    80002f0e:	fb045783          	lhu	a5,-80(s0)
    80002f12:	c39d                	beqz	a5,80002f38 <dirlink+0x6c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002f14:	24c1                	addiw	s1,s1,16
    80002f16:	04c92783          	lw	a5,76(s2)
    80002f1a:	fef4e1e3          	bltu	s1,a5,80002efc <dirlink+0x30>
    80002f1e:	79a2                	ld	s3,40(sp)
    80002f20:	7a02                	ld	s4,32(sp)
    80002f22:	a829                	j	80002f3c <dirlink+0x70>
    iput(ip);
    80002f24:	9a7ff0ef          	jal	800028ca <iput>
    return -1;
    80002f28:	557d                	li	a0,-1
    80002f2a:	a83d                	j	80002f68 <dirlink+0x9c>
      panic("dirlink read");
    80002f2c:	00004517          	auipc	a0,0x4
    80002f30:	55450513          	addi	a0,a0,1364 # 80007480 <etext+0x480>
    80002f34:	7f2020ef          	jal	80005726 <panic>
    80002f38:	79a2                	ld	s3,40(sp)
    80002f3a:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80002f3c:	4639                	li	a2,14
    80002f3e:	85d6                	mv	a1,s5
    80002f40:	fb240513          	addi	a0,s0,-78
    80002f44:	b4efd0ef          	jal	80000292 <strncpy>
  de.inum = inum;
    80002f48:	fb641823          	sh	s6,-80(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002f4c:	4741                	li	a4,16
    80002f4e:	86a6                	mv	a3,s1
    80002f50:	fb040613          	addi	a2,s0,-80
    80002f54:	4581                	li	a1,0
    80002f56:	854a                	mv	a0,s2
    80002f58:	c75ff0ef          	jal	80002bcc <writei>
    80002f5c:	1541                	addi	a0,a0,-16
    80002f5e:	00a03533          	snez	a0,a0
    80002f62:	40a0053b          	negw	a0,a0
    80002f66:	74e2                	ld	s1,56(sp)
}
    80002f68:	60a6                	ld	ra,72(sp)
    80002f6a:	6406                	ld	s0,64(sp)
    80002f6c:	7942                	ld	s2,48(sp)
    80002f6e:	6ae2                	ld	s5,24(sp)
    80002f70:	6b42                	ld	s6,16(sp)
    80002f72:	6161                	addi	sp,sp,80
    80002f74:	8082                	ret

0000000080002f76 <namei>:

struct inode*
namei(char *path)
{
    80002f76:	1101                	addi	sp,sp,-32
    80002f78:	ec06                	sd	ra,24(sp)
    80002f7a:	e822                	sd	s0,16(sp)
    80002f7c:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80002f7e:	fe040613          	addi	a2,s0,-32
    80002f82:	4581                	li	a1,0
    80002f84:	e0bff0ef          	jal	80002d8e <namex>
}
    80002f88:	60e2                	ld	ra,24(sp)
    80002f8a:	6442                	ld	s0,16(sp)
    80002f8c:	6105                	addi	sp,sp,32
    80002f8e:	8082                	ret

0000000080002f90 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80002f90:	1141                	addi	sp,sp,-16
    80002f92:	e406                	sd	ra,8(sp)
    80002f94:	e022                	sd	s0,0(sp)
    80002f96:	0800                	addi	s0,sp,16
    80002f98:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80002f9a:	4585                	li	a1,1
    80002f9c:	df3ff0ef          	jal	80002d8e <namex>
}
    80002fa0:	60a2                	ld	ra,8(sp)
    80002fa2:	6402                	ld	s0,0(sp)
    80002fa4:	0141                	addi	sp,sp,16
    80002fa6:	8082                	ret

0000000080002fa8 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80002fa8:	1101                	addi	sp,sp,-32
    80002faa:	ec06                	sd	ra,24(sp)
    80002fac:	e822                	sd	s0,16(sp)
    80002fae:	e426                	sd	s1,8(sp)
    80002fb0:	e04a                	sd	s2,0(sp)
    80002fb2:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80002fb4:	00017917          	auipc	s2,0x17
    80002fb8:	acc90913          	addi	s2,s2,-1332 # 80019a80 <log>
    80002fbc:	01892583          	lw	a1,24(s2)
    80002fc0:	02492503          	lw	a0,36(s2)
    80002fc4:	8ecff0ef          	jal	800020b0 <bread>
    80002fc8:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80002fca:	02892603          	lw	a2,40(s2)
    80002fce:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80002fd0:	00c05f63          	blez	a2,80002fee <write_head+0x46>
    80002fd4:	00017717          	auipc	a4,0x17
    80002fd8:	ad870713          	addi	a4,a4,-1320 # 80019aac <log+0x2c>
    80002fdc:	87aa                	mv	a5,a0
    80002fde:	060a                	slli	a2,a2,0x2
    80002fe0:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80002fe2:	4314                	lw	a3,0(a4)
    80002fe4:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80002fe6:	0711                	addi	a4,a4,4
    80002fe8:	0791                	addi	a5,a5,4
    80002fea:	fec79ce3          	bne	a5,a2,80002fe2 <write_head+0x3a>
  }
  bwrite(buf);
    80002fee:	8526                	mv	a0,s1
    80002ff0:	996ff0ef          	jal	80002186 <bwrite>
  brelse(buf);
    80002ff4:	8526                	mv	a0,s1
    80002ff6:	9c2ff0ef          	jal	800021b8 <brelse>
}
    80002ffa:	60e2                	ld	ra,24(sp)
    80002ffc:	6442                	ld	s0,16(sp)
    80002ffe:	64a2                	ld	s1,8(sp)
    80003000:	6902                	ld	s2,0(sp)
    80003002:	6105                	addi	sp,sp,32
    80003004:	8082                	ret

0000000080003006 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003006:	00017797          	auipc	a5,0x17
    8000300a:	aa27a783          	lw	a5,-1374(a5) # 80019aa8 <log+0x28>
    8000300e:	0cf05163          	blez	a5,800030d0 <install_trans+0xca>
{
    80003012:	715d                	addi	sp,sp,-80
    80003014:	e486                	sd	ra,72(sp)
    80003016:	e0a2                	sd	s0,64(sp)
    80003018:	fc26                	sd	s1,56(sp)
    8000301a:	f84a                	sd	s2,48(sp)
    8000301c:	f44e                	sd	s3,40(sp)
    8000301e:	f052                	sd	s4,32(sp)
    80003020:	ec56                	sd	s5,24(sp)
    80003022:	e85a                	sd	s6,16(sp)
    80003024:	e45e                	sd	s7,8(sp)
    80003026:	e062                	sd	s8,0(sp)
    80003028:	0880                	addi	s0,sp,80
    8000302a:	8b2a                	mv	s6,a0
    8000302c:	00017a97          	auipc	s5,0x17
    80003030:	a80a8a93          	addi	s5,s5,-1408 # 80019aac <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003034:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003036:	00004c17          	auipc	s8,0x4
    8000303a:	45ac0c13          	addi	s8,s8,1114 # 80007490 <etext+0x490>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    8000303e:	00017a17          	auipc	s4,0x17
    80003042:	a42a0a13          	addi	s4,s4,-1470 # 80019a80 <log>
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003046:	40000b93          	li	s7,1024
    8000304a:	a025                	j	80003072 <install_trans+0x6c>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    8000304c:	000aa603          	lw	a2,0(s5)
    80003050:	85ce                	mv	a1,s3
    80003052:	8562                	mv	a0,s8
    80003054:	3a8020ef          	jal	800053fc <printf>
    80003058:	a839                	j	80003076 <install_trans+0x70>
    brelse(lbuf);
    8000305a:	854a                	mv	a0,s2
    8000305c:	95cff0ef          	jal	800021b8 <brelse>
    brelse(dbuf);
    80003060:	8526                	mv	a0,s1
    80003062:	956ff0ef          	jal	800021b8 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003066:	2985                	addiw	s3,s3,1
    80003068:	0a91                	addi	s5,s5,4
    8000306a:	028a2783          	lw	a5,40(s4)
    8000306e:	04f9d563          	bge	s3,a5,800030b8 <install_trans+0xb2>
    if(recovering) {
    80003072:	fc0b1de3          	bnez	s6,8000304c <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003076:	018a2583          	lw	a1,24(s4)
    8000307a:	013585bb          	addw	a1,a1,s3
    8000307e:	2585                	addiw	a1,a1,1
    80003080:	024a2503          	lw	a0,36(s4)
    80003084:	82cff0ef          	jal	800020b0 <bread>
    80003088:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    8000308a:	000aa583          	lw	a1,0(s5)
    8000308e:	024a2503          	lw	a0,36(s4)
    80003092:	81eff0ef          	jal	800020b0 <bread>
    80003096:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003098:	865e                	mv	a2,s7
    8000309a:	05890593          	addi	a1,s2,88
    8000309e:	05850513          	addi	a0,a0,88
    800030a2:	942fd0ef          	jal	800001e4 <memmove>
    bwrite(dbuf);  // write dst to disk
    800030a6:	8526                	mv	a0,s1
    800030a8:	8deff0ef          	jal	80002186 <bwrite>
    if(recovering == 0)
    800030ac:	fa0b17e3          	bnez	s6,8000305a <install_trans+0x54>
      bunpin(dbuf);
    800030b0:	8526                	mv	a0,s1
    800030b2:	9beff0ef          	jal	80002270 <bunpin>
    800030b6:	b755                	j	8000305a <install_trans+0x54>
}
    800030b8:	60a6                	ld	ra,72(sp)
    800030ba:	6406                	ld	s0,64(sp)
    800030bc:	74e2                	ld	s1,56(sp)
    800030be:	7942                	ld	s2,48(sp)
    800030c0:	79a2                	ld	s3,40(sp)
    800030c2:	7a02                	ld	s4,32(sp)
    800030c4:	6ae2                	ld	s5,24(sp)
    800030c6:	6b42                	ld	s6,16(sp)
    800030c8:	6ba2                	ld	s7,8(sp)
    800030ca:	6c02                	ld	s8,0(sp)
    800030cc:	6161                	addi	sp,sp,80
    800030ce:	8082                	ret
    800030d0:	8082                	ret

00000000800030d2 <initlog>:
{
    800030d2:	7179                	addi	sp,sp,-48
    800030d4:	f406                	sd	ra,40(sp)
    800030d6:	f022                	sd	s0,32(sp)
    800030d8:	ec26                	sd	s1,24(sp)
    800030da:	e84a                	sd	s2,16(sp)
    800030dc:	e44e                	sd	s3,8(sp)
    800030de:	1800                	addi	s0,sp,48
    800030e0:	84aa                	mv	s1,a0
    800030e2:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800030e4:	00017917          	auipc	s2,0x17
    800030e8:	99c90913          	addi	s2,s2,-1636 # 80019a80 <log>
    800030ec:	00004597          	auipc	a1,0x4
    800030f0:	3c458593          	addi	a1,a1,964 # 800074b0 <etext+0x4b0>
    800030f4:	854a                	mv	a0,s2
    800030f6:	069020ef          	jal	8000595e <initlock>
  log.start = sb->logstart;
    800030fa:	0149a583          	lw	a1,20(s3)
    800030fe:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003102:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003106:	8526                	mv	a0,s1
    80003108:	fa9fe0ef          	jal	800020b0 <bread>
  log.lh.n = lh->n;
    8000310c:	4d30                	lw	a2,88(a0)
    8000310e:	02c92423          	sw	a2,40(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003112:	00c05f63          	blez	a2,80003130 <initlog+0x5e>
    80003116:	87aa                	mv	a5,a0
    80003118:	00017717          	auipc	a4,0x17
    8000311c:	99470713          	addi	a4,a4,-1644 # 80019aac <log+0x2c>
    80003120:	060a                	slli	a2,a2,0x2
    80003122:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003124:	4ff4                	lw	a3,92(a5)
    80003126:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003128:	0791                	addi	a5,a5,4
    8000312a:	0711                	addi	a4,a4,4
    8000312c:	fec79ce3          	bne	a5,a2,80003124 <initlog+0x52>
  brelse(buf);
    80003130:	888ff0ef          	jal	800021b8 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003134:	4505                	li	a0,1
    80003136:	ed1ff0ef          	jal	80003006 <install_trans>
  log.lh.n = 0;
    8000313a:	00017797          	auipc	a5,0x17
    8000313e:	9607a723          	sw	zero,-1682(a5) # 80019aa8 <log+0x28>
  write_head(); // clear the log
    80003142:	e67ff0ef          	jal	80002fa8 <write_head>
}
    80003146:	70a2                	ld	ra,40(sp)
    80003148:	7402                	ld	s0,32(sp)
    8000314a:	64e2                	ld	s1,24(sp)
    8000314c:	6942                	ld	s2,16(sp)
    8000314e:	69a2                	ld	s3,8(sp)
    80003150:	6145                	addi	sp,sp,48
    80003152:	8082                	ret

0000000080003154 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003154:	1101                	addi	sp,sp,-32
    80003156:	ec06                	sd	ra,24(sp)
    80003158:	e822                	sd	s0,16(sp)
    8000315a:	e426                	sd	s1,8(sp)
    8000315c:	e04a                	sd	s2,0(sp)
    8000315e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003160:	00017517          	auipc	a0,0x17
    80003164:	92050513          	addi	a0,a0,-1760 # 80019a80 <log>
    80003168:	081020ef          	jal	800059e8 <acquire>
  while(1){
    if(log.committing){
    8000316c:	00017497          	auipc	s1,0x17
    80003170:	91448493          	addi	s1,s1,-1772 # 80019a80 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003174:	4979                	li	s2,30
    80003176:	a029                	j	80003180 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003178:	85a6                	mv	a1,s1
    8000317a:	8526                	mv	a0,s1
    8000317c:	a5efe0ef          	jal	800013da <sleep>
    if(log.committing){
    80003180:	509c                	lw	a5,32(s1)
    80003182:	fbfd                	bnez	a5,80003178 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003184:	4cd8                	lw	a4,28(s1)
    80003186:	2705                	addiw	a4,a4,1
    80003188:	0027179b          	slliw	a5,a4,0x2
    8000318c:	9fb9                	addw	a5,a5,a4
    8000318e:	0017979b          	slliw	a5,a5,0x1
    80003192:	5494                	lw	a3,40(s1)
    80003194:	9fb5                	addw	a5,a5,a3
    80003196:	00f95763          	bge	s2,a5,800031a4 <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    8000319a:	85a6                	mv	a1,s1
    8000319c:	8526                	mv	a0,s1
    8000319e:	a3cfe0ef          	jal	800013da <sleep>
    800031a2:	bff9                	j	80003180 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    800031a4:	00017797          	auipc	a5,0x17
    800031a8:	8ee7ac23          	sw	a4,-1800(a5) # 80019a9c <log+0x1c>
      release(&log.lock);
    800031ac:	00017517          	auipc	a0,0x17
    800031b0:	8d450513          	addi	a0,a0,-1836 # 80019a80 <log>
    800031b4:	0c9020ef          	jal	80005a7c <release>
      break;
    }
  }
}
    800031b8:	60e2                	ld	ra,24(sp)
    800031ba:	6442                	ld	s0,16(sp)
    800031bc:	64a2                	ld	s1,8(sp)
    800031be:	6902                	ld	s2,0(sp)
    800031c0:	6105                	addi	sp,sp,32
    800031c2:	8082                	ret

00000000800031c4 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800031c4:	7139                	addi	sp,sp,-64
    800031c6:	fc06                	sd	ra,56(sp)
    800031c8:	f822                	sd	s0,48(sp)
    800031ca:	f426                	sd	s1,40(sp)
    800031cc:	f04a                	sd	s2,32(sp)
    800031ce:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800031d0:	00017497          	auipc	s1,0x17
    800031d4:	8b048493          	addi	s1,s1,-1872 # 80019a80 <log>
    800031d8:	8526                	mv	a0,s1
    800031da:	00f020ef          	jal	800059e8 <acquire>
  log.outstanding -= 1;
    800031de:	4cdc                	lw	a5,28(s1)
    800031e0:	37fd                	addiw	a5,a5,-1
    800031e2:	893e                	mv	s2,a5
    800031e4:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    800031e6:	509c                	lw	a5,32(s1)
    800031e8:	e7b1                	bnez	a5,80003234 <end_op+0x70>
    panic("log.committing");
  if(log.outstanding == 0){
    800031ea:	04091e63          	bnez	s2,80003246 <end_op+0x82>
    do_commit = 1;
    log.committing = 1;
    800031ee:	00017497          	auipc	s1,0x17
    800031f2:	89248493          	addi	s1,s1,-1902 # 80019a80 <log>
    800031f6:	4785                	li	a5,1
    800031f8:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800031fa:	8526                	mv	a0,s1
    800031fc:	081020ef          	jal	80005a7c <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003200:	549c                	lw	a5,40(s1)
    80003202:	06f04463          	bgtz	a5,8000326a <end_op+0xa6>
    acquire(&log.lock);
    80003206:	00017517          	auipc	a0,0x17
    8000320a:	87a50513          	addi	a0,a0,-1926 # 80019a80 <log>
    8000320e:	7da020ef          	jal	800059e8 <acquire>
    log.committing = 0;
    80003212:	00017797          	auipc	a5,0x17
    80003216:	8807a723          	sw	zero,-1906(a5) # 80019aa0 <log+0x20>
    wakeup(&log);
    8000321a:	00017517          	auipc	a0,0x17
    8000321e:	86650513          	addi	a0,a0,-1946 # 80019a80 <log>
    80003222:	a04fe0ef          	jal	80001426 <wakeup>
    release(&log.lock);
    80003226:	00017517          	auipc	a0,0x17
    8000322a:	85a50513          	addi	a0,a0,-1958 # 80019a80 <log>
    8000322e:	04f020ef          	jal	80005a7c <release>
}
    80003232:	a035                	j	8000325e <end_op+0x9a>
    80003234:	ec4e                	sd	s3,24(sp)
    80003236:	e852                	sd	s4,16(sp)
    80003238:	e456                	sd	s5,8(sp)
    panic("log.committing");
    8000323a:	00004517          	auipc	a0,0x4
    8000323e:	27e50513          	addi	a0,a0,638 # 800074b8 <etext+0x4b8>
    80003242:	4e4020ef          	jal	80005726 <panic>
    wakeup(&log);
    80003246:	00017517          	auipc	a0,0x17
    8000324a:	83a50513          	addi	a0,a0,-1990 # 80019a80 <log>
    8000324e:	9d8fe0ef          	jal	80001426 <wakeup>
  release(&log.lock);
    80003252:	00017517          	auipc	a0,0x17
    80003256:	82e50513          	addi	a0,a0,-2002 # 80019a80 <log>
    8000325a:	023020ef          	jal	80005a7c <release>
}
    8000325e:	70e2                	ld	ra,56(sp)
    80003260:	7442                	ld	s0,48(sp)
    80003262:	74a2                	ld	s1,40(sp)
    80003264:	7902                	ld	s2,32(sp)
    80003266:	6121                	addi	sp,sp,64
    80003268:	8082                	ret
    8000326a:	ec4e                	sd	s3,24(sp)
    8000326c:	e852                	sd	s4,16(sp)
    8000326e:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003270:	00017a97          	auipc	s5,0x17
    80003274:	83ca8a93          	addi	s5,s5,-1988 # 80019aac <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003278:	00017a17          	auipc	s4,0x17
    8000327c:	808a0a13          	addi	s4,s4,-2040 # 80019a80 <log>
    80003280:	018a2583          	lw	a1,24(s4)
    80003284:	012585bb          	addw	a1,a1,s2
    80003288:	2585                	addiw	a1,a1,1
    8000328a:	024a2503          	lw	a0,36(s4)
    8000328e:	e23fe0ef          	jal	800020b0 <bread>
    80003292:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003294:	000aa583          	lw	a1,0(s5)
    80003298:	024a2503          	lw	a0,36(s4)
    8000329c:	e15fe0ef          	jal	800020b0 <bread>
    800032a0:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800032a2:	40000613          	li	a2,1024
    800032a6:	05850593          	addi	a1,a0,88
    800032aa:	05848513          	addi	a0,s1,88
    800032ae:	f37fc0ef          	jal	800001e4 <memmove>
    bwrite(to);  // write the log
    800032b2:	8526                	mv	a0,s1
    800032b4:	ed3fe0ef          	jal	80002186 <bwrite>
    brelse(from);
    800032b8:	854e                	mv	a0,s3
    800032ba:	efffe0ef          	jal	800021b8 <brelse>
    brelse(to);
    800032be:	8526                	mv	a0,s1
    800032c0:	ef9fe0ef          	jal	800021b8 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800032c4:	2905                	addiw	s2,s2,1
    800032c6:	0a91                	addi	s5,s5,4
    800032c8:	028a2783          	lw	a5,40(s4)
    800032cc:	faf94ae3          	blt	s2,a5,80003280 <end_op+0xbc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    800032d0:	cd9ff0ef          	jal	80002fa8 <write_head>
    install_trans(0); // Now install writes to home locations
    800032d4:	4501                	li	a0,0
    800032d6:	d31ff0ef          	jal	80003006 <install_trans>
    log.lh.n = 0;
    800032da:	00016797          	auipc	a5,0x16
    800032de:	7c07a723          	sw	zero,1998(a5) # 80019aa8 <log+0x28>
    write_head();    // Erase the transaction from the log
    800032e2:	cc7ff0ef          	jal	80002fa8 <write_head>
    800032e6:	69e2                	ld	s3,24(sp)
    800032e8:	6a42                	ld	s4,16(sp)
    800032ea:	6aa2                	ld	s5,8(sp)
    800032ec:	bf29                	j	80003206 <end_op+0x42>

00000000800032ee <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800032ee:	1101                	addi	sp,sp,-32
    800032f0:	ec06                	sd	ra,24(sp)
    800032f2:	e822                	sd	s0,16(sp)
    800032f4:	e426                	sd	s1,8(sp)
    800032f6:	1000                	addi	s0,sp,32
    800032f8:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    800032fa:	00016517          	auipc	a0,0x16
    800032fe:	78650513          	addi	a0,a0,1926 # 80019a80 <log>
    80003302:	6e6020ef          	jal	800059e8 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003306:	00016617          	auipc	a2,0x16
    8000330a:	7a262603          	lw	a2,1954(a2) # 80019aa8 <log+0x28>
    8000330e:	47f5                	li	a5,29
    80003310:	04c7cd63          	blt	a5,a2,8000336a <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003314:	00016797          	auipc	a5,0x16
    80003318:	7887a783          	lw	a5,1928(a5) # 80019a9c <log+0x1c>
    8000331c:	04f05d63          	blez	a5,80003376 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003320:	4781                	li	a5,0
    80003322:	06c05063          	blez	a2,80003382 <log_write+0x94>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003326:	44cc                	lw	a1,12(s1)
    80003328:	00016717          	auipc	a4,0x16
    8000332c:	78470713          	addi	a4,a4,1924 # 80019aac <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80003330:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003332:	4314                	lw	a3,0(a4)
    80003334:	04b68763          	beq	a3,a1,80003382 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80003338:	2785                	addiw	a5,a5,1
    8000333a:	0711                	addi	a4,a4,4
    8000333c:	fef61be3          	bne	a2,a5,80003332 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003340:	060a                	slli	a2,a2,0x2
    80003342:	02060613          	addi	a2,a2,32
    80003346:	00016797          	auipc	a5,0x16
    8000334a:	73a78793          	addi	a5,a5,1850 # 80019a80 <log>
    8000334e:	97b2                	add	a5,a5,a2
    80003350:	44d8                	lw	a4,12(s1)
    80003352:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003354:	8526                	mv	a0,s1
    80003356:	ee7fe0ef          	jal	8000223c <bpin>
    log.lh.n++;
    8000335a:	00016717          	auipc	a4,0x16
    8000335e:	72670713          	addi	a4,a4,1830 # 80019a80 <log>
    80003362:	571c                	lw	a5,40(a4)
    80003364:	2785                	addiw	a5,a5,1
    80003366:	d71c                	sw	a5,40(a4)
    80003368:	a815                	j	8000339c <log_write+0xae>
    panic("too big a transaction");
    8000336a:	00004517          	auipc	a0,0x4
    8000336e:	15e50513          	addi	a0,a0,350 # 800074c8 <etext+0x4c8>
    80003372:	3b4020ef          	jal	80005726 <panic>
    panic("log_write outside of trans");
    80003376:	00004517          	auipc	a0,0x4
    8000337a:	16a50513          	addi	a0,a0,362 # 800074e0 <etext+0x4e0>
    8000337e:	3a8020ef          	jal	80005726 <panic>
  log.lh.block[i] = b->blockno;
    80003382:	00279693          	slli	a3,a5,0x2
    80003386:	02068693          	addi	a3,a3,32
    8000338a:	00016717          	auipc	a4,0x16
    8000338e:	6f670713          	addi	a4,a4,1782 # 80019a80 <log>
    80003392:	9736                	add	a4,a4,a3
    80003394:	44d4                	lw	a3,12(s1)
    80003396:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80003398:	faf60ee3          	beq	a2,a5,80003354 <log_write+0x66>
  }
  release(&log.lock);
    8000339c:	00016517          	auipc	a0,0x16
    800033a0:	6e450513          	addi	a0,a0,1764 # 80019a80 <log>
    800033a4:	6d8020ef          	jal	80005a7c <release>
}
    800033a8:	60e2                	ld	ra,24(sp)
    800033aa:	6442                	ld	s0,16(sp)
    800033ac:	64a2                	ld	s1,8(sp)
    800033ae:	6105                	addi	sp,sp,32
    800033b0:	8082                	ret

00000000800033b2 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800033b2:	1101                	addi	sp,sp,-32
    800033b4:	ec06                	sd	ra,24(sp)
    800033b6:	e822                	sd	s0,16(sp)
    800033b8:	e426                	sd	s1,8(sp)
    800033ba:	e04a                	sd	s2,0(sp)
    800033bc:	1000                	addi	s0,sp,32
    800033be:	84aa                	mv	s1,a0
    800033c0:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800033c2:	00004597          	auipc	a1,0x4
    800033c6:	13e58593          	addi	a1,a1,318 # 80007500 <etext+0x500>
    800033ca:	0521                	addi	a0,a0,8
    800033cc:	592020ef          	jal	8000595e <initlock>
  lk->name = name;
    800033d0:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800033d4:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800033d8:	0204a423          	sw	zero,40(s1)
}
    800033dc:	60e2                	ld	ra,24(sp)
    800033de:	6442                	ld	s0,16(sp)
    800033e0:	64a2                	ld	s1,8(sp)
    800033e2:	6902                	ld	s2,0(sp)
    800033e4:	6105                	addi	sp,sp,32
    800033e6:	8082                	ret

00000000800033e8 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    800033e8:	1101                	addi	sp,sp,-32
    800033ea:	ec06                	sd	ra,24(sp)
    800033ec:	e822                	sd	s0,16(sp)
    800033ee:	e426                	sd	s1,8(sp)
    800033f0:	e04a                	sd	s2,0(sp)
    800033f2:	1000                	addi	s0,sp,32
    800033f4:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800033f6:	00850913          	addi	s2,a0,8
    800033fa:	854a                	mv	a0,s2
    800033fc:	5ec020ef          	jal	800059e8 <acquire>
  while (lk->locked) {
    80003400:	409c                	lw	a5,0(s1)
    80003402:	c799                	beqz	a5,80003410 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80003404:	85ca                	mv	a1,s2
    80003406:	8526                	mv	a0,s1
    80003408:	fd3fd0ef          	jal	800013da <sleep>
  while (lk->locked) {
    8000340c:	409c                	lw	a5,0(s1)
    8000340e:	fbfd                	bnez	a5,80003404 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003410:	4785                	li	a5,1
    80003412:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003414:	9b1fd0ef          	jal	80000dc4 <myproc>
    80003418:	591c                	lw	a5,48(a0)
    8000341a:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    8000341c:	854a                	mv	a0,s2
    8000341e:	65e020ef          	jal	80005a7c <release>
}
    80003422:	60e2                	ld	ra,24(sp)
    80003424:	6442                	ld	s0,16(sp)
    80003426:	64a2                	ld	s1,8(sp)
    80003428:	6902                	ld	s2,0(sp)
    8000342a:	6105                	addi	sp,sp,32
    8000342c:	8082                	ret

000000008000342e <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000342e:	1101                	addi	sp,sp,-32
    80003430:	ec06                	sd	ra,24(sp)
    80003432:	e822                	sd	s0,16(sp)
    80003434:	e426                	sd	s1,8(sp)
    80003436:	e04a                	sd	s2,0(sp)
    80003438:	1000                	addi	s0,sp,32
    8000343a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000343c:	00850913          	addi	s2,a0,8
    80003440:	854a                	mv	a0,s2
    80003442:	5a6020ef          	jal	800059e8 <acquire>
  lk->locked = 0;
    80003446:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000344a:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    8000344e:	8526                	mv	a0,s1
    80003450:	fd7fd0ef          	jal	80001426 <wakeup>
  release(&lk->lk);
    80003454:	854a                	mv	a0,s2
    80003456:	626020ef          	jal	80005a7c <release>
}
    8000345a:	60e2                	ld	ra,24(sp)
    8000345c:	6442                	ld	s0,16(sp)
    8000345e:	64a2                	ld	s1,8(sp)
    80003460:	6902                	ld	s2,0(sp)
    80003462:	6105                	addi	sp,sp,32
    80003464:	8082                	ret

0000000080003466 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80003466:	7179                	addi	sp,sp,-48
    80003468:	f406                	sd	ra,40(sp)
    8000346a:	f022                	sd	s0,32(sp)
    8000346c:	ec26                	sd	s1,24(sp)
    8000346e:	e84a                	sd	s2,16(sp)
    80003470:	1800                	addi	s0,sp,48
    80003472:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80003474:	00850913          	addi	s2,a0,8
    80003478:	854a                	mv	a0,s2
    8000347a:	56e020ef          	jal	800059e8 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    8000347e:	409c                	lw	a5,0(s1)
    80003480:	ef81                	bnez	a5,80003498 <holdingsleep+0x32>
    80003482:	4481                	li	s1,0
  release(&lk->lk);
    80003484:	854a                	mv	a0,s2
    80003486:	5f6020ef          	jal	80005a7c <release>
  return r;
}
    8000348a:	8526                	mv	a0,s1
    8000348c:	70a2                	ld	ra,40(sp)
    8000348e:	7402                	ld	s0,32(sp)
    80003490:	64e2                	ld	s1,24(sp)
    80003492:	6942                	ld	s2,16(sp)
    80003494:	6145                	addi	sp,sp,48
    80003496:	8082                	ret
    80003498:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000349a:	0284a983          	lw	s3,40(s1)
    8000349e:	927fd0ef          	jal	80000dc4 <myproc>
    800034a2:	5904                	lw	s1,48(a0)
    800034a4:	413484b3          	sub	s1,s1,s3
    800034a8:	0014b493          	seqz	s1,s1
    800034ac:	69a2                	ld	s3,8(sp)
    800034ae:	bfd9                	j	80003484 <holdingsleep+0x1e>

00000000800034b0 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800034b0:	1141                	addi	sp,sp,-16
    800034b2:	e406                	sd	ra,8(sp)
    800034b4:	e022                	sd	s0,0(sp)
    800034b6:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800034b8:	00004597          	auipc	a1,0x4
    800034bc:	05858593          	addi	a1,a1,88 # 80007510 <etext+0x510>
    800034c0:	00016517          	auipc	a0,0x16
    800034c4:	70850513          	addi	a0,a0,1800 # 80019bc8 <ftable>
    800034c8:	496020ef          	jal	8000595e <initlock>
}
    800034cc:	60a2                	ld	ra,8(sp)
    800034ce:	6402                	ld	s0,0(sp)
    800034d0:	0141                	addi	sp,sp,16
    800034d2:	8082                	ret

00000000800034d4 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    800034d4:	1101                	addi	sp,sp,-32
    800034d6:	ec06                	sd	ra,24(sp)
    800034d8:	e822                	sd	s0,16(sp)
    800034da:	e426                	sd	s1,8(sp)
    800034dc:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800034de:	00016517          	auipc	a0,0x16
    800034e2:	6ea50513          	addi	a0,a0,1770 # 80019bc8 <ftable>
    800034e6:	502020ef          	jal	800059e8 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800034ea:	00016497          	auipc	s1,0x16
    800034ee:	6f648493          	addi	s1,s1,1782 # 80019be0 <ftable+0x18>
    800034f2:	00017717          	auipc	a4,0x17
    800034f6:	68e70713          	addi	a4,a4,1678 # 8001ab80 <disk>
    if(f->ref == 0){
    800034fa:	40dc                	lw	a5,4(s1)
    800034fc:	cf89                	beqz	a5,80003516 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800034fe:	02848493          	addi	s1,s1,40
    80003502:	fee49ce3          	bne	s1,a4,800034fa <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80003506:	00016517          	auipc	a0,0x16
    8000350a:	6c250513          	addi	a0,a0,1730 # 80019bc8 <ftable>
    8000350e:	56e020ef          	jal	80005a7c <release>
  return 0;
    80003512:	4481                	li	s1,0
    80003514:	a809                	j	80003526 <filealloc+0x52>
      f->ref = 1;
    80003516:	4785                	li	a5,1
    80003518:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000351a:	00016517          	auipc	a0,0x16
    8000351e:	6ae50513          	addi	a0,a0,1710 # 80019bc8 <ftable>
    80003522:	55a020ef          	jal	80005a7c <release>
}
    80003526:	8526                	mv	a0,s1
    80003528:	60e2                	ld	ra,24(sp)
    8000352a:	6442                	ld	s0,16(sp)
    8000352c:	64a2                	ld	s1,8(sp)
    8000352e:	6105                	addi	sp,sp,32
    80003530:	8082                	ret

0000000080003532 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80003532:	1101                	addi	sp,sp,-32
    80003534:	ec06                	sd	ra,24(sp)
    80003536:	e822                	sd	s0,16(sp)
    80003538:	e426                	sd	s1,8(sp)
    8000353a:	1000                	addi	s0,sp,32
    8000353c:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    8000353e:	00016517          	auipc	a0,0x16
    80003542:	68a50513          	addi	a0,a0,1674 # 80019bc8 <ftable>
    80003546:	4a2020ef          	jal	800059e8 <acquire>
  if(f->ref < 1)
    8000354a:	40dc                	lw	a5,4(s1)
    8000354c:	02f05063          	blez	a5,8000356c <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80003550:	2785                	addiw	a5,a5,1
    80003552:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80003554:	00016517          	auipc	a0,0x16
    80003558:	67450513          	addi	a0,a0,1652 # 80019bc8 <ftable>
    8000355c:	520020ef          	jal	80005a7c <release>
  return f;
}
    80003560:	8526                	mv	a0,s1
    80003562:	60e2                	ld	ra,24(sp)
    80003564:	6442                	ld	s0,16(sp)
    80003566:	64a2                	ld	s1,8(sp)
    80003568:	6105                	addi	sp,sp,32
    8000356a:	8082                	ret
    panic("filedup");
    8000356c:	00004517          	auipc	a0,0x4
    80003570:	fac50513          	addi	a0,a0,-84 # 80007518 <etext+0x518>
    80003574:	1b2020ef          	jal	80005726 <panic>

0000000080003578 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80003578:	7139                	addi	sp,sp,-64
    8000357a:	fc06                	sd	ra,56(sp)
    8000357c:	f822                	sd	s0,48(sp)
    8000357e:	f426                	sd	s1,40(sp)
    80003580:	0080                	addi	s0,sp,64
    80003582:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80003584:	00016517          	auipc	a0,0x16
    80003588:	64450513          	addi	a0,a0,1604 # 80019bc8 <ftable>
    8000358c:	45c020ef          	jal	800059e8 <acquire>
  if(f->ref < 1)
    80003590:	40dc                	lw	a5,4(s1)
    80003592:	04f05a63          	blez	a5,800035e6 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    80003596:	37fd                	addiw	a5,a5,-1
    80003598:	c0dc                	sw	a5,4(s1)
    8000359a:	06f04063          	bgtz	a5,800035fa <fileclose+0x82>
    8000359e:	f04a                	sd	s2,32(sp)
    800035a0:	ec4e                	sd	s3,24(sp)
    800035a2:	e852                	sd	s4,16(sp)
    800035a4:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800035a6:	0004a903          	lw	s2,0(s1)
    800035aa:	0094c783          	lbu	a5,9(s1)
    800035ae:	89be                	mv	s3,a5
    800035b0:	689c                	ld	a5,16(s1)
    800035b2:	8a3e                	mv	s4,a5
    800035b4:	6c9c                	ld	a5,24(s1)
    800035b6:	8abe                	mv	s5,a5
  f->ref = 0;
    800035b8:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800035bc:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800035c0:	00016517          	auipc	a0,0x16
    800035c4:	60850513          	addi	a0,a0,1544 # 80019bc8 <ftable>
    800035c8:	4b4020ef          	jal	80005a7c <release>

  if(ff.type == FD_PIPE){
    800035cc:	4785                	li	a5,1
    800035ce:	04f90163          	beq	s2,a5,80003610 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    800035d2:	ffe9079b          	addiw	a5,s2,-2
    800035d6:	4705                	li	a4,1
    800035d8:	04f77563          	bgeu	a4,a5,80003622 <fileclose+0xaa>
    800035dc:	7902                	ld	s2,32(sp)
    800035de:	69e2                	ld	s3,24(sp)
    800035e0:	6a42                	ld	s4,16(sp)
    800035e2:	6aa2                	ld	s5,8(sp)
    800035e4:	a00d                	j	80003606 <fileclose+0x8e>
    800035e6:	f04a                	sd	s2,32(sp)
    800035e8:	ec4e                	sd	s3,24(sp)
    800035ea:	e852                	sd	s4,16(sp)
    800035ec:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800035ee:	00004517          	auipc	a0,0x4
    800035f2:	f3250513          	addi	a0,a0,-206 # 80007520 <etext+0x520>
    800035f6:	130020ef          	jal	80005726 <panic>
    release(&ftable.lock);
    800035fa:	00016517          	auipc	a0,0x16
    800035fe:	5ce50513          	addi	a0,a0,1486 # 80019bc8 <ftable>
    80003602:	47a020ef          	jal	80005a7c <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80003606:	70e2                	ld	ra,56(sp)
    80003608:	7442                	ld	s0,48(sp)
    8000360a:	74a2                	ld	s1,40(sp)
    8000360c:	6121                	addi	sp,sp,64
    8000360e:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80003610:	85ce                	mv	a1,s3
    80003612:	8552                	mv	a0,s4
    80003614:	348000ef          	jal	8000395c <pipeclose>
    80003618:	7902                	ld	s2,32(sp)
    8000361a:	69e2                	ld	s3,24(sp)
    8000361c:	6a42                	ld	s4,16(sp)
    8000361e:	6aa2                	ld	s5,8(sp)
    80003620:	b7dd                	j	80003606 <fileclose+0x8e>
    begin_op();
    80003622:	b33ff0ef          	jal	80003154 <begin_op>
    iput(ff.ip);
    80003626:	8556                	mv	a0,s5
    80003628:	aa2ff0ef          	jal	800028ca <iput>
    end_op();
    8000362c:	b99ff0ef          	jal	800031c4 <end_op>
    80003630:	7902                	ld	s2,32(sp)
    80003632:	69e2                	ld	s3,24(sp)
    80003634:	6a42                	ld	s4,16(sp)
    80003636:	6aa2                	ld	s5,8(sp)
    80003638:	b7f9                	j	80003606 <fileclose+0x8e>

000000008000363a <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000363a:	715d                	addi	sp,sp,-80
    8000363c:	e486                	sd	ra,72(sp)
    8000363e:	e0a2                	sd	s0,64(sp)
    80003640:	fc26                	sd	s1,56(sp)
    80003642:	f052                	sd	s4,32(sp)
    80003644:	0880                	addi	s0,sp,80
    80003646:	84aa                	mv	s1,a0
    80003648:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    8000364a:	f7afd0ef          	jal	80000dc4 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    8000364e:	409c                	lw	a5,0(s1)
    80003650:	37f9                	addiw	a5,a5,-2
    80003652:	4705                	li	a4,1
    80003654:	04f76263          	bltu	a4,a5,80003698 <filestat+0x5e>
    80003658:	f84a                	sd	s2,48(sp)
    8000365a:	f44e                	sd	s3,40(sp)
    8000365c:	89aa                	mv	s3,a0
    ilock(f->ip);
    8000365e:	6c88                	ld	a0,24(s1)
    80003660:	8e8ff0ef          	jal	80002748 <ilock>
    stati(f->ip, &st);
    80003664:	fb840913          	addi	s2,s0,-72
    80003668:	85ca                	mv	a1,s2
    8000366a:	6c88                	ld	a0,24(s1)
    8000366c:	c40ff0ef          	jal	80002aac <stati>
    iunlock(f->ip);
    80003670:	6c88                	ld	a0,24(s1)
    80003672:	984ff0ef          	jal	800027f6 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80003676:	46e1                	li	a3,24
    80003678:	864a                	mv	a2,s2
    8000367a:	85d2                	mv	a1,s4
    8000367c:	0509b503          	ld	a0,80(s3)
    80003680:	c74fd0ef          	jal	80000af4 <copyout>
    80003684:	41f5551b          	sraiw	a0,a0,0x1f
    80003688:	7942                	ld	s2,48(sp)
    8000368a:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    8000368c:	60a6                	ld	ra,72(sp)
    8000368e:	6406                	ld	s0,64(sp)
    80003690:	74e2                	ld	s1,56(sp)
    80003692:	7a02                	ld	s4,32(sp)
    80003694:	6161                	addi	sp,sp,80
    80003696:	8082                	ret
  return -1;
    80003698:	557d                	li	a0,-1
    8000369a:	bfcd                	j	8000368c <filestat+0x52>

000000008000369c <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    8000369c:	7179                	addi	sp,sp,-48
    8000369e:	f406                	sd	ra,40(sp)
    800036a0:	f022                	sd	s0,32(sp)
    800036a2:	e84a                	sd	s2,16(sp)
    800036a4:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800036a6:	00854783          	lbu	a5,8(a0)
    800036aa:	cfd1                	beqz	a5,80003746 <fileread+0xaa>
    800036ac:	ec26                	sd	s1,24(sp)
    800036ae:	e44e                	sd	s3,8(sp)
    800036b0:	84aa                	mv	s1,a0
    800036b2:	892e                	mv	s2,a1
    800036b4:	89b2                	mv	s3,a2
    return -1;

  if(f->type == FD_PIPE){
    800036b6:	411c                	lw	a5,0(a0)
    800036b8:	4705                	li	a4,1
    800036ba:	04e78363          	beq	a5,a4,80003700 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800036be:	470d                	li	a4,3
    800036c0:	04e78763          	beq	a5,a4,8000370e <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    800036c4:	4709                	li	a4,2
    800036c6:	06e79a63          	bne	a5,a4,8000373a <fileread+0x9e>
    ilock(f->ip);
    800036ca:	6d08                	ld	a0,24(a0)
    800036cc:	87cff0ef          	jal	80002748 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    800036d0:	874e                	mv	a4,s3
    800036d2:	5094                	lw	a3,32(s1)
    800036d4:	864a                	mv	a2,s2
    800036d6:	4585                	li	a1,1
    800036d8:	6c88                	ld	a0,24(s1)
    800036da:	c00ff0ef          	jal	80002ada <readi>
    800036de:	892a                	mv	s2,a0
    800036e0:	00a05563          	blez	a0,800036ea <fileread+0x4e>
      f->off += r;
    800036e4:	509c                	lw	a5,32(s1)
    800036e6:	9fa9                	addw	a5,a5,a0
    800036e8:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800036ea:	6c88                	ld	a0,24(s1)
    800036ec:	90aff0ef          	jal	800027f6 <iunlock>
    800036f0:	64e2                	ld	s1,24(sp)
    800036f2:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800036f4:	854a                	mv	a0,s2
    800036f6:	70a2                	ld	ra,40(sp)
    800036f8:	7402                	ld	s0,32(sp)
    800036fa:	6942                	ld	s2,16(sp)
    800036fc:	6145                	addi	sp,sp,48
    800036fe:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80003700:	6908                	ld	a0,16(a0)
    80003702:	3b0000ef          	jal	80003ab2 <piperead>
    80003706:	892a                	mv	s2,a0
    80003708:	64e2                	ld	s1,24(sp)
    8000370a:	69a2                	ld	s3,8(sp)
    8000370c:	b7e5                	j	800036f4 <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    8000370e:	02451783          	lh	a5,36(a0)
    80003712:	03079693          	slli	a3,a5,0x30
    80003716:	92c1                	srli	a3,a3,0x30
    80003718:	4725                	li	a4,9
    8000371a:	02d76963          	bltu	a4,a3,8000374c <fileread+0xb0>
    8000371e:	0792                	slli	a5,a5,0x4
    80003720:	00016717          	auipc	a4,0x16
    80003724:	40870713          	addi	a4,a4,1032 # 80019b28 <devsw>
    80003728:	97ba                	add	a5,a5,a4
    8000372a:	639c                	ld	a5,0(a5)
    8000372c:	c78d                	beqz	a5,80003756 <fileread+0xba>
    r = devsw[f->major].read(1, addr, n);
    8000372e:	4505                	li	a0,1
    80003730:	9782                	jalr	a5
    80003732:	892a                	mv	s2,a0
    80003734:	64e2                	ld	s1,24(sp)
    80003736:	69a2                	ld	s3,8(sp)
    80003738:	bf75                	j	800036f4 <fileread+0x58>
    panic("fileread");
    8000373a:	00004517          	auipc	a0,0x4
    8000373e:	df650513          	addi	a0,a0,-522 # 80007530 <etext+0x530>
    80003742:	7e5010ef          	jal	80005726 <panic>
    return -1;
    80003746:	57fd                	li	a5,-1
    80003748:	893e                	mv	s2,a5
    8000374a:	b76d                	j	800036f4 <fileread+0x58>
      return -1;
    8000374c:	57fd                	li	a5,-1
    8000374e:	893e                	mv	s2,a5
    80003750:	64e2                	ld	s1,24(sp)
    80003752:	69a2                	ld	s3,8(sp)
    80003754:	b745                	j	800036f4 <fileread+0x58>
    80003756:	57fd                	li	a5,-1
    80003758:	893e                	mv	s2,a5
    8000375a:	64e2                	ld	s1,24(sp)
    8000375c:	69a2                	ld	s3,8(sp)
    8000375e:	bf59                	j	800036f4 <fileread+0x58>

0000000080003760 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80003760:	00954783          	lbu	a5,9(a0)
    80003764:	10078f63          	beqz	a5,80003882 <filewrite+0x122>
{
    80003768:	711d                	addi	sp,sp,-96
    8000376a:	ec86                	sd	ra,88(sp)
    8000376c:	e8a2                	sd	s0,80(sp)
    8000376e:	e0ca                	sd	s2,64(sp)
    80003770:	f456                	sd	s5,40(sp)
    80003772:	f05a                	sd	s6,32(sp)
    80003774:	1080                	addi	s0,sp,96
    80003776:	892a                	mv	s2,a0
    80003778:	8b2e                	mv	s6,a1
    8000377a:	8ab2                	mv	s5,a2
    return -1;

  if(f->type == FD_PIPE){
    8000377c:	411c                	lw	a5,0(a0)
    8000377e:	4705                	li	a4,1
    80003780:	02e78a63          	beq	a5,a4,800037b4 <filewrite+0x54>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80003784:	470d                	li	a4,3
    80003786:	02e78b63          	beq	a5,a4,800037bc <filewrite+0x5c>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    8000378a:	4709                	li	a4,2
    8000378c:	0ce79f63          	bne	a5,a4,8000386a <filewrite+0x10a>
    80003790:	f852                	sd	s4,48(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80003792:	0ac05a63          	blez	a2,80003846 <filewrite+0xe6>
    80003796:	e4a6                	sd	s1,72(sp)
    80003798:	fc4e                	sd	s3,56(sp)
    8000379a:	ec5e                	sd	s7,24(sp)
    8000379c:	e862                	sd	s8,16(sp)
    8000379e:	e466                	sd	s9,8(sp)
    int i = 0;
    800037a0:	4a01                	li	s4,0
      int n1 = n - i;
      if(n1 > max)
    800037a2:	6b85                	lui	s7,0x1
    800037a4:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800037a8:	6785                	lui	a5,0x1
    800037aa:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    800037ae:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800037b0:	4c05                	li	s8,1
    800037b2:	a8ad                	j	8000382c <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    800037b4:	6908                	ld	a0,16(a0)
    800037b6:	204000ef          	jal	800039ba <pipewrite>
    800037ba:	a04d                	j	8000385c <filewrite+0xfc>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800037bc:	02451783          	lh	a5,36(a0)
    800037c0:	03079693          	slli	a3,a5,0x30
    800037c4:	92c1                	srli	a3,a3,0x30
    800037c6:	4725                	li	a4,9
    800037c8:	0ad76f63          	bltu	a4,a3,80003886 <filewrite+0x126>
    800037cc:	0792                	slli	a5,a5,0x4
    800037ce:	00016717          	auipc	a4,0x16
    800037d2:	35a70713          	addi	a4,a4,858 # 80019b28 <devsw>
    800037d6:	97ba                	add	a5,a5,a4
    800037d8:	679c                	ld	a5,8(a5)
    800037da:	cbc5                	beqz	a5,8000388a <filewrite+0x12a>
    ret = devsw[f->major].write(1, addr, n);
    800037dc:	4505                	li	a0,1
    800037de:	9782                	jalr	a5
    800037e0:	a8b5                	j	8000385c <filewrite+0xfc>
      if(n1 > max)
    800037e2:	2981                	sext.w	s3,s3
      begin_op();
    800037e4:	971ff0ef          	jal	80003154 <begin_op>
      ilock(f->ip);
    800037e8:	01893503          	ld	a0,24(s2)
    800037ec:	f5dfe0ef          	jal	80002748 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800037f0:	874e                	mv	a4,s3
    800037f2:	02092683          	lw	a3,32(s2)
    800037f6:	016a0633          	add	a2,s4,s6
    800037fa:	85e2                	mv	a1,s8
    800037fc:	01893503          	ld	a0,24(s2)
    80003800:	bccff0ef          	jal	80002bcc <writei>
    80003804:	84aa                	mv	s1,a0
    80003806:	00a05763          	blez	a0,80003814 <filewrite+0xb4>
        f->off += r;
    8000380a:	02092783          	lw	a5,32(s2)
    8000380e:	9fa9                	addw	a5,a5,a0
    80003810:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80003814:	01893503          	ld	a0,24(s2)
    80003818:	fdffe0ef          	jal	800027f6 <iunlock>
      end_op();
    8000381c:	9a9ff0ef          	jal	800031c4 <end_op>

      if(r != n1){
    80003820:	02999563          	bne	s3,s1,8000384a <filewrite+0xea>
        // error from writei
        break;
      }
      i += r;
    80003824:	01448a3b          	addw	s4,s1,s4
    while(i < n){
    80003828:	015a5963          	bge	s4,s5,8000383a <filewrite+0xda>
      int n1 = n - i;
    8000382c:	414a87bb          	subw	a5,s5,s4
    80003830:	89be                	mv	s3,a5
      if(n1 > max)
    80003832:	fafbd8e3          	bge	s7,a5,800037e2 <filewrite+0x82>
    80003836:	89e6                	mv	s3,s9
    80003838:	b76d                	j	800037e2 <filewrite+0x82>
    8000383a:	64a6                	ld	s1,72(sp)
    8000383c:	79e2                	ld	s3,56(sp)
    8000383e:	6be2                	ld	s7,24(sp)
    80003840:	6c42                	ld	s8,16(sp)
    80003842:	6ca2                	ld	s9,8(sp)
    80003844:	a801                	j	80003854 <filewrite+0xf4>
    int i = 0;
    80003846:	4a01                	li	s4,0
    80003848:	a031                	j	80003854 <filewrite+0xf4>
    8000384a:	64a6                	ld	s1,72(sp)
    8000384c:	79e2                	ld	s3,56(sp)
    8000384e:	6be2                	ld	s7,24(sp)
    80003850:	6c42                	ld	s8,16(sp)
    80003852:	6ca2                	ld	s9,8(sp)
    }
    ret = (i == n ? n : -1);
    80003854:	034a9d63          	bne	s5,s4,8000388e <filewrite+0x12e>
    80003858:	8556                	mv	a0,s5
    8000385a:	7a42                	ld	s4,48(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    8000385c:	60e6                	ld	ra,88(sp)
    8000385e:	6446                	ld	s0,80(sp)
    80003860:	6906                	ld	s2,64(sp)
    80003862:	7aa2                	ld	s5,40(sp)
    80003864:	7b02                	ld	s6,32(sp)
    80003866:	6125                	addi	sp,sp,96
    80003868:	8082                	ret
    8000386a:	e4a6                	sd	s1,72(sp)
    8000386c:	fc4e                	sd	s3,56(sp)
    8000386e:	f852                	sd	s4,48(sp)
    80003870:	ec5e                	sd	s7,24(sp)
    80003872:	e862                	sd	s8,16(sp)
    80003874:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80003876:	00004517          	auipc	a0,0x4
    8000387a:	cca50513          	addi	a0,a0,-822 # 80007540 <etext+0x540>
    8000387e:	6a9010ef          	jal	80005726 <panic>
    return -1;
    80003882:	557d                	li	a0,-1
}
    80003884:	8082                	ret
      return -1;
    80003886:	557d                	li	a0,-1
    80003888:	bfd1                	j	8000385c <filewrite+0xfc>
    8000388a:	557d                	li	a0,-1
    8000388c:	bfc1                	j	8000385c <filewrite+0xfc>
    ret = (i == n ? n : -1);
    8000388e:	557d                	li	a0,-1
    80003890:	7a42                	ld	s4,48(sp)
    80003892:	b7e9                	j	8000385c <filewrite+0xfc>

0000000080003894 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80003894:	7179                	addi	sp,sp,-48
    80003896:	f406                	sd	ra,40(sp)
    80003898:	f022                	sd	s0,32(sp)
    8000389a:	ec26                	sd	s1,24(sp)
    8000389c:	e052                	sd	s4,0(sp)
    8000389e:	1800                	addi	s0,sp,48
    800038a0:	84aa                	mv	s1,a0
    800038a2:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800038a4:	0005b023          	sd	zero,0(a1)
    800038a8:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800038ac:	c29ff0ef          	jal	800034d4 <filealloc>
    800038b0:	e088                	sd	a0,0(s1)
    800038b2:	c549                	beqz	a0,8000393c <pipealloc+0xa8>
    800038b4:	c21ff0ef          	jal	800034d4 <filealloc>
    800038b8:	00aa3023          	sd	a0,0(s4)
    800038bc:	cd25                	beqz	a0,80003934 <pipealloc+0xa0>
    800038be:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    800038c0:	83dfc0ef          	jal	800000fc <kalloc>
    800038c4:	892a                	mv	s2,a0
    800038c6:	c12d                	beqz	a0,80003928 <pipealloc+0x94>
    800038c8:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    800038ca:	4985                	li	s3,1
    800038cc:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    800038d0:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    800038d4:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    800038d8:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    800038dc:	00004597          	auipc	a1,0x4
    800038e0:	c7458593          	addi	a1,a1,-908 # 80007550 <etext+0x550>
    800038e4:	07a020ef          	jal	8000595e <initlock>
  (*f0)->type = FD_PIPE;
    800038e8:	609c                	ld	a5,0(s1)
    800038ea:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800038ee:	609c                	ld	a5,0(s1)
    800038f0:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800038f4:	609c                	ld	a5,0(s1)
    800038f6:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800038fa:	609c                	ld	a5,0(s1)
    800038fc:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80003900:	000a3783          	ld	a5,0(s4)
    80003904:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80003908:	000a3783          	ld	a5,0(s4)
    8000390c:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80003910:	000a3783          	ld	a5,0(s4)
    80003914:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80003918:	000a3783          	ld	a5,0(s4)
    8000391c:	0127b823          	sd	s2,16(a5)
  return 0;
    80003920:	4501                	li	a0,0
    80003922:	6942                	ld	s2,16(sp)
    80003924:	69a2                	ld	s3,8(sp)
    80003926:	a01d                	j	8000394c <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80003928:	6088                	ld	a0,0(s1)
    8000392a:	c119                	beqz	a0,80003930 <pipealloc+0x9c>
    8000392c:	6942                	ld	s2,16(sp)
    8000392e:	a029                	j	80003938 <pipealloc+0xa4>
    80003930:	6942                	ld	s2,16(sp)
    80003932:	a029                	j	8000393c <pipealloc+0xa8>
    80003934:	6088                	ld	a0,0(s1)
    80003936:	c10d                	beqz	a0,80003958 <pipealloc+0xc4>
    fileclose(*f0);
    80003938:	c41ff0ef          	jal	80003578 <fileclose>
  if(*f1)
    8000393c:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80003940:	557d                	li	a0,-1
  if(*f1)
    80003942:	c789                	beqz	a5,8000394c <pipealloc+0xb8>
    fileclose(*f1);
    80003944:	853e                	mv	a0,a5
    80003946:	c33ff0ef          	jal	80003578 <fileclose>
  return -1;
    8000394a:	557d                	li	a0,-1
}
    8000394c:	70a2                	ld	ra,40(sp)
    8000394e:	7402                	ld	s0,32(sp)
    80003950:	64e2                	ld	s1,24(sp)
    80003952:	6a02                	ld	s4,0(sp)
    80003954:	6145                	addi	sp,sp,48
    80003956:	8082                	ret
  return -1;
    80003958:	557d                	li	a0,-1
    8000395a:	bfcd                	j	8000394c <pipealloc+0xb8>

000000008000395c <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    8000395c:	1101                	addi	sp,sp,-32
    8000395e:	ec06                	sd	ra,24(sp)
    80003960:	e822                	sd	s0,16(sp)
    80003962:	e426                	sd	s1,8(sp)
    80003964:	e04a                	sd	s2,0(sp)
    80003966:	1000                	addi	s0,sp,32
    80003968:	84aa                	mv	s1,a0
    8000396a:	892e                	mv	s2,a1
  acquire(&pi->lock);
    8000396c:	07c020ef          	jal	800059e8 <acquire>
  if(writable){
    80003970:	02090763          	beqz	s2,8000399e <pipeclose+0x42>
    pi->writeopen = 0;
    80003974:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80003978:	21848513          	addi	a0,s1,536
    8000397c:	aabfd0ef          	jal	80001426 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80003980:	2204a783          	lw	a5,544(s1)
    80003984:	e781                	bnez	a5,8000398c <pipeclose+0x30>
    80003986:	2244a783          	lw	a5,548(s1)
    8000398a:	c38d                	beqz	a5,800039ac <pipeclose+0x50>
    release(&pi->lock);
    kfree((char*)pi);
  } else
    release(&pi->lock);
    8000398c:	8526                	mv	a0,s1
    8000398e:	0ee020ef          	jal	80005a7c <release>
}
    80003992:	60e2                	ld	ra,24(sp)
    80003994:	6442                	ld	s0,16(sp)
    80003996:	64a2                	ld	s1,8(sp)
    80003998:	6902                	ld	s2,0(sp)
    8000399a:	6105                	addi	sp,sp,32
    8000399c:	8082                	ret
    pi->readopen = 0;
    8000399e:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800039a2:	21c48513          	addi	a0,s1,540
    800039a6:	a81fd0ef          	jal	80001426 <wakeup>
    800039aa:	bfd9                	j	80003980 <pipeclose+0x24>
    release(&pi->lock);
    800039ac:	8526                	mv	a0,s1
    800039ae:	0ce020ef          	jal	80005a7c <release>
    kfree((char*)pi);
    800039b2:	8526                	mv	a0,s1
    800039b4:	e68fc0ef          	jal	8000001c <kfree>
    800039b8:	bfe9                	j	80003992 <pipeclose+0x36>

00000000800039ba <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800039ba:	7159                	addi	sp,sp,-112
    800039bc:	f486                	sd	ra,104(sp)
    800039be:	f0a2                	sd	s0,96(sp)
    800039c0:	eca6                	sd	s1,88(sp)
    800039c2:	e8ca                	sd	s2,80(sp)
    800039c4:	e4ce                	sd	s3,72(sp)
    800039c6:	e0d2                	sd	s4,64(sp)
    800039c8:	fc56                	sd	s5,56(sp)
    800039ca:	1880                	addi	s0,sp,112
    800039cc:	84aa                	mv	s1,a0
    800039ce:	8aae                	mv	s5,a1
    800039d0:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    800039d2:	bf2fd0ef          	jal	80000dc4 <myproc>
    800039d6:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    800039d8:	8526                	mv	a0,s1
    800039da:	00e020ef          	jal	800059e8 <acquire>
  while(i < n){
    800039de:	0d405263          	blez	s4,80003aa2 <pipewrite+0xe8>
    800039e2:	f85a                	sd	s6,48(sp)
    800039e4:	f45e                	sd	s7,40(sp)
    800039e6:	f062                	sd	s8,32(sp)
    800039e8:	ec66                	sd	s9,24(sp)
    800039ea:	e86a                	sd	s10,16(sp)
  int i = 0;
    800039ec:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800039ee:	f9f40c13          	addi	s8,s0,-97
    800039f2:	4b85                	li	s7,1
    800039f4:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    800039f6:	21848d13          	addi	s10,s1,536
      sleep(&pi->nwrite, &pi->lock);
    800039fa:	21c48c93          	addi	s9,s1,540
    800039fe:	a82d                	j	80003a38 <pipewrite+0x7e>
      release(&pi->lock);
    80003a00:	8526                	mv	a0,s1
    80003a02:	07a020ef          	jal	80005a7c <release>
      return -1;
    80003a06:	597d                	li	s2,-1
    80003a08:	7b42                	ld	s6,48(sp)
    80003a0a:	7ba2                	ld	s7,40(sp)
    80003a0c:	7c02                	ld	s8,32(sp)
    80003a0e:	6ce2                	ld	s9,24(sp)
    80003a10:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80003a12:	854a                	mv	a0,s2
    80003a14:	70a6                	ld	ra,104(sp)
    80003a16:	7406                	ld	s0,96(sp)
    80003a18:	64e6                	ld	s1,88(sp)
    80003a1a:	6946                	ld	s2,80(sp)
    80003a1c:	69a6                	ld	s3,72(sp)
    80003a1e:	6a06                	ld	s4,64(sp)
    80003a20:	7ae2                	ld	s5,56(sp)
    80003a22:	6165                	addi	sp,sp,112
    80003a24:	8082                	ret
      wakeup(&pi->nread);
    80003a26:	856a                	mv	a0,s10
    80003a28:	9fffd0ef          	jal	80001426 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80003a2c:	85a6                	mv	a1,s1
    80003a2e:	8566                	mv	a0,s9
    80003a30:	9abfd0ef          	jal	800013da <sleep>
  while(i < n){
    80003a34:	05495a63          	bge	s2,s4,80003a88 <pipewrite+0xce>
    if(pi->readopen == 0 || killed(pr)){
    80003a38:	2204a783          	lw	a5,544(s1)
    80003a3c:	d3f1                	beqz	a5,80003a00 <pipewrite+0x46>
    80003a3e:	854e                	mv	a0,s3
    80003a40:	bd7fd0ef          	jal	80001616 <killed>
    80003a44:	fd55                	bnez	a0,80003a00 <pipewrite+0x46>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80003a46:	2184a783          	lw	a5,536(s1)
    80003a4a:	21c4a703          	lw	a4,540(s1)
    80003a4e:	2007879b          	addiw	a5,a5,512
    80003a52:	fcf70ae3          	beq	a4,a5,80003a26 <pipewrite+0x6c>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80003a56:	86de                	mv	a3,s7
    80003a58:	01590633          	add	a2,s2,s5
    80003a5c:	85e2                	mv	a1,s8
    80003a5e:	0509b503          	ld	a0,80(s3)
    80003a62:	956fd0ef          	jal	80000bb8 <copyin>
    80003a66:	05650063          	beq	a0,s6,80003aa6 <pipewrite+0xec>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80003a6a:	21c4a783          	lw	a5,540(s1)
    80003a6e:	0017871b          	addiw	a4,a5,1
    80003a72:	20e4ae23          	sw	a4,540(s1)
    80003a76:	1ff7f793          	andi	a5,a5,511
    80003a7a:	97a6                	add	a5,a5,s1
    80003a7c:	f9f44703          	lbu	a4,-97(s0)
    80003a80:	00e78c23          	sb	a4,24(a5)
      i++;
    80003a84:	2905                	addiw	s2,s2,1
    80003a86:	b77d                	j	80003a34 <pipewrite+0x7a>
    80003a88:	7b42                	ld	s6,48(sp)
    80003a8a:	7ba2                	ld	s7,40(sp)
    80003a8c:	7c02                	ld	s8,32(sp)
    80003a8e:	6ce2                	ld	s9,24(sp)
    80003a90:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80003a92:	21848513          	addi	a0,s1,536
    80003a96:	991fd0ef          	jal	80001426 <wakeup>
  release(&pi->lock);
    80003a9a:	8526                	mv	a0,s1
    80003a9c:	7e1010ef          	jal	80005a7c <release>
  return i;
    80003aa0:	bf8d                	j	80003a12 <pipewrite+0x58>
  int i = 0;
    80003aa2:	4901                	li	s2,0
    80003aa4:	b7fd                	j	80003a92 <pipewrite+0xd8>
    80003aa6:	7b42                	ld	s6,48(sp)
    80003aa8:	7ba2                	ld	s7,40(sp)
    80003aaa:	7c02                	ld	s8,32(sp)
    80003aac:	6ce2                	ld	s9,24(sp)
    80003aae:	6d42                	ld	s10,16(sp)
    80003ab0:	b7cd                	j	80003a92 <pipewrite+0xd8>

0000000080003ab2 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80003ab2:	711d                	addi	sp,sp,-96
    80003ab4:	ec86                	sd	ra,88(sp)
    80003ab6:	e8a2                	sd	s0,80(sp)
    80003ab8:	e4a6                	sd	s1,72(sp)
    80003aba:	e0ca                	sd	s2,64(sp)
    80003abc:	fc4e                	sd	s3,56(sp)
    80003abe:	f852                	sd	s4,48(sp)
    80003ac0:	f456                	sd	s5,40(sp)
    80003ac2:	1080                	addi	s0,sp,96
    80003ac4:	84aa                	mv	s1,a0
    80003ac6:	892e                	mv	s2,a1
    80003ac8:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80003aca:	afafd0ef          	jal	80000dc4 <myproc>
    80003ace:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80003ad0:	8526                	mv	a0,s1
    80003ad2:	717010ef          	jal	800059e8 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80003ad6:	2184a703          	lw	a4,536(s1)
    80003ada:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80003ade:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80003ae2:	02f71763          	bne	a4,a5,80003b10 <piperead+0x5e>
    80003ae6:	2244a783          	lw	a5,548(s1)
    80003aea:	cf85                	beqz	a5,80003b22 <piperead+0x70>
    if(killed(pr)){
    80003aec:	8552                	mv	a0,s4
    80003aee:	b29fd0ef          	jal	80001616 <killed>
    80003af2:	e11d                	bnez	a0,80003b18 <piperead+0x66>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80003af4:	85a6                	mv	a1,s1
    80003af6:	854e                	mv	a0,s3
    80003af8:	8e3fd0ef          	jal	800013da <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80003afc:	2184a703          	lw	a4,536(s1)
    80003b00:	21c4a783          	lw	a5,540(s1)
    80003b04:	fef701e3          	beq	a4,a5,80003ae6 <piperead+0x34>
    80003b08:	f05a                	sd	s6,32(sp)
    80003b0a:	ec5e                	sd	s7,24(sp)
    80003b0c:	e862                	sd	s8,16(sp)
    80003b0e:	a829                	j	80003b28 <piperead+0x76>
    80003b10:	f05a                	sd	s6,32(sp)
    80003b12:	ec5e                	sd	s7,24(sp)
    80003b14:	e862                	sd	s8,16(sp)
    80003b16:	a809                	j	80003b28 <piperead+0x76>
      release(&pi->lock);
    80003b18:	8526                	mv	a0,s1
    80003b1a:	763010ef          	jal	80005a7c <release>
      return -1;
    80003b1e:	59fd                	li	s3,-1
    80003b20:	a09d                	j	80003b86 <piperead+0xd4>
    80003b22:	f05a                	sd	s6,32(sp)
    80003b24:	ec5e                	sd	s7,24(sp)
    80003b26:	e862                	sd	s8,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80003b28:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80003b2a:	faf40c13          	addi	s8,s0,-81
    80003b2e:	4b85                	li	s7,1
    80003b30:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80003b32:	05505063          	blez	s5,80003b72 <piperead+0xc0>
    if(pi->nread == pi->nwrite)
    80003b36:	2184a783          	lw	a5,536(s1)
    80003b3a:	21c4a703          	lw	a4,540(s1)
    80003b3e:	02f70a63          	beq	a4,a5,80003b72 <piperead+0xc0>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80003b42:	0017871b          	addiw	a4,a5,1
    80003b46:	20e4ac23          	sw	a4,536(s1)
    80003b4a:	1ff7f793          	andi	a5,a5,511
    80003b4e:	97a6                	add	a5,a5,s1
    80003b50:	0187c783          	lbu	a5,24(a5)
    80003b54:	faf407a3          	sb	a5,-81(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80003b58:	86de                	mv	a3,s7
    80003b5a:	8662                	mv	a2,s8
    80003b5c:	85ca                	mv	a1,s2
    80003b5e:	050a3503          	ld	a0,80(s4)
    80003b62:	f93fc0ef          	jal	80000af4 <copyout>
    80003b66:	01650663          	beq	a0,s6,80003b72 <piperead+0xc0>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80003b6a:	2985                	addiw	s3,s3,1
    80003b6c:	0905                	addi	s2,s2,1
    80003b6e:	fd3a94e3          	bne	s5,s3,80003b36 <piperead+0x84>
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80003b72:	21c48513          	addi	a0,s1,540
    80003b76:	8b1fd0ef          	jal	80001426 <wakeup>
  release(&pi->lock);
    80003b7a:	8526                	mv	a0,s1
    80003b7c:	701010ef          	jal	80005a7c <release>
    80003b80:	7b02                	ld	s6,32(sp)
    80003b82:	6be2                	ld	s7,24(sp)
    80003b84:	6c42                	ld	s8,16(sp)
  return i;
}
    80003b86:	854e                	mv	a0,s3
    80003b88:	60e6                	ld	ra,88(sp)
    80003b8a:	6446                	ld	s0,80(sp)
    80003b8c:	64a6                	ld	s1,72(sp)
    80003b8e:	6906                	ld	s2,64(sp)
    80003b90:	79e2                	ld	s3,56(sp)
    80003b92:	7a42                	ld	s4,48(sp)
    80003b94:	7aa2                	ld	s5,40(sp)
    80003b96:	6125                	addi	sp,sp,96
    80003b98:	8082                	ret

0000000080003b9a <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    80003b9a:	1141                	addi	sp,sp,-16
    80003b9c:	e406                	sd	ra,8(sp)
    80003b9e:	e022                	sd	s0,0(sp)
    80003ba0:	0800                	addi	s0,sp,16
    80003ba2:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    80003ba4:	0035151b          	slliw	a0,a0,0x3
    80003ba8:	8921                	andi	a0,a0,8
      perm = PTE_X;
    if(flags & 0x2)
    80003baa:	8b89                	andi	a5,a5,2
    80003bac:	c399                	beqz	a5,80003bb2 <flags2perm+0x18>
      perm |= PTE_W;
    80003bae:	00456513          	ori	a0,a0,4
    return perm;
}
    80003bb2:	60a2                	ld	ra,8(sp)
    80003bb4:	6402                	ld	s0,0(sp)
    80003bb6:	0141                	addi	sp,sp,16
    80003bb8:	8082                	ret

0000000080003bba <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80003bba:	de010113          	addi	sp,sp,-544
    80003bbe:	20113c23          	sd	ra,536(sp)
    80003bc2:	20813823          	sd	s0,528(sp)
    80003bc6:	20913423          	sd	s1,520(sp)
    80003bca:	21213023          	sd	s2,512(sp)
    80003bce:	1400                	addi	s0,sp,544
    80003bd0:	892a                	mv	s2,a0
    80003bd2:	dea43823          	sd	a0,-528(s0)
    80003bd6:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80003bda:	9eafd0ef          	jal	80000dc4 <myproc>
    80003bde:	84aa                	mv	s1,a0

  begin_op();
    80003be0:	d74ff0ef          	jal	80003154 <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    80003be4:	854a                	mv	a0,s2
    80003be6:	b90ff0ef          	jal	80002f76 <namei>
    80003bea:	cd21                	beqz	a0,80003c42 <kexec+0x88>
    80003bec:	fbd2                	sd	s4,496(sp)
    80003bee:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80003bf0:	b59fe0ef          	jal	80002748 <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80003bf4:	04000713          	li	a4,64
    80003bf8:	4681                	li	a3,0
    80003bfa:	e5040613          	addi	a2,s0,-432
    80003bfe:	4581                	li	a1,0
    80003c00:	8552                	mv	a0,s4
    80003c02:	ed9fe0ef          	jal	80002ada <readi>
    80003c06:	04000793          	li	a5,64
    80003c0a:	00f51a63          	bne	a0,a5,80003c1e <kexec+0x64>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    80003c0e:	e5042703          	lw	a4,-432(s0)
    80003c12:	464c47b7          	lui	a5,0x464c4
    80003c16:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80003c1a:	02f70863          	beq	a4,a5,80003c4a <kexec+0x90>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80003c1e:	8552                	mv	a0,s4
    80003c20:	d35fe0ef          	jal	80002954 <iunlockput>
    end_op();
    80003c24:	da0ff0ef          	jal	800031c4 <end_op>
  }
  return -1;
    80003c28:	557d                	li	a0,-1
    80003c2a:	7a5e                	ld	s4,496(sp)
}
    80003c2c:	21813083          	ld	ra,536(sp)
    80003c30:	21013403          	ld	s0,528(sp)
    80003c34:	20813483          	ld	s1,520(sp)
    80003c38:	20013903          	ld	s2,512(sp)
    80003c3c:	22010113          	addi	sp,sp,544
    80003c40:	8082                	ret
    end_op();
    80003c42:	d82ff0ef          	jal	800031c4 <end_op>
    return -1;
    80003c46:	557d                	li	a0,-1
    80003c48:	b7d5                	j	80003c2c <kexec+0x72>
    80003c4a:	f3da                	sd	s6,480(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80003c4c:	8526                	mv	a0,s1
    80003c4e:	a80fd0ef          	jal	80000ece <proc_pagetable>
    80003c52:	8b2a                	mv	s6,a0
    80003c54:	26050f63          	beqz	a0,80003ed2 <kexec+0x318>
    80003c58:	ffce                	sd	s3,504(sp)
    80003c5a:	f7d6                	sd	s5,488(sp)
    80003c5c:	efde                	sd	s7,472(sp)
    80003c5e:	ebe2                	sd	s8,464(sp)
    80003c60:	e7e6                	sd	s9,456(sp)
    80003c62:	e3ea                	sd	s10,448(sp)
    80003c64:	ff6e                	sd	s11,440(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80003c66:	e8845783          	lhu	a5,-376(s0)
    80003c6a:	0e078963          	beqz	a5,80003d5c <kexec+0x1a2>
    80003c6e:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003c72:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80003c74:	4d01                	li	s10,0
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80003c76:	03800d93          	li	s11,56
    if(ph.vaddr % PGSIZE != 0)
    80003c7a:	6c85                	lui	s9,0x1
    80003c7c:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80003c80:	def43423          	sd	a5,-536(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80003c84:	6a85                	lui	s5,0x1
    80003c86:	a085                	j	80003ce6 <kexec+0x12c>
      panic("loadseg: address should exist");
    80003c88:	00004517          	auipc	a0,0x4
    80003c8c:	8d050513          	addi	a0,a0,-1840 # 80007558 <etext+0x558>
    80003c90:	297010ef          	jal	80005726 <panic>
    if(sz - i < PGSIZE)
    80003c94:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80003c96:	874a                	mv	a4,s2
    80003c98:	009b86bb          	addw	a3,s7,s1
    80003c9c:	4581                	li	a1,0
    80003c9e:	8552                	mv	a0,s4
    80003ca0:	e3bfe0ef          	jal	80002ada <readi>
    80003ca4:	22a91b63          	bne	s2,a0,80003eda <kexec+0x320>
  for(i = 0; i < sz; i += PGSIZE){
    80003ca8:	009a84bb          	addw	s1,s5,s1
    80003cac:	0334f263          	bgeu	s1,s3,80003cd0 <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80003cb0:	02049593          	slli	a1,s1,0x20
    80003cb4:	9181                	srli	a1,a1,0x20
    80003cb6:	95e2                	add	a1,a1,s8
    80003cb8:	855a                	mv	a0,s6
    80003cba:	ff8fc0ef          	jal	800004b2 <walkaddr>
    80003cbe:	862a                	mv	a2,a0
    if(pa == 0)
    80003cc0:	d561                	beqz	a0,80003c88 <kexec+0xce>
    if(sz - i < PGSIZE)
    80003cc2:	409987bb          	subw	a5,s3,s1
    80003cc6:	893e                	mv	s2,a5
    80003cc8:	fcfcf6e3          	bgeu	s9,a5,80003c94 <kexec+0xda>
    80003ccc:	8956                	mv	s2,s5
    80003cce:	b7d9                	j	80003c94 <kexec+0xda>
    sz = sz1;
    80003cd0:	df843903          	ld	s2,-520(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80003cd4:	2d05                	addiw	s10,s10,1
    80003cd6:	e0843783          	ld	a5,-504(s0)
    80003cda:	0387869b          	addiw	a3,a5,56
    80003cde:	e8845783          	lhu	a5,-376(s0)
    80003ce2:	06fd5e63          	bge	s10,a5,80003d5e <kexec+0x1a4>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80003ce6:	e0d43423          	sd	a3,-504(s0)
    80003cea:	876e                	mv	a4,s11
    80003cec:	e1840613          	addi	a2,s0,-488
    80003cf0:	4581                	li	a1,0
    80003cf2:	8552                	mv	a0,s4
    80003cf4:	de7fe0ef          	jal	80002ada <readi>
    80003cf8:	1db51f63          	bne	a0,s11,80003ed6 <kexec+0x31c>
    if(ph.type != ELF_PROG_LOAD)
    80003cfc:	e1842783          	lw	a5,-488(s0)
    80003d00:	4705                	li	a4,1
    80003d02:	fce799e3          	bne	a5,a4,80003cd4 <kexec+0x11a>
    if(ph.memsz < ph.filesz)
    80003d06:	e4043483          	ld	s1,-448(s0)
    80003d0a:	e3843783          	ld	a5,-456(s0)
    80003d0e:	1ef4e463          	bltu	s1,a5,80003ef6 <kexec+0x33c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80003d12:	e2843783          	ld	a5,-472(s0)
    80003d16:	94be                	add	s1,s1,a5
    80003d18:	1ef4e263          	bltu	s1,a5,80003efc <kexec+0x342>
    if(ph.vaddr % PGSIZE != 0)
    80003d1c:	de843703          	ld	a4,-536(s0)
    80003d20:	8ff9                	and	a5,a5,a4
    80003d22:	1e079063          	bnez	a5,80003f02 <kexec+0x348>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80003d26:	e1c42503          	lw	a0,-484(s0)
    80003d2a:	e71ff0ef          	jal	80003b9a <flags2perm>
    80003d2e:	86aa                	mv	a3,a0
    80003d30:	8626                	mv	a2,s1
    80003d32:	85ca                	mv	a1,s2
    80003d34:	855a                	mv	a0,s6
    80003d36:	a6ffc0ef          	jal	800007a4 <uvmalloc>
    80003d3a:	dea43c23          	sd	a0,-520(s0)
    80003d3e:	1c050563          	beqz	a0,80003f08 <kexec+0x34e>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80003d42:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80003d46:	00098863          	beqz	s3,80003d56 <kexec+0x19c>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80003d4a:	e2843c03          	ld	s8,-472(s0)
    80003d4e:	e2042b83          	lw	s7,-480(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80003d52:	4481                	li	s1,0
    80003d54:	bfb1                	j	80003cb0 <kexec+0xf6>
    sz = sz1;
    80003d56:	df843903          	ld	s2,-520(s0)
    80003d5a:	bfad                	j	80003cd4 <kexec+0x11a>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003d5c:	4901                	li	s2,0
  iunlockput(ip);
    80003d5e:	8552                	mv	a0,s4
    80003d60:	bf5fe0ef          	jal	80002954 <iunlockput>
  end_op();
    80003d64:	c60ff0ef          	jal	800031c4 <end_op>
  p = myproc();
    80003d68:	85cfd0ef          	jal	80000dc4 <myproc>
    80003d6c:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80003d6e:	04853d03          	ld	s10,72(a0)
  sz = PGROUNDUP(sz);
    80003d72:	6985                	lui	s3,0x1
    80003d74:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80003d76:	99ca                	add	s3,s3,s2
    80003d78:	77fd                	lui	a5,0xfffff
    80003d7a:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80003d7e:	4691                	li	a3,4
    80003d80:	6609                	lui	a2,0x2
    80003d82:	964e                	add	a2,a2,s3
    80003d84:	85ce                	mv	a1,s3
    80003d86:	855a                	mv	a0,s6
    80003d88:	a1dfc0ef          	jal	800007a4 <uvmalloc>
    80003d8c:	8a2a                	mv	s4,a0
    80003d8e:	e105                	bnez	a0,80003dae <kexec+0x1f4>
    proc_freepagetable(pagetable, sz);
    80003d90:	85ce                	mv	a1,s3
    80003d92:	855a                	mv	a0,s6
    80003d94:	9befd0ef          	jal	80000f52 <proc_freepagetable>
  return -1;
    80003d98:	557d                	li	a0,-1
    80003d9a:	79fe                	ld	s3,504(sp)
    80003d9c:	7a5e                	ld	s4,496(sp)
    80003d9e:	7abe                	ld	s5,488(sp)
    80003da0:	7b1e                	ld	s6,480(sp)
    80003da2:	6bfe                	ld	s7,472(sp)
    80003da4:	6c5e                	ld	s8,464(sp)
    80003da6:	6cbe                	ld	s9,456(sp)
    80003da8:	6d1e                	ld	s10,448(sp)
    80003daa:	7dfa                	ld	s11,440(sp)
    80003dac:	b541                	j	80003c2c <kexec+0x72>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80003dae:	75f9                	lui	a1,0xffffe
    80003db0:	95aa                	add	a1,a1,a0
    80003db2:	855a                	mv	a0,s6
    80003db4:	bbbfc0ef          	jal	8000096e <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80003db8:	800a0b93          	addi	s7,s4,-2048
    80003dbc:	800b8b93          	addi	s7,s7,-2048
  for(argc = 0; argv[argc]; argc++) {
    80003dc0:	e0043783          	ld	a5,-512(s0)
    80003dc4:	6388                	ld	a0,0(a5)
  sp = sz;
    80003dc6:	8952                	mv	s2,s4
  for(argc = 0; argv[argc]; argc++) {
    80003dc8:	4481                	li	s1,0
    ustack[argc] = sp;
    80003dca:	e9040c93          	addi	s9,s0,-368
    if(argc >= MAXARG)
    80003dce:	02000c13          	li	s8,32
  for(argc = 0; argv[argc]; argc++) {
    80003dd2:	cd21                	beqz	a0,80003e2a <kexec+0x270>
    sp -= strlen(argv[argc]) + 1;
    80003dd4:	d3afc0ef          	jal	8000030e <strlen>
    80003dd8:	0015079b          	addiw	a5,a0,1
    80003ddc:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80003de0:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80003de4:	13796563          	bltu	s2,s7,80003f0e <kexec+0x354>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80003de8:	e0043d83          	ld	s11,-512(s0)
    80003dec:	000db983          	ld	s3,0(s11)
    80003df0:	854e                	mv	a0,s3
    80003df2:	d1cfc0ef          	jal	8000030e <strlen>
    80003df6:	0015069b          	addiw	a3,a0,1
    80003dfa:	864e                	mv	a2,s3
    80003dfc:	85ca                	mv	a1,s2
    80003dfe:	855a                	mv	a0,s6
    80003e00:	cf5fc0ef          	jal	80000af4 <copyout>
    80003e04:	10054763          	bltz	a0,80003f12 <kexec+0x358>
    ustack[argc] = sp;
    80003e08:	00349793          	slli	a5,s1,0x3
    80003e0c:	97e6                	add	a5,a5,s9
    80003e0e:	0127b023          	sd	s2,0(a5) # fffffffffffff000 <end+0xffffffff7ffdc268>
  for(argc = 0; argv[argc]; argc++) {
    80003e12:	0485                	addi	s1,s1,1
    80003e14:	008d8793          	addi	a5,s11,8
    80003e18:	e0f43023          	sd	a5,-512(s0)
    80003e1c:	008db503          	ld	a0,8(s11)
    80003e20:	c509                	beqz	a0,80003e2a <kexec+0x270>
    if(argc >= MAXARG)
    80003e22:	fb8499e3          	bne	s1,s8,80003dd4 <kexec+0x21a>
  sz = sz1;
    80003e26:	89d2                	mv	s3,s4
    80003e28:	b7a5                	j	80003d90 <kexec+0x1d6>
  ustack[argc] = 0;
    80003e2a:	00349793          	slli	a5,s1,0x3
    80003e2e:	f9078793          	addi	a5,a5,-112
    80003e32:	97a2                	add	a5,a5,s0
    80003e34:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80003e38:	00349693          	slli	a3,s1,0x3
    80003e3c:	06a1                	addi	a3,a3,8
    80003e3e:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80003e42:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80003e46:	89d2                	mv	s3,s4
  if(sp < stackbase)
    80003e48:	f57964e3          	bltu	s2,s7,80003d90 <kexec+0x1d6>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80003e4c:	e9040613          	addi	a2,s0,-368
    80003e50:	85ca                	mv	a1,s2
    80003e52:	855a                	mv	a0,s6
    80003e54:	ca1fc0ef          	jal	80000af4 <copyout>
    80003e58:	f2054ce3          	bltz	a0,80003d90 <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80003e5c:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80003e60:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80003e64:	df043783          	ld	a5,-528(s0)
    80003e68:	0007c703          	lbu	a4,0(a5)
    80003e6c:	cf11                	beqz	a4,80003e88 <kexec+0x2ce>
    80003e6e:	0785                	addi	a5,a5,1
    if(*s == '/')
    80003e70:	02f00693          	li	a3,47
    80003e74:	a029                	j	80003e7e <kexec+0x2c4>
  for(last=s=path; *s; s++)
    80003e76:	0785                	addi	a5,a5,1
    80003e78:	fff7c703          	lbu	a4,-1(a5)
    80003e7c:	c711                	beqz	a4,80003e88 <kexec+0x2ce>
    if(*s == '/')
    80003e7e:	fed71ce3          	bne	a4,a3,80003e76 <kexec+0x2bc>
      last = s+1;
    80003e82:	def43823          	sd	a5,-528(s0)
    80003e86:	bfc5                	j	80003e76 <kexec+0x2bc>
  safestrcpy(p->name, last, sizeof(p->name));
    80003e88:	4641                	li	a2,16
    80003e8a:	df043583          	ld	a1,-528(s0)
    80003e8e:	158a8513          	addi	a0,s5,344
    80003e92:	c46fc0ef          	jal	800002d8 <safestrcpy>
  oldpagetable = p->pagetable;
    80003e96:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80003e9a:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80003e9e:	054ab423          	sd	s4,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80003ea2:	058ab783          	ld	a5,88(s5)
    80003ea6:	e6843703          	ld	a4,-408(s0)
    80003eaa:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80003eac:	058ab783          	ld	a5,88(s5)
    80003eb0:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80003eb4:	85ea                	mv	a1,s10
    80003eb6:	89cfd0ef          	jal	80000f52 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80003eba:	0004851b          	sext.w	a0,s1
    80003ebe:	79fe                	ld	s3,504(sp)
    80003ec0:	7a5e                	ld	s4,496(sp)
    80003ec2:	7abe                	ld	s5,488(sp)
    80003ec4:	7b1e                	ld	s6,480(sp)
    80003ec6:	6bfe                	ld	s7,472(sp)
    80003ec8:	6c5e                	ld	s8,464(sp)
    80003eca:	6cbe                	ld	s9,456(sp)
    80003ecc:	6d1e                	ld	s10,448(sp)
    80003ece:	7dfa                	ld	s11,440(sp)
    80003ed0:	bbb1                	j	80003c2c <kexec+0x72>
    80003ed2:	7b1e                	ld	s6,480(sp)
    80003ed4:	b3a9                	j	80003c1e <kexec+0x64>
    80003ed6:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    80003eda:	df843583          	ld	a1,-520(s0)
    80003ede:	855a                	mv	a0,s6
    80003ee0:	872fd0ef          	jal	80000f52 <proc_freepagetable>
  if(ip){
    80003ee4:	79fe                	ld	s3,504(sp)
    80003ee6:	7abe                	ld	s5,488(sp)
    80003ee8:	7b1e                	ld	s6,480(sp)
    80003eea:	6bfe                	ld	s7,472(sp)
    80003eec:	6c5e                	ld	s8,464(sp)
    80003eee:	6cbe                	ld	s9,456(sp)
    80003ef0:	6d1e                	ld	s10,448(sp)
    80003ef2:	7dfa                	ld	s11,440(sp)
    80003ef4:	b32d                	j	80003c1e <kexec+0x64>
    80003ef6:	df243c23          	sd	s2,-520(s0)
    80003efa:	b7c5                	j	80003eda <kexec+0x320>
    80003efc:	df243c23          	sd	s2,-520(s0)
    80003f00:	bfe9                	j	80003eda <kexec+0x320>
    80003f02:	df243c23          	sd	s2,-520(s0)
    80003f06:	bfd1                	j	80003eda <kexec+0x320>
    80003f08:	df243c23          	sd	s2,-520(s0)
    80003f0c:	b7f9                	j	80003eda <kexec+0x320>
  sz = sz1;
    80003f0e:	89d2                	mv	s3,s4
    80003f10:	b541                	j	80003d90 <kexec+0x1d6>
    80003f12:	89d2                	mv	s3,s4
    80003f14:	bdb5                	j	80003d90 <kexec+0x1d6>

0000000080003f16 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80003f16:	7179                	addi	sp,sp,-48
    80003f18:	f406                	sd	ra,40(sp)
    80003f1a:	f022                	sd	s0,32(sp)
    80003f1c:	ec26                	sd	s1,24(sp)
    80003f1e:	e84a                	sd	s2,16(sp)
    80003f20:	1800                	addi	s0,sp,48
    80003f22:	892e                	mv	s2,a1
    80003f24:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80003f26:	fdc40593          	addi	a1,s0,-36
    80003f2a:	dbdfd0ef          	jal	80001ce6 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80003f2e:	fdc42703          	lw	a4,-36(s0)
    80003f32:	47bd                	li	a5,15
    80003f34:	02e7ea63          	bltu	a5,a4,80003f68 <argfd+0x52>
    80003f38:	e8dfc0ef          	jal	80000dc4 <myproc>
    80003f3c:	fdc42703          	lw	a4,-36(s0)
    80003f40:	00371793          	slli	a5,a4,0x3
    80003f44:	0d078793          	addi	a5,a5,208
    80003f48:	953e                	add	a0,a0,a5
    80003f4a:	611c                	ld	a5,0(a0)
    80003f4c:	c385                	beqz	a5,80003f6c <argfd+0x56>
    return -1;
  if(pfd)
    80003f4e:	00090463          	beqz	s2,80003f56 <argfd+0x40>
    *pfd = fd;
    80003f52:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80003f56:	4501                	li	a0,0
  if(pf)
    80003f58:	c091                	beqz	s1,80003f5c <argfd+0x46>
    *pf = f;
    80003f5a:	e09c                	sd	a5,0(s1)
}
    80003f5c:	70a2                	ld	ra,40(sp)
    80003f5e:	7402                	ld	s0,32(sp)
    80003f60:	64e2                	ld	s1,24(sp)
    80003f62:	6942                	ld	s2,16(sp)
    80003f64:	6145                	addi	sp,sp,48
    80003f66:	8082                	ret
    return -1;
    80003f68:	557d                	li	a0,-1
    80003f6a:	bfcd                	j	80003f5c <argfd+0x46>
    80003f6c:	557d                	li	a0,-1
    80003f6e:	b7fd                	j	80003f5c <argfd+0x46>

0000000080003f70 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80003f70:	1101                	addi	sp,sp,-32
    80003f72:	ec06                	sd	ra,24(sp)
    80003f74:	e822                	sd	s0,16(sp)
    80003f76:	e426                	sd	s1,8(sp)
    80003f78:	1000                	addi	s0,sp,32
    80003f7a:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80003f7c:	e49fc0ef          	jal	80000dc4 <myproc>
    80003f80:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80003f82:	0d050793          	addi	a5,a0,208
    80003f86:	4501                	li	a0,0
    80003f88:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80003f8a:	6398                	ld	a4,0(a5)
    80003f8c:	cb19                	beqz	a4,80003fa2 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80003f8e:	2505                	addiw	a0,a0,1
    80003f90:	07a1                	addi	a5,a5,8
    80003f92:	fed51ce3          	bne	a0,a3,80003f8a <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80003f96:	557d                	li	a0,-1
}
    80003f98:	60e2                	ld	ra,24(sp)
    80003f9a:	6442                	ld	s0,16(sp)
    80003f9c:	64a2                	ld	s1,8(sp)
    80003f9e:	6105                	addi	sp,sp,32
    80003fa0:	8082                	ret
      p->ofile[fd] = f;
    80003fa2:	00351793          	slli	a5,a0,0x3
    80003fa6:	0d078793          	addi	a5,a5,208
    80003faa:	963e                	add	a2,a2,a5
    80003fac:	e204                	sd	s1,0(a2)
      return fd;
    80003fae:	b7ed                	j	80003f98 <fdalloc+0x28>

0000000080003fb0 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80003fb0:	715d                	addi	sp,sp,-80
    80003fb2:	e486                	sd	ra,72(sp)
    80003fb4:	e0a2                	sd	s0,64(sp)
    80003fb6:	fc26                	sd	s1,56(sp)
    80003fb8:	f84a                	sd	s2,48(sp)
    80003fba:	f44e                	sd	s3,40(sp)
    80003fbc:	f052                	sd	s4,32(sp)
    80003fbe:	ec56                	sd	s5,24(sp)
    80003fc0:	e85a                	sd	s6,16(sp)
    80003fc2:	0880                	addi	s0,sp,80
    80003fc4:	892e                	mv	s2,a1
    80003fc6:	8a2e                	mv	s4,a1
    80003fc8:	8ab2                	mv	s5,a2
    80003fca:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80003fcc:	fb040593          	addi	a1,s0,-80
    80003fd0:	fc1fe0ef          	jal	80002f90 <nameiparent>
    80003fd4:	84aa                	mv	s1,a0
    80003fd6:	10050763          	beqz	a0,800040e4 <create+0x134>
    return 0;

  ilock(dp);
    80003fda:	f6efe0ef          	jal	80002748 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80003fde:	4601                	li	a2,0
    80003fe0:	fb040593          	addi	a1,s0,-80
    80003fe4:	8526                	mv	a0,s1
    80003fe6:	cfdfe0ef          	jal	80002ce2 <dirlookup>
    80003fea:	89aa                	mv	s3,a0
    80003fec:	c131                	beqz	a0,80004030 <create+0x80>
    iunlockput(dp);
    80003fee:	8526                	mv	a0,s1
    80003ff0:	965fe0ef          	jal	80002954 <iunlockput>
    ilock(ip);
    80003ff4:	854e                	mv	a0,s3
    80003ff6:	f52fe0ef          	jal	80002748 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80003ffa:	4789                	li	a5,2
    80003ffc:	02f91563          	bne	s2,a5,80004026 <create+0x76>
    80004000:	0449d783          	lhu	a5,68(s3)
    80004004:	37f9                	addiw	a5,a5,-2
    80004006:	17c2                	slli	a5,a5,0x30
    80004008:	93c1                	srli	a5,a5,0x30
    8000400a:	4705                	li	a4,1
    8000400c:	00f76d63          	bltu	a4,a5,80004026 <create+0x76>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004010:	854e                	mv	a0,s3
    80004012:	60a6                	ld	ra,72(sp)
    80004014:	6406                	ld	s0,64(sp)
    80004016:	74e2                	ld	s1,56(sp)
    80004018:	7942                	ld	s2,48(sp)
    8000401a:	79a2                	ld	s3,40(sp)
    8000401c:	7a02                	ld	s4,32(sp)
    8000401e:	6ae2                	ld	s5,24(sp)
    80004020:	6b42                	ld	s6,16(sp)
    80004022:	6161                	addi	sp,sp,80
    80004024:	8082                	ret
    iunlockput(ip);
    80004026:	854e                	mv	a0,s3
    80004028:	92dfe0ef          	jal	80002954 <iunlockput>
    return 0;
    8000402c:	4981                	li	s3,0
    8000402e:	b7cd                	j	80004010 <create+0x60>
  if((ip = ialloc(dp->dev, type)) == 0){
    80004030:	85ca                	mv	a1,s2
    80004032:	4088                	lw	a0,0(s1)
    80004034:	da4fe0ef          	jal	800025d8 <ialloc>
    80004038:	892a                	mv	s2,a0
    8000403a:	cd15                	beqz	a0,80004076 <create+0xc6>
  ilock(ip);
    8000403c:	f0cfe0ef          	jal	80002748 <ilock>
  ip->major = major;
    80004040:	05591323          	sh	s5,70(s2)
  ip->minor = minor;
    80004044:	05691423          	sh	s6,72(s2)
  ip->nlink = 1;
    80004048:	4785                	li	a5,1
    8000404a:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    8000404e:	854a                	mv	a0,s2
    80004050:	e44fe0ef          	jal	80002694 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004054:	4705                	li	a4,1
    80004056:	02ea0463          	beq	s4,a4,8000407e <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    8000405a:	00492603          	lw	a2,4(s2)
    8000405e:	fb040593          	addi	a1,s0,-80
    80004062:	8526                	mv	a0,s1
    80004064:	e69fe0ef          	jal	80002ecc <dirlink>
    80004068:	06054263          	bltz	a0,800040cc <create+0x11c>
  iunlockput(dp);
    8000406c:	8526                	mv	a0,s1
    8000406e:	8e7fe0ef          	jal	80002954 <iunlockput>
  return ip;
    80004072:	89ca                	mv	s3,s2
    80004074:	bf71                	j	80004010 <create+0x60>
    iunlockput(dp);
    80004076:	8526                	mv	a0,s1
    80004078:	8ddfe0ef          	jal	80002954 <iunlockput>
    return 0;
    8000407c:	bf51                	j	80004010 <create+0x60>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    8000407e:	00492603          	lw	a2,4(s2)
    80004082:	00003597          	auipc	a1,0x3
    80004086:	4f658593          	addi	a1,a1,1270 # 80007578 <etext+0x578>
    8000408a:	854a                	mv	a0,s2
    8000408c:	e41fe0ef          	jal	80002ecc <dirlink>
    80004090:	02054e63          	bltz	a0,800040cc <create+0x11c>
    80004094:	40d0                	lw	a2,4(s1)
    80004096:	00003597          	auipc	a1,0x3
    8000409a:	4ea58593          	addi	a1,a1,1258 # 80007580 <etext+0x580>
    8000409e:	854a                	mv	a0,s2
    800040a0:	e2dfe0ef          	jal	80002ecc <dirlink>
    800040a4:	02054463          	bltz	a0,800040cc <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    800040a8:	00492603          	lw	a2,4(s2)
    800040ac:	fb040593          	addi	a1,s0,-80
    800040b0:	8526                	mv	a0,s1
    800040b2:	e1bfe0ef          	jal	80002ecc <dirlink>
    800040b6:	00054b63          	bltz	a0,800040cc <create+0x11c>
    dp->nlink++;  // for ".."
    800040ba:	04a4d783          	lhu	a5,74(s1)
    800040be:	2785                	addiw	a5,a5,1
    800040c0:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800040c4:	8526                	mv	a0,s1
    800040c6:	dcefe0ef          	jal	80002694 <iupdate>
    800040ca:	b74d                	j	8000406c <create+0xbc>
  ip->nlink = 0;
    800040cc:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    800040d0:	854a                	mv	a0,s2
    800040d2:	dc2fe0ef          	jal	80002694 <iupdate>
  iunlockput(ip);
    800040d6:	854a                	mv	a0,s2
    800040d8:	87dfe0ef          	jal	80002954 <iunlockput>
  iunlockput(dp);
    800040dc:	8526                	mv	a0,s1
    800040de:	877fe0ef          	jal	80002954 <iunlockput>
  return 0;
    800040e2:	b73d                	j	80004010 <create+0x60>
    return 0;
    800040e4:	89aa                	mv	s3,a0
    800040e6:	b72d                	j	80004010 <create+0x60>

00000000800040e8 <sys_dup>:
{
    800040e8:	7179                	addi	sp,sp,-48
    800040ea:	f406                	sd	ra,40(sp)
    800040ec:	f022                	sd	s0,32(sp)
    800040ee:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    800040f0:	fd840613          	addi	a2,s0,-40
    800040f4:	4581                	li	a1,0
    800040f6:	4501                	li	a0,0
    800040f8:	e1fff0ef          	jal	80003f16 <argfd>
    return -1;
    800040fc:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    800040fe:	02054363          	bltz	a0,80004124 <sys_dup+0x3c>
    80004102:	ec26                	sd	s1,24(sp)
    80004104:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004106:	fd843483          	ld	s1,-40(s0)
    8000410a:	8526                	mv	a0,s1
    8000410c:	e65ff0ef          	jal	80003f70 <fdalloc>
    80004110:	892a                	mv	s2,a0
    return -1;
    80004112:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004114:	00054d63          	bltz	a0,8000412e <sys_dup+0x46>
  filedup(f);
    80004118:	8526                	mv	a0,s1
    8000411a:	c18ff0ef          	jal	80003532 <filedup>
  return fd;
    8000411e:	87ca                	mv	a5,s2
    80004120:	64e2                	ld	s1,24(sp)
    80004122:	6942                	ld	s2,16(sp)
}
    80004124:	853e                	mv	a0,a5
    80004126:	70a2                	ld	ra,40(sp)
    80004128:	7402                	ld	s0,32(sp)
    8000412a:	6145                	addi	sp,sp,48
    8000412c:	8082                	ret
    8000412e:	64e2                	ld	s1,24(sp)
    80004130:	6942                	ld	s2,16(sp)
    80004132:	bfcd                	j	80004124 <sys_dup+0x3c>

0000000080004134 <sys_read>:
{
    80004134:	7179                	addi	sp,sp,-48
    80004136:	f406                	sd	ra,40(sp)
    80004138:	f022                	sd	s0,32(sp)
    8000413a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000413c:	fd840593          	addi	a1,s0,-40
    80004140:	4505                	li	a0,1
    80004142:	bc1fd0ef          	jal	80001d02 <argaddr>
  argint(2, &n);
    80004146:	fe440593          	addi	a1,s0,-28
    8000414a:	4509                	li	a0,2
    8000414c:	b9bfd0ef          	jal	80001ce6 <argint>
  if(argfd(0, 0, &f) < 0)
    80004150:	fe840613          	addi	a2,s0,-24
    80004154:	4581                	li	a1,0
    80004156:	4501                	li	a0,0
    80004158:	dbfff0ef          	jal	80003f16 <argfd>
    8000415c:	87aa                	mv	a5,a0
    return -1;
    8000415e:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004160:	0007ca63          	bltz	a5,80004174 <sys_read+0x40>
  return fileread(f, p, n);
    80004164:	fe442603          	lw	a2,-28(s0)
    80004168:	fd843583          	ld	a1,-40(s0)
    8000416c:	fe843503          	ld	a0,-24(s0)
    80004170:	d2cff0ef          	jal	8000369c <fileread>
}
    80004174:	70a2                	ld	ra,40(sp)
    80004176:	7402                	ld	s0,32(sp)
    80004178:	6145                	addi	sp,sp,48
    8000417a:	8082                	ret

000000008000417c <sys_write>:
{
    8000417c:	7179                	addi	sp,sp,-48
    8000417e:	f406                	sd	ra,40(sp)
    80004180:	f022                	sd	s0,32(sp)
    80004182:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004184:	fd840593          	addi	a1,s0,-40
    80004188:	4505                	li	a0,1
    8000418a:	b79fd0ef          	jal	80001d02 <argaddr>
  argint(2, &n);
    8000418e:	fe440593          	addi	a1,s0,-28
    80004192:	4509                	li	a0,2
    80004194:	b53fd0ef          	jal	80001ce6 <argint>
  if(argfd(0, 0, &f) < 0)
    80004198:	fe840613          	addi	a2,s0,-24
    8000419c:	4581                	li	a1,0
    8000419e:	4501                	li	a0,0
    800041a0:	d77ff0ef          	jal	80003f16 <argfd>
    800041a4:	87aa                	mv	a5,a0
    return -1;
    800041a6:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    800041a8:	0007ca63          	bltz	a5,800041bc <sys_write+0x40>
  return filewrite(f, p, n);
    800041ac:	fe442603          	lw	a2,-28(s0)
    800041b0:	fd843583          	ld	a1,-40(s0)
    800041b4:	fe843503          	ld	a0,-24(s0)
    800041b8:	da8ff0ef          	jal	80003760 <filewrite>
}
    800041bc:	70a2                	ld	ra,40(sp)
    800041be:	7402                	ld	s0,32(sp)
    800041c0:	6145                	addi	sp,sp,48
    800041c2:	8082                	ret

00000000800041c4 <sys_close>:
{
    800041c4:	1101                	addi	sp,sp,-32
    800041c6:	ec06                	sd	ra,24(sp)
    800041c8:	e822                	sd	s0,16(sp)
    800041ca:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    800041cc:	fe040613          	addi	a2,s0,-32
    800041d0:	fec40593          	addi	a1,s0,-20
    800041d4:	4501                	li	a0,0
    800041d6:	d41ff0ef          	jal	80003f16 <argfd>
    return -1;
    800041da:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    800041dc:	02054163          	bltz	a0,800041fe <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800041e0:	be5fc0ef          	jal	80000dc4 <myproc>
    800041e4:	fec42783          	lw	a5,-20(s0)
    800041e8:	078e                	slli	a5,a5,0x3
    800041ea:	0d078793          	addi	a5,a5,208
    800041ee:	953e                	add	a0,a0,a5
    800041f0:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800041f4:	fe043503          	ld	a0,-32(s0)
    800041f8:	b80ff0ef          	jal	80003578 <fileclose>
  return 0;
    800041fc:	4781                	li	a5,0
}
    800041fe:	853e                	mv	a0,a5
    80004200:	60e2                	ld	ra,24(sp)
    80004202:	6442                	ld	s0,16(sp)
    80004204:	6105                	addi	sp,sp,32
    80004206:	8082                	ret

0000000080004208 <sys_fstat>:
{
    80004208:	1101                	addi	sp,sp,-32
    8000420a:	ec06                	sd	ra,24(sp)
    8000420c:	e822                	sd	s0,16(sp)
    8000420e:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004210:	fe040593          	addi	a1,s0,-32
    80004214:	4505                	li	a0,1
    80004216:	aedfd0ef          	jal	80001d02 <argaddr>
  if(argfd(0, 0, &f) < 0)
    8000421a:	fe840613          	addi	a2,s0,-24
    8000421e:	4581                	li	a1,0
    80004220:	4501                	li	a0,0
    80004222:	cf5ff0ef          	jal	80003f16 <argfd>
    80004226:	87aa                	mv	a5,a0
    return -1;
    80004228:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000422a:	0007c863          	bltz	a5,8000423a <sys_fstat+0x32>
  return filestat(f, st);
    8000422e:	fe043583          	ld	a1,-32(s0)
    80004232:	fe843503          	ld	a0,-24(s0)
    80004236:	c04ff0ef          	jal	8000363a <filestat>
}
    8000423a:	60e2                	ld	ra,24(sp)
    8000423c:	6442                	ld	s0,16(sp)
    8000423e:	6105                	addi	sp,sp,32
    80004240:	8082                	ret

0000000080004242 <sys_link>:
{
    80004242:	7169                	addi	sp,sp,-304
    80004244:	f606                	sd	ra,296(sp)
    80004246:	f222                	sd	s0,288(sp)
    80004248:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000424a:	08000613          	li	a2,128
    8000424e:	ed040593          	addi	a1,s0,-304
    80004252:	4501                	li	a0,0
    80004254:	acbfd0ef          	jal	80001d1e <argstr>
    return -1;
    80004258:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000425a:	0c054e63          	bltz	a0,80004336 <sys_link+0xf4>
    8000425e:	08000613          	li	a2,128
    80004262:	f5040593          	addi	a1,s0,-176
    80004266:	4505                	li	a0,1
    80004268:	ab7fd0ef          	jal	80001d1e <argstr>
    return -1;
    8000426c:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000426e:	0c054463          	bltz	a0,80004336 <sys_link+0xf4>
    80004272:	ee26                	sd	s1,280(sp)
  begin_op();
    80004274:	ee1fe0ef          	jal	80003154 <begin_op>
  if((ip = namei(old)) == 0){
    80004278:	ed040513          	addi	a0,s0,-304
    8000427c:	cfbfe0ef          	jal	80002f76 <namei>
    80004280:	84aa                	mv	s1,a0
    80004282:	c53d                	beqz	a0,800042f0 <sys_link+0xae>
  ilock(ip);
    80004284:	cc4fe0ef          	jal	80002748 <ilock>
  if(ip->type == T_DIR){
    80004288:	04449703          	lh	a4,68(s1)
    8000428c:	4785                	li	a5,1
    8000428e:	06f70663          	beq	a4,a5,800042fa <sys_link+0xb8>
    80004292:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004294:	04a4d783          	lhu	a5,74(s1)
    80004298:	2785                	addiw	a5,a5,1
    8000429a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000429e:	8526                	mv	a0,s1
    800042a0:	bf4fe0ef          	jal	80002694 <iupdate>
  iunlock(ip);
    800042a4:	8526                	mv	a0,s1
    800042a6:	d50fe0ef          	jal	800027f6 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    800042aa:	fd040593          	addi	a1,s0,-48
    800042ae:	f5040513          	addi	a0,s0,-176
    800042b2:	cdffe0ef          	jal	80002f90 <nameiparent>
    800042b6:	892a                	mv	s2,a0
    800042b8:	cd21                	beqz	a0,80004310 <sys_link+0xce>
  ilock(dp);
    800042ba:	c8efe0ef          	jal	80002748 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800042be:	854a                	mv	a0,s2
    800042c0:	00092703          	lw	a4,0(s2)
    800042c4:	409c                	lw	a5,0(s1)
    800042c6:	04f71263          	bne	a4,a5,8000430a <sys_link+0xc8>
    800042ca:	40d0                	lw	a2,4(s1)
    800042cc:	fd040593          	addi	a1,s0,-48
    800042d0:	bfdfe0ef          	jal	80002ecc <dirlink>
    800042d4:	02054b63          	bltz	a0,8000430a <sys_link+0xc8>
  iunlockput(dp);
    800042d8:	854a                	mv	a0,s2
    800042da:	e7afe0ef          	jal	80002954 <iunlockput>
  iput(ip);
    800042de:	8526                	mv	a0,s1
    800042e0:	deafe0ef          	jal	800028ca <iput>
  end_op();
    800042e4:	ee1fe0ef          	jal	800031c4 <end_op>
  return 0;
    800042e8:	4781                	li	a5,0
    800042ea:	64f2                	ld	s1,280(sp)
    800042ec:	6952                	ld	s2,272(sp)
    800042ee:	a0a1                	j	80004336 <sys_link+0xf4>
    end_op();
    800042f0:	ed5fe0ef          	jal	800031c4 <end_op>
    return -1;
    800042f4:	57fd                	li	a5,-1
    800042f6:	64f2                	ld	s1,280(sp)
    800042f8:	a83d                	j	80004336 <sys_link+0xf4>
    iunlockput(ip);
    800042fa:	8526                	mv	a0,s1
    800042fc:	e58fe0ef          	jal	80002954 <iunlockput>
    end_op();
    80004300:	ec5fe0ef          	jal	800031c4 <end_op>
    return -1;
    80004304:	57fd                	li	a5,-1
    80004306:	64f2                	ld	s1,280(sp)
    80004308:	a03d                	j	80004336 <sys_link+0xf4>
    iunlockput(dp);
    8000430a:	854a                	mv	a0,s2
    8000430c:	e48fe0ef          	jal	80002954 <iunlockput>
  ilock(ip);
    80004310:	8526                	mv	a0,s1
    80004312:	c36fe0ef          	jal	80002748 <ilock>
  ip->nlink--;
    80004316:	04a4d783          	lhu	a5,74(s1)
    8000431a:	37fd                	addiw	a5,a5,-1
    8000431c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004320:	8526                	mv	a0,s1
    80004322:	b72fe0ef          	jal	80002694 <iupdate>
  iunlockput(ip);
    80004326:	8526                	mv	a0,s1
    80004328:	e2cfe0ef          	jal	80002954 <iunlockput>
  end_op();
    8000432c:	e99fe0ef          	jal	800031c4 <end_op>
  return -1;
    80004330:	57fd                	li	a5,-1
    80004332:	64f2                	ld	s1,280(sp)
    80004334:	6952                	ld	s2,272(sp)
}
    80004336:	853e                	mv	a0,a5
    80004338:	70b2                	ld	ra,296(sp)
    8000433a:	7412                	ld	s0,288(sp)
    8000433c:	6155                	addi	sp,sp,304
    8000433e:	8082                	ret

0000000080004340 <sys_unlink>:
{
    80004340:	7151                	addi	sp,sp,-240
    80004342:	f586                	sd	ra,232(sp)
    80004344:	f1a2                	sd	s0,224(sp)
    80004346:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004348:	08000613          	li	a2,128
    8000434c:	f3040593          	addi	a1,s0,-208
    80004350:	4501                	li	a0,0
    80004352:	9cdfd0ef          	jal	80001d1e <argstr>
    80004356:	14054d63          	bltz	a0,800044b0 <sys_unlink+0x170>
    8000435a:	eda6                	sd	s1,216(sp)
  begin_op();
    8000435c:	df9fe0ef          	jal	80003154 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004360:	fb040593          	addi	a1,s0,-80
    80004364:	f3040513          	addi	a0,s0,-208
    80004368:	c29fe0ef          	jal	80002f90 <nameiparent>
    8000436c:	84aa                	mv	s1,a0
    8000436e:	c955                	beqz	a0,80004422 <sys_unlink+0xe2>
  ilock(dp);
    80004370:	bd8fe0ef          	jal	80002748 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004374:	00003597          	auipc	a1,0x3
    80004378:	20458593          	addi	a1,a1,516 # 80007578 <etext+0x578>
    8000437c:	fb040513          	addi	a0,s0,-80
    80004380:	94dfe0ef          	jal	80002ccc <namecmp>
    80004384:	10050b63          	beqz	a0,8000449a <sys_unlink+0x15a>
    80004388:	00003597          	auipc	a1,0x3
    8000438c:	1f858593          	addi	a1,a1,504 # 80007580 <etext+0x580>
    80004390:	fb040513          	addi	a0,s0,-80
    80004394:	939fe0ef          	jal	80002ccc <namecmp>
    80004398:	10050163          	beqz	a0,8000449a <sys_unlink+0x15a>
    8000439c:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    8000439e:	f2c40613          	addi	a2,s0,-212
    800043a2:	fb040593          	addi	a1,s0,-80
    800043a6:	8526                	mv	a0,s1
    800043a8:	93bfe0ef          	jal	80002ce2 <dirlookup>
    800043ac:	892a                	mv	s2,a0
    800043ae:	0e050563          	beqz	a0,80004498 <sys_unlink+0x158>
    800043b2:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800043b4:	b94fe0ef          	jal	80002748 <ilock>
  if(ip->nlink < 1)
    800043b8:	04a91783          	lh	a5,74(s2)
    800043bc:	06f05863          	blez	a5,8000442c <sys_unlink+0xec>
  if(ip->type == T_DIR && !isdirempty(ip)){
    800043c0:	04491703          	lh	a4,68(s2)
    800043c4:	4785                	li	a5,1
    800043c6:	06f70963          	beq	a4,a5,80004438 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    800043ca:	fc040993          	addi	s3,s0,-64
    800043ce:	4641                	li	a2,16
    800043d0:	4581                	li	a1,0
    800043d2:	854e                	mv	a0,s3
    800043d4:	db1fb0ef          	jal	80000184 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800043d8:	4741                	li	a4,16
    800043da:	f2c42683          	lw	a3,-212(s0)
    800043de:	864e                	mv	a2,s3
    800043e0:	4581                	li	a1,0
    800043e2:	8526                	mv	a0,s1
    800043e4:	fe8fe0ef          	jal	80002bcc <writei>
    800043e8:	47c1                	li	a5,16
    800043ea:	08f51863          	bne	a0,a5,8000447a <sys_unlink+0x13a>
  if(ip->type == T_DIR){
    800043ee:	04491703          	lh	a4,68(s2)
    800043f2:	4785                	li	a5,1
    800043f4:	08f70963          	beq	a4,a5,80004486 <sys_unlink+0x146>
  iunlockput(dp);
    800043f8:	8526                	mv	a0,s1
    800043fa:	d5afe0ef          	jal	80002954 <iunlockput>
  ip->nlink--;
    800043fe:	04a95783          	lhu	a5,74(s2)
    80004402:	37fd                	addiw	a5,a5,-1
    80004404:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004408:	854a                	mv	a0,s2
    8000440a:	a8afe0ef          	jal	80002694 <iupdate>
  iunlockput(ip);
    8000440e:	854a                	mv	a0,s2
    80004410:	d44fe0ef          	jal	80002954 <iunlockput>
  end_op();
    80004414:	db1fe0ef          	jal	800031c4 <end_op>
  return 0;
    80004418:	4501                	li	a0,0
    8000441a:	64ee                	ld	s1,216(sp)
    8000441c:	694e                	ld	s2,208(sp)
    8000441e:	69ae                	ld	s3,200(sp)
    80004420:	a061                	j	800044a8 <sys_unlink+0x168>
    end_op();
    80004422:	da3fe0ef          	jal	800031c4 <end_op>
    return -1;
    80004426:	557d                	li	a0,-1
    80004428:	64ee                	ld	s1,216(sp)
    8000442a:	a8bd                	j	800044a8 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    8000442c:	00003517          	auipc	a0,0x3
    80004430:	15c50513          	addi	a0,a0,348 # 80007588 <etext+0x588>
    80004434:	2f2010ef          	jal	80005726 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004438:	04c92703          	lw	a4,76(s2)
    8000443c:	02000793          	li	a5,32
    80004440:	f8e7f5e3          	bgeu	a5,a4,800043ca <sys_unlink+0x8a>
    80004444:	89be                	mv	s3,a5
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004446:	4741                	li	a4,16
    80004448:	86ce                	mv	a3,s3
    8000444a:	f1840613          	addi	a2,s0,-232
    8000444e:	4581                	li	a1,0
    80004450:	854a                	mv	a0,s2
    80004452:	e88fe0ef          	jal	80002ada <readi>
    80004456:	47c1                	li	a5,16
    80004458:	00f51b63          	bne	a0,a5,8000446e <sys_unlink+0x12e>
    if(de.inum != 0)
    8000445c:	f1845783          	lhu	a5,-232(s0)
    80004460:	ebb1                	bnez	a5,800044b4 <sys_unlink+0x174>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004462:	29c1                	addiw	s3,s3,16
    80004464:	04c92783          	lw	a5,76(s2)
    80004468:	fcf9efe3          	bltu	s3,a5,80004446 <sys_unlink+0x106>
    8000446c:	bfb9                	j	800043ca <sys_unlink+0x8a>
      panic("isdirempty: readi");
    8000446e:	00003517          	auipc	a0,0x3
    80004472:	13250513          	addi	a0,a0,306 # 800075a0 <etext+0x5a0>
    80004476:	2b0010ef          	jal	80005726 <panic>
    panic("unlink: writei");
    8000447a:	00003517          	auipc	a0,0x3
    8000447e:	13e50513          	addi	a0,a0,318 # 800075b8 <etext+0x5b8>
    80004482:	2a4010ef          	jal	80005726 <panic>
    dp->nlink--;
    80004486:	04a4d783          	lhu	a5,74(s1)
    8000448a:	37fd                	addiw	a5,a5,-1
    8000448c:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004490:	8526                	mv	a0,s1
    80004492:	a02fe0ef          	jal	80002694 <iupdate>
    80004496:	b78d                	j	800043f8 <sys_unlink+0xb8>
    80004498:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    8000449a:	8526                	mv	a0,s1
    8000449c:	cb8fe0ef          	jal	80002954 <iunlockput>
  end_op();
    800044a0:	d25fe0ef          	jal	800031c4 <end_op>
  return -1;
    800044a4:	557d                	li	a0,-1
    800044a6:	64ee                	ld	s1,216(sp)
}
    800044a8:	70ae                	ld	ra,232(sp)
    800044aa:	740e                	ld	s0,224(sp)
    800044ac:	616d                	addi	sp,sp,240
    800044ae:	8082                	ret
    return -1;
    800044b0:	557d                	li	a0,-1
    800044b2:	bfdd                	j	800044a8 <sys_unlink+0x168>
    iunlockput(ip);
    800044b4:	854a                	mv	a0,s2
    800044b6:	c9efe0ef          	jal	80002954 <iunlockput>
    goto bad;
    800044ba:	694e                	ld	s2,208(sp)
    800044bc:	69ae                	ld	s3,200(sp)
    800044be:	bff1                	j	8000449a <sys_unlink+0x15a>

00000000800044c0 <sys_open>:

uint64
sys_open(void)
{
    800044c0:	7131                	addi	sp,sp,-192
    800044c2:	fd06                	sd	ra,184(sp)
    800044c4:	f922                	sd	s0,176(sp)
    800044c6:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800044c8:	f4c40593          	addi	a1,s0,-180
    800044cc:	4505                	li	a0,1
    800044ce:	819fd0ef          	jal	80001ce6 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    800044d2:	08000613          	li	a2,128
    800044d6:	f5040593          	addi	a1,s0,-176
    800044da:	4501                	li	a0,0
    800044dc:	843fd0ef          	jal	80001d1e <argstr>
    800044e0:	87aa                	mv	a5,a0
    return -1;
    800044e2:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    800044e4:	0a07c363          	bltz	a5,8000458a <sys_open+0xca>
    800044e8:	f526                	sd	s1,168(sp)

  begin_op();
    800044ea:	c6bfe0ef          	jal	80003154 <begin_op>

  if(omode & O_CREATE){
    800044ee:	f4c42783          	lw	a5,-180(s0)
    800044f2:	2007f793          	andi	a5,a5,512
    800044f6:	c3dd                	beqz	a5,8000459c <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    800044f8:	4681                	li	a3,0
    800044fa:	4601                	li	a2,0
    800044fc:	4589                	li	a1,2
    800044fe:	f5040513          	addi	a0,s0,-176
    80004502:	aafff0ef          	jal	80003fb0 <create>
    80004506:	84aa                	mv	s1,a0
    if(ip == 0){
    80004508:	c549                	beqz	a0,80004592 <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    8000450a:	04449703          	lh	a4,68(s1)
    8000450e:	478d                	li	a5,3
    80004510:	00f71763          	bne	a4,a5,8000451e <sys_open+0x5e>
    80004514:	0464d703          	lhu	a4,70(s1)
    80004518:	47a5                	li	a5,9
    8000451a:	0ae7ee63          	bltu	a5,a4,800045d6 <sys_open+0x116>
    8000451e:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80004520:	fb5fe0ef          	jal	800034d4 <filealloc>
    80004524:	892a                	mv	s2,a0
    80004526:	c561                	beqz	a0,800045ee <sys_open+0x12e>
    80004528:	ed4e                	sd	s3,152(sp)
    8000452a:	a47ff0ef          	jal	80003f70 <fdalloc>
    8000452e:	89aa                	mv	s3,a0
    80004530:	0a054b63          	bltz	a0,800045e6 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80004534:	04449703          	lh	a4,68(s1)
    80004538:	478d                	li	a5,3
    8000453a:	0cf70363          	beq	a4,a5,80004600 <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000453e:	4789                	li	a5,2
    80004540:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80004544:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80004548:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000454c:	f4c42783          	lw	a5,-180(s0)
    80004550:	0017f713          	andi	a4,a5,1
    80004554:	00174713          	xori	a4,a4,1
    80004558:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    8000455c:	0037f713          	andi	a4,a5,3
    80004560:	00e03733          	snez	a4,a4
    80004564:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80004568:	4007f793          	andi	a5,a5,1024
    8000456c:	c791                	beqz	a5,80004578 <sys_open+0xb8>
    8000456e:	04449703          	lh	a4,68(s1)
    80004572:	4789                	li	a5,2
    80004574:	08f70d63          	beq	a4,a5,8000460e <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    80004578:	8526                	mv	a0,s1
    8000457a:	a7cfe0ef          	jal	800027f6 <iunlock>
  end_op();
    8000457e:	c47fe0ef          	jal	800031c4 <end_op>

  return fd;
    80004582:	854e                	mv	a0,s3
    80004584:	74aa                	ld	s1,168(sp)
    80004586:	790a                	ld	s2,160(sp)
    80004588:	69ea                	ld	s3,152(sp)
}
    8000458a:	70ea                	ld	ra,184(sp)
    8000458c:	744a                	ld	s0,176(sp)
    8000458e:	6129                	addi	sp,sp,192
    80004590:	8082                	ret
      end_op();
    80004592:	c33fe0ef          	jal	800031c4 <end_op>
      return -1;
    80004596:	557d                	li	a0,-1
    80004598:	74aa                	ld	s1,168(sp)
    8000459a:	bfc5                	j	8000458a <sys_open+0xca>
    if((ip = namei(path)) == 0){
    8000459c:	f5040513          	addi	a0,s0,-176
    800045a0:	9d7fe0ef          	jal	80002f76 <namei>
    800045a4:	84aa                	mv	s1,a0
    800045a6:	c11d                	beqz	a0,800045cc <sys_open+0x10c>
    ilock(ip);
    800045a8:	9a0fe0ef          	jal	80002748 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800045ac:	04449703          	lh	a4,68(s1)
    800045b0:	4785                	li	a5,1
    800045b2:	f4f71ce3          	bne	a4,a5,8000450a <sys_open+0x4a>
    800045b6:	f4c42783          	lw	a5,-180(s0)
    800045ba:	d3b5                	beqz	a5,8000451e <sys_open+0x5e>
      iunlockput(ip);
    800045bc:	8526                	mv	a0,s1
    800045be:	b96fe0ef          	jal	80002954 <iunlockput>
      end_op();
    800045c2:	c03fe0ef          	jal	800031c4 <end_op>
      return -1;
    800045c6:	557d                	li	a0,-1
    800045c8:	74aa                	ld	s1,168(sp)
    800045ca:	b7c1                	j	8000458a <sys_open+0xca>
      end_op();
    800045cc:	bf9fe0ef          	jal	800031c4 <end_op>
      return -1;
    800045d0:	557d                	li	a0,-1
    800045d2:	74aa                	ld	s1,168(sp)
    800045d4:	bf5d                	j	8000458a <sys_open+0xca>
    iunlockput(ip);
    800045d6:	8526                	mv	a0,s1
    800045d8:	b7cfe0ef          	jal	80002954 <iunlockput>
    end_op();
    800045dc:	be9fe0ef          	jal	800031c4 <end_op>
    return -1;
    800045e0:	557d                	li	a0,-1
    800045e2:	74aa                	ld	s1,168(sp)
    800045e4:	b75d                	j	8000458a <sys_open+0xca>
      fileclose(f);
    800045e6:	854a                	mv	a0,s2
    800045e8:	f91fe0ef          	jal	80003578 <fileclose>
    800045ec:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800045ee:	8526                	mv	a0,s1
    800045f0:	b64fe0ef          	jal	80002954 <iunlockput>
    end_op();
    800045f4:	bd1fe0ef          	jal	800031c4 <end_op>
    return -1;
    800045f8:	557d                	li	a0,-1
    800045fa:	74aa                	ld	s1,168(sp)
    800045fc:	790a                	ld	s2,160(sp)
    800045fe:	b771                	j	8000458a <sys_open+0xca>
    f->type = FD_DEVICE;
    80004600:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80004604:	04649783          	lh	a5,70(s1)
    80004608:	02f91223          	sh	a5,36(s2)
    8000460c:	bf35                	j	80004548 <sys_open+0x88>
    itrunc(ip);
    8000460e:	8526                	mv	a0,s1
    80004610:	a26fe0ef          	jal	80002836 <itrunc>
    80004614:	b795                	j	80004578 <sys_open+0xb8>

0000000080004616 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80004616:	7175                	addi	sp,sp,-144
    80004618:	e506                	sd	ra,136(sp)
    8000461a:	e122                	sd	s0,128(sp)
    8000461c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000461e:	b37fe0ef          	jal	80003154 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80004622:	08000613          	li	a2,128
    80004626:	f7040593          	addi	a1,s0,-144
    8000462a:	4501                	li	a0,0
    8000462c:	ef2fd0ef          	jal	80001d1e <argstr>
    80004630:	02054363          	bltz	a0,80004656 <sys_mkdir+0x40>
    80004634:	4681                	li	a3,0
    80004636:	4601                	li	a2,0
    80004638:	4585                	li	a1,1
    8000463a:	f7040513          	addi	a0,s0,-144
    8000463e:	973ff0ef          	jal	80003fb0 <create>
    80004642:	c911                	beqz	a0,80004656 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004644:	b10fe0ef          	jal	80002954 <iunlockput>
  end_op();
    80004648:	b7dfe0ef          	jal	800031c4 <end_op>
  return 0;
    8000464c:	4501                	li	a0,0
}
    8000464e:	60aa                	ld	ra,136(sp)
    80004650:	640a                	ld	s0,128(sp)
    80004652:	6149                	addi	sp,sp,144
    80004654:	8082                	ret
    end_op();
    80004656:	b6ffe0ef          	jal	800031c4 <end_op>
    return -1;
    8000465a:	557d                	li	a0,-1
    8000465c:	bfcd                	j	8000464e <sys_mkdir+0x38>

000000008000465e <sys_mknod>:

uint64
sys_mknod(void)
{
    8000465e:	7135                	addi	sp,sp,-160
    80004660:	ed06                	sd	ra,152(sp)
    80004662:	e922                	sd	s0,144(sp)
    80004664:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80004666:	aeffe0ef          	jal	80003154 <begin_op>
  argint(1, &major);
    8000466a:	f6c40593          	addi	a1,s0,-148
    8000466e:	4505                	li	a0,1
    80004670:	e76fd0ef          	jal	80001ce6 <argint>
  argint(2, &minor);
    80004674:	f6840593          	addi	a1,s0,-152
    80004678:	4509                	li	a0,2
    8000467a:	e6cfd0ef          	jal	80001ce6 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000467e:	08000613          	li	a2,128
    80004682:	f7040593          	addi	a1,s0,-144
    80004686:	4501                	li	a0,0
    80004688:	e96fd0ef          	jal	80001d1e <argstr>
    8000468c:	02054563          	bltz	a0,800046b6 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80004690:	f6841683          	lh	a3,-152(s0)
    80004694:	f6c41603          	lh	a2,-148(s0)
    80004698:	458d                	li	a1,3
    8000469a:	f7040513          	addi	a0,s0,-144
    8000469e:	913ff0ef          	jal	80003fb0 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800046a2:	c911                	beqz	a0,800046b6 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800046a4:	ab0fe0ef          	jal	80002954 <iunlockput>
  end_op();
    800046a8:	b1dfe0ef          	jal	800031c4 <end_op>
  return 0;
    800046ac:	4501                	li	a0,0
}
    800046ae:	60ea                	ld	ra,152(sp)
    800046b0:	644a                	ld	s0,144(sp)
    800046b2:	610d                	addi	sp,sp,160
    800046b4:	8082                	ret
    end_op();
    800046b6:	b0ffe0ef          	jal	800031c4 <end_op>
    return -1;
    800046ba:	557d                	li	a0,-1
    800046bc:	bfcd                	j	800046ae <sys_mknod+0x50>

00000000800046be <sys_chdir>:

uint64
sys_chdir(void)
{
    800046be:	7135                	addi	sp,sp,-160
    800046c0:	ed06                	sd	ra,152(sp)
    800046c2:	e922                	sd	s0,144(sp)
    800046c4:	e14a                	sd	s2,128(sp)
    800046c6:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800046c8:	efcfc0ef          	jal	80000dc4 <myproc>
    800046cc:	892a                	mv	s2,a0
  
  begin_op();
    800046ce:	a87fe0ef          	jal	80003154 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    800046d2:	08000613          	li	a2,128
    800046d6:	f6040593          	addi	a1,s0,-160
    800046da:	4501                	li	a0,0
    800046dc:	e42fd0ef          	jal	80001d1e <argstr>
    800046e0:	04054363          	bltz	a0,80004726 <sys_chdir+0x68>
    800046e4:	e526                	sd	s1,136(sp)
    800046e6:	f6040513          	addi	a0,s0,-160
    800046ea:	88dfe0ef          	jal	80002f76 <namei>
    800046ee:	84aa                	mv	s1,a0
    800046f0:	c915                	beqz	a0,80004724 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    800046f2:	856fe0ef          	jal	80002748 <ilock>
  if(ip->type != T_DIR){
    800046f6:	04449703          	lh	a4,68(s1)
    800046fa:	4785                	li	a5,1
    800046fc:	02f71963          	bne	a4,a5,8000472e <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80004700:	8526                	mv	a0,s1
    80004702:	8f4fe0ef          	jal	800027f6 <iunlock>
  iput(p->cwd);
    80004706:	15093503          	ld	a0,336(s2)
    8000470a:	9c0fe0ef          	jal	800028ca <iput>
  end_op();
    8000470e:	ab7fe0ef          	jal	800031c4 <end_op>
  p->cwd = ip;
    80004712:	14993823          	sd	s1,336(s2)
  return 0;
    80004716:	4501                	li	a0,0
    80004718:	64aa                	ld	s1,136(sp)
}
    8000471a:	60ea                	ld	ra,152(sp)
    8000471c:	644a                	ld	s0,144(sp)
    8000471e:	690a                	ld	s2,128(sp)
    80004720:	610d                	addi	sp,sp,160
    80004722:	8082                	ret
    80004724:	64aa                	ld	s1,136(sp)
    end_op();
    80004726:	a9ffe0ef          	jal	800031c4 <end_op>
    return -1;
    8000472a:	557d                	li	a0,-1
    8000472c:	b7fd                	j	8000471a <sys_chdir+0x5c>
    iunlockput(ip);
    8000472e:	8526                	mv	a0,s1
    80004730:	a24fe0ef          	jal	80002954 <iunlockput>
    end_op();
    80004734:	a91fe0ef          	jal	800031c4 <end_op>
    return -1;
    80004738:	557d                	li	a0,-1
    8000473a:	64aa                	ld	s1,136(sp)
    8000473c:	bff9                	j	8000471a <sys_chdir+0x5c>

000000008000473e <sys_exec>:

uint64
sys_exec(void)
{
    8000473e:	7105                	addi	sp,sp,-480
    80004740:	ef86                	sd	ra,472(sp)
    80004742:	eba2                	sd	s0,464(sp)
    80004744:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80004746:	e2840593          	addi	a1,s0,-472
    8000474a:	4505                	li	a0,1
    8000474c:	db6fd0ef          	jal	80001d02 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80004750:	08000613          	li	a2,128
    80004754:	f3040593          	addi	a1,s0,-208
    80004758:	4501                	li	a0,0
    8000475a:	dc4fd0ef          	jal	80001d1e <argstr>
    8000475e:	87aa                	mv	a5,a0
    return -1;
    80004760:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80004762:	0e07c063          	bltz	a5,80004842 <sys_exec+0x104>
    80004766:	e7a6                	sd	s1,456(sp)
    80004768:	e3ca                	sd	s2,448(sp)
    8000476a:	ff4e                	sd	s3,440(sp)
    8000476c:	fb52                	sd	s4,432(sp)
    8000476e:	f756                	sd	s5,424(sp)
    80004770:	f35a                	sd	s6,416(sp)
    80004772:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80004774:	e3040a13          	addi	s4,s0,-464
    80004778:	10000613          	li	a2,256
    8000477c:	4581                	li	a1,0
    8000477e:	8552                	mv	a0,s4
    80004780:	a05fb0ef          	jal	80000184 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80004784:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80004786:	89d2                	mv	s3,s4
    80004788:	4901                	li	s2,0
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    8000478a:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if(argv[i] == 0)
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000478e:	6b05                	lui	s6,0x1
    if(i >= NELEM(argv)){
    80004790:	02000b93          	li	s7,32
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80004794:	00391513          	slli	a0,s2,0x3
    80004798:	85d6                	mv	a1,s5
    8000479a:	e2843783          	ld	a5,-472(s0)
    8000479e:	953e                	add	a0,a0,a5
    800047a0:	cbcfd0ef          	jal	80001c5c <fetchaddr>
    800047a4:	02054663          	bltz	a0,800047d0 <sys_exec+0x92>
    if(uarg == 0){
    800047a8:	e2043783          	ld	a5,-480(s0)
    800047ac:	c7a1                	beqz	a5,800047f4 <sys_exec+0xb6>
    argv[i] = kalloc();
    800047ae:	94ffb0ef          	jal	800000fc <kalloc>
    800047b2:	85aa                	mv	a1,a0
    800047b4:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800047b8:	cd01                	beqz	a0,800047d0 <sys_exec+0x92>
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800047ba:	865a                	mv	a2,s6
    800047bc:	e2043503          	ld	a0,-480(s0)
    800047c0:	ce6fd0ef          	jal	80001ca6 <fetchstr>
    800047c4:	00054663          	bltz	a0,800047d0 <sys_exec+0x92>
    if(i >= NELEM(argv)){
    800047c8:	0905                	addi	s2,s2,1
    800047ca:	09a1                	addi	s3,s3,8
    800047cc:	fd7914e3          	bne	s2,s7,80004794 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800047d0:	100a0a13          	addi	s4,s4,256
    800047d4:	6088                	ld	a0,0(s1)
    800047d6:	cd31                	beqz	a0,80004832 <sys_exec+0xf4>
    kfree(argv[i]);
    800047d8:	845fb0ef          	jal	8000001c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800047dc:	04a1                	addi	s1,s1,8
    800047de:	ff449be3          	bne	s1,s4,800047d4 <sys_exec+0x96>
  return -1;
    800047e2:	557d                	li	a0,-1
    800047e4:	64be                	ld	s1,456(sp)
    800047e6:	691e                	ld	s2,448(sp)
    800047e8:	79fa                	ld	s3,440(sp)
    800047ea:	7a5a                	ld	s4,432(sp)
    800047ec:	7aba                	ld	s5,424(sp)
    800047ee:	7b1a                	ld	s6,416(sp)
    800047f0:	6bfa                	ld	s7,408(sp)
    800047f2:	a881                	j	80004842 <sys_exec+0x104>
      argv[i] = 0;
    800047f4:	0009079b          	sext.w	a5,s2
    800047f8:	e3040593          	addi	a1,s0,-464
    800047fc:	078e                	slli	a5,a5,0x3
    800047fe:	97ae                	add	a5,a5,a1
    80004800:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80004804:	f3040513          	addi	a0,s0,-208
    80004808:	bb2ff0ef          	jal	80003bba <kexec>
    8000480c:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000480e:	100a0a13          	addi	s4,s4,256
    80004812:	6088                	ld	a0,0(s1)
    80004814:	c511                	beqz	a0,80004820 <sys_exec+0xe2>
    kfree(argv[i]);
    80004816:	807fb0ef          	jal	8000001c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000481a:	04a1                	addi	s1,s1,8
    8000481c:	ff449be3          	bne	s1,s4,80004812 <sys_exec+0xd4>
  return ret;
    80004820:	854a                	mv	a0,s2
    80004822:	64be                	ld	s1,456(sp)
    80004824:	691e                	ld	s2,448(sp)
    80004826:	79fa                	ld	s3,440(sp)
    80004828:	7a5a                	ld	s4,432(sp)
    8000482a:	7aba                	ld	s5,424(sp)
    8000482c:	7b1a                	ld	s6,416(sp)
    8000482e:	6bfa                	ld	s7,408(sp)
    80004830:	a809                	j	80004842 <sys_exec+0x104>
  return -1;
    80004832:	557d                	li	a0,-1
    80004834:	64be                	ld	s1,456(sp)
    80004836:	691e                	ld	s2,448(sp)
    80004838:	79fa                	ld	s3,440(sp)
    8000483a:	7a5a                	ld	s4,432(sp)
    8000483c:	7aba                	ld	s5,424(sp)
    8000483e:	7b1a                	ld	s6,416(sp)
    80004840:	6bfa                	ld	s7,408(sp)
}
    80004842:	60fe                	ld	ra,472(sp)
    80004844:	645e                	ld	s0,464(sp)
    80004846:	613d                	addi	sp,sp,480
    80004848:	8082                	ret

000000008000484a <sys_pipe>:

uint64
sys_pipe(void)
{
    8000484a:	7139                	addi	sp,sp,-64
    8000484c:	fc06                	sd	ra,56(sp)
    8000484e:	f822                	sd	s0,48(sp)
    80004850:	f426                	sd	s1,40(sp)
    80004852:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80004854:	d70fc0ef          	jal	80000dc4 <myproc>
    80004858:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000485a:	fd840593          	addi	a1,s0,-40
    8000485e:	4501                	li	a0,0
    80004860:	ca2fd0ef          	jal	80001d02 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80004864:	fc840593          	addi	a1,s0,-56
    80004868:	fd040513          	addi	a0,s0,-48
    8000486c:	828ff0ef          	jal	80003894 <pipealloc>
    return -1;
    80004870:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80004872:	0a054763          	bltz	a0,80004920 <sys_pipe+0xd6>
  fd0 = -1;
    80004876:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    8000487a:	fd043503          	ld	a0,-48(s0)
    8000487e:	ef2ff0ef          	jal	80003f70 <fdalloc>
    80004882:	fca42223          	sw	a0,-60(s0)
    80004886:	08054463          	bltz	a0,8000490e <sys_pipe+0xc4>
    8000488a:	fc843503          	ld	a0,-56(s0)
    8000488e:	ee2ff0ef          	jal	80003f70 <fdalloc>
    80004892:	fca42023          	sw	a0,-64(s0)
    80004896:	06054263          	bltz	a0,800048fa <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    8000489a:	4691                	li	a3,4
    8000489c:	fc440613          	addi	a2,s0,-60
    800048a0:	fd843583          	ld	a1,-40(s0)
    800048a4:	68a8                	ld	a0,80(s1)
    800048a6:	a4efc0ef          	jal	80000af4 <copyout>
    800048aa:	00054e63          	bltz	a0,800048c6 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800048ae:	4691                	li	a3,4
    800048b0:	fc040613          	addi	a2,s0,-64
    800048b4:	fd843583          	ld	a1,-40(s0)
    800048b8:	95b6                	add	a1,a1,a3
    800048ba:	68a8                	ld	a0,80(s1)
    800048bc:	a38fc0ef          	jal	80000af4 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800048c0:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800048c2:	04055f63          	bgez	a0,80004920 <sys_pipe+0xd6>
    p->ofile[fd0] = 0;
    800048c6:	fc442783          	lw	a5,-60(s0)
    800048ca:	078e                	slli	a5,a5,0x3
    800048cc:	0d078793          	addi	a5,a5,208
    800048d0:	97a6                	add	a5,a5,s1
    800048d2:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800048d6:	fc042783          	lw	a5,-64(s0)
    800048da:	078e                	slli	a5,a5,0x3
    800048dc:	0d078793          	addi	a5,a5,208
    800048e0:	97a6                	add	a5,a5,s1
    800048e2:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800048e6:	fd043503          	ld	a0,-48(s0)
    800048ea:	c8ffe0ef          	jal	80003578 <fileclose>
    fileclose(wf);
    800048ee:	fc843503          	ld	a0,-56(s0)
    800048f2:	c87fe0ef          	jal	80003578 <fileclose>
    return -1;
    800048f6:	57fd                	li	a5,-1
    800048f8:	a025                	j	80004920 <sys_pipe+0xd6>
    if(fd0 >= 0)
    800048fa:	fc442783          	lw	a5,-60(s0)
    800048fe:	0007c863          	bltz	a5,8000490e <sys_pipe+0xc4>
      p->ofile[fd0] = 0;
    80004902:	078e                	slli	a5,a5,0x3
    80004904:	0d078793          	addi	a5,a5,208
    80004908:	97a6                	add	a5,a5,s1
    8000490a:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000490e:	fd043503          	ld	a0,-48(s0)
    80004912:	c67fe0ef          	jal	80003578 <fileclose>
    fileclose(wf);
    80004916:	fc843503          	ld	a0,-56(s0)
    8000491a:	c5ffe0ef          	jal	80003578 <fileclose>
    return -1;
    8000491e:	57fd                	li	a5,-1
}
    80004920:	853e                	mv	a0,a5
    80004922:	70e2                	ld	ra,56(sp)
    80004924:	7442                	ld	s0,48(sp)
    80004926:	74a2                	ld	s1,40(sp)
    80004928:	6121                	addi	sp,sp,64
    8000492a:	8082                	ret
    8000492c:	0000                	unimp
	...

0000000080004930 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80004930:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80004932:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80004934:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80004936:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80004938:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000493a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000493c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000493e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80004940:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80004942:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80004944:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80004946:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80004948:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000494a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000494c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000494e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80004950:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80004952:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80004954:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80004956:	a14fd0ef          	jal	80001b6a <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000495a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000495c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000495e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80004960:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80004962:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80004964:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80004966:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80004968:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    8000496a:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000496c:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000496e:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80004970:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80004972:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80004974:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80004976:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80004978:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    8000497a:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000497c:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000497e:	10200073          	sret
    80004982:	00000013          	nop
    80004986:	00000013          	nop
    8000498a:	00000013          	nop

000000008000498e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000498e:	1141                	addi	sp,sp,-16
    80004990:	e406                	sd	ra,8(sp)
    80004992:	e022                	sd	s0,0(sp)
    80004994:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80004996:	0c000737          	lui	a4,0xc000
    8000499a:	4785                	li	a5,1
    8000499c:	d71c                	sw	a5,40(a4)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    8000499e:	c35c                	sw	a5,4(a4)
}
    800049a0:	60a2                	ld	ra,8(sp)
    800049a2:	6402                	ld	s0,0(sp)
    800049a4:	0141                	addi	sp,sp,16
    800049a6:	8082                	ret

00000000800049a8 <plicinithart>:

void
plicinithart(void)
{
    800049a8:	1141                	addi	sp,sp,-16
    800049aa:	e406                	sd	ra,8(sp)
    800049ac:	e022                	sd	s0,0(sp)
    800049ae:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800049b0:	be0fc0ef          	jal	80000d90 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800049b4:	0085171b          	slliw	a4,a0,0x8
    800049b8:	0c0027b7          	lui	a5,0xc002
    800049bc:	97ba                	add	a5,a5,a4
    800049be:	40200713          	li	a4,1026
    800049c2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800049c6:	00d5151b          	slliw	a0,a0,0xd
    800049ca:	0c2017b7          	lui	a5,0xc201
    800049ce:	97aa                	add	a5,a5,a0
    800049d0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800049d4:	60a2                	ld	ra,8(sp)
    800049d6:	6402                	ld	s0,0(sp)
    800049d8:	0141                	addi	sp,sp,16
    800049da:	8082                	ret

00000000800049dc <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800049dc:	1141                	addi	sp,sp,-16
    800049de:	e406                	sd	ra,8(sp)
    800049e0:	e022                	sd	s0,0(sp)
    800049e2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800049e4:	bacfc0ef          	jal	80000d90 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800049e8:	00d5151b          	slliw	a0,a0,0xd
    800049ec:	0c2017b7          	lui	a5,0xc201
    800049f0:	97aa                	add	a5,a5,a0
  return irq;
}
    800049f2:	43c8                	lw	a0,4(a5)
    800049f4:	60a2                	ld	ra,8(sp)
    800049f6:	6402                	ld	s0,0(sp)
    800049f8:	0141                	addi	sp,sp,16
    800049fa:	8082                	ret

00000000800049fc <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800049fc:	1101                	addi	sp,sp,-32
    800049fe:	ec06                	sd	ra,24(sp)
    80004a00:	e822                	sd	s0,16(sp)
    80004a02:	e426                	sd	s1,8(sp)
    80004a04:	1000                	addi	s0,sp,32
    80004a06:	84aa                	mv	s1,a0
  int hart = cpuid();
    80004a08:	b88fc0ef          	jal	80000d90 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80004a0c:	00d5179b          	slliw	a5,a0,0xd
    80004a10:	0c201737          	lui	a4,0xc201
    80004a14:	97ba                	add	a5,a5,a4
    80004a16:	c3c4                	sw	s1,4(a5)
}
    80004a18:	60e2                	ld	ra,24(sp)
    80004a1a:	6442                	ld	s0,16(sp)
    80004a1c:	64a2                	ld	s1,8(sp)
    80004a1e:	6105                	addi	sp,sp,32
    80004a20:	8082                	ret

0000000080004a22 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80004a22:	1141                	addi	sp,sp,-16
    80004a24:	e406                	sd	ra,8(sp)
    80004a26:	e022                	sd	s0,0(sp)
    80004a28:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80004a2a:	479d                	li	a5,7
    80004a2c:	04a7ca63          	blt	a5,a0,80004a80 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80004a30:	00016797          	auipc	a5,0x16
    80004a34:	15078793          	addi	a5,a5,336 # 8001ab80 <disk>
    80004a38:	97aa                	add	a5,a5,a0
    80004a3a:	0187c783          	lbu	a5,24(a5)
    80004a3e:	e7b9                	bnez	a5,80004a8c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80004a40:	00451693          	slli	a3,a0,0x4
    80004a44:	00016797          	auipc	a5,0x16
    80004a48:	13c78793          	addi	a5,a5,316 # 8001ab80 <disk>
    80004a4c:	6398                	ld	a4,0(a5)
    80004a4e:	9736                	add	a4,a4,a3
    80004a50:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80004a54:	6398                	ld	a4,0(a5)
    80004a56:	9736                	add	a4,a4,a3
    80004a58:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80004a5c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80004a60:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80004a64:	97aa                	add	a5,a5,a0
    80004a66:	4705                	li	a4,1
    80004a68:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80004a6c:	00016517          	auipc	a0,0x16
    80004a70:	12c50513          	addi	a0,a0,300 # 8001ab98 <disk+0x18>
    80004a74:	9b3fc0ef          	jal	80001426 <wakeup>
}
    80004a78:	60a2                	ld	ra,8(sp)
    80004a7a:	6402                	ld	s0,0(sp)
    80004a7c:	0141                	addi	sp,sp,16
    80004a7e:	8082                	ret
    panic("free_desc 1");
    80004a80:	00003517          	auipc	a0,0x3
    80004a84:	b4850513          	addi	a0,a0,-1208 # 800075c8 <etext+0x5c8>
    80004a88:	49f000ef          	jal	80005726 <panic>
    panic("free_desc 2");
    80004a8c:	00003517          	auipc	a0,0x3
    80004a90:	b4c50513          	addi	a0,a0,-1204 # 800075d8 <etext+0x5d8>
    80004a94:	493000ef          	jal	80005726 <panic>

0000000080004a98 <virtio_disk_init>:
{
    80004a98:	1101                	addi	sp,sp,-32
    80004a9a:	ec06                	sd	ra,24(sp)
    80004a9c:	e822                	sd	s0,16(sp)
    80004a9e:	e426                	sd	s1,8(sp)
    80004aa0:	e04a                	sd	s2,0(sp)
    80004aa2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80004aa4:	00003597          	auipc	a1,0x3
    80004aa8:	b4458593          	addi	a1,a1,-1212 # 800075e8 <etext+0x5e8>
    80004aac:	00016517          	auipc	a0,0x16
    80004ab0:	1fc50513          	addi	a0,a0,508 # 8001aca8 <disk+0x128>
    80004ab4:	6ab000ef          	jal	8000595e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004ab8:	100017b7          	lui	a5,0x10001
    80004abc:	4398                	lw	a4,0(a5)
    80004abe:	2701                	sext.w	a4,a4
    80004ac0:	747277b7          	lui	a5,0x74727
    80004ac4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80004ac8:	14f71863          	bne	a4,a5,80004c18 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80004acc:	100017b7          	lui	a5,0x10001
    80004ad0:	43dc                	lw	a5,4(a5)
    80004ad2:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004ad4:	4709                	li	a4,2
    80004ad6:	14e79163          	bne	a5,a4,80004c18 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004ada:	100017b7          	lui	a5,0x10001
    80004ade:	479c                	lw	a5,8(a5)
    80004ae0:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80004ae2:	12e79b63          	bne	a5,a4,80004c18 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80004ae6:	100017b7          	lui	a5,0x10001
    80004aea:	47d8                	lw	a4,12(a5)
    80004aec:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004aee:	554d47b7          	lui	a5,0x554d4
    80004af2:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80004af6:	12f71163          	bne	a4,a5,80004c18 <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004afa:	100017b7          	lui	a5,0x10001
    80004afe:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004b02:	4705                	li	a4,1
    80004b04:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004b06:	470d                	li	a4,3
    80004b08:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80004b0a:	10001737          	lui	a4,0x10001
    80004b0e:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80004b10:	c7ffe6b7          	lui	a3,0xc7ffe
    80004b14:	75f68693          	addi	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47fdb9c7>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80004b18:	8f75                	and	a4,a4,a3
    80004b1a:	100016b7          	lui	a3,0x10001
    80004b1e:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004b20:	472d                	li	a4,11
    80004b22:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004b24:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80004b28:	439c                	lw	a5,0(a5)
    80004b2a:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80004b2e:	8ba1                	andi	a5,a5,8
    80004b30:	0e078a63          	beqz	a5,80004c24 <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80004b34:	100017b7          	lui	a5,0x10001
    80004b38:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80004b3c:	43fc                	lw	a5,68(a5)
    80004b3e:	2781                	sext.w	a5,a5
    80004b40:	0e079863          	bnez	a5,80004c30 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80004b44:	100017b7          	lui	a5,0x10001
    80004b48:	5bdc                	lw	a5,52(a5)
    80004b4a:	2781                	sext.w	a5,a5
  if(max == 0)
    80004b4c:	0e078863          	beqz	a5,80004c3c <virtio_disk_init+0x1a4>
  if(max < NUM)
    80004b50:	471d                	li	a4,7
    80004b52:	0ef77b63          	bgeu	a4,a5,80004c48 <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80004b56:	da6fb0ef          	jal	800000fc <kalloc>
    80004b5a:	00016497          	auipc	s1,0x16
    80004b5e:	02648493          	addi	s1,s1,38 # 8001ab80 <disk>
    80004b62:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80004b64:	d98fb0ef          	jal	800000fc <kalloc>
    80004b68:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80004b6a:	d92fb0ef          	jal	800000fc <kalloc>
    80004b6e:	87aa                	mv	a5,a0
    80004b70:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80004b72:	6088                	ld	a0,0(s1)
    80004b74:	0e050063          	beqz	a0,80004c54 <virtio_disk_init+0x1bc>
    80004b78:	00016717          	auipc	a4,0x16
    80004b7c:	01073703          	ld	a4,16(a4) # 8001ab88 <disk+0x8>
    80004b80:	cb71                	beqz	a4,80004c54 <virtio_disk_init+0x1bc>
    80004b82:	cbe9                	beqz	a5,80004c54 <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80004b84:	6605                	lui	a2,0x1
    80004b86:	4581                	li	a1,0
    80004b88:	dfcfb0ef          	jal	80000184 <memset>
  memset(disk.avail, 0, PGSIZE);
    80004b8c:	00016497          	auipc	s1,0x16
    80004b90:	ff448493          	addi	s1,s1,-12 # 8001ab80 <disk>
    80004b94:	6605                	lui	a2,0x1
    80004b96:	4581                	li	a1,0
    80004b98:	6488                	ld	a0,8(s1)
    80004b9a:	deafb0ef          	jal	80000184 <memset>
  memset(disk.used, 0, PGSIZE);
    80004b9e:	6605                	lui	a2,0x1
    80004ba0:	4581                	li	a1,0
    80004ba2:	6888                	ld	a0,16(s1)
    80004ba4:	de0fb0ef          	jal	80000184 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80004ba8:	100017b7          	lui	a5,0x10001
    80004bac:	4721                	li	a4,8
    80004bae:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80004bb0:	4098                	lw	a4,0(s1)
    80004bb2:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80004bb6:	40d8                	lw	a4,4(s1)
    80004bb8:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80004bbc:	649c                	ld	a5,8(s1)
    80004bbe:	0007869b          	sext.w	a3,a5
    80004bc2:	10001737          	lui	a4,0x10001
    80004bc6:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80004bca:	9781                	srai	a5,a5,0x20
    80004bcc:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80004bd0:	689c                	ld	a5,16(s1)
    80004bd2:	0007869b          	sext.w	a3,a5
    80004bd6:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80004bda:	9781                	srai	a5,a5,0x20
    80004bdc:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80004be0:	4785                	li	a5,1
    80004be2:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80004be4:	00f48c23          	sb	a5,24(s1)
    80004be8:	00f48ca3          	sb	a5,25(s1)
    80004bec:	00f48d23          	sb	a5,26(s1)
    80004bf0:	00f48da3          	sb	a5,27(s1)
    80004bf4:	00f48e23          	sb	a5,28(s1)
    80004bf8:	00f48ea3          	sb	a5,29(s1)
    80004bfc:	00f48f23          	sb	a5,30(s1)
    80004c00:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80004c04:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c08:	07272823          	sw	s2,112(a4)
}
    80004c0c:	60e2                	ld	ra,24(sp)
    80004c0e:	6442                	ld	s0,16(sp)
    80004c10:	64a2                	ld	s1,8(sp)
    80004c12:	6902                	ld	s2,0(sp)
    80004c14:	6105                	addi	sp,sp,32
    80004c16:	8082                	ret
    panic("could not find virtio disk");
    80004c18:	00003517          	auipc	a0,0x3
    80004c1c:	9e050513          	addi	a0,a0,-1568 # 800075f8 <etext+0x5f8>
    80004c20:	307000ef          	jal	80005726 <panic>
    panic("virtio disk FEATURES_OK unset");
    80004c24:	00003517          	auipc	a0,0x3
    80004c28:	9f450513          	addi	a0,a0,-1548 # 80007618 <etext+0x618>
    80004c2c:	2fb000ef          	jal	80005726 <panic>
    panic("virtio disk should not be ready");
    80004c30:	00003517          	auipc	a0,0x3
    80004c34:	a0850513          	addi	a0,a0,-1528 # 80007638 <etext+0x638>
    80004c38:	2ef000ef          	jal	80005726 <panic>
    panic("virtio disk has no queue 0");
    80004c3c:	00003517          	auipc	a0,0x3
    80004c40:	a1c50513          	addi	a0,a0,-1508 # 80007658 <etext+0x658>
    80004c44:	2e3000ef          	jal	80005726 <panic>
    panic("virtio disk max queue too short");
    80004c48:	00003517          	auipc	a0,0x3
    80004c4c:	a3050513          	addi	a0,a0,-1488 # 80007678 <etext+0x678>
    80004c50:	2d7000ef          	jal	80005726 <panic>
    panic("virtio disk kalloc");
    80004c54:	00003517          	auipc	a0,0x3
    80004c58:	a4450513          	addi	a0,a0,-1468 # 80007698 <etext+0x698>
    80004c5c:	2cb000ef          	jal	80005726 <panic>

0000000080004c60 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80004c60:	711d                	addi	sp,sp,-96
    80004c62:	ec86                	sd	ra,88(sp)
    80004c64:	e8a2                	sd	s0,80(sp)
    80004c66:	e4a6                	sd	s1,72(sp)
    80004c68:	e0ca                	sd	s2,64(sp)
    80004c6a:	fc4e                	sd	s3,56(sp)
    80004c6c:	f852                	sd	s4,48(sp)
    80004c6e:	f456                	sd	s5,40(sp)
    80004c70:	f05a                	sd	s6,32(sp)
    80004c72:	ec5e                	sd	s7,24(sp)
    80004c74:	e862                	sd	s8,16(sp)
    80004c76:	1080                	addi	s0,sp,96
    80004c78:	89aa                	mv	s3,a0
    80004c7a:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80004c7c:	00c52b83          	lw	s7,12(a0)
    80004c80:	001b9b9b          	slliw	s7,s7,0x1
    80004c84:	1b82                	slli	s7,s7,0x20
    80004c86:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80004c8a:	00016517          	auipc	a0,0x16
    80004c8e:	01e50513          	addi	a0,a0,30 # 8001aca8 <disk+0x128>
    80004c92:	557000ef          	jal	800059e8 <acquire>
  for(int i = 0; i < NUM; i++){
    80004c96:	44a1                	li	s1,8
      disk.free[i] = 0;
    80004c98:	00016a97          	auipc	s5,0x16
    80004c9c:	ee8a8a93          	addi	s5,s5,-280 # 8001ab80 <disk>
  for(int i = 0; i < 3; i++){
    80004ca0:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80004ca2:	5c7d                	li	s8,-1
    80004ca4:	a095                	j	80004d08 <virtio_disk_rw+0xa8>
      disk.free[i] = 0;
    80004ca6:	00fa8733          	add	a4,s5,a5
    80004caa:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80004cae:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    80004cb0:	0207c563          	bltz	a5,80004cda <virtio_disk_rw+0x7a>
  for(int i = 0; i < 3; i++){
    80004cb4:	2905                	addiw	s2,s2,1
    80004cb6:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80004cb8:	05490c63          	beq	s2,s4,80004d10 <virtio_disk_rw+0xb0>
    idx[i] = alloc_desc();
    80004cbc:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80004cbe:	00016717          	auipc	a4,0x16
    80004cc2:	ec270713          	addi	a4,a4,-318 # 8001ab80 <disk>
    80004cc6:	4781                	li	a5,0
    if(disk.free[i]){
    80004cc8:	01874683          	lbu	a3,24(a4)
    80004ccc:	fee9                	bnez	a3,80004ca6 <virtio_disk_rw+0x46>
  for(int i = 0; i < NUM; i++){
    80004cce:	2785                	addiw	a5,a5,1
    80004cd0:	0705                	addi	a4,a4,1
    80004cd2:	fe979be3          	bne	a5,s1,80004cc8 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80004cd6:	0185a023          	sw	s8,0(a1)
      for(int j = 0; j < i; j++)
    80004cda:	01205d63          	blez	s2,80004cf4 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80004cde:	fa042503          	lw	a0,-96(s0)
    80004ce2:	d41ff0ef          	jal	80004a22 <free_desc>
      for(int j = 0; j < i; j++)
    80004ce6:	4785                	li	a5,1
    80004ce8:	0127d663          	bge	a5,s2,80004cf4 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80004cec:	fa442503          	lw	a0,-92(s0)
    80004cf0:	d33ff0ef          	jal	80004a22 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80004cf4:	00016597          	auipc	a1,0x16
    80004cf8:	fb458593          	addi	a1,a1,-76 # 8001aca8 <disk+0x128>
    80004cfc:	00016517          	auipc	a0,0x16
    80004d00:	e9c50513          	addi	a0,a0,-356 # 8001ab98 <disk+0x18>
    80004d04:	ed6fc0ef          	jal	800013da <sleep>
  for(int i = 0; i < 3; i++){
    80004d08:	fa040613          	addi	a2,s0,-96
    80004d0c:	4901                	li	s2,0
    80004d0e:	b77d                	j	80004cbc <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80004d10:	fa042503          	lw	a0,-96(s0)
    80004d14:	00451693          	slli	a3,a0,0x4

  if(write)
    80004d18:	00016797          	auipc	a5,0x16
    80004d1c:	e6878793          	addi	a5,a5,-408 # 8001ab80 <disk>
    80004d20:	00451713          	slli	a4,a0,0x4
    80004d24:	0a070713          	addi	a4,a4,160
    80004d28:	973e                	add	a4,a4,a5
    80004d2a:	01603633          	snez	a2,s6
    80004d2e:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80004d30:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80004d34:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80004d38:	6398                	ld	a4,0(a5)
    80004d3a:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80004d3c:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80004d40:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80004d42:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80004d44:	6390                	ld	a2,0(a5)
    80004d46:	00d60833          	add	a6,a2,a3
    80004d4a:	4741                	li	a4,16
    80004d4c:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80004d50:	4585                	li	a1,1
    80004d52:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80004d56:	fa442703          	lw	a4,-92(s0)
    80004d5a:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80004d5e:	0712                	slli	a4,a4,0x4
    80004d60:	963a                	add	a2,a2,a4
    80004d62:	05898813          	addi	a6,s3,88
    80004d66:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80004d6a:	0007b883          	ld	a7,0(a5)
    80004d6e:	9746                	add	a4,a4,a7
    80004d70:	40000613          	li	a2,1024
    80004d74:	c710                	sw	a2,8(a4)
  if(write)
    80004d76:	001b3613          	seqz	a2,s6
    80004d7a:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80004d7e:	8e4d                	or	a2,a2,a1
    80004d80:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80004d84:	fa842603          	lw	a2,-88(s0)
    80004d88:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80004d8c:	00451813          	slli	a6,a0,0x4
    80004d90:	02080813          	addi	a6,a6,32
    80004d94:	983e                	add	a6,a6,a5
    80004d96:	577d                	li	a4,-1
    80004d98:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80004d9c:	0612                	slli	a2,a2,0x4
    80004d9e:	98b2                	add	a7,a7,a2
    80004da0:	03068713          	addi	a4,a3,48
    80004da4:	973e                	add	a4,a4,a5
    80004da6:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80004daa:	6398                	ld	a4,0(a5)
    80004dac:	9732                	add	a4,a4,a2
    80004dae:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80004db0:	4689                	li	a3,2
    80004db2:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80004db6:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80004dba:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80004dbe:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80004dc2:	6794                	ld	a3,8(a5)
    80004dc4:	0026d703          	lhu	a4,2(a3)
    80004dc8:	8b1d                	andi	a4,a4,7
    80004dca:	0706                	slli	a4,a4,0x1
    80004dcc:	96ba                	add	a3,a3,a4
    80004dce:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80004dd2:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80004dd6:	6798                	ld	a4,8(a5)
    80004dd8:	00275783          	lhu	a5,2(a4)
    80004ddc:	2785                	addiw	a5,a5,1
    80004dde:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80004de2:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80004de6:	100017b7          	lui	a5,0x10001
    80004dea:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80004dee:	0049a783          	lw	a5,4(s3)
    sleep(b, &disk.vdisk_lock);
    80004df2:	00016917          	auipc	s2,0x16
    80004df6:	eb690913          	addi	s2,s2,-330 # 8001aca8 <disk+0x128>
  while(b->disk == 1) {
    80004dfa:	84ae                	mv	s1,a1
    80004dfc:	00b79a63          	bne	a5,a1,80004e10 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80004e00:	85ca                	mv	a1,s2
    80004e02:	854e                	mv	a0,s3
    80004e04:	dd6fc0ef          	jal	800013da <sleep>
  while(b->disk == 1) {
    80004e08:	0049a783          	lw	a5,4(s3)
    80004e0c:	fe978ae3          	beq	a5,s1,80004e00 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80004e10:	fa042903          	lw	s2,-96(s0)
    80004e14:	00491713          	slli	a4,s2,0x4
    80004e18:	02070713          	addi	a4,a4,32
    80004e1c:	00016797          	auipc	a5,0x16
    80004e20:	d6478793          	addi	a5,a5,-668 # 8001ab80 <disk>
    80004e24:	97ba                	add	a5,a5,a4
    80004e26:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80004e2a:	00016997          	auipc	s3,0x16
    80004e2e:	d5698993          	addi	s3,s3,-682 # 8001ab80 <disk>
    80004e32:	00491713          	slli	a4,s2,0x4
    80004e36:	0009b783          	ld	a5,0(s3)
    80004e3a:	97ba                	add	a5,a5,a4
    80004e3c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80004e40:	854a                	mv	a0,s2
    80004e42:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80004e46:	bddff0ef          	jal	80004a22 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80004e4a:	8885                	andi	s1,s1,1
    80004e4c:	f0fd                	bnez	s1,80004e32 <virtio_disk_rw+0x1d2>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80004e4e:	00016517          	auipc	a0,0x16
    80004e52:	e5a50513          	addi	a0,a0,-422 # 8001aca8 <disk+0x128>
    80004e56:	427000ef          	jal	80005a7c <release>
}
    80004e5a:	60e6                	ld	ra,88(sp)
    80004e5c:	6446                	ld	s0,80(sp)
    80004e5e:	64a6                	ld	s1,72(sp)
    80004e60:	6906                	ld	s2,64(sp)
    80004e62:	79e2                	ld	s3,56(sp)
    80004e64:	7a42                	ld	s4,48(sp)
    80004e66:	7aa2                	ld	s5,40(sp)
    80004e68:	7b02                	ld	s6,32(sp)
    80004e6a:	6be2                	ld	s7,24(sp)
    80004e6c:	6c42                	ld	s8,16(sp)
    80004e6e:	6125                	addi	sp,sp,96
    80004e70:	8082                	ret

0000000080004e72 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80004e72:	1101                	addi	sp,sp,-32
    80004e74:	ec06                	sd	ra,24(sp)
    80004e76:	e822                	sd	s0,16(sp)
    80004e78:	e426                	sd	s1,8(sp)
    80004e7a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80004e7c:	00016497          	auipc	s1,0x16
    80004e80:	d0448493          	addi	s1,s1,-764 # 8001ab80 <disk>
    80004e84:	00016517          	auipc	a0,0x16
    80004e88:	e2450513          	addi	a0,a0,-476 # 8001aca8 <disk+0x128>
    80004e8c:	35d000ef          	jal	800059e8 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80004e90:	100017b7          	lui	a5,0x10001
    80004e94:	53bc                	lw	a5,96(a5)
    80004e96:	8b8d                	andi	a5,a5,3
    80004e98:	10001737          	lui	a4,0x10001
    80004e9c:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    80004e9e:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80004ea2:	689c                	ld	a5,16(s1)
    80004ea4:	0204d703          	lhu	a4,32(s1)
    80004ea8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80004eac:	04f70863          	beq	a4,a5,80004efc <virtio_disk_intr+0x8a>
    __sync_synchronize();
    80004eb0:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80004eb4:	6898                	ld	a4,16(s1)
    80004eb6:	0204d783          	lhu	a5,32(s1)
    80004eba:	8b9d                	andi	a5,a5,7
    80004ebc:	078e                	slli	a5,a5,0x3
    80004ebe:	97ba                	add	a5,a5,a4
    80004ec0:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80004ec2:	00479713          	slli	a4,a5,0x4
    80004ec6:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80004eca:	9726                	add	a4,a4,s1
    80004ecc:	01074703          	lbu	a4,16(a4)
    80004ed0:	e329                	bnez	a4,80004f12 <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80004ed2:	0792                	slli	a5,a5,0x4
    80004ed4:	02078793          	addi	a5,a5,32
    80004ed8:	97a6                	add	a5,a5,s1
    80004eda:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80004edc:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80004ee0:	d46fc0ef          	jal	80001426 <wakeup>

    disk.used_idx += 1;
    80004ee4:	0204d783          	lhu	a5,32(s1)
    80004ee8:	2785                	addiw	a5,a5,1
    80004eea:	17c2                	slli	a5,a5,0x30
    80004eec:	93c1                	srli	a5,a5,0x30
    80004eee:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80004ef2:	6898                	ld	a4,16(s1)
    80004ef4:	00275703          	lhu	a4,2(a4)
    80004ef8:	faf71ce3          	bne	a4,a5,80004eb0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80004efc:	00016517          	auipc	a0,0x16
    80004f00:	dac50513          	addi	a0,a0,-596 # 8001aca8 <disk+0x128>
    80004f04:	379000ef          	jal	80005a7c <release>
}
    80004f08:	60e2                	ld	ra,24(sp)
    80004f0a:	6442                	ld	s0,16(sp)
    80004f0c:	64a2                	ld	s1,8(sp)
    80004f0e:	6105                	addi	sp,sp,32
    80004f10:	8082                	ret
      panic("virtio_disk_intr status");
    80004f12:	00002517          	auipc	a0,0x2
    80004f16:	79e50513          	addi	a0,a0,1950 # 800076b0 <etext+0x6b0>
    80004f1a:	00d000ef          	jal	80005726 <panic>

0000000080004f1e <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    80004f1e:	1141                	addi	sp,sp,-16
    80004f20:	e406                	sd	ra,8(sp)
    80004f22:	e022                	sd	s0,0(sp)
    80004f24:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mie" : "=r" (x) );
    80004f26:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80004f2a:	0207e793          	ori	a5,a5,32
  asm volatile("csrw mie, %0" : : "r" (x));
    80004f2e:	30479073          	csrw	mie,a5
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    80004f32:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80004f36:	577d                	li	a4,-1
    80004f38:	177e                	slli	a4,a4,0x3f
    80004f3a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    80004f3c:	30a79073          	csrw	0x30a,a5
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    80004f40:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80004f44:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80004f48:	30679073          	csrw	mcounteren,a5
  asm volatile("csrr %0, time" : "=r" (x) );
    80004f4c:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    80004f50:	000f4737          	lui	a4,0xf4
    80004f54:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80004f58:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80004f5a:	14d79073          	csrw	stimecmp,a5
}
    80004f5e:	60a2                	ld	ra,8(sp)
    80004f60:	6402                	ld	s0,0(sp)
    80004f62:	0141                	addi	sp,sp,16
    80004f64:	8082                	ret

0000000080004f66 <start>:
{
    80004f66:	1141                	addi	sp,sp,-16
    80004f68:	e406                	sd	ra,8(sp)
    80004f6a:	e022                	sd	s0,0(sp)
    80004f6c:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80004f6e:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80004f72:	7779                	lui	a4,0xffffe
    80004f74:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdba67>
    80004f78:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80004f7a:	6705                	lui	a4,0x1
    80004f7c:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    80004f80:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80004f82:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80004f86:	ffffb797          	auipc	a5,0xffffb
    80004f8a:	3b478793          	addi	a5,a5,948 # 8000033a <main>
    80004f8e:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    80004f92:	4781                	li	a5,0
    80004f94:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80004f98:	67c1                	lui	a5,0x10
    80004f9a:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80004f9c:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    80004fa0:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    80004fa4:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    80004fa8:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    80004fac:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    80004fb0:	57fd                	li	a5,-1
    80004fb2:	83a9                	srli	a5,a5,0xa
    80004fb4:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    80004fb8:	47bd                	li	a5,15
    80004fba:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    80004fbe:	f61ff0ef          	jal	80004f1e <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    80004fc2:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    80004fc6:	2781                	sext.w	a5,a5
  asm volatile("mv tp, %0" : : "r" (x));
    80004fc8:	823e                	mv	tp,a5
  asm volatile("mret");
    80004fca:	30200073          	mret
}
    80004fce:	60a2                	ld	ra,8(sp)
    80004fd0:	6402                	ld	s0,0(sp)
    80004fd2:	0141                	addi	sp,sp,16
    80004fd4:	8082                	ret

0000000080004fd6 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    80004fd6:	7119                	addi	sp,sp,-128
    80004fd8:	fc86                	sd	ra,120(sp)
    80004fda:	f8a2                	sd	s0,112(sp)
    80004fdc:	f4a6                	sd	s1,104(sp)
    80004fde:	0100                	addi	s0,sp,128
  char buf[32];
  int i = 0;

  while(i < n){
    80004fe0:	06c05b63          	blez	a2,80005056 <consolewrite+0x80>
    80004fe4:	f0ca                	sd	s2,96(sp)
    80004fe6:	ecce                	sd	s3,88(sp)
    80004fe8:	e8d2                	sd	s4,80(sp)
    80004fea:	e4d6                	sd	s5,72(sp)
    80004fec:	e0da                	sd	s6,64(sp)
    80004fee:	fc5e                	sd	s7,56(sp)
    80004ff0:	f862                	sd	s8,48(sp)
    80004ff2:	f466                	sd	s9,40(sp)
    80004ff4:	f06a                	sd	s10,32(sp)
    80004ff6:	8b2a                	mv	s6,a0
    80004ff8:	8bae                	mv	s7,a1
    80004ffa:	8a32                	mv	s4,a2
  int i = 0;
    80004ffc:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    80004ffe:	02000c93          	li	s9,32
    80005002:	02000d13          	li	s10,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80005006:	f8040a93          	addi	s5,s0,-128
    8000500a:	5c7d                	li	s8,-1
    8000500c:	a025                	j	80005034 <consolewrite+0x5e>
    if(nn > n - i)
    8000500e:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80005012:	86ce                	mv	a3,s3
    80005014:	01748633          	add	a2,s1,s7
    80005018:	85da                	mv	a1,s6
    8000501a:	8556                	mv	a0,s5
    8000501c:	f62fc0ef          	jal	8000177e <either_copyin>
    80005020:	03850d63          	beq	a0,s8,8000505a <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80005024:	85ce                	mv	a1,s3
    80005026:	8556                	mv	a0,s5
    80005028:	7b4000ef          	jal	800057dc <uartwrite>
    i += nn;
    8000502c:	009904bb          	addw	s1,s2,s1
  while(i < n){
    80005030:	0144d963          	bge	s1,s4,80005042 <consolewrite+0x6c>
    if(nn > n - i)
    80005034:	409a07bb          	subw	a5,s4,s1
    80005038:	893e                	mv	s2,a5
    8000503a:	fcfcdae3          	bge	s9,a5,8000500e <consolewrite+0x38>
    8000503e:	896a                	mv	s2,s10
    80005040:	b7f9                	j	8000500e <consolewrite+0x38>
    80005042:	7906                	ld	s2,96(sp)
    80005044:	69e6                	ld	s3,88(sp)
    80005046:	6a46                	ld	s4,80(sp)
    80005048:	6aa6                	ld	s5,72(sp)
    8000504a:	6b06                	ld	s6,64(sp)
    8000504c:	7be2                	ld	s7,56(sp)
    8000504e:	7c42                	ld	s8,48(sp)
    80005050:	7ca2                	ld	s9,40(sp)
    80005052:	7d02                	ld	s10,32(sp)
    80005054:	a821                	j	8000506c <consolewrite+0x96>
  int i = 0;
    80005056:	4481                	li	s1,0
    80005058:	a811                	j	8000506c <consolewrite+0x96>
    8000505a:	7906                	ld	s2,96(sp)
    8000505c:	69e6                	ld	s3,88(sp)
    8000505e:	6a46                	ld	s4,80(sp)
    80005060:	6aa6                	ld	s5,72(sp)
    80005062:	6b06                	ld	s6,64(sp)
    80005064:	7be2                	ld	s7,56(sp)
    80005066:	7c42                	ld	s8,48(sp)
    80005068:	7ca2                	ld	s9,40(sp)
    8000506a:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    8000506c:	8526                	mv	a0,s1
    8000506e:	70e6                	ld	ra,120(sp)
    80005070:	7446                	ld	s0,112(sp)
    80005072:	74a6                	ld	s1,104(sp)
    80005074:	6109                	addi	sp,sp,128
    80005076:	8082                	ret

0000000080005078 <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80005078:	711d                	addi	sp,sp,-96
    8000507a:	ec86                	sd	ra,88(sp)
    8000507c:	e8a2                	sd	s0,80(sp)
    8000507e:	e4a6                	sd	s1,72(sp)
    80005080:	e0ca                	sd	s2,64(sp)
    80005082:	fc4e                	sd	s3,56(sp)
    80005084:	f852                	sd	s4,48(sp)
    80005086:	f05a                	sd	s6,32(sp)
    80005088:	ec5e                	sd	s7,24(sp)
    8000508a:	1080                	addi	s0,sp,96
    8000508c:	8b2a                	mv	s6,a0
    8000508e:	8a2e                	mv	s4,a1
    80005090:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80005092:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    80005094:	0001e517          	auipc	a0,0x1e
    80005098:	c2c50513          	addi	a0,a0,-980 # 80022cc0 <cons>
    8000509c:	14d000ef          	jal	800059e8 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    800050a0:	0001e497          	auipc	s1,0x1e
    800050a4:	c2048493          	addi	s1,s1,-992 # 80022cc0 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800050a8:	0001e917          	auipc	s2,0x1e
    800050ac:	cb090913          	addi	s2,s2,-848 # 80022d58 <cons+0x98>
  while(n > 0){
    800050b0:	0b305b63          	blez	s3,80005166 <consoleread+0xee>
    while(cons.r == cons.w){
    800050b4:	0984a783          	lw	a5,152(s1)
    800050b8:	09c4a703          	lw	a4,156(s1)
    800050bc:	0af71063          	bne	a4,a5,8000515c <consoleread+0xe4>
      if(killed(myproc())){
    800050c0:	d05fb0ef          	jal	80000dc4 <myproc>
    800050c4:	d52fc0ef          	jal	80001616 <killed>
    800050c8:	e12d                	bnez	a0,8000512a <consoleread+0xb2>
      sleep(&cons.r, &cons.lock);
    800050ca:	85a6                	mv	a1,s1
    800050cc:	854a                	mv	a0,s2
    800050ce:	b0cfc0ef          	jal	800013da <sleep>
    while(cons.r == cons.w){
    800050d2:	0984a783          	lw	a5,152(s1)
    800050d6:	09c4a703          	lw	a4,156(s1)
    800050da:	fef703e3          	beq	a4,a5,800050c0 <consoleread+0x48>
    800050de:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800050e0:	0001e717          	auipc	a4,0x1e
    800050e4:	be070713          	addi	a4,a4,-1056 # 80022cc0 <cons>
    800050e8:	0017869b          	addiw	a3,a5,1
    800050ec:	08d72c23          	sw	a3,152(a4)
    800050f0:	07f7f693          	andi	a3,a5,127
    800050f4:	9736                	add	a4,a4,a3
    800050f6:	01874703          	lbu	a4,24(a4)
    800050fa:	00070a9b          	sext.w	s5,a4

    if(c == C('D')){  // end-of-file
    800050fe:	4691                	li	a3,4
    80005100:	04da8663          	beq	s5,a3,8000514c <consoleread+0xd4>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80005104:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80005108:	4685                	li	a3,1
    8000510a:	faf40613          	addi	a2,s0,-81
    8000510e:	85d2                	mv	a1,s4
    80005110:	855a                	mv	a0,s6
    80005112:	e22fc0ef          	jal	80001734 <either_copyout>
    80005116:	57fd                	li	a5,-1
    80005118:	04f50663          	beq	a0,a5,80005164 <consoleread+0xec>
      break;

    dst++;
    8000511c:	0a05                	addi	s4,s4,1
    --n;
    8000511e:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    80005120:	47a9                	li	a5,10
    80005122:	04fa8b63          	beq	s5,a5,80005178 <consoleread+0x100>
    80005126:	7aa2                	ld	s5,40(sp)
    80005128:	b761                	j	800050b0 <consoleread+0x38>
        release(&cons.lock);
    8000512a:	0001e517          	auipc	a0,0x1e
    8000512e:	b9650513          	addi	a0,a0,-1130 # 80022cc0 <cons>
    80005132:	14b000ef          	jal	80005a7c <release>
        return -1;
    80005136:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80005138:	60e6                	ld	ra,88(sp)
    8000513a:	6446                	ld	s0,80(sp)
    8000513c:	64a6                	ld	s1,72(sp)
    8000513e:	6906                	ld	s2,64(sp)
    80005140:	79e2                	ld	s3,56(sp)
    80005142:	7a42                	ld	s4,48(sp)
    80005144:	7b02                	ld	s6,32(sp)
    80005146:	6be2                	ld	s7,24(sp)
    80005148:	6125                	addi	sp,sp,96
    8000514a:	8082                	ret
      if(n < target){
    8000514c:	0179fa63          	bgeu	s3,s7,80005160 <consoleread+0xe8>
        cons.r--;
    80005150:	0001e717          	auipc	a4,0x1e
    80005154:	c0f72423          	sw	a5,-1016(a4) # 80022d58 <cons+0x98>
    80005158:	7aa2                	ld	s5,40(sp)
    8000515a:	a031                	j	80005166 <consoleread+0xee>
    8000515c:	f456                	sd	s5,40(sp)
    8000515e:	b749                	j	800050e0 <consoleread+0x68>
    80005160:	7aa2                	ld	s5,40(sp)
    80005162:	a011                	j	80005166 <consoleread+0xee>
    80005164:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80005166:	0001e517          	auipc	a0,0x1e
    8000516a:	b5a50513          	addi	a0,a0,-1190 # 80022cc0 <cons>
    8000516e:	10f000ef          	jal	80005a7c <release>
  return target - n;
    80005172:	413b853b          	subw	a0,s7,s3
    80005176:	b7c9                	j	80005138 <consoleread+0xc0>
    80005178:	7aa2                	ld	s5,40(sp)
    8000517a:	b7f5                	j	80005166 <consoleread+0xee>

000000008000517c <consputc>:
{
    8000517c:	1141                	addi	sp,sp,-16
    8000517e:	e406                	sd	ra,8(sp)
    80005180:	e022                	sd	s0,0(sp)
    80005182:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80005184:	10000793          	li	a5,256
    80005188:	00f50863          	beq	a0,a5,80005198 <consputc+0x1c>
    uartputc_sync(c);
    8000518c:	6e4000ef          	jal	80005870 <uartputc_sync>
}
    80005190:	60a2                	ld	ra,8(sp)
    80005192:	6402                	ld	s0,0(sp)
    80005194:	0141                	addi	sp,sp,16
    80005196:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80005198:	4521                	li	a0,8
    8000519a:	6d6000ef          	jal	80005870 <uartputc_sync>
    8000519e:	02000513          	li	a0,32
    800051a2:	6ce000ef          	jal	80005870 <uartputc_sync>
    800051a6:	4521                	li	a0,8
    800051a8:	6c8000ef          	jal	80005870 <uartputc_sync>
    800051ac:	b7d5                	j	80005190 <consputc+0x14>

00000000800051ae <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800051ae:	1101                	addi	sp,sp,-32
    800051b0:	ec06                	sd	ra,24(sp)
    800051b2:	e822                	sd	s0,16(sp)
    800051b4:	e426                	sd	s1,8(sp)
    800051b6:	1000                	addi	s0,sp,32
    800051b8:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800051ba:	0001e517          	auipc	a0,0x1e
    800051be:	b0650513          	addi	a0,a0,-1274 # 80022cc0 <cons>
    800051c2:	027000ef          	jal	800059e8 <acquire>

  switch(c){
    800051c6:	47d5                	li	a5,21
    800051c8:	08f48d63          	beq	s1,a5,80005262 <consoleintr+0xb4>
    800051cc:	0297c563          	blt	a5,s1,800051f6 <consoleintr+0x48>
    800051d0:	47a1                	li	a5,8
    800051d2:	0ef48263          	beq	s1,a5,800052b6 <consoleintr+0x108>
    800051d6:	47c1                	li	a5,16
    800051d8:	10f49363          	bne	s1,a5,800052de <consoleintr+0x130>
  case C('P'):  // Print process list.
    procdump();
    800051dc:	decfc0ef          	jal	800017c8 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800051e0:	0001e517          	auipc	a0,0x1e
    800051e4:	ae050513          	addi	a0,a0,-1312 # 80022cc0 <cons>
    800051e8:	095000ef          	jal	80005a7c <release>
}
    800051ec:	60e2                	ld	ra,24(sp)
    800051ee:	6442                	ld	s0,16(sp)
    800051f0:	64a2                	ld	s1,8(sp)
    800051f2:	6105                	addi	sp,sp,32
    800051f4:	8082                	ret
  switch(c){
    800051f6:	07f00793          	li	a5,127
    800051fa:	0af48e63          	beq	s1,a5,800052b6 <consoleintr+0x108>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800051fe:	0001e717          	auipc	a4,0x1e
    80005202:	ac270713          	addi	a4,a4,-1342 # 80022cc0 <cons>
    80005206:	0a072783          	lw	a5,160(a4)
    8000520a:	09872703          	lw	a4,152(a4)
    8000520e:	9f99                	subw	a5,a5,a4
    80005210:	07f00713          	li	a4,127
    80005214:	fcf766e3          	bltu	a4,a5,800051e0 <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80005218:	47b5                	li	a5,13
    8000521a:	0cf48563          	beq	s1,a5,800052e4 <consoleintr+0x136>
      consputc(c);
    8000521e:	8526                	mv	a0,s1
    80005220:	f5dff0ef          	jal	8000517c <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80005224:	0001e717          	auipc	a4,0x1e
    80005228:	a9c70713          	addi	a4,a4,-1380 # 80022cc0 <cons>
    8000522c:	0a072683          	lw	a3,160(a4)
    80005230:	0016879b          	addiw	a5,a3,1
    80005234:	863e                	mv	a2,a5
    80005236:	0af72023          	sw	a5,160(a4)
    8000523a:	07f6f693          	andi	a3,a3,127
    8000523e:	9736                	add	a4,a4,a3
    80005240:	00970c23          	sb	s1,24(a4)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80005244:	ff648713          	addi	a4,s1,-10
    80005248:	c371                	beqz	a4,8000530c <consoleintr+0x15e>
    8000524a:	14f1                	addi	s1,s1,-4
    8000524c:	c0e1                	beqz	s1,8000530c <consoleintr+0x15e>
    8000524e:	0001e717          	auipc	a4,0x1e
    80005252:	b0a72703          	lw	a4,-1270(a4) # 80022d58 <cons+0x98>
    80005256:	9f99                	subw	a5,a5,a4
    80005258:	08000713          	li	a4,128
    8000525c:	f8e792e3          	bne	a5,a4,800051e0 <consoleintr+0x32>
    80005260:	a075                	j	8000530c <consoleintr+0x15e>
    80005262:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80005264:	0001e717          	auipc	a4,0x1e
    80005268:	a5c70713          	addi	a4,a4,-1444 # 80022cc0 <cons>
    8000526c:	0a072783          	lw	a5,160(a4)
    80005270:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80005274:	0001e497          	auipc	s1,0x1e
    80005278:	a4c48493          	addi	s1,s1,-1460 # 80022cc0 <cons>
    while(cons.e != cons.w &&
    8000527c:	4929                	li	s2,10
    8000527e:	02f70863          	beq	a4,a5,800052ae <consoleintr+0x100>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80005282:	37fd                	addiw	a5,a5,-1
    80005284:	07f7f713          	andi	a4,a5,127
    80005288:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    8000528a:	01874703          	lbu	a4,24(a4)
    8000528e:	03270263          	beq	a4,s2,800052b2 <consoleintr+0x104>
      cons.e--;
    80005292:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80005296:	10000513          	li	a0,256
    8000529a:	ee3ff0ef          	jal	8000517c <consputc>
    while(cons.e != cons.w &&
    8000529e:	0a04a783          	lw	a5,160(s1)
    800052a2:	09c4a703          	lw	a4,156(s1)
    800052a6:	fcf71ee3          	bne	a4,a5,80005282 <consoleintr+0xd4>
    800052aa:	6902                	ld	s2,0(sp)
    800052ac:	bf15                	j	800051e0 <consoleintr+0x32>
    800052ae:	6902                	ld	s2,0(sp)
    800052b0:	bf05                	j	800051e0 <consoleintr+0x32>
    800052b2:	6902                	ld	s2,0(sp)
    800052b4:	b735                	j	800051e0 <consoleintr+0x32>
    if(cons.e != cons.w){
    800052b6:	0001e717          	auipc	a4,0x1e
    800052ba:	a0a70713          	addi	a4,a4,-1526 # 80022cc0 <cons>
    800052be:	0a072783          	lw	a5,160(a4)
    800052c2:	09c72703          	lw	a4,156(a4)
    800052c6:	f0f70de3          	beq	a4,a5,800051e0 <consoleintr+0x32>
      cons.e--;
    800052ca:	37fd                	addiw	a5,a5,-1
    800052cc:	0001e717          	auipc	a4,0x1e
    800052d0:	a8f72a23          	sw	a5,-1388(a4) # 80022d60 <cons+0xa0>
      consputc(BACKSPACE);
    800052d4:	10000513          	li	a0,256
    800052d8:	ea5ff0ef          	jal	8000517c <consputc>
    800052dc:	b711                	j	800051e0 <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800052de:	f00481e3          	beqz	s1,800051e0 <consoleintr+0x32>
    800052e2:	bf31                	j	800051fe <consoleintr+0x50>
      consputc(c);
    800052e4:	4529                	li	a0,10
    800052e6:	e97ff0ef          	jal	8000517c <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800052ea:	0001e797          	auipc	a5,0x1e
    800052ee:	9d678793          	addi	a5,a5,-1578 # 80022cc0 <cons>
    800052f2:	0a07a703          	lw	a4,160(a5)
    800052f6:	0017069b          	addiw	a3,a4,1
    800052fa:	8636                	mv	a2,a3
    800052fc:	0ad7a023          	sw	a3,160(a5)
    80005300:	07f77713          	andi	a4,a4,127
    80005304:	97ba                	add	a5,a5,a4
    80005306:	4729                	li	a4,10
    80005308:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000530c:	0001e797          	auipc	a5,0x1e
    80005310:	a4c7a823          	sw	a2,-1456(a5) # 80022d5c <cons+0x9c>
        wakeup(&cons.r);
    80005314:	0001e517          	auipc	a0,0x1e
    80005318:	a4450513          	addi	a0,a0,-1468 # 80022d58 <cons+0x98>
    8000531c:	90afc0ef          	jal	80001426 <wakeup>
    80005320:	b5c1                	j	800051e0 <consoleintr+0x32>

0000000080005322 <consoleinit>:

void
consoleinit(void)
{
    80005322:	1141                	addi	sp,sp,-16
    80005324:	e406                	sd	ra,8(sp)
    80005326:	e022                	sd	s0,0(sp)
    80005328:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000532a:	00002597          	auipc	a1,0x2
    8000532e:	39e58593          	addi	a1,a1,926 # 800076c8 <etext+0x6c8>
    80005332:	0001e517          	auipc	a0,0x1e
    80005336:	98e50513          	addi	a0,a0,-1650 # 80022cc0 <cons>
    8000533a:	624000ef          	jal	8000595e <initlock>

  uartinit();
    8000533e:	448000ef          	jal	80005786 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80005342:	00014797          	auipc	a5,0x14
    80005346:	7e678793          	addi	a5,a5,2022 # 80019b28 <devsw>
    8000534a:	00000717          	auipc	a4,0x0
    8000534e:	d2e70713          	addi	a4,a4,-722 # 80005078 <consoleread>
    80005352:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80005354:	00000717          	auipc	a4,0x0
    80005358:	c8270713          	addi	a4,a4,-894 # 80004fd6 <consolewrite>
    8000535c:	ef98                	sd	a4,24(a5)
}
    8000535e:	60a2                	ld	ra,8(sp)
    80005360:	6402                	ld	s0,0(sp)
    80005362:	0141                	addi	sp,sp,16
    80005364:	8082                	ret

0000000080005366 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80005366:	7139                	addi	sp,sp,-64
    80005368:	fc06                	sd	ra,56(sp)
    8000536a:	f822                	sd	s0,48(sp)
    8000536c:	f04a                	sd	s2,32(sp)
    8000536e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80005370:	c219                	beqz	a2,80005376 <printint+0x10>
    80005372:	08054163          	bltz	a0,800053f4 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    80005376:	4301                	li	t1,0

  i = 0;
    80005378:	fc840913          	addi	s2,s0,-56
    x = xx;
    8000537c:	86ca                	mv	a3,s2
  i = 0;
    8000537e:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    80005380:	00002817          	auipc	a6,0x2
    80005384:	4b080813          	addi	a6,a6,1200 # 80007830 <digits>
    80005388:	88ba                	mv	a7,a4
    8000538a:	0017061b          	addiw	a2,a4,1
    8000538e:	8732                	mv	a4,a2
    80005390:	02b577b3          	remu	a5,a0,a1
    80005394:	97c2                	add	a5,a5,a6
    80005396:	0007c783          	lbu	a5,0(a5)
    8000539a:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    8000539e:	87aa                	mv	a5,a0
    800053a0:	02b55533          	divu	a0,a0,a1
    800053a4:	0685                	addi	a3,a3,1
    800053a6:	feb7f1e3          	bgeu	a5,a1,80005388 <printint+0x22>

  if(sign)
    800053aa:	00030c63          	beqz	t1,800053c2 <printint+0x5c>
    buf[i++] = '-';
    800053ae:	fe060793          	addi	a5,a2,-32
    800053b2:	00878633          	add	a2,a5,s0
    800053b6:	02d00793          	li	a5,45
    800053ba:	fef60423          	sb	a5,-24(a2)
    800053be:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
    800053c2:	02e05463          	blez	a4,800053ea <printint+0x84>
    800053c6:	f426                	sd	s1,40(sp)
    800053c8:	377d                	addiw	a4,a4,-1
    800053ca:	00e904b3          	add	s1,s2,a4
    800053ce:	197d                	addi	s2,s2,-1
    800053d0:	993a                	add	s2,s2,a4
    800053d2:	1702                	slli	a4,a4,0x20
    800053d4:	9301                	srli	a4,a4,0x20
    800053d6:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    800053da:	0004c503          	lbu	a0,0(s1)
    800053de:	d9fff0ef          	jal	8000517c <consputc>
  while(--i >= 0)
    800053e2:	14fd                	addi	s1,s1,-1
    800053e4:	ff249be3          	bne	s1,s2,800053da <printint+0x74>
    800053e8:	74a2                	ld	s1,40(sp)
}
    800053ea:	70e2                	ld	ra,56(sp)
    800053ec:	7442                	ld	s0,48(sp)
    800053ee:	7902                	ld	s2,32(sp)
    800053f0:	6121                	addi	sp,sp,64
    800053f2:	8082                	ret
    x = -xx;
    800053f4:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800053f8:	4305                	li	t1,1
    x = -xx;
    800053fa:	bfbd                	j	80005378 <printint+0x12>

00000000800053fc <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    800053fc:	7131                	addi	sp,sp,-192
    800053fe:	fc86                	sd	ra,120(sp)
    80005400:	f8a2                	sd	s0,112(sp)
    80005402:	f0ca                	sd	s2,96(sp)
    80005404:	0100                	addi	s0,sp,128
    80005406:	892a                	mv	s2,a0
    80005408:	e40c                	sd	a1,8(s0)
    8000540a:	e810                	sd	a2,16(s0)
    8000540c:	ec14                	sd	a3,24(s0)
    8000540e:	f018                	sd	a4,32(s0)
    80005410:	f41c                	sd	a5,40(s0)
    80005412:	03043823          	sd	a6,48(s0)
    80005416:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    8000541a:	00002797          	auipc	a5,0x2
    8000541e:	4667a783          	lw	a5,1126(a5) # 80007880 <panicking>
    80005422:	cf9d                	beqz	a5,80005460 <printf+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80005424:	00840793          	addi	a5,s0,8
    80005428:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000542c:	00094503          	lbu	a0,0(s2)
    80005430:	22050663          	beqz	a0,8000565c <printf+0x260>
    80005434:	f4a6                	sd	s1,104(sp)
    80005436:	ecce                	sd	s3,88(sp)
    80005438:	e8d2                	sd	s4,80(sp)
    8000543a:	e4d6                	sd	s5,72(sp)
    8000543c:	e0da                	sd	s6,64(sp)
    8000543e:	fc5e                	sd	s7,56(sp)
    80005440:	f862                	sd	s8,48(sp)
    80005442:	f06a                	sd	s10,32(sp)
    80005444:	ec6e                	sd	s11,24(sp)
    80005446:	4a01                	li	s4,0
    if(cx != '%'){
    80005448:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    8000544c:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80005450:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    80005454:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    80005458:	4b29                	li	s6,10
    if(c0 == 'd'){
    8000545a:	06400b93          	li	s7,100
    8000545e:	a015                	j	80005482 <printf+0x86>
    acquire(&pr.lock);
    80005460:	0001e517          	auipc	a0,0x1e
    80005464:	90850513          	addi	a0,a0,-1784 # 80022d68 <pr>
    80005468:	580000ef          	jal	800059e8 <acquire>
    8000546c:	bf65                	j	80005424 <printf+0x28>
      consputc(cx);
    8000546e:	d0fff0ef          	jal	8000517c <consputc>
      continue;
    80005472:	84d2                	mv	s1,s4
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80005474:	2485                	addiw	s1,s1,1
    80005476:	8a26                	mv	s4,s1
    80005478:	94ca                	add	s1,s1,s2
    8000547a:	0004c503          	lbu	a0,0(s1)
    8000547e:	1c050663          	beqz	a0,8000564a <printf+0x24e>
    if(cx != '%'){
    80005482:	ff3516e3          	bne	a0,s3,8000546e <printf+0x72>
    i++;
    80005486:	001a079b          	addiw	a5,s4,1
    8000548a:	84be                	mv	s1,a5
    c0 = fmt[i+0] & 0xff;
    8000548c:	00f90733          	add	a4,s2,a5
    80005490:	00074a83          	lbu	s5,0(a4)
    if(c0) c1 = fmt[i+1] & 0xff;
    80005494:	200a8963          	beqz	s5,800056a6 <printf+0x2aa>
    80005498:	00174683          	lbu	a3,1(a4)
    if(c1) c2 = fmt[i+2] & 0xff;
    8000549c:	1e068c63          	beqz	a3,80005694 <printf+0x298>
    if(c0 == 'd'){
    800054a0:	037a8863          	beq	s5,s7,800054d0 <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    800054a4:	f94a8713          	addi	a4,s5,-108
    800054a8:	00173713          	seqz	a4,a4
    800054ac:	f9c68613          	addi	a2,a3,-100
    800054b0:	ee05                	bnez	a2,800054e8 <printf+0xec>
    800054b2:	cb1d                	beqz	a4,800054e8 <printf+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    800054b4:	f8843783          	ld	a5,-120(s0)
    800054b8:	00878713          	addi	a4,a5,8
    800054bc:	f8e43423          	sd	a4,-120(s0)
    800054c0:	4605                	li	a2,1
    800054c2:	85da                	mv	a1,s6
    800054c4:	6388                	ld	a0,0(a5)
    800054c6:	ea1ff0ef          	jal	80005366 <printint>
      i += 1;
    800054ca:	002a049b          	addiw	s1,s4,2
    800054ce:	b75d                	j	80005474 <printf+0x78>
      printint(va_arg(ap, int), 10, 1);
    800054d0:	f8843783          	ld	a5,-120(s0)
    800054d4:	00878713          	addi	a4,a5,8
    800054d8:	f8e43423          	sd	a4,-120(s0)
    800054dc:	4605                	li	a2,1
    800054de:	85da                	mv	a1,s6
    800054e0:	4388                	lw	a0,0(a5)
    800054e2:	e85ff0ef          	jal	80005366 <printint>
    800054e6:	b779                	j	80005474 <printf+0x78>
    if(c1) c2 = fmt[i+2] & 0xff;
    800054e8:	97ca                	add	a5,a5,s2
    800054ea:	8636                	mv	a2,a3
    800054ec:	0027c683          	lbu	a3,2(a5)
    800054f0:	a2c9                	j	800056b2 <printf+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    800054f2:	f8843783          	ld	a5,-120(s0)
    800054f6:	00878713          	addi	a4,a5,8
    800054fa:	f8e43423          	sd	a4,-120(s0)
    800054fe:	4605                	li	a2,1
    80005500:	45a9                	li	a1,10
    80005502:	6388                	ld	a0,0(a5)
    80005504:	e63ff0ef          	jal	80005366 <printint>
      i += 2;
    80005508:	003a049b          	addiw	s1,s4,3
    8000550c:	b7a5                	j	80005474 <printf+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    8000550e:	f8843783          	ld	a5,-120(s0)
    80005512:	00878713          	addi	a4,a5,8
    80005516:	f8e43423          	sd	a4,-120(s0)
    8000551a:	4601                	li	a2,0
    8000551c:	85da                	mv	a1,s6
    8000551e:	0007e503          	lwu	a0,0(a5)
    80005522:	e45ff0ef          	jal	80005366 <printint>
    80005526:	b7b9                	j	80005474 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80005528:	f8843783          	ld	a5,-120(s0)
    8000552c:	00878713          	addi	a4,a5,8
    80005530:	f8e43423          	sd	a4,-120(s0)
    80005534:	4601                	li	a2,0
    80005536:	85da                	mv	a1,s6
    80005538:	6388                	ld	a0,0(a5)
    8000553a:	e2dff0ef          	jal	80005366 <printint>
      i += 1;
    8000553e:	002a049b          	addiw	s1,s4,2
    80005542:	bf0d                	j	80005474 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80005544:	f8843783          	ld	a5,-120(s0)
    80005548:	00878713          	addi	a4,a5,8
    8000554c:	f8e43423          	sd	a4,-120(s0)
    80005550:	4601                	li	a2,0
    80005552:	45a9                	li	a1,10
    80005554:	6388                	ld	a0,0(a5)
    80005556:	e11ff0ef          	jal	80005366 <printint>
      i += 2;
    8000555a:	003a049b          	addiw	s1,s4,3
    8000555e:	bf19                	j	80005474 <printf+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    80005560:	f8843783          	ld	a5,-120(s0)
    80005564:	00878713          	addi	a4,a5,8
    80005568:	f8e43423          	sd	a4,-120(s0)
    8000556c:	4601                	li	a2,0
    8000556e:	45c1                	li	a1,16
    80005570:	0007e503          	lwu	a0,0(a5)
    80005574:	df3ff0ef          	jal	80005366 <printint>
    80005578:	bdf5                	j	80005474 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    8000557a:	f8843783          	ld	a5,-120(s0)
    8000557e:	00878713          	addi	a4,a5,8
    80005582:	f8e43423          	sd	a4,-120(s0)
    80005586:	45c1                	li	a1,16
    80005588:	6388                	ld	a0,0(a5)
    8000558a:	dddff0ef          	jal	80005366 <printint>
      i += 1;
    8000558e:	002a049b          	addiw	s1,s4,2
    80005592:	b5cd                	j	80005474 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80005594:	f8843783          	ld	a5,-120(s0)
    80005598:	00878713          	addi	a4,a5,8
    8000559c:	f8e43423          	sd	a4,-120(s0)
    800055a0:	4601                	li	a2,0
    800055a2:	45c1                	li	a1,16
    800055a4:	6388                	ld	a0,0(a5)
    800055a6:	dc1ff0ef          	jal	80005366 <printint>
      i += 2;
    800055aa:	003a049b          	addiw	s1,s4,3
    800055ae:	b5d9                	j	80005474 <printf+0x78>
    800055b0:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800055b2:	f8843783          	ld	a5,-120(s0)
    800055b6:	00878713          	addi	a4,a5,8
    800055ba:	f8e43423          	sd	a4,-120(s0)
    800055be:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    800055c2:	03000513          	li	a0,48
    800055c6:	bb7ff0ef          	jal	8000517c <consputc>
  consputc('x');
    800055ca:	07800513          	li	a0,120
    800055ce:	bafff0ef          	jal	8000517c <consputc>
    800055d2:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800055d4:	00002c97          	auipc	s9,0x2
    800055d8:	25cc8c93          	addi	s9,s9,604 # 80007830 <digits>
    800055dc:	03cad793          	srli	a5,s5,0x3c
    800055e0:	97e6                	add	a5,a5,s9
    800055e2:	0007c503          	lbu	a0,0(a5)
    800055e6:	b97ff0ef          	jal	8000517c <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800055ea:	0a92                	slli	s5,s5,0x4
    800055ec:	3a7d                	addiw	s4,s4,-1
    800055ee:	fe0a17e3          	bnez	s4,800055dc <printf+0x1e0>
    800055f2:	7ca2                	ld	s9,40(sp)
    800055f4:	b541                	j	80005474 <printf+0x78>
    } else if(c0 == 'c'){
      consputc(va_arg(ap, uint));
    800055f6:	f8843783          	ld	a5,-120(s0)
    800055fa:	00878713          	addi	a4,a5,8
    800055fe:	f8e43423          	sd	a4,-120(s0)
    80005602:	4388                	lw	a0,0(a5)
    80005604:	b79ff0ef          	jal	8000517c <consputc>
    80005608:	b5b5                	j	80005474 <printf+0x78>
    } else if(c0 == 's'){
      if((s = va_arg(ap, char*)) == 0)
    8000560a:	f8843783          	ld	a5,-120(s0)
    8000560e:	00878713          	addi	a4,a5,8
    80005612:	f8e43423          	sd	a4,-120(s0)
    80005616:	0007ba03          	ld	s4,0(a5)
    8000561a:	000a0d63          	beqz	s4,80005634 <printf+0x238>
        s = "(null)";
      for(; *s; s++)
    8000561e:	000a4503          	lbu	a0,0(s4)
    80005622:	e40509e3          	beqz	a0,80005474 <printf+0x78>
        consputc(*s);
    80005626:	b57ff0ef          	jal	8000517c <consputc>
      for(; *s; s++)
    8000562a:	0a05                	addi	s4,s4,1
    8000562c:	000a4503          	lbu	a0,0(s4)
    80005630:	f97d                	bnez	a0,80005626 <printf+0x22a>
    80005632:	b589                	j	80005474 <printf+0x78>
        s = "(null)";
    80005634:	00002a17          	auipc	s4,0x2
    80005638:	09ca0a13          	addi	s4,s4,156 # 800076d0 <etext+0x6d0>
      for(; *s; s++)
    8000563c:	02800513          	li	a0,40
    80005640:	b7dd                	j	80005626 <printf+0x22a>
    } else if(c0 == '%'){
      consputc('%');
    80005642:	8556                	mv	a0,s5
    80005644:	b39ff0ef          	jal	8000517c <consputc>
    80005648:	b535                	j	80005474 <printf+0x78>
    8000564a:	74a6                	ld	s1,104(sp)
    8000564c:	69e6                	ld	s3,88(sp)
    8000564e:	6a46                	ld	s4,80(sp)
    80005650:	6aa6                	ld	s5,72(sp)
    80005652:	6b06                	ld	s6,64(sp)
    80005654:	7be2                	ld	s7,56(sp)
    80005656:	7c42                	ld	s8,48(sp)
    80005658:	7d02                	ld	s10,32(sp)
    8000565a:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    8000565c:	00002797          	auipc	a5,0x2
    80005660:	2247a783          	lw	a5,548(a5) # 80007880 <panicking>
    80005664:	c38d                	beqz	a5,80005686 <printf+0x28a>
    release(&pr.lock);

  return 0;
}
    80005666:	4501                	li	a0,0
    80005668:	70e6                	ld	ra,120(sp)
    8000566a:	7446                	ld	s0,112(sp)
    8000566c:	7906                	ld	s2,96(sp)
    8000566e:	6129                	addi	sp,sp,192
    80005670:	8082                	ret
    80005672:	74a6                	ld	s1,104(sp)
    80005674:	69e6                	ld	s3,88(sp)
    80005676:	6a46                	ld	s4,80(sp)
    80005678:	6aa6                	ld	s5,72(sp)
    8000567a:	6b06                	ld	s6,64(sp)
    8000567c:	7be2                	ld	s7,56(sp)
    8000567e:	7c42                	ld	s8,48(sp)
    80005680:	7d02                	ld	s10,32(sp)
    80005682:	6de2                	ld	s11,24(sp)
    80005684:	bfe1                	j	8000565c <printf+0x260>
    release(&pr.lock);
    80005686:	0001d517          	auipc	a0,0x1d
    8000568a:	6e250513          	addi	a0,a0,1762 # 80022d68 <pr>
    8000568e:	3ee000ef          	jal	80005a7c <release>
  return 0;
    80005692:	bfd1                	j	80005666 <printf+0x26a>
    if(c0 == 'd'){
    80005694:	e37a8ee3          	beq	s5,s7,800054d0 <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    80005698:	f94a8713          	addi	a4,s5,-108
    8000569c:	00173713          	seqz	a4,a4
    800056a0:	8636                	mv	a2,a3
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800056a2:	4781                	li	a5,0
    800056a4:	a00d                	j	800056c6 <printf+0x2ca>
    } else if(c0 == 'l' && c1 == 'd'){
    800056a6:	f94a8713          	addi	a4,s5,-108
    800056aa:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    800056ae:	8656                	mv	a2,s5
    800056b0:	86d6                	mv	a3,s5
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800056b2:	f9460793          	addi	a5,a2,-108
    800056b6:	0017b793          	seqz	a5,a5
    800056ba:	8ff9                	and	a5,a5,a4
    800056bc:	f9c68593          	addi	a1,a3,-100
    800056c0:	e199                	bnez	a1,800056c6 <printf+0x2ca>
    800056c2:	e20798e3          	bnez	a5,800054f2 <printf+0xf6>
    } else if(c0 == 'u'){
    800056c6:	e58a84e3          	beq	s5,s8,8000550e <printf+0x112>
    } else if(c0 == 'l' && c1 == 'u'){
    800056ca:	f8b60593          	addi	a1,a2,-117
    800056ce:	e199                	bnez	a1,800056d4 <printf+0x2d8>
    800056d0:	e4071ce3          	bnez	a4,80005528 <printf+0x12c>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    800056d4:	f8b68593          	addi	a1,a3,-117
    800056d8:	e199                	bnez	a1,800056de <printf+0x2e2>
    800056da:	e60795e3          	bnez	a5,80005544 <printf+0x148>
    } else if(c0 == 'x'){
    800056de:	e9aa81e3          	beq	s5,s10,80005560 <printf+0x164>
    } else if(c0 == 'l' && c1 == 'x'){
    800056e2:	f8860613          	addi	a2,a2,-120
    800056e6:	e219                	bnez	a2,800056ec <printf+0x2f0>
    800056e8:	e80719e3          	bnez	a4,8000557a <printf+0x17e>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    800056ec:	f8868693          	addi	a3,a3,-120
    800056f0:	e299                	bnez	a3,800056f6 <printf+0x2fa>
    800056f2:	ea0791e3          	bnez	a5,80005594 <printf+0x198>
    } else if(c0 == 'p'){
    800056f6:	ebba8de3          	beq	s5,s11,800055b0 <printf+0x1b4>
    } else if(c0 == 'c'){
    800056fa:	06300793          	li	a5,99
    800056fe:	eefa8ce3          	beq	s5,a5,800055f6 <printf+0x1fa>
    } else if(c0 == 's'){
    80005702:	07300793          	li	a5,115
    80005706:	f0fa82e3          	beq	s5,a5,8000560a <printf+0x20e>
    } else if(c0 == '%'){
    8000570a:	02500793          	li	a5,37
    8000570e:	f2fa8ae3          	beq	s5,a5,80005642 <printf+0x246>
    } else if(c0 == 0){
    80005712:	f60a80e3          	beqz	s5,80005672 <printf+0x276>
      consputc('%');
    80005716:	02500513          	li	a0,37
    8000571a:	a63ff0ef          	jal	8000517c <consputc>
      consputc(c0);
    8000571e:	8556                	mv	a0,s5
    80005720:	a5dff0ef          	jal	8000517c <consputc>
    80005724:	bb81                	j	80005474 <printf+0x78>

0000000080005726 <panic>:

void
panic(char *s)
{
    80005726:	1101                	addi	sp,sp,-32
    80005728:	ec06                	sd	ra,24(sp)
    8000572a:	e822                	sd	s0,16(sp)
    8000572c:	e426                	sd	s1,8(sp)
    8000572e:	e04a                	sd	s2,0(sp)
    80005730:	1000                	addi	s0,sp,32
    80005732:	892a                	mv	s2,a0
  panicking = 1;
    80005734:	4485                	li	s1,1
    80005736:	00002797          	auipc	a5,0x2
    8000573a:	1497a523          	sw	s1,330(a5) # 80007880 <panicking>
  printf("panic: ");
    8000573e:	00002517          	auipc	a0,0x2
    80005742:	f9a50513          	addi	a0,a0,-102 # 800076d8 <etext+0x6d8>
    80005746:	cb7ff0ef          	jal	800053fc <printf>
  printf("%s\n", s);
    8000574a:	85ca                	mv	a1,s2
    8000574c:	00002517          	auipc	a0,0x2
    80005750:	f9450513          	addi	a0,a0,-108 # 800076e0 <etext+0x6e0>
    80005754:	ca9ff0ef          	jal	800053fc <printf>
  panicked = 1; // freeze uart output from other CPUs
    80005758:	00002797          	auipc	a5,0x2
    8000575c:	1297a223          	sw	s1,292(a5) # 8000787c <panicked>
  for(;;)
    80005760:	a001                	j	80005760 <panic+0x3a>

0000000080005762 <printfinit>:
    ;
}

void
printfinit(void)
{
    80005762:	1141                	addi	sp,sp,-16
    80005764:	e406                	sd	ra,8(sp)
    80005766:	e022                	sd	s0,0(sp)
    80005768:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    8000576a:	00002597          	auipc	a1,0x2
    8000576e:	f7e58593          	addi	a1,a1,-130 # 800076e8 <etext+0x6e8>
    80005772:	0001d517          	auipc	a0,0x1d
    80005776:	5f650513          	addi	a0,a0,1526 # 80022d68 <pr>
    8000577a:	1e4000ef          	jal	8000595e <initlock>
}
    8000577e:	60a2                	ld	ra,8(sp)
    80005780:	6402                	ld	s0,0(sp)
    80005782:	0141                	addi	sp,sp,16
    80005784:	8082                	ret

0000000080005786 <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80005786:	1141                	addi	sp,sp,-16
    80005788:	e406                	sd	ra,8(sp)
    8000578a:	e022                	sd	s0,0(sp)
    8000578c:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    8000578e:	100007b7          	lui	a5,0x10000
    80005792:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80005796:	10000737          	lui	a4,0x10000
    8000579a:	f8000693          	li	a3,-128
    8000579e:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800057a2:	468d                	li	a3,3
    800057a4:	10000637          	lui	a2,0x10000
    800057a8:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800057ac:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800057b0:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800057b4:	8732                	mv	a4,a2
    800057b6:	461d                	li	a2,7
    800057b8:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800057bc:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    800057c0:	00002597          	auipc	a1,0x2
    800057c4:	f3058593          	addi	a1,a1,-208 # 800076f0 <etext+0x6f0>
    800057c8:	0001d517          	auipc	a0,0x1d
    800057cc:	5b850513          	addi	a0,a0,1464 # 80022d80 <tx_lock>
    800057d0:	18e000ef          	jal	8000595e <initlock>
}
    800057d4:	60a2                	ld	ra,8(sp)
    800057d6:	6402                	ld	s0,0(sp)
    800057d8:	0141                	addi	sp,sp,16
    800057da:	8082                	ret

00000000800057dc <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800057dc:	715d                	addi	sp,sp,-80
    800057de:	e486                	sd	ra,72(sp)
    800057e0:	e0a2                	sd	s0,64(sp)
    800057e2:	fc26                	sd	s1,56(sp)
    800057e4:	ec56                	sd	s5,24(sp)
    800057e6:	0880                	addi	s0,sp,80
    800057e8:	8aaa                	mv	s5,a0
    800057ea:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800057ec:	0001d517          	auipc	a0,0x1d
    800057f0:	59450513          	addi	a0,a0,1428 # 80022d80 <tx_lock>
    800057f4:	1f4000ef          	jal	800059e8 <acquire>

  int i = 0;
  while(i < n){ 
    800057f8:	06905063          	blez	s1,80005858 <uartwrite+0x7c>
    800057fc:	f84a                	sd	s2,48(sp)
    800057fe:	f44e                	sd	s3,40(sp)
    80005800:	f052                	sd	s4,32(sp)
    80005802:	e85a                	sd	s6,16(sp)
    80005804:	e45e                	sd	s7,8(sp)
    80005806:	8a56                	mv	s4,s5
    80005808:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    8000580a:	00002497          	auipc	s1,0x2
    8000580e:	07e48493          	addi	s1,s1,126 # 80007888 <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    80005812:	0001d997          	auipc	s3,0x1d
    80005816:	56e98993          	addi	s3,s3,1390 # 80022d80 <tx_lock>
    8000581a:	00002917          	auipc	s2,0x2
    8000581e:	06a90913          	addi	s2,s2,106 # 80007884 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    80005822:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    80005826:	4b05                	li	s6,1
    80005828:	a005                	j	80005848 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    8000582a:	85ce                	mv	a1,s3
    8000582c:	854a                	mv	a0,s2
    8000582e:	badfb0ef          	jal	800013da <sleep>
    while(tx_busy != 0){
    80005832:	409c                	lw	a5,0(s1)
    80005834:	fbfd                	bnez	a5,8000582a <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80005836:	000a4783          	lbu	a5,0(s4)
    8000583a:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000583e:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    80005842:	0a05                	addi	s4,s4,1
    80005844:	015a0563          	beq	s4,s5,8000584e <uartwrite+0x72>
    while(tx_busy != 0){
    80005848:	409c                	lw	a5,0(s1)
    8000584a:	f3e5                	bnez	a5,8000582a <uartwrite+0x4e>
    8000584c:	b7ed                	j	80005836 <uartwrite+0x5a>
    8000584e:	7942                	ld	s2,48(sp)
    80005850:	79a2                	ld	s3,40(sp)
    80005852:	7a02                	ld	s4,32(sp)
    80005854:	6b42                	ld	s6,16(sp)
    80005856:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80005858:	0001d517          	auipc	a0,0x1d
    8000585c:	52850513          	addi	a0,a0,1320 # 80022d80 <tx_lock>
    80005860:	21c000ef          	jal	80005a7c <release>
}
    80005864:	60a6                	ld	ra,72(sp)
    80005866:	6406                	ld	s0,64(sp)
    80005868:	74e2                	ld	s1,56(sp)
    8000586a:	6ae2                	ld	s5,24(sp)
    8000586c:	6161                	addi	sp,sp,80
    8000586e:	8082                	ret

0000000080005870 <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80005870:	1101                	addi	sp,sp,-32
    80005872:	ec06                	sd	ra,24(sp)
    80005874:	e822                	sd	s0,16(sp)
    80005876:	e426                	sd	s1,8(sp)
    80005878:	1000                	addi	s0,sp,32
    8000587a:	84aa                	mv	s1,a0
  if(panicking == 0)
    8000587c:	00002797          	auipc	a5,0x2
    80005880:	0047a783          	lw	a5,4(a5) # 80007880 <panicking>
    80005884:	cf95                	beqz	a5,800058c0 <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80005886:	00002797          	auipc	a5,0x2
    8000588a:	ff67a783          	lw	a5,-10(a5) # 8000787c <panicked>
    8000588e:	ef85                	bnez	a5,800058c6 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80005890:	10000737          	lui	a4,0x10000
    80005894:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80005896:	00074783          	lbu	a5,0(a4)
    8000589a:	0207f793          	andi	a5,a5,32
    8000589e:	dfe5                	beqz	a5,80005896 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    800058a0:	0ff4f513          	zext.b	a0,s1
    800058a4:	100007b7          	lui	a5,0x10000
    800058a8:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    800058ac:	00002797          	auipc	a5,0x2
    800058b0:	fd47a783          	lw	a5,-44(a5) # 80007880 <panicking>
    800058b4:	cb91                	beqz	a5,800058c8 <uartputc_sync+0x58>
    pop_off();
}
    800058b6:	60e2                	ld	ra,24(sp)
    800058b8:	6442                	ld	s0,16(sp)
    800058ba:	64a2                	ld	s1,8(sp)
    800058bc:	6105                	addi	sp,sp,32
    800058be:	8082                	ret
    push_off();
    800058c0:	0e4000ef          	jal	800059a4 <push_off>
    800058c4:	b7c9                	j	80005886 <uartputc_sync+0x16>
    for(;;)
    800058c6:	a001                	j	800058c6 <uartputc_sync+0x56>
    pop_off();
    800058c8:	164000ef          	jal	80005a2c <pop_off>
}
    800058cc:	b7ed                	j	800058b6 <uartputc_sync+0x46>

00000000800058ce <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800058ce:	1141                	addi	sp,sp,-16
    800058d0:	e406                	sd	ra,8(sp)
    800058d2:	e022                	sd	s0,0(sp)
    800058d4:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    800058d6:	100007b7          	lui	a5,0x10000
    800058da:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800058de:	8b85                	andi	a5,a5,1
    800058e0:	cb89                	beqz	a5,800058f2 <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    800058e2:	100007b7          	lui	a5,0x10000
    800058e6:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800058ea:	60a2                	ld	ra,8(sp)
    800058ec:	6402                	ld	s0,0(sp)
    800058ee:	0141                	addi	sp,sp,16
    800058f0:	8082                	ret
    return -1;
    800058f2:	557d                	li	a0,-1
    800058f4:	bfdd                	j	800058ea <uartgetc+0x1c>

00000000800058f6 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800058f6:	1101                	addi	sp,sp,-32
    800058f8:	ec06                	sd	ra,24(sp)
    800058fa:	e822                	sd	s0,16(sp)
    800058fc:	e426                	sd	s1,8(sp)
    800058fe:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    80005900:	100007b7          	lui	a5,0x10000
    80005904:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  acquire(&tx_lock);
    80005908:	0001d517          	auipc	a0,0x1d
    8000590c:	47850513          	addi	a0,a0,1144 # 80022d80 <tx_lock>
    80005910:	0d8000ef          	jal	800059e8 <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    80005914:	100007b7          	lui	a5,0x10000
    80005918:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    8000591c:	0207f793          	andi	a5,a5,32
    80005920:	ef99                	bnez	a5,8000593e <uartintr+0x48>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80005922:	0001d517          	auipc	a0,0x1d
    80005926:	45e50513          	addi	a0,a0,1118 # 80022d80 <tx_lock>
    8000592a:	152000ef          	jal	80005a7c <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    8000592e:	54fd                	li	s1,-1
    int c = uartgetc();
    80005930:	f9fff0ef          	jal	800058ce <uartgetc>
    if(c == -1)
    80005934:	02950063          	beq	a0,s1,80005954 <uartintr+0x5e>
      break;
    consoleintr(c);
    80005938:	877ff0ef          	jal	800051ae <consoleintr>
  while(1){
    8000593c:	bfd5                	j	80005930 <uartintr+0x3a>
    tx_busy = 0;
    8000593e:	00002797          	auipc	a5,0x2
    80005942:	f407a523          	sw	zero,-182(a5) # 80007888 <tx_busy>
    wakeup(&tx_chan);
    80005946:	00002517          	auipc	a0,0x2
    8000594a:	f3e50513          	addi	a0,a0,-194 # 80007884 <tx_chan>
    8000594e:	ad9fb0ef          	jal	80001426 <wakeup>
    80005952:	bfc1                	j	80005922 <uartintr+0x2c>
  }
}
    80005954:	60e2                	ld	ra,24(sp)
    80005956:	6442                	ld	s0,16(sp)
    80005958:	64a2                	ld	s1,8(sp)
    8000595a:	6105                	addi	sp,sp,32
    8000595c:	8082                	ret

000000008000595e <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    8000595e:	1141                	addi	sp,sp,-16
    80005960:	e406                	sd	ra,8(sp)
    80005962:	e022                	sd	s0,0(sp)
    80005964:	0800                	addi	s0,sp,16
  lk->name = name;
    80005966:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80005968:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    8000596c:	00053823          	sd	zero,16(a0)
}
    80005970:	60a2                	ld	ra,8(sp)
    80005972:	6402                	ld	s0,0(sp)
    80005974:	0141                	addi	sp,sp,16
    80005976:	8082                	ret

0000000080005978 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80005978:	411c                	lw	a5,0(a0)
    8000597a:	e399                	bnez	a5,80005980 <holding+0x8>
    8000597c:	4501                	li	a0,0
  return r;
}
    8000597e:	8082                	ret
{
    80005980:	1101                	addi	sp,sp,-32
    80005982:	ec06                	sd	ra,24(sp)
    80005984:	e822                	sd	s0,16(sp)
    80005986:	e426                	sd	s1,8(sp)
    80005988:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    8000598a:	691c                	ld	a5,16(a0)
    8000598c:	84be                	mv	s1,a5
    8000598e:	c16fb0ef          	jal	80000da4 <mycpu>
    80005992:	40a48533          	sub	a0,s1,a0
    80005996:	00153513          	seqz	a0,a0
}
    8000599a:	60e2                	ld	ra,24(sp)
    8000599c:	6442                	ld	s0,16(sp)
    8000599e:	64a2                	ld	s1,8(sp)
    800059a0:	6105                	addi	sp,sp,32
    800059a2:	8082                	ret

00000000800059a4 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    800059a4:	1101                	addi	sp,sp,-32
    800059a6:	ec06                	sd	ra,24(sp)
    800059a8:	e822                	sd	s0,16(sp)
    800059aa:	e426                	sd	s1,8(sp)
    800059ac:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800059ae:	100027f3          	csrr	a5,sstatus
    800059b2:	84be                	mv	s1,a5
    800059b4:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800059b8:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800059ba:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    800059be:	be6fb0ef          	jal	80000da4 <mycpu>
    800059c2:	5d3c                	lw	a5,120(a0)
    800059c4:	cb99                	beqz	a5,800059da <push_off+0x36>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    800059c6:	bdefb0ef          	jal	80000da4 <mycpu>
    800059ca:	5d3c                	lw	a5,120(a0)
    800059cc:	2785                	addiw	a5,a5,1
    800059ce:	dd3c                	sw	a5,120(a0)
}
    800059d0:	60e2                	ld	ra,24(sp)
    800059d2:	6442                	ld	s0,16(sp)
    800059d4:	64a2                	ld	s1,8(sp)
    800059d6:	6105                	addi	sp,sp,32
    800059d8:	8082                	ret
    mycpu()->intena = old;
    800059da:	bcafb0ef          	jal	80000da4 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    800059de:	0014d793          	srli	a5,s1,0x1
    800059e2:	8b85                	andi	a5,a5,1
    800059e4:	dd7c                	sw	a5,124(a0)
    800059e6:	b7c5                	j	800059c6 <push_off+0x22>

00000000800059e8 <acquire>:
{
    800059e8:	1101                	addi	sp,sp,-32
    800059ea:	ec06                	sd	ra,24(sp)
    800059ec:	e822                	sd	s0,16(sp)
    800059ee:	e426                	sd	s1,8(sp)
    800059f0:	1000                	addi	s0,sp,32
    800059f2:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    800059f4:	fb1ff0ef          	jal	800059a4 <push_off>
  if(holding(lk))
    800059f8:	8526                	mv	a0,s1
    800059fa:	f7fff0ef          	jal	80005978 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    800059fe:	4705                	li	a4,1
  if(holding(lk))
    80005a00:	e105                	bnez	a0,80005a20 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80005a02:	87ba                	mv	a5,a4
    80005a04:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80005a08:	2781                	sext.w	a5,a5
    80005a0a:	ffe5                	bnez	a5,80005a02 <acquire+0x1a>
  __sync_synchronize();
    80005a0c:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80005a10:	b94fb0ef          	jal	80000da4 <mycpu>
    80005a14:	e888                	sd	a0,16(s1)
}
    80005a16:	60e2                	ld	ra,24(sp)
    80005a18:	6442                	ld	s0,16(sp)
    80005a1a:	64a2                	ld	s1,8(sp)
    80005a1c:	6105                	addi	sp,sp,32
    80005a1e:	8082                	ret
    panic("acquire");
    80005a20:	00002517          	auipc	a0,0x2
    80005a24:	cd850513          	addi	a0,a0,-808 # 800076f8 <etext+0x6f8>
    80005a28:	cffff0ef          	jal	80005726 <panic>

0000000080005a2c <pop_off>:

void
pop_off(void)
{
    80005a2c:	1141                	addi	sp,sp,-16
    80005a2e:	e406                	sd	ra,8(sp)
    80005a30:	e022                	sd	s0,0(sp)
    80005a32:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80005a34:	b70fb0ef          	jal	80000da4 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80005a38:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80005a3c:	8b89                	andi	a5,a5,2
  if(intr_get())
    80005a3e:	e39d                	bnez	a5,80005a64 <pop_off+0x38>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80005a40:	5d3c                	lw	a5,120(a0)
    80005a42:	02f05763          	blez	a5,80005a70 <pop_off+0x44>
    panic("pop_off");
  c->noff -= 1;
    80005a46:	37fd                	addiw	a5,a5,-1
    80005a48:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80005a4a:	eb89                	bnez	a5,80005a5c <pop_off+0x30>
    80005a4c:	5d7c                	lw	a5,124(a0)
    80005a4e:	c799                	beqz	a5,80005a5c <pop_off+0x30>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80005a50:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80005a54:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80005a58:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80005a5c:	60a2                	ld	ra,8(sp)
    80005a5e:	6402                	ld	s0,0(sp)
    80005a60:	0141                	addi	sp,sp,16
    80005a62:	8082                	ret
    panic("pop_off - interruptible");
    80005a64:	00002517          	auipc	a0,0x2
    80005a68:	c9c50513          	addi	a0,a0,-868 # 80007700 <etext+0x700>
    80005a6c:	cbbff0ef          	jal	80005726 <panic>
    panic("pop_off");
    80005a70:	00002517          	auipc	a0,0x2
    80005a74:	ca850513          	addi	a0,a0,-856 # 80007718 <etext+0x718>
    80005a78:	cafff0ef          	jal	80005726 <panic>

0000000080005a7c <release>:
{
    80005a7c:	1101                	addi	sp,sp,-32
    80005a7e:	ec06                	sd	ra,24(sp)
    80005a80:	e822                	sd	s0,16(sp)
    80005a82:	e426                	sd	s1,8(sp)
    80005a84:	1000                	addi	s0,sp,32
    80005a86:	84aa                	mv	s1,a0
  if(!holding(lk))
    80005a88:	ef1ff0ef          	jal	80005978 <holding>
    80005a8c:	c105                	beqz	a0,80005aac <release+0x30>
  lk->cpu = 0;
    80005a8e:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80005a92:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80005a96:	0310000f          	fence	rw,w
    80005a9a:	0004a023          	sw	zero,0(s1)
  pop_off();
    80005a9e:	f8fff0ef          	jal	80005a2c <pop_off>
}
    80005aa2:	60e2                	ld	ra,24(sp)
    80005aa4:	6442                	ld	s0,16(sp)
    80005aa6:	64a2                	ld	s1,8(sp)
    80005aa8:	6105                	addi	sp,sp,32
    80005aaa:	8082                	ret
    panic("release");
    80005aac:	00002517          	auipc	a0,0x2
    80005ab0:	c7450513          	addi	a0,a0,-908 # 80007720 <etext+0x720>
    80005ab4:	c73ff0ef          	jal	80005726 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	slli	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
