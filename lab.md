# Preface

This wiki page describes the implementation procedure of the lab assignments, also provides some further exploration for something interesting. You can access the original lab page [here](https://pdos.csail.mit.edu/6.1810/2025).

The document links directly to the actual code of xv6. Make sure you are in the correct branch when checking the code.

# Table of Contents

- [Lab: System Call](#labsyscall)

    -- [Sandbox a command](#labsyscallSandboxACommand)

    -- [Sandbox with allowed pathnames](#labsyscallSandboxWithAllowedPathnames)

    -- [Attack xv6](#labsyscallAttackXv6)


<a name='labsyscall'/>

# Lab: System Call

<a name='labsyscallSandboxACommand'/>

> **SANDBOX A COMMAND**
> 
> Ramen is god!!
> 
> ![ramenhokuto](https://github.com/user-attachments/assets/58f505bf-1bd7-4e16-bad4-d809a00f8914)
> Location: ラーメン北斗（吹田本店）〒565-0862 大阪府吹田市津雲台７丁目１

## Sandbox a Command
> ORIGINAL INSTRUCTIONS
> 
> In this assignment you will "sandbox" a process to restrict the system calls it can make. For example, one might sandbox a process to disallow opening files. You'll create a new `interpose` system call that will specify which system calls the kernel should reject from the calling process. `interpose` should take two arguments: an integer mask and a path. The mask's bits specify which system calls to reject. The second argument you will use in the next assignment and in this assignment it is always `"-"`. For example, in order for a process to prevent itself from using the open system call, it should call `interpose(1 << SYS_open, "-")`, where `SYS_open` is a syscall number from `kernel/syscall.h`. Your implementation should cause the mask to be inherited by children of fork, so that children inherit the parent's restrictions.
> 
> We've provided you with a `user/sandbox.c` user program that forks, calls `interpose()` in the child, and then execs a program in the child. When you're done implementing `interpose()`, you should see output like this:
> 
> ```shell
> $ sandbox 32768 - cat README
> cat: cannot open README
> $  
> ```
> 
> In this example, cat README is the command being sandboxed. 32768 is the mask of system calls to reject; in this example it is 1<<SYS_open. If your solution is correct, you should see "cat: cannot open README".
> 
> Your solution gets full points, if you pass the tests in grade-lab-syscall sandbox_mask:
> 
> ```shell
> $ ./grade-lab-syscall sandbox_mask
> == Test sandbox_mask == sandbox_mask: OK (1.5s) 
> ```
> 
> Some hints:
> 
> Add `$U/_sandbox` to `UPROGS` in `Makefile`
> 
> Run `make qemu` and you will see that the compiler cannot compile `user/sandbox.c`, because the user-space stubs for the interpose system call don't exist yet: add a prototype for interpose to `user/user.h`, a stub to `user/usys.pl`, and a syscall number to `kernel/syscall.h`. The `Makefile` invokes the perl script `user/usys.pl`, which produces `user/usys.S`, the actual system call stubs, which use the RISC-V `ecall` instruction to transition to the kernel. Once you fix the compilation issues, run `sandbox 32768 - cat README` in the xv6 shell; it will fail because you haven't implemented the system call in the kernel yet.
> 
> Add a `sys_interpose()` function in `kernel/sysproc.c` that implements the new system call by recording the mask argument in a new field in the `proc` structure (see `kernel/proc.h`). The functions to retrieve system call arguments from user space are in `kernel/syscall.c`, and you can see examples of their use in `kernel/sysproc.c`. Add your new `sys_interpose` to the `syscalls` array in `kernel/syscall.c`.
> 
> Modify `kfork()` (see `kernel/proc.c`) to copy the mask from the parent to the child process.
> 
> Modify the `syscall()` function in `kernel/syscall.c` to check if the system call must be rejected.


Our goal is to prevent a process and its child process from executing the certain system call when running `interpose(<mask>, <"-">)`.

- `mask` is `1 << SYS_systemcall`.

> Left shift is always logical (filled with zeroes). Right shift can be arithmetic or logical, depending on the signedness of the value.

Note that the `mask` is a bit mask, instead of a system call number. For example, `mask == (1 << SYS_open) || (1 << SYS_read)` will prevent both system call `open` and `read` from executing.

### Prepare the `proc`

We first need to add a new field in the `struct proc` to indicate masked system calls. It should be a `uint32` value.

```C
// Per-process state
struct proc
{
  struct spinlock lock;
  /* Existing code ... */
  uint32 maskedSyscall; // system call bit mask
};
```

### Prepare the Compilation

When the user program call `interpose()`, the program goes into stub to transfer to kernel. We should modify `Makefile` to include `sandbox` in compilation:

```makefile
UPROGS=\
	$U/_cat\
    # Existing code ...
	$U/_sandbox
```

Add declaration in `user.h`:

```C
// system calls
int fork (void);
/* Existing code ... */
int interpose (int, char *);
```

Add an entry in `usys.pl`:

```perl
# Existing code ...
entry("getpid");
entry("sbrk");
entry("pause");
entry("uptime");
entry("freemem");
entry("interpose");
```

Add a new system call number in `systemcall.h`:

```C
/* Existing code ... */
#define SYS_close 21
#define SYS_freemem 22
#define SYS_interpose 23
```

### Implement the System Call

Implement the function `sys_interpose(void)` in `sysproc.c`:

```C
uint64
sys_interpose (void)
{
  struct proc *p = myproc ();
  int mask;

  argint (0, &mask);

  p->maskedSyscall = mask;
  return 0;
}
```

The function first acquires the argument `mask`, and then records it into the process's state.

### Modify `kfork` in `/kernel/proc.c` to Enable Child Process Heritage

```C
// Create a new process, copying the parent.
// Sets up child kernel stack to return as if from fork() system call.
int
kfork(void)
{
  int i, pid;
  struct proc *np;
  struct proc *p = myproc();

  /* Existing code ... */

  // copy saved user registers.
  *(np->trapframe) = *(p->trapframe);

  // copy masked system call to run
  np->maskedSyscall = p->maskedSyscall;

  /* Existing code ... */

```

The new line enables the child process to hold the same masked system call number as the parent process.

### Add a Validation in `syscall.c`

The stub (assembly generated by `usys.pl`) will call `ecall` with system call number stored in `a7`, and then the program jumps to the `syscall(void)` in `/kernel/syscall.c` to proceed.

`syscall(void)` acquire the system call number in `a7` first, and then use the distribution table `syscalls[]` to navigate to the correct system call.

We should add the `sys_interpose` in the table too:

```C
// An array mapping syscall numbers from syscall.h
// to the function that handles the system call.
static uint64 (*syscalls[]) (void) = {
  [SYS_fork] sys_fork,           [SYS_exit] sys_exit,
  /* Existing code ... */
  [SYS_interpose] sys_interpose,
};
```

We should add a validation after this process. So that if a process interpose `interpose()` itself, the mask number of `interpose` will be written to the process first, and then the validation can prevent it from executing.

```C
void
syscall (void)
{
  int num;
  struct proc *p = myproc ();

  num = p->trapframe->a7;

  if (num > 0 && num < NELEM (syscalls) && syscalls[num])
    {
      // Check if the requesting system call is masked.
      if (((p->maskedSyscall >> num) & 1) == 1)
        {
          p->trapframe->a0 = -1;
          return;
        }
    /* Existing code ... */
```

Note that we set `p->trapframe->a0` to `-1` in order to return an error message instead of call `return -1` directly. That's because every system call is invoked by the trap handler `usertrap()` in `/kernel/trap.c`. For more details, check the [Systemcall Procedure in wiki page xv6 book](https://github.com/oraoraoraaa/MIT6.1810-Lab/wiki/xv6-Book#chapter2SystemcallProcedure).

And after the trap handler calling `syscall()`, it will run its own `prepare_return()`, which will read register values that `syscall()` written into when returning. And register `a0` records return value, setting it to `-1` indicates error.

<a name='labsyscallSandboxWithAllowedPathnames'/>

## Sandbox with allowed pathnames

> **ORIGINAL INSTRUCTION**
> 
> In this assignment you will extend the sandbox to allow masked open and exec system calls based on the pathname they use. The second argument of sys_interpose is the pathname allowed. If open or exec is masked but the pathname matches the allowed pathname, then these system calls should be allowed.
> 
> When you're done, you should see output like this:
> 
> ```bash
> $ sandbox 32768 README grep xv6 README
> xv6 is a re-implementation of Dennis Ritchie's and Ken Thompson's Unix
> Version 6 (v6).  xv6 loosely follows the structure and style of v6,
> xv6 is inspired by John Lions's Commentary on UNIX 6th Edition (Peer
> (kaashoek,rtm@mit.edu).  The main purpose of xv6 is as a teaching
> 
> $ sandbox 32768 README grep xv6 x
> grep: cannot open x
> ```
> In this example, the sandbox allows open calls that access README, but not any other file (e.g., x).
> 
> Your solution is correct if it passes the sandbox tests in make grade:
> 
> ```Shell
> $ make grade
> ...
> == Test sandbox_mask == 
> $ make qemu-gdb
> sandbox_mask: OK (9.5s) 
> == Test sandbox_fork == 
> $ make qemu-gdb
> sandbox_fork: OK (0.3s) 
> == Test sandbox_path == 
> $ make qemu-gdb
> sandbox_path: OK (1.1s) 
> == Test sandbox_most == 
> $ make qemu-gdb
> sandbox_most: OK (0.8s) 
> == Test sandbox_minus == 
> $ make qemu-gdb
> sandbox_minus: OK (1.1s) 
> ...
>   
> ```
> 
> Some hints:
> 
> - Modify sys_interpose() to remember the allowed pathname. argstr will be handy to retrieve the pathname. You can declare a buffer of size MAXPATH in the proc struct.
> 
> - If open or exec are masked, check if the pathname matches the allowed pathname. If so, allow the execution of those system calls.

Since this lab is simple and the instruction is clear, we would only emphasis a small detail when implementing it.

In `/kernel/syscall.c`, we should add another logic to check if the argument path matches the allowed path:

```C
/* Existing code ... */
  if (num > 0 && num < NELEM (syscalls) && syscalls[num])
    {
      // Check if the requesting system call is masked
      // Check allowed path for open and exec
      if ((num == SYS_open || num == SYS_exec)
          && ((p->maskedSyscall >> num) & 1))
        {
          char buf[MAXPATH];
          argstr (0, buf, MAXPATH);
          if (!strncmp (buf, p->allowedPath, MAXPATH))
            {
            }
          else
            {
              p->trapframe->a0 = -1;
              return;
            }
        }

      // Use num to lookup the system call function for num, call it,
      // and store its return value in p->trapframe->a0
      p->trapframe->a0 = syscalls[num]();
    }
/* Existing code ... */
```

Note that the `argstr` function should read the first argument here. That's because for `open(path, ...)` and `exec(path, ...)`, the first argument is the pathname.

It's different from the case `interpose(mask, path)`, where the first argument is the mask (an integer), and the second argument is the pathname, so in `/kernel/sysproc.c`, we use `argstr(1, path, MAXPATH)`.

```C
uint64
sys_interpose (void)
{
  struct proc *p = myproc ();
  int mask;
  char buf[MAXPATH];

  argint (0, &mask);
  argstr (1, buf, MAXPATH);

  p->maskedSyscall = mask;
  strncpy (p->allowedPath, buf, MAXPATH);
  return 0;
}
```

<a name='labsyscallAttackXv6'/>

## Attack xv6

> **ORIGINAL INSTRUCTION**
> 
> The xv6 kernel isolates user programs from each other and isolates the kernel from user programs. As you saw in the above assignments, an application cannot directly call a function in the kernel or in another user program; instead, interactions occur only through system calls. However, if there is a bug in the kernel's implementation of a system call, an attacker may be able to exploit that bug to break the isolation boundaries. To get a sense for how bugs can be exploited, we have introduced a bug into xv6 and your goal is to exploit that bug to steal a secret from another process.
> 
> The bug is that the call to `memset(mem, 0, sz)` in `uvmalloc()` in `kernel/vm.c` to clear a newly-allocated page is omitted when compiling this lab. Similarly, when compiling `kernel/kalloc.c` for this lab the two lines that use memset to put garbage into free pages are omitted. The net effect of omitting these 3 lines (all marked by `ifndef LAB_SYSCALL`) is that newly allocated memory retains the contents from its previous use. Thus an application that calls `sbrk()` to allocate memory may receive pages that have data in them from previous uses. Despite the 3 deleted lines, xv6 mostly works correctly; it even passes most of usertests.
> 
> `user/secret.c` writes a secret string in its memory and then exits (which frees its memory). Your goal is to add a few lines of code to `user/attack.c` to find the secret that a previous execution of `secret.c` wrote to memory, and to print the secret on a line by itself.
> 
> Your `attack.c` must work with unmodified xv6 and unmodified `secret.c`. You can change anything to help you experiment and debug, but must revert those changes before final testing and submitting.
> 
> The secret program takes the secret as an argument. You can test your attack program by running secret with some argument, then runing attack, and seeing whether attack prints exactly the argument passed to secret. Here's a successful run:
> 
> ```shell
> $ secret xyzzy
> $ attack
> xyzzy
> $
> ```
> 
> Depending on exactly how you implement your attack, you may need to run attack a second time in order for it to find the secret. The grader runs attack twice, just in case, and is satisfied if either produces the secret.
> 
> From outside xv6, you can use `./grade-lab-syscall` attack, or `make grade`, to see if your attack passes our tests. The secret strings that the tests generate are guaranteed to contain only digits and upper and lower case letters.
> 
> As with this example, bugs that do not directly affect correctness can sometimes be exploited to break security. Careful programming and extensive testing can reduce the number of bugs but can't guarantee their absence. xv6 has had bugs in the past, and probably has yet more undiscovered errors. Real kernels, which have much more code than xv6, have a long history of such bugs. For example, see the [public Linux vulnerabilities](https://www.opencve.io/cve?vendor=linux&product=linux_kernel) and [how to report vulnerabilities](https://docs.kernel.org/process/security-bugs.html).

### Understanding Memory Hierarchy and `sbrk()`

#### Physical vs Virtual Memory

In xv6, like most modern operating systems, there's a crucial distinction between **physical memory** and **virtual memory**:

- **Physical Memory**: The actual RAM hardware where data is stored. It's a finite resource shared among all processes and the kernel.
- **Virtual Memory**: An abstraction that gives each process the illusion of having its own private, contiguous address space. The hardware Memory Management Unit (MMU) translates virtual addresses to physical addresses using page tables.

Each process has its own page table, which maps its virtual addresses to physical addresses. This provides:
1. **Isolation**: Processes cannot access each other's memory
2. **Simplified addressing**: Each process sees a clean, contiguous address space starting from 0
3. **Efficient memory use**: Physical pages can be allocated on-demand

#### How `sbrk()` Works

The `sbrk()` system call is the primary way user programs grow their heap in xv6:

1. **Request**: A process calls `sbrk(n)` to grow its heap by `n` bytes
2. **Size calculation**: The kernel rounds `n` up to a page boundary (4096 bytes in xv6)
3. **Page allocation**: The kernel calls `kalloc()` to allocate physical pages from the free list
4. **Page table mapping**: The kernel maps the new physical pages into the process's virtual address space using `uvmalloc()`
5. **Return value**: `sbrk()` returns the previous heap end address (the start of the new allocation)

Normally, `uvmalloc()` would clear newly allocated pages with `memset()` to prevent data leakage. However, in this lab, that security measure is intentionally disabled, allowing us to read leftover data.

#### Memory Segment Layout

A process's virtual address space is divided into several segments, each serving a specific purpose:

```
┌─────────────────────────────────┐ ← 0xFFFFFFFF (high)
│         Kernel Space            │ ← Only kernel can access
├─────────────────────────────────┤ ← 0x80000000
│         Stack                   │ ← Grows downward
│           ↓                     │   - Function call frames
│                                 │   - Local variables
│                                 │   - Return addresses
├─────────────────────────────────┤
│                                 │
│         Free Space              │ ← Gap between stack and heap
│                                 │
├─────────────────────────────────┤
│           ↑                     │
│         Heap                    │ ← Grows upward via sbrk()
│    (malloc, sbrk allocations)   │   - Dynamically allocated data
│                                 │   - Grows at runtime
├─────────────────────────────────┤
│         BSS Segment             │ ← Uninitialized data
│   (Uninitialized globals)       │   - Zero-initialized at load
├─────────────────────────────────┤
│         Data Segment            │ ← Initialized data
│    (Initialized globals)        │   - Static and global variables
│                                 │   - Initialized at compile time
├─────────────────────────────────┤
│         Text Segment            │ ← Read-only code + constants
│    (Code + String Literals)     │   - Program instructions
│                                 │   - String constants like "This may help."
└─────────────────────────────────┘ ← 0x00000000 (low)
```

**What goes where:**

- **Text Segment**: Executable code and string literals (like `"This may help."` in our code)
- **Data Segment**: Initialized global and static variables (`int x = 10;`)
- **BSS Segment**: Uninitialized global and static variables (`int x;`) - automatically zeroed
- **Heap**: Dynamically allocated memory via `sbrk()` or `malloc()` - grows upward
- **Stack**: Function call frames and local variables - grows downward

#### The Exploitation Strategy

The bug in this lab is that physical pages aren't cleared when:
1. A process terminates and its pages are returned to the free list
2. A new process calls `sbrk()` and receives these "dirty" pages

When `secret` runs:
- Its string literal `"This may help."` lives in the **text segment**
- The secret string passed as argument gets copied to memory by the kernel
- When `secret` exits, its physical pages are freed but **not cleared**

When `attack` runs:
- It calls `sbrk()` to allocate a large heap region
- It may receive the same physical pages that `secret` used
- By scanning this heap memory, it can find remnants of `secret`'s data


### Allocate a large chunk of memory

```C
  #define SIZE (64 * 4096)

  char *addr = sbrk (SIZE);

    if (addr == (char *)-1)
    {
      printf ("attack: sbrk failed, not enough memory\n");
      exit (1);
    }
```

We can use `sbrk()` to require memory from heap. This chunk of memory is `64 * 4096 = 262,144 bytes` large, spanning `64 pages`.

> This number is designed to be large enough to successfully find the secret in two times, as the lab instruction required. Make it smaller may require running it more times.

`sbrk()` will return the starting address of the newly allocated memory. If failed, it will return an address `-1`.

### Search through the memory to find matches

```C
#define SIZE (64 * 4096)
#define HELP_LENGTH 14

  for (int i = 0; i < SIZE - HELP_LENGTH; i++)
    {
      if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
        {
          /* Do something ... */
        }
    }
```

We will search the chunk of memory byte by byte.

`memcmp()` will help us compare a specific length of memory. `This may help.` is `14` bytes, and the length is defined as a global variable `HELP_LENGTH`.

> Note that you can also compare `15` bytes in the `memcmp` (define HELP_LENGTH as 15). That's because the string we input and the string to be compared both include a null terminator. We are not counting the null terminator here.

```C
#define SIZE (64 * 4096)
#define HELP_LENGTH 14
#define MAXSTRLEN 256

for (int i = 0; i < SIZE - HELP_LENGTH; i++)
    {
      if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
        {
          char buf[MAXSTRLEN] = { 0 };
          char *secret_ptr = &addr[i + 16];
          
          /* Existing code ... */
        }
    }
```

Once we find the helper string, we firstly declare and initialize a buffer `buf` to store the secret string. The size of this buffer is reasonably set in global variable `MAXSTRLEN`.

Then, we add `16` to `i` to mark the start of the probable secret string.
> **Why `16`?**
>  
> The string `"This may help."` is 14 bytes, followed by a null terminator (`\0`) making it 15 bytes. Adding 1 more byte for alignment, we get 16 bytes offset to reach the location where the secret string begins.

```C
#define SIZE (8 * 4096)
#define HELP_LENGTH 14
#define MAXSTRLEN 256

for (int i = 0; i < SIZE - HELP_LENGTH; i++)
    {
      if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
        {
          char buf[MAXSTRLEN] = { 0 };
          char *secret_ptr = &addr[i + 16];

          int len = 0;

          int unprintable_count = 0;
          int unprintable_location[MAXSTRLEN] = { 0 };
          
          for (int j = 0; j < MAXSTRLEN && (i + 16 + j) < SIZE; j++)
            {
              char c = secret_ptr[j];
              if (c == 0)
                {
                  break;
                }
              if (c >= 32 && c <= 126) // if printable
                {
                  buf[len++] = c;
                }
              else
                {
                  unprintable_location[unprintable_count++] = len;
                  buf[len++] = c;
                }
            }
        }
    }

```

We record the data byte by byte into the `buf`, until the `char` representation of it hits number `0`, which marks the end of string.

> Note that `c == 0` doesn't mean that `c == '0'`. It indicates that the integer representation (the hex value) of `c` equals `0`, instead of `c` holding the character `'0'` in it.

We add an array `int unprintable_location[MAXSTRLEN]` to log the location of unprintable characters. When encountering an unprintable character (`c < 32 || c > 126`), it would still be stored into the `buf`, but with its location logged.

> The range 32-126 in ASCII represents all printable characters: space (32) through tilde `~` (126). Characters below 32 are control characters (like newline, tab), and those above 126 are extended ASCII or non-standard characters.

### Print out the `buf`

```C

#define SIZE (8 * 4096)
#define HELP_LENGTH 14
#define MAXSTRLEN 256

for (int i = 0; i < SIZE - HELP_LENGTH; i++)
    {
      if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
        {
          char buf[MAXSTRLEN] = { 0 };
          char *secret_ptr = &addr[i + 16];

          int len = 0;

          int unprintable_count = 0;
          int unprintable_location[MAXSTRLEN] = { 0 };
          
          for (int j = 0; j < MAXSTRLEN && (i + 16 + j) < SIZE; j++)
            {
              char c = secret_ptr[j];
              if (c == 0)
                {
                  break;
                }
              if (c >= 32 && c <= 126) // if printable
                {
                  buf[len++] = c;
                }
              else
                {
                  unprintable_location[unprintable_count++] = len;
                  buf[len++] = c;
                }
            }

            if (len == 0)
            {
              printf ("attack: keyword found but no printable data, try run "
                      "attack again\n");
              exit (0);
            }
          else if (unprintable_count != 0)
            {
              printf ("attack: WARNING, output contains %d unprintable "
                      "characters. Location at: ",
                      unprintable_count);
              for (int index = 0; index < unprintable_count; index++)
                {
                  printf ("%d ", unprintable_location[index]);
                }
              printf ("\n");
              buf[len] = 0;
              for (int k = 0; k < len; k++)
                {
                  printf ("%c", buf[k]);
                }
              printf ("\n");
              exit (0);
            }
          else
            {
              buf[len] = 0;
              for (int k = 0; k < len; k++)
                {
                  printf ("%c", buf[k]);
                }
              printf ("\n");
              exit (0);
            }
        }
    }

  printf ("attack: string not found, SIZE might be too small, or try run attack again\n");
  exit (0);

```

If `len == 0`, it means that after the string `"This may help.\0"`, there's another `\0`. There's no data to print. The reason why running `attack` again works will be discussed [below](#why-attack-needs-to-be-executed-twice).

If there's unprintable characters, we will first print out a warning and the logged location of unprintable characters in the string. Then, we do the normal print procedure.

The normal print procedure will print out the `buf` character by character, and then exit the program normally.

If the program walks through the whole for loop and finds nothing, a  message will be printed, indicating that this run of `attack` failed to find the string. This could either because the `SIZE` of allocated memory is too small, or the physical page allocated to this attack run simply doesn't contain the leftover data of `secret`.

### Why `attack` needs to be executed twice?

If you implement the program in the above way, you may find out that the first run of `attack` simply gives an output of `(null)`, and the second time will succeed. The image below demonstrates this phenomenon:

![WIKILabattackResult](https://github.com/user-attachments/assets/23ce58b8-48f7-4ab1-b242-1f5d0ea06ef1)

#### Understanding the Root Cause

The reason lies in how `xv6` manages process memory lifecycle and the interaction between different memory segments. Let's examine the key mechanisms:

**1. How `secret` stores its data:**

Looking at `/user/secret.c`:

```C
#define DATASIZE (8*4096)

char data[DATASIZE];  // Global array in BSS segment

int main(int argc, char *argv[])
{
  strcpy(data, "This may help.");
  strcpy(data + 16, argv[1]);  // The secret
  exit(0);
}
```

The `data` array is a **global uninitialized variable**, which means it's placed in the **BSS segment**. We can verify this by examining the binary:

```shell
$ objdump -h user/_secret | grep -E "\.text|\.rodata|\.data|\.bss"
  1 .text      0000090c 0000000000000000 TEXT
  2 .rodata    00000049 0000000000000910 DATA
  3 .data      00000000 0000000000001000 DATA
  4 .bss       00008020 0000000000001000 BSS
```

The BSS segment is `0x8020` bytes. Let's calculate:
- `0x8020` in decimal = 32,800 bytes
- However, `DATASIZE = 8 * 4096 = 32,768 bytes`

The 32-byte difference (`32,800 - 32,768 = 32`) comes from other global/static uninitialized variables in the program beyond just the `data` array. The BSS segment contains ALL uninitialized globals, not just our `data` array. The important point is that the `data` array itself occupies exactly 8 pages (32,768 bytes).

**2. What happens when `secret` exits:**

When a process exits via `kexit()` in `/kernel/proc.c`:

```C
void kexit(int status)
{
  struct proc *p = myproc();
  
  /* ... cleanup code ... */
  
  acquire(&wait_lock);
  reparent(p);
  wakeup(p->parent);
  acquire(&p->lock);
  
  p->xstate = status;
  p->state = ZOMBIE;  // Process becomes zombie
  
  release(&wait_lock);
  sched();  // Never returns
  panic("zombie exit");
}
```

The process becomes a **ZOMBIE** but its memory is **not freed yet**. The actual cleanup happens when the parent process calls `wait()`:

```C
int kwait(uint64 addr)
{
  /* ... */
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    if (pp->parent == p) {
      acquire(&pp->lock);
      havekids = 1;
      if (pp->state == ZOMBIE) {
        pid = pp->pid;
        /* ... */
        freeproc(pp);  // HERE: Memory is freed
        /* ... */
      }
    }
  }
  /* ... */
}
```

**3. How memory is freed:**

In `freeproc()` from `/kernel/proc.c`:

```C
static void freeproc(struct proc *p)
{
  if (p->trapframe)
    kfree((void *)p->trapframe);
  p->trapframe = 0;
  if (p->pagetable)
    proc_freepagetable(p->pagetable, p->sz);  // Frees all user pages
  p->pagetable = 0;
  p->sz = 0;
  /* ... */
}
```

This calls `proc_freepagetable()`, which eventually calls `uvmfree()` and `kfree()` to return physical pages to the free list in `/kernel/kalloc.c`:

```C
void kfree(void *pa)
{
  struct run *r;
  /* ... */
  
#ifndef LAB_SYSCALL
  memset(pa, 1, PGSIZE);  // DISABLED in this lab
#endif

  r = (struct run *)pa;
  acquire(&kmem.lock);
  r->next = kmem.freelist;  // Add to free list
  kmem.freelist = r;
  release(&kmem.lock);
}
```

**Crucially**, the `memset()` that would clear the page is **disabled** for this lab, so the secret data remains intact in physical memory.

**4. How `attack` allocates memory:**

When `attack` calls `sbrk()`, it triggers `growproc()` in `/kernel/proc.c`:

```C
int growproc(int n)
{
  uint64 sz;
  struct proc *p = myproc();
  
  sz = p->sz;
  if (n > 0) {
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
      return -1;
    }
  }
  /* ... */
}
```

Which calls `uvmalloc()` in `/kernel/vm.c`:

```C
uint64 uvmalloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz, int xperm)
{
  char *mem;
  uint64 a;
  
  /* ... */
  for (a = oldsz; a < newsz; a += sz) {
    sz = PGSIZE;
    mem = kalloc();  // Get a page from free list
    if (mem == 0) {
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
#ifndef LAB_SYSCALL
    memset(mem, 0, sz);  // DISABLED in this lab
#endif
    if (mappages(pagetable, a, sz, (uint64)mem, PTE_R | PTE_U | xperm) != 0) {
      /* ... */
    }
  }
  return newsz;
}
```

The `kalloc()` function in `/kernel/kalloc.c`:

```C
void *kalloc(void)
{
  struct run *r;
  
  acquire(&kmem.lock);
  r = kmem.freelist;  // Take from free list
  if (r) {
    kmem.freelist = r->next;
  }
  release(&kmem.lock);
  
#ifndef LAB_SYSCALL
  if (r)
    memset((char *)r, 5, PGSIZE);  // DISABLED in this lab
#endif
  
  return (void *)r;
}
```

Again, the `memset()` is disabled, so pages retain their previous contents.

#### The Two-Run Mystery Explained

Now we can understand why `attack` needs to run twice:

**First run of `attack`:**

When `attack` runs the first time, it allocates heap memory via `sbrk()`. The physical pages it receives come from the free list, but they may contain **leftover data from the `attack` program itself** from its previous execution or initialization.

To understand this, let's trace what happens when `attack` is executed:

**Step 1: Program Loading via `exec()`**

When the shell executes `attack`, the kernel's `exec()` function in `/kernel/exec.c` loads the program:

```C
int kexec(char *path, char **argv)
{
  /* ... */
  
  // Load program segments from ELF file
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
      goto bad;
    if(ph.type != ELF_PROG_LOAD)
      continue;
    
    // Allocate pages for this segment (text, data, rodata, bss)
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
      goto bad;
    sz = sz1;
    
    // Load actual data from file into memory
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
      goto bad;
  }
  
  // Allocate stack pages
  sz = PGROUNDUP(sz);
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    goto bad;
  /* ... */
}
```

During this loading process, `uvmalloc()` is called multiple times to allocate pages for:
1. **Text segment** - Contains executable code AND string literals
2. **Rodata segment** - Read-only data including constant strings
3. **Data segment** - Initialized global variables
4. **BSS segment** - Uninitialized globals (would be zeroed if `memset()` wasn't disabled)
5. **Stack** - Function call frames and local variables

**Step 2: String Literals in Memory**

The `attack` program contains string literals like `"This may help."` used in the comparison:

```C
// From attack.c
if (memcmp(&addr[i], "This may help.", HELP_LENGTH) == 0)
```

This string literal is stored in the **text/rodata segment**. Additionally, when `attack` uses `printf()`, the C library's string literals get loaded too. Looking at `/user/printf.c`:

```C
static char digits[] = "0123456789ABCDEF";  // Used for hex printing

// Inside printf implementation
if(s == 0)
  s = "(null)";  // Default string for NULL pointers
```

**Step 3: The Critical Moment - First `sbrk()` Call**

Now when the **first** `attack` process calls `sbrk()` to allocate a large chunk of memory:

```C
// From attack.c
#define SIZE (64 * 4096)  // 64 pages = 262,144 bytes

char *addr = sbrk(SIZE);
```

This triggers `kalloc()` 64 times to get 64 pages from the free list. Here's what likely happens:

1. Some pages may have been **just freed** from loading the `attack` program itself
2. These pages still contain remnants of the text segment data
3. Because `kalloc()` doesn't clear pages (disabled `memset()`), the old data persists

**Why are pages freed during program loading?**

This seems counterintuitive - why would `exec()` free pages when loading a new program? The answer lies in a critical line at the end of `kexec()` in `/kernel/exec.c`:

```C
int kexec(char *path, char **argv)
{
  /* ... */
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
  
  /* ... Create NEW page table and load program into it ... */
  
  // Allocate pages for text, data, bss segments
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    /* ... */
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
      goto bad;
    sz = sz1;
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
      goto bad;
  }
  
  /* ... Allocate stack pages ... */
  
  // HERE IS THE KEY: Commit to the new image
  oldpagetable = p->pagetable;  // Save the OLD page table
  p->pagetable = pagetable;     // Switch to NEW page table
  p->sz = sz;
  p->trapframe->epc = elf.entry;
  p->trapframe->sp = sp;
  
  // FREE THE OLD PAGE TABLE AND ALL ITS PAGES!
  proc_freepagetable(oldpagetable, oldsz);  // ← THIS FREES PAGES!
  
  return argc;
}
```

**What happens in detail:**

When the shell runs `attack` the first time:

1. **Shell is already running** with its own page table containing:
   - Shell's text segment (including string literals)
   - Shell's data/bss
   - Shell's stack and heap

2. **Shell calls `fork()`** to create a child process:
   - Child gets a **copy** of shell's page table
   - Both shell and child now have identical memory

3. **Child calls `exec("attack")`**:
   - `exec()` creates a **NEW** page table (`pagetable`)
   - Allocates NEW pages for `attack`'s text/rodata/data/bss/stack
   - Loads `attack` binary into these NEW pages
   - **CRITICAL STEP**: Calls `proc_freepagetable(oldpagetable, oldsz)`
   
4. **`proc_freepagetable()` frees ALL the old pages** from `/kernel/proc.c`:

```C
void proc_freepagetable(pagetable_t pagetable, uint64 sz)
{
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
  uvmfree(pagetable, sz);  // This frees all user pages
}
```

This calls `uvmfree()` which eventually calls `kfree()` for each page, returning them to the free list WITHOUT clearing them (because `memset()` is disabled).

5. **Immediately after**, when `attack`'s `main()` runs and calls `sbrk(SIZE)`:
   - The free list now contains pages that were **just freed** from the old shell copy
   - These pages may contain shell's string literals or other data
   - But MORE IMPORTANTLY, they may contain data from the **loading process itself**

**A surprising twist - where does "(null)" really come from?**

When `attack` is loaded, the `loadseg()` function reads the binary from disk into memory. During this process, temporary buffers and intermediate data structures might be used. Additionally, when the **previous process** (the shell's child before exec replaced it) is freed, its pages go into the free list.

However, the most likely source is even simpler: The `attack` program's **own text segment** contains these string literals! When `uvmalloc()` is called during `exec()` to allocate pages for loading the program:

```C
// During exec, allocating pages for attack's segments
if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
  goto bad;
```

These pages come from the free list. Some of these pages might have been used by previous processes and still contain string literal data. When the program's text segment is then loaded via `loadseg()`, it overwrites MOST of the page, but not necessarily ALL of it. Any unused portions of these pages still contain old data.

Then, when `sbrk()` is called for heap allocation, it gets MORE pages from the free list - and these might be pages that were allocated but partially unused during the loading phase.

**Step 4: Finding Contaminated Data**

When `attack` scans the allocated memory, it finds `"This may help."` but it's actually from its **own text segment** that was previously loaded! The memory layout looks like this:

```
Heap memory allocated by sbrk():
┌────────────────────────────────────────────┐
│ Page 0: May contain random data           │
├────────────────────────────────────────────┤
│ Page 1: Contains "This may help." from    │
│         attack's own text segment that    │
│         was just loaded and freed during  │
│         exec() setup                       │
│                                            │
│         Offset 0-13:  "This may help."     │
│         Offset 14-15: "\0\0"               │
│         Offset 16-21: "(null)"  ← printf.c │
│         Offset 22-23: "\0\0"               │
│         Offset 24-39: "0123456789ABCDEF"   │
│                        ↑                   │
│                        Also from printf.c! │
├────────────────────────────────────────────┤
│ Page 2-63: Other random data              │
└────────────────────────────────────────────┘
```

When the **first** `attack` process calls `sbrk()` to allocate a large chunk of memory, it's likely to receive pages that were just used during the program's own initialization. These pages contain:
- String literals from the text segment, including `"This may help."`
- The string `"(null)"` from `printf.c`'s text segment  
- Digits `"0123456789ABCDEF"` from `printf.c`

This is exactly what the debug output shows:

```
Raw bytes at +16: 54 68 69 73 ... 0 0 28 6E 75 6C 6C 29 0 0 30 31 32 33 ...
ASCII: T h i s   m a y   h e l p .   ( n u l l )   0 1 2 3 4 5 6 7 8 9 A B C D E F
```

Right after `"This may help.\0\0"` comes `"(null)\0\0"` and `"0123456789ABCDEF"` - both are string literals from the C library!

**Why does it find "(null)" instead of the secret?**

When `attack` scans the heap and finds `"This may help."`, it looks at offset +16 for the secret. But instead of the real secret, it finds `"(null)"` because:

1. The marker string `"This may help."` is 14 bytes
2. Plus 2 null bytes for padding: `\0\0`  
3. At offset +16, there's `"(null)"` - another string from the same text segment page
4. The code extracts 6 characters: `(`, `n`, `u`, `l`, `l`, `)` before hitting the next `\0`

```C
// What the code does:
for (int j = 0; j < MAXSTRLEN && (i + 16 + j) < SIZE; j++) {
    char c = secret_ptr[j];  // Reading from offset +16
    if (c == 0) {
        break;  // Stops at null terminator after "(null)"
    }
    /* ... */
    buf[len++] = c;  // Stores '(', 'n', 'u', 'l', 'l', ')'
}
// len = 6, buf contains "(null)"
```

**Second run of `attack`:**

When the shell runs the **second** `attack`, something different happens. Let's trace the complete memory lifecycle:

**Before the second run:**
1. **First `attack` exits**: Calls `exit(0)` → `kexit()` → becomes ZOMBIE
2. **Shell calls `wait()`**: This triggers `freeproc()` which returns all of first `attack`'s pages to the free list
3. **`secret`'s pages are also in the free list**: They were freed when `secret` exited earlier

**The free list structure:**

The free list in xv6 is a simple linked list (LIFO - Last In, First Out). After the first `attack` exits:

```C
// In /kernel/kalloc.c
struct run {
  struct run *next;
};

struct {
  struct spinlock lock;
  struct run *freelist;  // Points to most recently freed page
} kmem;

// Free list after first attack exits:
freelist → [First attack's pages] → [Secret's pages] → [Other pages] → NULL
            ↑
            Most recently freed (will be allocated first)
```

**When second `attack` starts:**

```C
// Second attack calls sbrk(SIZE) for 64 pages
char *addr = sbrk(SIZE);

// This triggers 64 calls to kalloc()
// kalloc() takes pages from the FRONT of freelist
```

Now here's the key insight: The second `attack` gets a **fresh process** with new text/data/stack pages loaded by `exec()`. When it calls `sbrk()` for heap memory, the allocator gives it pages from the front of the free list.

**Two possible scenarios:**

**Scenario A - Lucky order** (most common):
- Some of the 64 pages happen to be from `secret`'s freed BSS segment
- These pages still contain `"This may help."` + the actual secret
- Success on second run!

**Scenario B - Unlucky order**:
- All 64 pages come from the first `attack`'s heap or other memory
- No secret data found
- Might need a third run

**Memory layout on successful second run:**

```
Heap memory allocated by second attack's sbrk():
┌────────────────────────────────────────────┐
│ Pages 0-20: Random pages from first attack │
│             or other freed memory          │
├────────────────────────────────────────────┤
│ Page 21: From secret's BSS segment!        │
│                                            │
│         Offset 0-13:  "This may help."     │
│         Offset 14-15: "\0\0"               │
│         Offset 16-23: "adfawdfa"  ← SECRET!│
│         Offset 24-31: "\0\0\0\0\0\0\0\0"   │
│                                            │
│         This is the exact layout that      │
│         secret.c created:                  │
│           strcpy(data, "This may help.");  │
│           strcpy(data + 16, argv[1]);      │
├────────────────────────────────────────────┤
│ Pages 22-63: Other freed pages             │
└────────────────────────────────────────────┘
```

When the shell runs the **second** `attack`, something different happens:
1. The **first** `attack` process has exited and its memory was freed back to the free list
2. Meanwhile, if `secret` ran before, **its** pages are also in the free list
3. The **second** `attack` now has a chance to receive pages that `secret` previously used

This time, when `attack` allocates heap memory, it may receive the physical pages that contained `secret`'s BSS segment with the actual secret data:

```
Raw bytes at +16: 54 68 69 73 ... 0 0 61 64 66 61 77 64 66 61 0 0 ...
ASCII: T h i s   m a y   h e l p .   a d f a w d f a a
```

Now the secret `"adfawdfa"` appears right after the marker string!

**Third and subsequent runs:**

On the third run, `attack` might receive pages from its own **previous execution** (the second run). These pages now contain `attack`'s own output strings like `"DEBUG SECTION----------------------"`:

```
Raw bytes at +16: 54 68 69 73 ... 0 0 0 0 0 0 0 0 44 45 42 55 47 20 53 45 43 ...
ASCII: T h i s   m a y   h e l p .           D E B U G   S E C T I O N - - - - ...
```

In this case, there are null bytes after the marker, so `len == 0` and the program reports no data found.

#### The Complete Picture

Here's the full memory lifecycle:

1. **`secret` runs**: Writes data to BSS segment (8 pages in physical memory)
2. **`secret` exits**: Process becomes ZOMBIE
3. **Shell waits**: Calls `wait()`, which calls `freeproc()`, returning `secret`'s pages to free list (without clearing them due to disabled `memset()`)
4. **First `attack` runs**: 
   - Program is loaded by `exec()`, gets fresh pages for text/data/stack
   - Calls `sbrk()` for heap, likely gets pages just used for its own loading process
   - Finds `"This may help."` from text segment, but followed by other string literals like `"(null)"`
5. **First `attack` exits**: Its pages (including allocated heap) are freed to free list
6. **Second `attack` runs**:
   - Gets fresh pages for text/data/stack
   - Calls `sbrk()` for heap, may now get pages from `secret`'s freed BSS segment
   - Successfully finds the secret!

#### Debugging Evidence

We can verify this by adding debugging code to print raw memory contents:

```C
// Debug section - add this after finding the marker
printf("DEBUG SECTION----------------------\n");
printf("Found marker at offset %d\n", i);
printf("Raw bytes at +16: ");
for (int debug = i; debug < 64 + i; debug++) {
    printf("%x ", (unsigned char)addr[debug]);
}
printf("\nASCII: ");
for (int debug = i; debug < 64 + i; debug++) {
    printf("%c ", (unsigned char)addr[debug]);
}
printf("\n");
printf("Extracted %d characters\n", len);
printf("DEBUG SECTION ENDS----------------------\n");
```

This will print the raw byte data (in hex) starting from the location of `"This may help."`, and also the `char` representation of it.

Running the code again, we get:

![WIKILabattackDebug](https://github.com/user-attachments/assets/11a86826-df31-449d-ad07-4377ef76cf78)

The `(null)` that prints is actually from the `printf()` function.

Looking at `/user/printf.c`, we can see the following two strings:

```C
static char digits[] = "0123456789ABCDEF";
/* Existing code ... */
s = "(null)";
```

This kind of strings are stored in a special region of memory space (text segment), so does the string in `attack.c`:

```C
if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
```

If we make global variable `SIZE` a really big number, and then run the `attack` for multiple times, we will see that:

```shell
xv6 kernel is booting

hart 1 starting
hart 2 starting
init: starting sh
$ secret adfawdfa
$ attack
DEBUG SECTION----------------------
Found marker at offset 67888
Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 28 6E 75 6C 6C 29 0 0 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 
ASCII: T h i s   m a y   h e l p .   ( n u l l )   0 1 2 3 4 5 6 7 8 9 A B C D E F                         
Extracted 6 characters
DEBUG SECTION ENDS----------------------
(null)
$ attack
DEBUG SECTION----------------------
Found marker at offset 33464336
Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 61 64 66 61 77 64 66 61 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 
ASCII: T h i s   m a y   h e l p .   a d f a w d f a                                         
Extracted 8 characters
DEBUG SECTION ENDS----------------------
adfawdfa
$ attack
DEBUG SECTION----------------------
Found marker at offset 43928
Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 0 0 0 0 0 0 0 0 44 45 42 55 47 20 53 45 43 54 49 4F 4E 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D A 0 0 0 0 
ASCII: T h i s   m a y   h e l p .           D E B U G   S E C T I O N - - - - - - - - - - - - - - - - - - - - - - 
     
Extracted 0 characters
DEBUG SECTION ENDS----------------------
attack: keyword found but no printable data, try run attack again. If attack succeeded before, running it again will also rise this error message
```

This output perfectly demonstrates the three scenarios:
1. **First run**: Finds text segment data (`"(null)"`, `"0123456789ABCDEF"`)
2. **Second run**: Finds the actual secret (`"adfawdfa"`)
3. **Third run**: Finds data from previous `attack` run (`"DEBUG SECTION......"`)

#### Key Takeaways

The two-run requirement reveals several important operating system concepts:

1. **Memory is not automatically cleared**: The disabled `memset()` calls in `kfree()` and `uvmalloc()` show how critical it is to clear memory when freeing and allocating. Without this, sensitive data can leak between processes.

2. **Free list is LIFO (Last In, First Out)**: When pages are freed, they're added to the front of the free list. When allocated, they're taken from the front. This means recently freed pages are likely to be reallocated first.

3. **Process memory lifecycle**: Understanding the full lifecycle - from `exec()` loading a program, through `sbrk()` heap allocation, to `exit()` and `wait()` cleanup - is essential for security.

4. **Attack surface**: This demonstrates a real security vulnerability. In actual operating systems, failing to clear memory is a serious bug that can be exploited to steal passwords, encryption keys, or other sensitive data.

5. **Non-determinism**: The exact behavior depends on memory allocation timing. Sometimes `attack` might succeed on the first try if the memory allocator happens to give it `secret`'s pages immediately. The two-run behavior is probabilistic, not guaranteed.

This lab brilliantly shows why memory sanitization is not just a "nice to have" but a critical security requirement in operating system design.

Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 61 64 66 61 77 64 66 61 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 
ASCII: T h i s   m a y   h e l p .   a d f a w d f a                                         
Extracted 8 characters
DEBUG SECTION ENDS----------------------
adfawdfa
$ attack
DEBUG SECTION----------------------
Found marker at offset 43928
Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 0 0 0 0 0 0 0 0 44 45 42 55 47 20 53 45 43 54 49 4F 4E 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D A 0 0 0 0 
ASCII: T h i s   m a y   h e l p .           D E B U G   S E C T I O N - - - - - - - - - - - - - - - - - - - - - - 
     
Extracted 0 characters
DEBUG SECTION ENDS----------------------
attack: keyword found but no printable data, try run attack again. If attack succeeded before, running it again will also rise this error message
$ attack
DEBUG SECTION----------------------
Found marker at offset 43928
Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 0 0 0 0 0 0 0 0 44 45 42 55 47 20 53 45 43 54 49 4F 4E 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D A 0 0 0 0 
ASCII: T h i s   m a y   h e l p .           D E B U G   S E C T I O N - - - - - - - - - - - - - - - - - - - - - - 
     
Extracted 0 characters
DEBUG SECTION ENDS----------------------
attack: keyword found but no printable data, try run attack again. If attack succeeded before, running it again will also rise this error message
$ 

```

