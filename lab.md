# Preface

This wiki page describes the implementation procedure of the lab assignments, also provides some further exploration for something interesting. You can access the original lab page [here](https://pdos.csail.mit.edu/6.1810/2025).

The document links directly to the actual code of xv6. Make sure you are in the correct branch when checking the code.

# Table of Contents

- [Lab: System Call](#lab-system-call)

  -- [Sandbox a command](#sandbox-a-command)

  -- [Sandbox with allowed pathnames](#sandbox-with-allowed-pathnames)

  -- [Attack xv6](#attack-xv6)

- [Lab: Pagetable](#lab-pagetable)

  -- [Inspect a user-process page table](#inspect-a-user-process-page-table)

  -- [Speed up system calls](#speed-up-system-calls)

  -- [Print a page table](#print-a-page-table)

  -- [Use superpages](#use-superpages)

- [Lab: Traps](#lab-traps)

  -- [Backtrace](#backtrace)

- [Lab: Copy on Write Fork](#lab-copy-on-write-fork)

  -- [Implement Copy-on-Write Fork](#implement-copy-on-write-fork)

# Lab: System Call

## Sandbox a Command

> **SANDBOX A COMMAND**
>
> ![ramenhokuto](https://github.com/user-attachments/assets/58f505bf-1bd7-4e16-bad4-d809a00f8914)
>
> **ORIGINAL INSTRUCTIONS**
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

## Sandbox with allowed pathnames

> **SANDBOX WITH ALLOWED PATHNAMES**
>
> ![dormroom](https://github.com/user-attachments/assets/d665d863-1bbb-48a6-8351-3c1acc6dfa47)
>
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
>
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

## Attack xv6

> **ATTACK XV6**
>
> ![departurehall](https://github.com/user-attachments/assets/dbb06f52-1d89-4d62-92dd-b69374076919)
>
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

If the program walks through the whole for loop and finds nothing, a message will be printed, indicating that this run of `attack` failed to find the string. This could either because the `SIZE` of allocated memory is too small, or the physical page allocated to this attack run simply doesn't contain the leftover data of `secret`.

### Why `attack` needs to be executed twice?

If you implement the program in the above way, you may find out that the first run of `attack` simply gives an output of `(null)`, and the second time will succeed. The image below demonstrates this phenomenon:

![WIKILabattackResult](https://github.com/user-attachments/assets/23ce58b8-48f7-4ab1-b242-1f5d0ea06ef1)

To better understand this issue, we wrote the following debugging section in the code to print the raw data:

> **Debugging Evidence**
>
> ```C
> // Debug section - add this after finding the marker
> printf("DEBUG SECTION----------------------\n");
> printf("Found marker at offset %d\n", i);
> printf("Raw bytes at +16: ");
> for (int debug = i; debug < 64 + i; debug++) {
>     printf("%x ", (unsigned char)addr[debug]);
> }
> printf("\nASCII: ");
> for (int debug = i; debug < 64 + i; debug++) {
>     printf("%c ", (unsigned char)addr[debug]);
> }
> printf("\n");
> printf("Extracted %d characters\n", len);
> printf("DEBUG SECTION ENDS----------------------\n");
> ```
>
> This will print the raw byte data (in hex) starting from the location of `"This may help."`, and also the `char` representation of it.
>
> Running the code again, we get:
>
> ![WIKILabattackDebug](https://github.com/user-attachments/assets/11a86826-df31-449d-ad07-4377ef76cf78)
>
> The `(null)` that prints is actually from the `printf()` function.
>
> Looking at `/user/printf.c`, we can see the following two strings:
>
> ```C
> static char digits[] = "0123456789ABCDEF";
> /* Existing code ... */
> s = "(null)";
> ```
>
> This kind of strings are stored in a special region of memory space (text segment), so does the string in `attack.c`:
>
> ```C
> if (memcmp (&addr[i], "This may help.", HELP_LENGTH) == 0)
> ```
>
> If we make global variable `SIZE` a really big number, and then run the `attack` for multiple times, we will see that:
>
> ```shell
> xv6 kernel is booting
>
> hart 1 starting
> hart 2 starting
> init: starting sh
> $ secret adfawdfa
> $ attack
> DEBUG SECTION----------------------
> Found marker at offset 67888
> Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 28 6E 75 6C 6C 29 0 0 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
> ASCII: T h i s   m a y   h e l p .   ( n u l l )   0 1 2 3 4 5 6 7 8 9 A B C D E F
> Extracted 6 characters
> DEBUG SECTION ENDS----------------------
> (null)
> $ attack
> DEBUG SECTION----------------------
> Found marker at offset 33464336
> Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 61 64 66 61 77 64 66 61 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
> ASCII: T h i s   m a y   h e l p .   a d f a w d f a
> Extracted 8 characters
> DEBUG SECTION ENDS----------------------
> adfawdfa
> $ attack
> DEBUG SECTION----------------------
> Found marker at offset 43928
> Raw bytes at +16: 54 68 69 73 20 6D 61 79 20 68 65 6C 70 2E 0 0 0 0 0 0 0 0 0 0 44 45 42 55 47 20 53 45 43 54 49 4F 4E 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D 2D A 0 0 0 0
> ASCII: T h i s   m a y   h e l p .           D E B U G   S E C T I O N - - - - - - - - - - - - - - - - - - - - - -
>
> Extracted 0 characters
> DEBUG SECTION ENDS----------------------
> attack: keyword found but no printable data, try run attack again. If attack succeeded before, running it again will also rise this error message
> ```

The first run of `attack` usually lands on a page that only contains xv6's own helper strings, not the secret.

#### Helper page for `secret` is built

1. `secret.c` bakes the marker into the binary and copies the user-provided secret into its `data` buffer:

   ```c
   // user/secret.c
   strcpy(data, "This may help.");
   strcpy(data + 16, argv[1]);
   ```

2. The user-space runtime (`user/printf.c`) ships with utility strings like the hexadecimal digit table and the fallback for `%s` arguments that are `NULL`:

   ```c
   // user/printf.c
   static char digits[] = "0123456789ABCDEF";
   // ...
   if ((s = va_arg(ap, char*)) == 0)
     s = "(null)";
   ```

3. The linker script `user/user.ld` places every `.rodata` contribution together before any writable data. Because the combined literals are smaller than one page, they all live together:

```ld
.rodata : {
  . = ALIGN(16);
  *(.srodata .srodata.*)
  . = ALIGN(16);
  *(.rodata .rodata.*)
}
```

You can see the end result in `user/secret.sym`: `.rodata` starts at `0x910` and `.data` at `0x1000`, so the helper strings sit entirely within the first 4 KiB page of the program image.

```
0000000000000000 .text
0000000000000910 .rodata
0000000000001000 .data
0000000000001000 .bss
```

#### Run `secret` and exit, then run `attack` for the first time

When xv6 loads `secret`, `exec.c` allocates physical pages for each ELF program segment and copies the bytes in order:

```c
// kernel/exec.c
if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
  goto bad;
// ...
if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
  goto bad;
```

That first loadable segment covers both `.text` and `.rodata`, so the page containing the marker, `(null)`, and `digits[]` is allocated before the BSS page that eventually holds the copied secret.

When `secret` exits, `uvmunmap()` walks the address space from low to high virtual addresses, returning pages to the free list in the same order. Consequently, the next call to `sbrk()` (by `attack`) first reuses the stale `.rodata` page. The scan stops at the first marker it finds, so the first run prints the `(null)` fallback instead of the real secret.

#### Running `attack` a second time

Running `attack` a second time typically pulls in the next freed page—the one that held `data[16]`—so the loop now reads the actual secret bytes.

You can also design a more robust `attack` would keep scanning after the first marker and verify that the bytes that follow are printable. That avoids the double-run requirement while still exploiting the same allocator bug. Since you should know all the mechanism above beforehand, it's not really possible to consider all this stuff for the first version of code.

Either way, the key insight is that the uninitialised `.rodata` page is recycled first, so you often need another allocation (or a smarter scan) before you reach the page where `secret` stored the user-supplied string.

# Lab: Pagetable

## Inspect a user-process page table

> **INSPECT A USER-PROCESS PAGE TABLE**
>
> ![taipei_xiangshan](https://github.com/user-attachments/assets/2a64d495-65f4-4ba2-94cc-e48db0e55e2f)
>
> **ORIGINAL INSTRUCTIONS**
>
> To help you understand RISC-V page tables, your first task is to explain the page table for a user process.
>
> Run `make qemu` and run the user program `pgtbltest`. The `print_pgtbl` functions prints out the page-table entries for the first 10 and last 10 pages of the `pgtbltest` process using the pgpte system call that we added to xv6 for this lab. The output looks as follows:
>
> ```
> va 0 pte 0x21FCF45B pa 0x87F3D000 perm 0x5B
> va 1000 pte 0x21FCE85B pa 0x87F3A000 perm 0x5B
> ...
> va 0xFFFFD000 pte 0x0 pa 0x0 perm 0x0
> va 0xFFFFE000 pte 0x21FD80C7 pa 0x87F60000 perm 0xC7
> va 0xFFFFF000 pte 0x20001C4B pa 0x80007000 perm 0x4B
> ```
>
> For every page table entry in the `print_pgtbl` output, explain what it logically contains and what its permission bits are. Figure 3.4 in the xv6 book might be helpful, although note that the figure might have a slightly different set of pages than process that's being inspected here. Note that xv6 doesn't place the virtual pages consecutively in physical memory.

Flag information:

```C
#define PTE_V (1L << 0) // valid
#define PTE_R (1L << 1)
#define PTE_W (1L << 2)
#define PTE_X (1L << 3)
#define PTE_U (1L << 4) // user can access
```

Answer:

### `va` low to high (0x0 - 0x9000)

1. 0x0 and 0x1000

- Logical Meaning: Text section, storing actual instructions and strings.
- Permission: 0x5B - 00 0101 1011 (VR-XU)

2. 0x2000

- Logical Meaning: Data section, storing initialized global/static variables.
- Permission: 0x17 - 00 0001 0111 (VRW-U)

3. 0x3000

- Logical Meaning: Guard page that user program cannot access. Prevent user stack overflow.
- Permission: 0x7 - 00 0000 0111 (VRW--)

4. 0x4000

- Logical Meaning: User stack (1 page size).
- Permission: 0xD7 - 00 1101 0111 (VRW-U)

5. 0x5000 - 0x9000

- Logical Meaning: Heap (unmapped memory, doesn't exist for now)
- Permission: 0

### `va` high to low (0x3FFFFFF000 - 0x3FFFFF6000)

1. 0x3FFFFFF000

- Logical Meaning: Trampoline (1 page size)
- Permission: 0x4B - 00 0100 1011 (VR-X-)

2. 0x3FFFFFE000

- Logical Meaning: Trapframe (1 page size)
- Permission: 0xC7 - 00 1100 0111 (VRW--)

3. 0x3FFFFFD000 - 0x3FFFFF6000

- Logical Meaning: Unused (unmapped memory, doesn't exist for now)
- Permission: 0

## Speed up system calls

> **SPEED UP SYSTEM CALLS**
>
> ![air china](https://github.com/user-attachments/assets/91ced0d9-dd29-403c-8386-964ed379f80d)
>
> **ORIGINAL INSTRUCTIONS**
>
> Some operating systems (e.g., Linux) speed up certain system calls by sharing data in a read-only region between userspace and the kernel. This eliminates the need for kernel crossings when performing these system calls. To help you learn how to insert mappings into a page table, your task is to implement this optimization for the `getpid()` system call in xv6.
>
> When each process is created, map one read-only page at `USYSCALL` (a virtual address defined in `memlayout.h`). At the start of this page, store a struct `usyscall` (also defined in `memlayout.h`), and initialize it to store the PID of the current process. For this lab, `ugetpid()` has been provided on the userspace side and will automatically use the `USYSCALL` mapping. You will receive full credit for this part of the lab if the `ugetpid` test case passes when running `pgtbltest`.
>
> Some hints:
>
> - Choose permission bits that allow userspace to only read the page.
> - There are a few things that need to be done over the lifecycle of a new page. For inspiration, understand the trapframe handling in `kernel/proc.c`.
>
> Which other xv6 system call(s) could be made faster using this shared page? Explain how.

### Overview

Traditional system call will take the following procedure:

```
User Mode → Trap → Kernel Mode → Look up data → Return → User Mode
```

We need to optimize it using the shared space between kernel and user space, and user program can access it directly.

```
User Mode → Read from shared page → Continue
```

### Implementation Steps

#### Step 1: Verify Structure Definitions

**File: `kernel/memlayout.h`**

Ensure these definitions exist:

```c
#define USYSCALL (TRAPFRAME - PGSIZE)

struct usyscall {
  int pid;  // Process ID
};
```

The structure is simple: just contains the process ID.

The memory layout of user process address space now should look like this:

```
┌─────────────────────────────────────────────────────────────┐
│                    VIRTUAL ADDRESS SPACE                    │
│                         (0 - MAXVA)                         │
├─────────────────────────────────────────────────────────────┤
│  0xFFFFFFFFFFFFFFFF                                         │
│         ▲                                                   │
│         │                                                   │
│         │  [Invalid - Unused]                               │
│         │                                                   │
│  0x0000004000000000 (MAXVA = 2^38 = 256 GB)                 │
├─────────────────────────────────────────────────────────────┤
│  0x0000003FFFFFF000  ┌─────────────────────────────────┐    │
│                      │      TRAMPOLINE (4KB)           │    │
│                      │  - Trap entry/exit code         │    │
│                      │  - Permissions: R-X-- (kernel)  │    │
│                      │  - PTE flags: 0x4b              │    │
│                      │  - Shared across all processes  │    │
│  0x0000003FFFFFE000  ├─────────────────────────────────┤    │
│                      │      TRAPFRAME (4KB)            │    │
│                      │  - Saved user registers         │    │
│                      │  - Kernel stack pointer         │    │
│                      │  - Permissions: RW--- (kernel)  │    │
│                      │  - PTE flags: 0xc7              │    │
│                      │  - Per-process                  │    │
│  0x0000003FFFFFD000  ├─────────────────────────────────┤    │
│                      │      USYSCALL (4KB)             │    │
│                      │  - Shared syscall data (PID)    │    │
│                      │  - Permissions: R---U(read-only)│    │
│                      │  - PTE flags: 0x13              │    │
│                      │  - Per-process                  │    │
│  0x0000003FFFFFC000  └─────────────────────────────────┘    │
│                            ...                              │
└─────────────────────────────────────────────────────────────┘
```

`USYSCALL` is mapped just below `TRAPFRAME` in the virtual address space. Each process gets its own read-only page at this fixed virtual address

#### Step 2: Add Field to Process Structure

**File: `kernel/proc.h`**

Add to the `struct proc` definition:

```c
struct proc {
  struct spinlock lock;

  // ... other fields ...

  struct trapframe *trapframe;
  struct usyscall *usyscall;    // ← Add this line

  // ... other fields ...
};
```

Each process needs a pointer to its own `usyscall` page.

#### Step 3: Allocate and Initialize in allocproc()

**File: `kernel/proc.c`**

In the `allocproc()` function, after allocating the trapframe:

```c
static struct proc*
allocproc(void)
{
  struct proc *p;

  // ... existing code to find unused proc ...

  p->pid = allocpid();
  p->state = USED;

  // Allocate a trapframe page.
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    freeproc(p);
    release(&p->lock);
    return 0;
  }

  // ========== ADD THIS SECTION ==========
  // Allocate a usyscall page.
  if((p->usyscall = (struct usyscall *)kalloc()) == 0){
    freeproc(p);
    release(&p->lock);
    return 0;
  }

  // Initialize pid in usyscall
  p->usyscall->pid = p->pid;
  // ========== END ADDITION ==========

  // ... rest of allocproc ...
}
```

1. `kalloc()` allocates a physical page (4096 bytes)
2. Casts it to `struct usyscall*` pointer
3. If allocation fails, calls `freeproc()` to clean up
4. Stores the process's PID in the structure
5. This physical page will be mapped into user address space

#### Step 4: Map into User Page Table

**File: `kernel/proc.c`**

In the `proc_pagetable()` function, after mapping the trapframe:

```c
pagetable_t
proc_pagetable(struct proc *p)
{
  pagetable_t pagetable;

  // An empty page table.
  pagetable = uvmcreate();
  if(pagetable == 0)
    return 0;

  // map the trampoline code
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
              (uint64)trampoline, PTE_R | PTE_X) < 0){
    uvmfree(pagetable, 0);
    return 0;
  }

  // map the trapframe page
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
              (uint64)(p->trapframe), PTE_R | PTE_W) < 0){
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    uvmfree(pagetable, 0);
    return 0;
  }

  // ========== ADD THIS SECTION ==========
  // map the usyscall page just below the trapframe page
  if (mappages(pagetable, USYSCALL, PGSIZE,
               (uint64)(p->usyscall), PTE_R | PTE_U) < 0){
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    uvmunmap(pagetable, TRAPFRAME, 1, 0);
    uvmfree(pagetable, 0);
    return 0;
  }
  // ========== END ADDITION ==========

  return pagetable;
}
```

**Permission Bits:**

- `PTE_R` (Read): Allows reading from this page
- `PTE_U` (User): User mode can access this page
- **NO `PTE_W`**: Page is NOT writable (security!)

This creates a **read-only** mapping for userspace.

If mapping fails, we must:

1. Unmap previously mapped pages (TRAMPOLINE, TRAPFRAME)
2. Free the page table
3. Return 0 to indicate failure

#### Step 5: Free Resources Properly

**File: `kernel/proc.c`**

**In `freeproc()` function:**

```c
static void
freeproc(struct proc *p)
{
  if(p->trapframe)
    kfree((void*)p->trapframe);
  p->trapframe = 0;

  // ========== ADD THIS SECTION ==========
  if(p->usyscall)
    kfree((void*)p->usyscall);
  p->usyscall = 0;
  // ========== END ADDITION ==========

  if(p->pagetable)
    proc_freepagetable(p->pagetable, p->sz);

  // ... rest of cleanup ...
}
```

**In `proc_freepagetable()` function:**

```c
void
proc_freepagetable(pagetable_t pagetable, uint64 sz)
{
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
  uvmunmap(pagetable, USYSCALL, 1, 0);  // ← Add this line
  uvmfree(pagetable, sz);
}
```

- `kfree()` in `freeproc()` frees the physical page
- `uvmunmap()` in `proc_freepagetable()` removes the virtual mapping
- Both are necessary to prevent memory leaks
- Order matters: unmap before freeing the page table

### In Userspace

The userspace side (already provided in xv6) does:

```c
int ugetpid(void)
{
  struct usyscall *u = (struct usyscall *)USYSCALL;
  return u->pid;
}
```

It's just a direct memory read.

## Print a page table

> **PRINT A PAGE TABLE**
>
> ![fayuanqianlu](https://github.com/user-attachments/assets/2fa244a9-be37-4b22-bd38-144e0bfe4f1b)
>
> **ORIGINAL INSTRUCTIONS**
>
> To help you visualize RISC-V page tables, and perhaps to aid future debugging, your next task is to write a function that prints the contents of a page table.
>
> We added a system call `kpgtbl()`, which calls `vmprint()` in `vm.c`. It takes a `pagetable_t` argument, and your job is to print that pagetable in the format described below.
> When you run `print_kpgtbl()` test, your implementation should print the following output:
>
> ```
> page table 0x0000000087f22000
>  ..0x0000000000000000: pte 0x0000000021fc7801 pa 0x0000000087f1e000
>  .. ..0x0000000000000000: pte 0x0000000021fc7401 pa 0x0000000087f1d000
>  .. .. ..0x0000000000000000: pte 0x0000000021fc7c5b pa 0x0000000087f1f000
>  .. .. ..0x0000000000001000: pte 0x0000000021fc705b pa 0x0000000087f1c000
>  .. .. ..0x0000000000002000: pte 0x0000000021fc6cd7 pa 0x0000000087f1b000
>  .. .. ..0x0000000000003000: pte 0x0000000021fc6807 pa 0x0000000087f1a000
>  .. .. ..0x0000000000004000: pte 0x0000000021fc64d7 pa 0x0000000087f19000
>  ..0x0000003fc0000000: pte 0x0000000021fc8401 pa 0x0000000087f21000
>  .. ..0x0000003fffe00000: pte 0x0000000021fc8001 pa 0x0000000087f20000
>  .. .. ..0x0000003fffffd000: pte 0x0000000021fd4813 pa 0x0000000087f52000
>  .. .. ..0x0000003fffffe000: pte 0x0000000021fd00c7 pa 0x0000000087f40000
>  .. .. ..0x0000003ffffff000: pte 0x0000000020001c4b pa 0x0000000080007000
> ```
>
> The first line displays the argument to `vmprint`. After that there is a line for each PTE, including PTEs that refer to page-table pages deeper in the tree. Each PTE line is indented by a number of " .." that indicates its depth in the tree. Each PTE line shows its virtual addresss, the `pte` bits, and the physical address extracted from the PTE. Don't print PTEs that are not valid. In the above example, the top-level page-table page has mappings for entries 0 and 255. The next level down for entry 0 has only index 0 mapped, and the bottom-level for that index 0 has a few entries mapped.
>
> Your code might emit different physical addresses than those shown above. The number of entries and the virtual addresses should be the same.
>
> Some hints:
>
> - Use the macros at the end of the file `kernel/riscv.h`.
> - The function `freewalk` may be inspirational.
> - Use `%p` in your `printf` calls to print out full 64-bit hex PTEs and addresses as shown in the example.
> - For every leaf page in the `vmprint` output, explain what it logically contains and what its permission bits are, and how it relates to the output of the earlier `print_pgtbl()` exercise above. Figure 3.4 in the xv6 book might be helpful, although note that the figure might have a slightly different set of pages than the process that's being inspected here.

### Overview

Implement `vmprint()` to visualize the hierarchical structure of RISC-V page tables for debugging and learning.

> **RISC-V Sv39 Page Tables**
>
> Three-Level Page Table Structure:
>
> ```
> Virtual Address (39 bits used):
> ┌─────────┬─────────┬─────────┬─────────────┐
> │ L2 (9b) │ L1 (9b) │ L0 (9b) │ Offset(12b) │
> └─────────┴─────────┴─────────┴─────────────┘
>   38...30   29...21   20...12    11...0
>
> Each level: 512 entries (2^9)
> Page size: 4096 bytes (2^12)
> ```
>
> Page Table Entry (PTE) Format:
>
> ```
> ┌──────────────────┬───────────┬──────┐
> │ Physical Addr    │ Reserved  │ Flags│
> │ (bits 53-10)     │ (bits 9-8)│(7-0) │
> └──────────────────┴───────────┴──────┘
> ```
>
> Flags (bits 0-7):
>
> - Bit 0: V (Valid)
> - Bit 1: R (Read)
> - Bit 2: W (Write)
> - Bit 3: X (Execute)
> - Bit 4: U (User accessible)
> - Bit 5: G (Global)
> - Bit 6: A (Accessed)
> - Bit 7: D (Dirty)
>
> Identifying PTE Types:
>
> - **Non-leaf PTE**: V=1, R=W=X=0 → Points to next level page table
> - **Leaf PTE**: V=1, at least one of R/W/X=1 → Points to physical page

### Understanding the Output

Sample output with annotations:

```
page table 0x0000000087f22000                        ← Root page table
 ..0x0000000000000000: pte 0x21fc7801 pa 0x87f1e000 ← Level 2, entry 0
 .. ..0x0000000000000000: pte 0x21fc7401 pa 0x87f1d000 ← Level 1, entry 0
 .. .. ..0x0000000000000000: pte 0x21fc7c5b pa 0x87f1f000 ← Leaf: code
 .. .. ..0x0000000000001000: pte 0x21fc705b pa 0x87f1c000 ← Leaf: code
 .. .. ..0x0000000000002000: pte 0x21fc6cd7 pa 0x87f1b000 ← Leaf: data
 .. .. ..0x0000000000003000: pte 0x21fc6807 pa 0x87f1a000 ← Leaf: data
 ..0x0000003fc0000000: pte 0x21fc8401 pa 0x87f21000 ← Level 2, entry 255
 .. ..0x0000003fffe00000: pte 0x21fc8001 pa 0x87f20000 ← Level 1, entry 511
 .. .. ..0x0000003fffffd000: pte 0x21fd4813 pa 0x87f52000 ← Leaf: USYSCALL
 .. .. ..0x0000003fffffe000: pte 0x21fd00c7 pa 0x87f40000 ← Leaf: TRAPFRAME
 .. .. ..0x0000003ffffff000: pte 0x20001c4b pa 0x80007000 ← Leaf: TRAMPOLINE
```

### Implementation Steps

#### Understanding the Required Macros

**File: `kernel/riscv.h`**

```c
// Check if PTE is valid
#define PTE_V (1L << 0)

// Permission bits
#define PTE_R (1L << 1)
#define PTE_W (1L << 2)
#define PTE_X (1L << 3)
#define PTE_U (1L << 4)

// Extract physical address from PTE
#define PTE2PA(pte) (((pte) >> 10) << 12)

// Extract all flag bits
#define PTE_FLAGS(pte) ((pte) & 0x3FF)

// Extract page table index for a level
#define PXMASK          0x1FF // 9 bits
#define PXSHIFT(level)  (PGSHIFT+(9*(level)))
#define PX(level, va) ((((uint64) (va)) >> PXSHIFT(level)) & PXMASK)
```

#### Step 1: Implement Helper Function

**File: `kernel/vm.c`**

```c
#if defined(LAB_PGTBL) || defined(SOL_MMAP) || defined(SOL_COW)
void
vmprint_helper(pagetable_t pagetable, int depth, uint64 va_base) {
  // Iterate through all 512 entries in this page table
  for (int i = 0; i < 512; i++){
    pte_t pte = pagetable[i];

    // Only process valid entries
    if ((pte & PTE_V) != 0) {
      // Print indentation: " .." for each level
      for (int j = 0; j <= depth; j++){
        printf(" ..");
      }

      // Calculate the virtual address for this PTE
      // The formula: va_base | (index << shift_amount)
      //
      // shift_amount depends on depth:
      // - depth 0 (Level 2): 12 + 9*2 = 30 bits
      // - depth 1 (Level 1): 12 + 9*1 = 21 bits
      // - depth 2 (Level 0): 12 + 9*0 = 12 bits
      int shift = 12 + 9 * (2 - depth);
      uint64 va = va_base | (i << shift);

      // Print: VA, PTE value, Physical Address
      printf("%p: pte %p pa %p\n",
             (void *)va,
             (void *)pte,
             (void *)PTE2PA(pte));

      // Determine if this is a non-leaf PTE
      // Non-leaf: Valid but no R/W/X bits set
      if ((pte & PTE_V) && ((pte & (PTE_R | PTE_W | PTE_X)) == 0)){
        // This PTE points to another page table
        // Recurse into it
        pagetable_t child = (pagetable_t)PTE2PA(pte);
        vmprint_helper(child, depth + 1, va);
      }
    }
  }
}
```

1. **Indentation Logic:**

   ```c
   for (int j = 0; j <= depth; j++){
     printf(" ..");
   }
   ```

   - Depth 0: " .." (one set)
   - Depth 1: " .. .." (two sets)
   - Depth 2: " .. .. .." (three sets)

2. **Virtual Address Calculation:**

   ```c
   int shift = 12 + 9 * (2 - depth);
   uint64 va = va_base | (i << shift);
   ```

   Example at depth 0 (Level 2), index 5:
   - shift = 12 + 9\*2 = 30
   - va = 0 | (5 << 30) = 0x0000000140000000

   The base address accumulates as we descend:
   - Level 2: Sets bits 30-38
   - Level 1: Sets bits 21-29 (keeps Level 2 bits)
   - Level 0: Sets bits 12-20 (keeps Level 2 & 1 bits)

3. **Leaf vs Non-Leaf Detection:**

   ```c
   if ((pte & (PTE_R | PTE_W | PTE_X)) == 0)
   ```

   - If no permission bits set → non-leaf (points to page table)
   - If any permission bit set → leaf (points to physical page)

#### Step 2: Implement Main Function

**File: `kernel/vm.c`**

```c
void
vmprint(pagetable_t pagetable) {
  printf("page table %p\n", pagetable);
  vmprint_helper(pagetable, 0, 0);
}
#endif
```

Simple wrapper that prints the page table address and starts recursion.

## Use superpages

> **USE SUPERPAGES**
>
> ![bike uphill](https://github.com/user-attachments/assets/66b0ce9d-7f96-4457-8f44-aa0ffea956fb)
>
> **ORIGINAL INSTRUCTIONS**
>
> The RISC-V paging hardware supports two-megabyte pages as well as ordinary 4096-byte pages. The general idea of larger pages is called superpages, and (since RISC-V supports more than one size) 2M pages are called megapages. The operating system creates a superpage by setting the PTE_V and PTE_R bits in the level-1 PTE, and setting the physical page number to point to the start of a two-megabyte region of physical memory. This physical address must be two-mega-byte aligned (i.e., a multiple of two megabytes). You can read about this in the RISC-V privileged manual by searching for megapage and superpage; in particular, the top of page 112. Use of superpages decreases the amount of physical memory used by the page table, and can decrease misses in the TLB cache. For some programs this leads to large increases in performance.
>
> Your job is to modify the xv6 kernel to use superpages. In particular, if a user program calls sbrk() with a size of 2 megabytes or more, and the newly created address range includes one or more areas that are two-megabyte-aligned and at least two megabytes in size, the kernel should use a single superpage (instead of hundreds of ordinary pages). You will receive full credit for this part of the lab if the superpg_fork and superpg_free test cases pass when running pgtbltest.
>
> Some hints:
>
> - Read superpg_fork and superpg_free in user/pgtbltest.c.
> - A good place to start is sys_sbrk in kernel/sysproc.c, which is invoked by the sbrk system call. Follow the code path to the growproc function that eagerly allocates memory for sbrk.
> - Your kernel will need to be able to allocate and free two-megabyte regions. Modify kalloc.c to set aside a few two-megabyte areas of physical memory, and create superalloc() and superfree() functions. You'll only need a handful of two-megabyte chunks of memory.
> - Superpages must be allocated when a process with superpages forks, and freed when it exits; you'll need to modify uvmcopy() and uvmunmap().
> - When sbrk frees a superpage partially (e.g., freeing the last 4096 bytes of a superpage), you will need to "demote" a super page into regular pages.
>
> Real operating systems dynamically promote a collection of pages to a superpage. The following reference explains why that is a good idea and what is hard in a more serious design: [Juan Navarro, Sitaram Iyer, Peter Druschel, and Alan Cox. Practical, transparent operating system support for superpages. SIGOPS Oper. Syst. Rev., 36(SI):89-104, December 2002](https://www.usenix.org/conference/osdi-02/practical-transparent-operating-system-support-superpages). This reference summarizes superpage-implementations for different OSes: [A comprehensive analysis of superpage management mechanism and policies](https://www.usenix.org/conference/atc20/presentation/zhu-weixi).

### Overview

The following picture shows the detailed implementation of superpages in xv6.

![WIKILabPgtblSuperpageImplementation](https://github.com/user-attachments/assets/4bfb0ad8-3399-4418-bf10-40d381d5dc07)

To use a superpage for a virtual address, we set the level-1 pte to directly hold the value of the physical address of 2MB memory chunk.

The risc-v hardware will take all bits left in the virtual address as offset when encountering a leaf pte. The leaf pte have `PTE_V` and `PTE_R` set.

`user/pgtbltest.c` has two tests seperately for superpage fork and superpage free. They both call `sbrk()` to increase or decrease the heap size.

> `sbrk()`
>
> `sbrk()` is a system call that stands for "space increment after program break" or "system break", although it is most commonly associated with the term "space increment". It is used to dynamically adjust the size of a program's data segment, also known as the heap, by changing its "break" value by a specified amount.

`sbrk()` will trigger `sys_sbrk()` in `kernel/sysproc.c`, then into `growproc()` in `kernel/proc.c`, and finally into `uvmalloc()` or `uvmdealloc()` in `kernel/kalloc.c`.

Therefore, we should mainly modify `uvmalloc()` and `uvmdealloc()` to implement the allocation and freeing of superpages.

### Implementation Steps

#### Step 1: Reserve Space for Superpages in Physical Memory

We need to set aside some memory for superpages. Viewing the physical memory as a topdown chunk with high address on the top, we can define the region of superpages just below `PHYSTOP`.

`SUPERSTART` is defined in `memlayout.h:45`:

```C
// the kernel expects there to be RAM
// for use by the kernel and user pages
// from physical address 0x80000000 to PHYSTOP.
#define KERNBASE 0x80000000L
#define PHYSTOP (KERNBASE + 128 * 1024 * 1024)
#define SUPERSTART (PHYSTOP - 30 * 1024 * 1024)
```

#### Step 2: Define a New Data Structure for Superpages

Similar to regular pages, use a singly linked list to represent superpages.

In `kernel/kalloc.c`:

```C
struct run_super
{
  struct run_super *next;
};

struct
{
  struct spinlock lock;
  struct run_super *freelist;
} kmem_super;
```

- `run_super` is a singly linked list, storing a pointer to the next superpage.
- `kmem_super` is a struct to manage free superpages. `freelist` points to the first superpage among all free superpages.

#### Step 3: Initialize Superpages

In `kalloc.c`, when initializing the allocator, we would need to initialize the superpages also.

```C
void
kinit ()
{
  initlock (&kmem.lock, "kmem");
  initlock (&kmem_super.lock, "kmem_super");
  freerange (end, (void *)(SUPERSTART - PGSIZE));
  freerange_super ((void *)SUPERSTART, (void *)PHYSTOP);
}

/* Existing code ... */

void
freerange_super (void *pa_start, void *pa_end)
{
  char *p;
  // int debug_counter = 0;
  p = (char *)SUPERPGROUNDUP ((uint64)pa_start);
  for (; p + SUPERPGSIZE <= (char *)pa_end; p += SUPERPGSIZE)
    {
      kfree_super (p);
      // debug_counter++;
    }
  // printf ("DEBUG: kalloc.c:freerange_super(): %d superpage(s) from pa %p to
  // "
  //         "%p successfully added to "
  //         "freelist.\n",
  //         debug_counter, pa_start, pa_end);
}

/* Existing code ... */

// Free the superpage of physical memory pointed at by pa,
// which normally should have been returned by a
// call to kalloc_super().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree_super (void *pa)
{
  struct run_super *rs;

  if (((uint64)pa % SUPERPGSIZE) != 0 || (uint64)pa < SUPERSTART
      || (uint64)pa >= PHYSTOP)
    panic ("kfree");

  // Fill with junk to catch dangling refs.
  memset (pa, 2, SUPERPGSIZE);

  rs = (struct run_super *)pa;

  acquire (&kmem_super.lock);
  rs->next = kmem_super.freelist;
  kmem_super.freelist = rs;
  release (&kmem_super.lock);
}
```

- `freerange()` is to free a range of physical memory from `pa_start` to `pa_end`, and add the freed pages into the singly linked list.
- `kfree()` is to wipe out the page starting from `pa` and add the freed page to the singly linked list. The following graph shows how it will work in a clear way.

![WIKILabPgtblKfree](https://github.com/user-attachments/assets/da1b6932-495a-46a3-b098-e6d0c7bae6f6)

`freerange_super()` and `kfree_super()` hold the exactly same logic as their regular page counterparts, but only change the regular page to the superpage.

#### Step 4: Implement Allocation of Superpages

In `kalloc.c`, we implement the `kalloc_super()` as the exact logic as `kalloc()`.

```C
// Allocate one 2-MB page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc_super (void)
{
  struct run_super *rs;

  acquire (&kmem_super.lock);
  rs = kmem_super.freelist;
  if (rs)
    kmem_super.freelist = rs->next;
  release (&kmem_super.lock);

  if (rs)
    memset ((char *)rs, 6, SUPERPGSIZE);
  return (void *)rs;
}
```

#### Step 5: Determine When to Use Superpages

As we mentioned before, we should firstly modify `uvmalloc()` in `kernel/vm.c` to determine whether or not to use a superpage when it's assigned with the job to allocate and map more pages.

```C
// Allocate PTEs and physical memory to grow process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
uint64
uvmalloc (pagetable_t pagetable, uint64 oldsz, uint64 newsz, int xperm)
{
  // printf ("DEBUG: vm.c:uvmalloc(): pid %d requiring %p to %p, sz %ld.\n",
  //         myproc ()->pid, (void *)oldsz, (void *)newsz, (newsz - oldsz));

  char *mem;
  uint64 a;
  int sz;
  // int debug_counter_superpg = 0;
  // int debug_counter_pg = 0;

  if (newsz < oldsz)
    return oldsz;

  oldsz = PGROUNDUP (oldsz);

  for (a = oldsz; a < newsz; a += sz)
    {
      // if va aligned and required mem >= superpage size, allocate a superpage
      if (((a % SUPERPGSIZE) == 0) && ((newsz - a) >= SUPERPGSIZE))
        {
          if (uvmalloc_super (pagetable, a, xperm) != 0)
            {
              uvmdealloc (pagetable, a, oldsz);
              return 0;
            }
          sz = SUPERPGSIZE;

          // debug_counter_superpg++;
          continue;
        }

      // allocate normal page
      sz = PGSIZE;
      mem = kalloc ();
      if (mem == 0)
        {
          uvmdealloc (pagetable, a, oldsz);
          return 0;
        }
#ifndef LAB_SYSCALL
      memset (mem, 0, sz);
#endif
      if (mappages (pagetable, a, sz, (uint64)mem, PTE_R | PTE_U | xperm) != 0)
        {
          kfree (mem);
          uvmdealloc (pagetable, a, oldsz);
          return 0;
        }
      // debug_counter_pg++;
    }

  // printf ("DEBUG: vm.c:uvmalloc(): Allocation and map complete! %d "
  //         "superpage(s) and %d regular page(s) are allocated.\n",
  //         debug_counter_superpg, debug_counter_pg);

  return newsz;
}
```

`uvmalloc()` will take the page table of current process `pagetable`, size before grow `oldsz`, size after grow `newsz` and permission bits of ptes `xperm` as arguments. It will iterate from `oldsz` to `newsz` with a step size of `PGSIZE` to allocate new pages to the current iterating virtual address `a`.

When:

1. `a` is aligned to `SUPERPGSIZE`
2. Remaining required memory >= `SUPERPGSIZE`

`uvmalloc()` will pass `pagetable` and `a` to `uvmalloc_super()` to allocate a superpage for `a` and map it. If failed, deallocate what has been done so far and return `0`.

#### Step 6: Implement Allocation and Mapping of Superpages

`uvmalloc_super()` will try to allocate a superpage and map the physical address of it with the virtual memory.

```C
// Allocate and map a superpage. spgstart is the starting
// virtual address of the superpage.
// Returns -1 if failed and 0 if succeeded.
int
uvmalloc_super (pagetable_t pagetable, uint64 spgstart, int xperm)
{
  // printf ("DEBUG: vm.c:uvmalloc_super(): superpage allocation for pid "
  //         "%d triggered at va %p\n",
  //         myproc ()->pid, (void *)spgstart);

  char *mem;

  if ((mem = kalloc_super ()) == 0)
    return -1;

  // printf ("DEBUG: vm.c:uvmalloc_super(): allocation success at physmem %p, "
  //         "number %d superpage from top.\n",
  //         (void *)mem, (int)(PHYSTOP - (uint64)mem) / SUPERPGSIZE);

  memset (mem, 0, SUPERPGSIZE);

  if (mappages_super (pagetable, spgstart, SUPERPGSIZE, (uint64)mem,
                      PTE_R | PTE_U | xperm)
      != 0)
    {
      kfree_super (mem);
      return -1;
    }

  return 0;
}
```

`mappages_super()` will try to map passed virtual address `va` with the physical address of newly allocated superpage `pa`.

```C
// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa.
// va and size MUST be superpage-aligned.
// Returns 0 on success, -1 if walk_super() couldn't
// allocate a needed page-table page.
int
mappages_super (pagetable_t pagetable, uint64 va, uint64 size, uint64 pa,
                int perm)
{
  uint64 a, last;
  pte_t *pte_l1;

  if ((va % SUPERPGSIZE) != 0)
    panic ("mappages_super: va not aligned");

  if ((size % SUPERPGSIZE) != 0)
    panic ("mappages_super: size not aligned");

  if (size == 0)
    panic ("mappages_super: size");

  a = va;
  last = va + size - SUPERPGSIZE;
  for (;;)
    {
      if (a > last)
        break;
      if ((pte_l1 = walk_super (pagetable, va, 1)) == 0)
        return -1;
      if (*pte_l1 & PTE_V)
        panic ("mappages_super: remap");

      *pte_l1 = PA2PTE (pa) | perm | PTE_V | PTE_R;

      // printf (
      //     "DEBUG: vm.c:mappages_super(): Map between va %p and pa %p
      //     success! " "Level 1 pte address: %p, flag 0x%lx\n", (void *)a,
      //     (void *)pa, (void *)pte_l1, PTE_FLAGS (*pte_l1));

      a += SUPERPGSIZE;
      pa += SUPERPGSIZE;
    }
  return 0;
}
```

`walk_super()` will return the level-1 pte address of corresponding `va`. It will try to allocate a new level-2 pte if mapping of `va` doesn't exist.

```C
// Return the address of the LEVEL 1 PTE in pagetable_l2
// that corresponds to virtual address va.  If alloc!=0,
// create required l2 page-table pages.
//
// A 64-bit virtual address is split into 4 fields:
//   39..63 -- must be zero.
//   30..38 -- 9 bits of level-2 index.
//   21..29 -- 9 bits of level-1 index.
//   0..20 -- 21 bits of offset in 2MB memory chunk.
pte_t *
walk_super (pagetable_t pagetable_l2, uint64 va, int alloc)
{
  if (va >= MAXVA)
    panic ("walk_super");

  pagetable_t pagetable_l1;

  pte_t *pte_l2 = &pagetable_l2[PX (2, va)];
  if (*pte_l2 & PTE_V)
    {
      pagetable_l1 = (pagetable_t)PTE2PA (*pte_l2);
    }
  else
    {
      if (!alloc || (pagetable_l1 = (pde_t *)kalloc ()) == 0)
        return 0;
      memset (pagetable_l1, 0, PGSIZE);
      *pte_l2 = PA2PTE (pagetable_l1) | PTE_V;
    }

  return &pagetable_l1[PX (1, va)];
}
```

#### Step 7: Implement Pagetable Copying when Forking

When the parent fork a child process, it will call `uvmcopy()` to copy the parent's pagetable to the child's pagetable. We have to implement the copying of superpages in it.

```C
// Given a parent process's page table, copy
// its memory into a child's page table.
// Copies both the page table and the
// physical memory.
// returns 0 on success, -1 on failure.
// frees any allocated pages on failure.
int
uvmcopy (pagetable_t old, pagetable_t new, uint64 sz)
{
  // printf ("DEBUG: vm.c:uvmcopy(): pid %d copying pagetable from pa %p to %p,
  // "
  //         "proc size %ld, passed sz %ld\n",
  //         myproc ()->pid, (void *)old, (void *)new, myproc ()->sz, sz);

  // int debug_counter_superpg = 0;
  // int debug_counter_pg = 0;

  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;
  int szinc = PGSIZE;

  for (i = 0; i < sz; i += szinc)
    {
      // check if current va is mapped to a superpage
      if (is_superpage (old, i))
        {
          pte = walk_super (old, i, 0);

          szinc = SUPERPGSIZE;
          pa = PTE2PA (*pte);
          flags = PTE_FLAGS (*pte);
          if ((mem = kalloc_super ()) == 0)
            goto err;
          memmove (mem, (char *)pa, SUPERPGSIZE);
          if (mappages_super (new, i, SUPERPGSIZE, (uint64)mem, flags) != 0)
            {
              kfree_super (mem);
              goto err;
            }
          // debug_counter_superpg++;
          continue;
        }

      // regular page copy
      if ((pte = walk (old, i, 0)) == 0)
        continue;
      if ((*pte & PTE_V) == 0)
        {
          continue;
        }
      szinc = PGSIZE;
      pa = PTE2PA (*pte);
      flags = PTE_FLAGS (*pte);
      if ((mem = kalloc ()) == 0)
        goto err;
      memmove (mem, (char *)pa, PGSIZE);
      if (mappages (new, i, PGSIZE, (uint64)mem, flags) != 0)
        {
          kfree (mem);
          goto err;
        }
      // debug_counter_pg++;
    }

  // printf ("DEBUG: vm.c:uvmcopy(): Success! Copied %d superpage(s) and %d "
  //         "regular page(s) to new pagetable.\n",
  //         debug_counter_superpg, debug_counter_pg);
  return 0;

err:
  uvmunmap (new, 0, i / PGSIZE, 1);
  return -1;
}
```

Everytime it copys a page to the new page table, it will check if current virtual address `i` is mapped to a superpage by calling `is_superpage()`. If so, do the superpage copying logic.

```C
// Judge if a given va at pagetable is mapped to a superpage.
// L1 PTE would have PTE_R and PTE_V set if points to a superpage.
// Return 1 if va is mapped to a superpage.
// Return 0 if va is mapped to a regular page or mapping doesn't exist.
int
is_superpage (pagetable_t pagetable, uint64 va)
{
  pte_t *pte_l1;
  if ((pte_l1 = walk_super (pagetable, va, 0)) == 0)
    return 0;

  if ((*pte_l1 & PTE_V) && (*pte_l1 & PTE_R))
    return 1;
  return 0;
}
```

`is_superpage()` will extract the level-1 pte of passed virtual address `va`, and to check if both `PTE_V` and `PTE_R` are set in the level-1 pte.

#### Step 8: Implement Deallocation and Unmapping of Superpages

Since `uvmdealloc()` will call `uvmunmap()` to deallocate pages, we only need to implement logics in `uvmunmap()`.

```C
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap (pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
  // printf ("DEBUG: vm.c:uvmunmap(): pid %d unmapping %ld pages starting from
  // "
  //         "va %p, do_free: %d\n",
  //         myproc ()->pid, npages, (void *)va, do_free);

  // int debug_counter_superpg = 0;
  // int debug_counter_pg = 0;

  uint64 a;
  pte_t *pte;
  int sz = PGSIZE;

  if ((va % PGSIZE) != 0)
    panic ("uvmunmap: not aligned");

  uint64 upper_limit = va + npages * PGSIZE;

  for (a = va; a < upper_limit; a += sz)
    {
      // check if current address is mapped to a superpage
      // superpage full unmapping
      if (is_superpage (pagetable, a) && (upper_limit - a) >= SUPERPGSIZE)
        {
          sz = SUPERPGSIZE;
          pte = walk_super (pagetable, a, 0);

          if (PTE_FLAGS (*pte) == PTE_V)
            panic ("uvmunmap: pte_l1 not a leaf in superpage case");

          if (do_free)
            {
              uint64 pa = PTE2PA (*pte);
              kfree_super ((void *)pa);
            }
          *pte = 0;
          // debug_counter_superpg++;
          continue;
        }
      // superpage partial unmapping
      else if (is_superpage (pagetable, a) && (upper_limit - a) < SUPERPGSIZE)
        {
          if (superpg_demotion (pagetable, a) != 0)
            panic ("uvmunmap: superpage demotion failed");
        }

      // regular page unmapping
      if ((pte = walk (pagetable, a, 0))
          == 0) // leaf page table entry allocated?
        continue;
      if ((*pte & PTE_V) == 0) // has physical page been allocated?
        continue;
      sz = PGSIZE;
      if (PTE_FLAGS (*pte) == PTE_V)
        panic ("uvmunmap: not a leaf");
      if (do_free)
        {
          uint64 pa = PTE2PA (*pte);
          kfree ((void *)pa);
        }
      *pte = 0;
      // debug_counter_pg++;
    }

  // printf ("DEBUG: vm.c:uvmunmap(): Success! %d superpage(s) and %d regular "
  //         "page(s) are unmapped.\n",
  //         debug_counter_superpg, debug_counter_pg);
}
```

`uvmunmap()` will iterate through all the virtual addresses at a step length of `PGSIZE`, and check if current virtual address `a` is mapped to a superpage by calling `is_superpage()`. If `a` indeed points to somewhere within a 2MB physical memory chunk (it's using superpage), do the superpage deallocation logic.

`uvmunmap()` will also determine the deallocation size to check if it will cause a partial superpage unmapping (for example, only unmap the top 4KB of a superpage). If so, it would call `superpg_demotion()` to demote all the contents in the superpage to 512 normal pages, and then fall back to normal unmapping progress.

```C
// Demote superpage to 512 normal pages when partially unmapped.
// pte_l1 in va points to the actual 2MB memory chunk.
// va doesn't need to be superpage aligned.
int
superpg_demotion (pagetable_t pagetable, uint64 va)
{

  pte_t *pte_l1;
  char *mem;

  if ((pte_l1 = walk_super (pagetable, va, 0)) == 0)
    panic ("superpg_demotion: unmapped superpage.");

  uint64 va_start = (va & (~0x1FFFFF));
  uint64 pa_start = PTE2PA (*pte_l1);
  int flag = PTE_FLAGS (*pte_l1);

  // printf ("DEBUG: vm.c:superpg_demotion(): Demoting superpage va %p, pte_l1
  // "
  //         "at %p, *pte_l1: %p starting va: %p\n",
  //         (void *)va, (void *)pte_l1, (void *)*pte_l1, (void *)va_start);

  *pte_l1 = 0;
  uint64 va_r = va_start;
  uint64 pa_r = pa_start;

  int i = 0;

  for (; i < 512; i++)
    {
      if ((mem = kalloc ()) == 0)
        {
          // printf ("DEBUG: vm.c:superpg_demotion(): failed when allocating "
          //         "memory for number %d page from bottom. va %p\n",
          //         i, (void *)mem);
          goto err;
        }

      // printf ("DEBUG: vm.c:superpg_demotion(): page successfully allocated "
      //         "for va %p at pa %p\n",
      //         (void *)va_r, (void *)pa_r);

      if (mappages (pagetable, va_r, PGSIZE, (uint64)mem, flag) != 0)
        {
          // printf ("DEBUG: vm.c:superpg_demotion(): failed when mapping va %p
          // "
          //         "to pa %p\n",
          //         (void *)va_r, (void *)pa_r);
          goto err;
        }

      memmove (mem, (void *)pa_r, PGSIZE);
      va_r += PGSIZE;
      pa_r += PGSIZE;
    }

  kfree_super ((void *)pa_start);

  // printf ("DEBUG: vm.c:superpg_demotion(): Demotion complete! New root
  // pte_l0 "
  //         "at %p. Falling back to "
  //         "normal page unmapping\n",
  //         (void *)walk (pagetable, va, 0));
  return 0;

err:
  uvmunmap (pagetable, va_start, i, 1);
  return -1;
}
```

`superpg_demotion()` takes current page table `pagetable` and the virtual address `va` as arguments. `va` doesn't need to be superpage aligned, it can be mapped to somewhere inside the superpage chunk and doesn't have to point to the starting address of the superpage chunk.

`superpg_demotion()` will first try to extract the level-1 pte `pte_l1` of `va`. If succeeded, it will calculate and store virtual address `va_start` that points to the starting point of the 2MB memory chunk. Then, it will use `pte_l1` to calculate the starting physical address `pa_start` of superpage.

It will clear `*pte_l1` first, and then iteratly allocate a new regular page, do the mapping, and copy the contents to new pages. After all the work has been done, clear the superpage and return 0 for success.

The following graph shows the detailed progress of superpage demotion:

![WIKILabPgtblDemotion](https://github.com/user-attachments/assets/043d6ba3-222f-452e-bb50-8e45d963686f)

# Lab: Traps

## Backtrace

> **BACKTRACE**
>
> ![]()
>
> **ORIGINAL INSTRUCTIONS**
>
> For debugging it is often useful to have a backtrace: a list of the function calls on the stack above the point at which the error occurred. To help with backtraces, the compiler generates machine code that maintains a stack frame on the stack corresponding to each function in the current call chain. Each stack frame consists of the return address and a "frame pointer" to the caller's stack frame. Register `s0` contains a pointer to the current stack frame (it actually points to the the address of the saved return address on the stack plus 8). Your `backtrace` should use the frame pointers to walk up the stack and print the saved return address in each stack frame.
>
> Implement a `backtrace()` function in `kernel/printf.c`. Insert a call to this function in `sys_pause`, and then run `bttest`, which calls `sys_pause`. Your output should be a list of return addresses with this form (but the numbers will likely be different):
>
> ```sh
> backtrace:
> 0x0000000080002cda
> 0x0000000080002bb6
> 0x0000000080002898
> ```
>
> After `bttest` exit qemu. In a terminal window: run `addr2line -e kernel/kernel` (or `riscv64-unknown-elf-addr2line -e kernel/kernel`) and cut-and-paste the addresses from your backtrace, like this:
>
> ```sh
> $ addr2line -e kernel/kernel
> 0x0000000080002de2
> 0x0000000080002f4a
> 0x0000000080002bfc
> Ctrl-D
> ```
>
> You should see something like this:
>
> ```sh
> kernel/sysproc.c:74
> kernel/syscall.c:224
> kernel/trap.c:85
> ```
>
> Some hints:
>
> - Add the prototype for your `backtrace()` to `kernel/defs.h` so that you can invoke backtrace in `sys_pause`.
> - The GCC compiler stores the frame pointer of the currently executing function in the register `s0`. In the section marked by `#ifndef __ASSEMBLER__ ... #endif`, add the following function to `kernel/riscv.h`:
>
> ```C
> static inline uint64
> r_fp()
> {
>   uint64 x;
>   asm volatile("mv %0, s0" : "=r" (x) );
>   return x;
> }
> ```
>
> and call this function in `backtrace` to read the current frame pointer. `r_fp()` uses [in-line assembly](https://gcc.gnu.org/onlinedocs/gcc/Using-Assembly-Language-with-C.html) to read `s0`.
>
> - These [notes](https://github.com/oraoraoraaa/MIT6.1810-Lab/wiki/xv6-Book#risc-v-stack-frame) have a picture of the layout of stack frames. Note that the return address lives at a fixed offset (-8) from the frame pointer of a stackframe, and that the saved frame pointer lives at fixed offset (-16) from the frame pointer.
> - Your `backtrace()` will need a way to recognize that it has seen the last stack frame, and should stop. A useful fact is that the memory allocated for each kernel stack consists of a single page-aligned page, so that all the stack frames for a given stack are on the same page. You can use `PGROUNDDOWN(fp)` (see` kernel/riscv.h`) to identify the page that a frame pointer refers to.
>
> Once your backtrace is working, call it from `panic` in `kernel/printf.c` so that you see the kernel's backtrace when it panics.

### Overview

![WIKILabTrapsBacktrace](https://github.com/user-attachments/assets/d56df254-8d57-46aa-ba29-56e655b04155)

Note that `fp - 8` and `fp - 16` means BYTE OFFSET in the above figure. While implementing in code, if `fp` is defined as a pointer, make sure the pointer arithmetic doesn't go wrong.

For example, if `fp` is defined as `uint64*`, then return address should be in `fp - 1`, and saved frame pointer should be in `fp - 2`.

### Implementation Steps

#### Step 1: Configure the `sys_pause`

Define `backtrace()` in `kernel/printf.c`, and declare prototype in `kernel/defs.h`:

```C
// kernel/printf.c

void
backtrace ()
{
  printf("Success.\n");
}

// kernel/defs.h

// printf.c
int printf (char *, ...) __attribute__ ((format (printf, 1, 2)));
void backtrace ();
void panic (char *) __attribute__ ((noreturn));
void printfinit (void);

```

Make `sys_pause` to call `backtrace()`:

```C
// kernel/sysproc.c

uint64
sys_pause (void)
{
  int n;
  uint ticks0;

  backtrace ();

  argint (0, &n);
  if (n < 0)
    n = 0;
  acquire (&tickslock);
  ticks0 = ticks;
  while (ticks - ticks0 < n)
    {
      if (killed (myproc ()))
        {
          release (&tickslock);
          return -1;
        }
      sleep (&ticks, &tickslock);
    }
  release (&tickslock);
  return 0;
}
```

Then try to run `bttest`, you should see a "Success." output in the terminal.

#### Step 2: Implement `backtrace()`

Add function provided to read `fp` in `kernel/riscv.h`:

```C
// kernel/riscv.h

static inline uint64
r_fp ()
{
  uint64 x;
  asm volatile ("mv %0, s0" : "=r"(x));
  return x;
}
```

Implement `backtrace()`:

```C
void
backtrace ()
{
  uint64 *fp = (uint64 *)r_fp ();
  uint64 *ra;

  while (1)
    {
      ra = fp - 1;
      printf ("%p\n", (void *)*ra); // return address
      if (PGROUNDDOWN ((uint64)fp) != PGROUNDDOWN ((uint64)(*(fp - 2))))
        break;
      fp = (uint64 *)*(fp - 2);
    }
}
```

Note the pointer arithmetic.

### Result

The output in qemu is like:

```sh
xv6 kernel is booting

hart 2 starting
hart 1 starting
init: starting sh
$ bttest
0x0000000080001e4a
0x0000000080001d38
0x0000000080001ac2
$ QEMU: Terminated
```

And the output in another terminal window is like:

```sh
addr2line -e kernel/kernel

0x0000000080001e4a
/home/rin/Local/Github/MIT6.1810-Lab/xv6-OS/kernel/sysproc.c:77
0x0000000080001d38
/home/rin/Local/Github/MIT6.1810-Lab/xv6-OS/kernel/syscall.c:141 (discriminator 1)
0x0000000080001ac2
/home/rin/Local/Github/MIT6.1810-Lab/xv6-OS/kernel/trap.c:80
```

The output return addresses correctly point to the place where a system call should return. See [xv6-Book#systemcall-procedure](https://github.com/oraoraoraaa/MIT6.1810-Lab/wiki/xv6-Book#systemcall-procedure) for details.

## Alarm

> **ORIGINAL INSTRUCTIONS**
>
> In this exercise you'll add a feature to xv6 that periodically alerts a process as it uses CPU time. This might be useful for compute-bound processes that want to limit how much CPU time they chew up, or for processes that want to compute but also want to take some periodic action. More generally, you'll be implementing a primitive form of user-level interrupt/fault handlers; you could use something similar to handle page faults in the application, for example. Your solution is correct if it passes alarmtest and `usertests -q`.
>
> You should add a new `sigalarm(interval, handler)` system call. If an application calls `sigalarm(n, fn)`, then after every n "ticks" of CPU time that the program consumes, the kernel should cause application function `fn` to be called. When `fn` returns, the application should resume where it left off. A tick is a fairly arbitrary unit of time in xv6, determined by how often a hardware timer generates interrupts. If an application calls `sigalarm(0, 0)`, the kernel should stop generating periodic alarm calls.
>
> You'll find a file `user/alarmtest.c` in your xv6 repository. Add it to the `Makefile`. It won't compile correctly until you've added `sigalarm` and `sigreturn` system calls (see below).
>
> `alarmtest` calls `sigalarm(2, periodic)` in `test0` to ask the kernel to force a call to `periodic()` every 2 ticks, and then spins for a while. You can see the assembly code for `alarmtest` in `user/alarmtest.asm`, which may be handy for debugging. Your solution is correct when `alarmtest` produces output like this and `usertests -q` also runs correctly:
>
> ```sh
> $ alarmtest
> test0 start
> ........alarm!
> test0 passed
> test1 start
> ...alarm!
> ..alarm!
> ...alarm!
> ..alarm!
> ...alarm!
> ..alarm!
> ...alarm!
> ..alarm!
> ...alarm!
> ..alarm!
> test1 passed
> test2 start
> ................alarm!
> test2 passed
> test3 start
> test3 passed
> $ usertests -q
> ...
> ALL TESTS PASSED
> $
> ```
>
> When you're done, your solution will be only a few lines of code, but it may be tricky to get it right. We'll test your code with the version of `alarmtest.c` in the original repository. You can modify `alarmtest.c` to help you debug, but make sure the original `alarmtest` says that all the tests pass.
>
> **`test0`: invoke handler**
>
> Get started by modifying the kernel to jump to the alarm handler in user space, which will cause `test0` to print "alarm!". Don't worry yet what happens after the "alarm!" output; it's OK for now if your program crashes after printing "alarm!". Here are some hints:
>
> - You'll need to modify the `Makefile` to cause `alarmtest.c` to be compiled as an xv6 user program.
> - The right declarations to put in `user/user.h` are:
>
> ```C
> int sigalarm(int ticks, void (*handler)());
> int sigreturn(void);
> ```
>
> - Update `user/usys.pl` (which generates `user/usys.S`), `kernel/syscall.h`, and `kernel/syscall.c` to allow `alarmtest` to invoke the `sigalarm` and `sigreturn` system calls.
> - For now, your `sys_sigreturn` should just return zero.
> - Your `sys_sigalarm()` should store the alarm interval and the pointer to the handler function in new fields in the proc structure (in `kernel/proc.h`).
> - You'll need to keep track of how many ticks have passed since the last call (or are left until the next call) to a process's alarm handler; you'll need a new field in `struct proc` for this too. You can initialize `proc` fields in `allocproc()` in `proc.c`.
> - Every tick, the hardware clock forces an interrupt, which is handled in `usertrap()` in `kernel/trap.c`.
> - You only want to manipulate a process's alarm ticks if there's a timer interrupt; you want something like
>
> ```C
> if(which_dev == 2) ...
> ```
>
> - Only invoke the alarm function if the process has a timer outstanding. Note that the address of the user's alarm function might be 0 (e.g., in `user/alarmtest.asm`, periodic is at address 0).
> - You'll need to modify `usertrap()` so that when a process's alarm interval expires, the user process executes the handler function. When a trap on the RISC-V returns to user space, what determines the instruction address at which user-space code resumes execution?
> - It will be easier to look at traps with `gdb` if you tell `qemu` to use only one CPU, which you can do by running
>
> ```sh
> make CPUS=1 qemu-gdb
> ```
>
> - You've succeeded if alarmtest prints "alarm!".
>
> **`test1/test2()/test3()`: resume interrupted code**
>
> Chances are that `alarmtest` crashes in `test0` or `test1` after it prints "alarm!", or that `alarmtest` (eventually) prints "test1 failed", or that `alarmtest` exits without printing "test1 passed". To fix this, you must ensure that, when the alarm handler is done, control returns to the instruction at which the user program was originally interrupted by the timer interrupt. You must ensure that the register contents are restored to the values they held at the time of the interrupt, so that the user program can continue undisturbed after the alarm. Finally, you should "re-arm" the alarm counter after each time it goes off, so that the handler is called periodically.
>
> As a starting point, we've made a design decision for you: user alarm handlers are required to call the sigreturn system call when they have finished. Have a look at periodic in alarmtest.c for an example. This means that you can add code to `usertrap` and `sys_sigreturn` that cooperate to cause the user process to resume properly after it has handled the alarm.
>
> Some hints:
>
> - Your solution will require you to save and restore registers---what registers do you need to save and restore to resume the interrupted code correctly? (Hint: it will be many).
> - Have `usertrap` save enough state in `struct proc` when the timer goes off that `sigreturn` can correctly return to the interrupted user code.
> - Prevent re-entrant calls to the handler----if a handler hasn't returned yet, the kernel shouldn't call it again. `test2` tests this.
> - Make sure to restore `a0`. `sigreturn` is a system call, and its return value is stored in `a0`.
>
> Once you pass `test0`, `test1`, `test2`, and `test3` run `usertests -q` to make sure you didn't break any other parts of the kernel.

### Overview - `test0`

1. `test0()` invokes `sigalarm` system call with arguments `tick` and `handler`

```C
// tests whether the kernel calls
// the alarm handler even a single time.
void
test0 ()
{
  int i;
  printf ("test0 start\n");
  count = 0;
  sigalarm (2, periodic);
  for (i = 0; i < 1000 * 500000; i++)
    {
      if ((i % 1000000) == 0)
        write (2, ".", 1);
      if (count > 0)
        break;
    }
  sigalarm (0, 0);
  if (count > 0)
    {
      printf ("test0 passed\n");
    }
  else
    {
      printf ("\ntest0 failed: the kernel never called the alarm handler\n");
    }
}
```

2. `sys_sigalarm` sets the alarm and return. After return, it comes back to `test0` and enter a very long loop to wait for invoke

3. `usertrap()` checks alarm condition everytime a timer interrupt occurs, and jump to the handler `periodic`

4. Handler `periodic()` prints "alarm!" and calls `sigreturn()`, but right now `sys_sigreturn()` only returns 0, so the program will exit with an error code -1. But that marks the success of this step

```C
void
periodic ()
{
  s11_var = ~S11_CHECKVAL;
  count = count + 1;
  printf ("alarm!\n");
  sigreturn ();
  printf ("oops, sigreturn returned!\n");
  exit (1);
}
```

### Implementation - `test0`

#### Add System Call `sys_sigalarm` and `sys_sigreturn` and Make `alarmtest.c`

Create a new file `kernel/sysalarm.c`:

```C
// kernel/sysalarm.c

#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "vm.h"

uint64
sys_sigalarm (void)
{
  panic("Success.\n");
  return 0;
}

uint64
sys_sigreturn (void)
{
  return 0;
}
```

Define system call number in `kernel/syscall.h`:

```C
// kernel/syscall.h

// System call numbers
#define SYS_fork 1
#define SYS_exit 2
#define SYS_wait 3
#define SYS_pipe 4
#define SYS_read 5
#define SYS_kill 6
#define SYS_exec 7
#define SYS_fstat 8
#define SYS_chdir 9
#define SYS_dup 10
#define SYS_getpid 11
#define SYS_sbrk 12
#define SYS_pause 13
#define SYS_uptime 14
#define SYS_open 15
#define SYS_write 16
#define SYS_mknod 17
#define SYS_unlink 18
#define SYS_link 19
#define SYS_mkdir 20
#define SYS_close 21
#define SYS_sigalarm 22
#define SYS_sigreturn 23
```

Configure `kernel/syscall.c`:

```C
// kernel/syscall.c

/* Existing code ... */

extern uint64 sys_sigalarm (void);
extern uint64 sys_sigreturn (void);

// An array mapping syscall numbers from syscall.h
// to the function that handles the system call.
static uint64 (*syscalls[]) (void)
    = { [SYS_fork] sys_fork,          [SYS_exit] sys_exit,
        [SYS_wait] sys_wait,          [SYS_pipe] sys_pipe,
        [SYS_read] sys_read,          [SYS_kill] sys_kill,
        [SYS_exec] sys_exec,          [SYS_fstat] sys_fstat,
        [SYS_chdir] sys_chdir,        [SYS_dup] sys_dup,
        [SYS_getpid] sys_getpid,      [SYS_sbrk] sys_sbrk,
        [SYS_pause] sys_pause,        [SYS_uptime] sys_uptime,
        [SYS_open] sys_open,          [SYS_write] sys_write,
        [SYS_mknod] sys_mknod,        [SYS_unlink] sys_unlink,
        [SYS_link] sys_link,          [SYS_mkdir] sys_mkdir,
        [SYS_close] sys_close,        [SYS_sigalarm] sys_sigalarm,
        [SYS_sigreturn] sys_sigreturn };
```

Now the kernel side is ready, configure the user side.

In `usys.pl`, add entries for `sigalarm` and `sigreturn`:

```C
// user/usys.pl

/* Existing code ... */

entry("sigalarm");
entry("sigreturn");
```

Define the functions in `user/user.h`:

```C
// system calls
int fork (void);
int exit (int) __attribute__ ((noreturn));
int wait (int *);
int pipe (int *);
int write (int, const void *, int);
int read (int, void *, int);
int close (int);
int kill (int);
int exec (const char *, char **);
int open (const char *, int);
int mknod (const char *, short, short);
int unlink (const char *);
int fstat (int fd, struct stat *);
int link (const char *, const char *);
int mkdir (const char *);
int chdir (const char *);
int dup (int);
int getpid (void);
char *sys_sbrk (int, int);
int pause (int);
int uptime (void);
int sigalarm (int ticks, void (*handler) ());
int sigreturn (void);
```

Finally, in `MakeFile`, add entry to compile `kernel/sysalarm.c`:

```m
OBJS = \
  $K/entry.o \
  $K/kalloc.o \
  $K/string.o \
  $K/main.o \
  $K/vm.o \
  $K/proc.o \
  $K/swtch.o \
  $K/trampoline.o \
  $K/trap.o \
  $K/sysalarm.o \
  $K/syscall.o \
  $K/sysproc.o \
  $K/bio.o \
  $K/fs.o \
  $K/log.o \
  $K/sleeplock.o \
  $K/file.o \
  $K/pipe.o \
  $K/exec.o \
  $K/sysfile.o \
  $K/kernelvec.o \
  $K/plic.o \
  $K/virtio_disk.o
```

After the above steps, try to run `alarmtest`, we should get a panic message "Success."

#### Add Alarm-Related Parameters to `struct proc` and Initialize

Define `alarm_tick`, `alarm_tick_remaining` and `handler` in `struct proc`:

```C
// kernel/proc.h

// Per-process state
struct proc
{
  struct spinlock lock;

  // p->lock must be held when using these:
  enum procstate state; // Process state
  void *chan;           // If non-zero, sleeping on chan
  int killed;           // If non-zero, have been killed
  int xstate;           // Exit status to be returned to parent's wait
  int pid;              // Process ID

  // wait_lock must be held when using this:
  struct proc *parent; // Parent process

  // these are private to the process, so p->lock need not be held.
  uint64 kstack;               // Virtual address of kernel stack
  uint64 sz;                   // Size of process memory (bytes)
  pagetable_t pagetable;       // User page table
  struct trapframe *trapframe; // data page for trampoline.S
  struct context context;      // swtch() here to run process
  struct file *ofile[NOFILE];  // Open files
  struct inode *cwd;           // Current directory
  char name[16];               // Process name (debugging)

  int alarm_tick;
  int alarm_tick_remaining;
  uint64 alarm_handler;
};
```

Initialize alarm as disabled by setting them to -1 upon allocation of every process:

```C
// kernel/proc.c

/* Existing code ... */

// Look in the process table for an UNUSED proc.
// If found, initialize state required to run in the kernel,
// and return with p->lock held.
// If there are no free procs, or a memory allocation fails, return 0.
static struct proc *
allocproc (void)
{
  struct proc *p;

  /* Existing code ... */

  // Initialize alarm as disabled
  p->alarm_tick_remaining = -1;
  p->alarm_handler = -1;
  p->alarm_tick = -1;

  /* Existing code ... */

  return p;
}

/* Existing code ... */

```

#### Implement `sys_sigalarm`

```C
// kernel/sysalarm.c

#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "vm.h"

uint64
sys_sigalarm (void)
{
  int tick;
  uint64 handler;
  struct proc *p = myproc ();

  argint (0, &tick);
  argaddr (1, &handler);

  if (tick == 0 && handler == 0)
    {
      // disable alarm
      p->alarm_tick = -1;
      p->alarm_handler = -1;
      p->alarm_tick_remaining = -1;
      return 0;
    }

  p->alarm_tick = tick;
  p->alarm_tick_remaining = tick;
  p->alarm_handler = handler;

  return 0;
}

uint64
sys_sigreturn (void)
{
  return 0;
}

```

When `sys_sigalarm()` returns, the process will have alarm set properly. Now the last thing to do is to check alarm condition and jump to the handler upon every timer interrupt in `usertrap()`:

```C
// kernel/trap.c: usertrap()

/* Existing code ... */

  else if ((which_dev = devintr ()) != 0)
    {
      if (which_dev == 2 && p->alarm_tick_remaining != -1)
        {
          // alarm
          if (p->alarm_tick_remaining > 0)
            {
              p->alarm_tick_remaining--; // pass
            }
          else
            {
              // call handler
              p->trapframe->epc = p->alarm_handler;
              p->alarm_tick_remaining = p->alarm_tick;
            }
        }
      else
        {
          // ok
        }
    }

/* Existing code ... */
```

By overwriting `p->trapframe->epc` with the address of the handler, `prepare_return()` will write the handler's address to register `sepc`:

```C
// kernel/trap.c

void
prepare_return (void)
{
  struct proc *p = myproc ();

  /* Existing code ... */

  // set S Exception Program Counter to the saved user pc.
  w_sepc (p->trapframe->epc);
}
```

And trampoline eventually goes to the handler when executing `sret`. For more details, see [xv6-Book#trap-handling-procedure](https://github.com/oraoraoraaa/MIT6.1810-Lab/wiki/xv6-Book#trap-handling-procedure).

Since the program goes to `periodic()` when the tick triggers, and `periodic()` calls `sigreturn()` and it returns 0, we end up with an error message and an error code -1.

```C
void
periodic ()
{
  s11_var = ~S11_CHECKVAL;
  count = count + 1;
  printf ("alarm!\n");
  sigreturn ();
  printf ("oops, sigreturn returned!\n");
  exit (1);
}
```

### Overview - `test1/test2()/test3()`

As we know that when the timer interrupt occurs and the condition meets, `usertrap()` would modify the register `epc` to jump to the handler. Before that, we need to preserve registers' value in order to go back to where user code has been interrupted.

We also don't want the program to re-entry the handler since the handler may takes time to execute and trigger the tick again, which would cause an infinite and disastrous iteration.

### Implementation - `test1/test2()/test3()`

#### Define New Data Structure in `struct proc`

```C
// kernel/proc.h

/* Existing code ... */

// Per-process state
struct proc
{

  /* Existing code ... */

  // alarm
  int alarm_tick;
  int alarm_tick_remaining;
  uint64 alarm_handler;
  struct trapframe saved_trapframe;
  int alarm_lock;
};
```

`saved_trapframe` stores the trapframe before the `epc` is overwritten in `usertrap()`, and `alarm_lock` should be activated when the process is in the handler function.

Also, we have to modify `kernel/proc.c: allocproc()` to initialize the lock:

```C
// kernel/proc.c: allocproc()

/* Existing code ... */

  // Initialize alarm as disabled
  p->alarm_tick_remaining = -1;
  p->alarm_handler = -1;
  p->alarm_tick = -1;
  p->alarm_lock = 0;

/* Existing code ... */

```

#### Modify Jumping Logic in `usertrap()` and Preserve Registers State

`usertrap()` should only jump to the handler when:

1. Alarm has been enabled (`alarm_tick_remaining != -1`)
2. `alarm_lock` is DISABLED
3. `alarm_tick_remaining == 0`

When the process has entered the handler (`alarm_lock` activated), the remaining tick should flow normally but if it hits 0 and handler hasn't returned yet, we should reset the remaining tick and do nothing.

```C
// kernel/trap.c: usertrap()

/* Existing code ... */

  else if ((which_dev = devintr ()) != 0)
    {
      if (which_dev == 2 && p->alarm_tick_remaining != -1)
        {
          // alarm
          if (p->alarm_tick_remaining > 0)
            {
              p->alarm_tick_remaining--; // pass
            }
          else if (p->alarm_tick_remaining == 0 && p->alarm_lock == 0)
            {
              // preserve entire trapframe
              p->saved_trapframe = *(p->trapframe);

              // activate lock
              p->alarm_lock = 1;

              // call handler
              p->trapframe->epc = p->alarm_handler;
              p->alarm_tick_remaining = p->alarm_tick;
            }
          else
            {
              p->alarm_tick_remaining = p->alarm_tick; // reset remaining ticks
            }
        }
      else
        {
          // ok
        }
    }

/* Existing code ... */
```

#### Implement `sys_sigreturn()`

`sys_sigreturn()` should restore the saved trapframe and reset the remaining tick.

The `alarm_lock` is deactivated just before the return to minimize the window.

```C
uint64
sys_sigreturn (void)
{
  struct proc *p = myproc ();
  *(p->trapframe) = p->saved_trapframe;
  p->alarm_tick_remaining = p->alarm_tick;
  prepare_return ();

  p->alarm_lock = 0;
  return p->trapframe->a0;
}
```

Note that the return value is set to `a0` because when the return value of the `sys_sigreturn()` itself is stored in `a0`.

# Lab: Copy on Write Fork

## Implement Copy-on-Write Fork

> **IMPLEMENT COPY-ON-WRITE FORK**
> ![Katsuragawa](https://github.com/user-attachments/assets/fc42be44-b01d-4bf2-a349-4a93d7f4b3be)
>
> **ORIGINAL INSTRUCTIONS**
>
> The `fork()` system call in xv6 copies all of the parent process's user-space memory into the child. If the parent is large, copying can take a long time. Worse, the work is often largely wasted: `fork()` is commonly followed by `exec()` in the child, which discards the copied memory, usually without using most of it.
>
> Your goal in implementing copy-on-write (COW) `fork()` is to defer allocating and copying physical memory pages until the copies are actually needed, if ever.
>
> COW `fork()` creates just a pagetable for the child, with PTEs for user memory pointing to the parent's physical pages. COW `fork()` marks all the user PTEs in both parent and child as read-only. When either process tries to write one of these COW pages, the CPU will force a page fault. The kernel page-fault handler detects this case, allocates a page of physical memory for the faulting process, copies the original page into the new page, and modifies the relevant PTE in the faulting process to refer to the new page, this time with the PTE marked writeable. When the page fault handler returns, the user process will be able to write its copy of the page.
>
> COW `fork()` makes freeing of the physical pages that implement user memory a little trickier. A given physical page may be referred to by multiple processes' page tables, and should be freed only when the last reference disappears.
>
> **Plan of attack:**
>
> 1. Modify `uvmcopy()` to map the parent's physical pages into the child, instead of allocating new pages. Clear `PTE_W` in the PTEs of both child and parent for pages that have `PTE_W` set.
> 2. Modify `vmfault()` to recognize page faults. When a write page-fault occurs on a COW page that was originally writeable, allocate a new page with `kalloc()`, copy the old page to the new page, and install the new page in the PTE with `PTE_W` set.
> 3. Ensure that each physical page is freed when the last PTE reference to it goes away -- but not before. Keep, for each physical page, a "reference count" of the number of user page tables that refer to that page.
> 4. Modify `copyout()` to use the same scheme as page faults when it encounters a COW page.
>
> **Some hints:**
>
> - It may be useful to have a way to record, for each PTE, whether it is a COW mapping. You can use the RSW (reserved for software) bits in the RISC-V PTE for this.
> - `usertests -q` explores scenarios that `cowtest` does not test, so don't forget to check that all tests pass for both.
> - If a COW page fault occurs and there's no free memory, the process should be killed.

### Overview

We have to implement:

1. During `fork()`, the child shares the parent's physical pages instead of copying them. Both parent and child PTEs are marked **read-only** and tagged with a new **COW flag**.
2. When either process writes to a COW page, a **page fault** is triggered. The kernel allocates a new page, copies the content, and remaps the faulting process's PTE to the new page with write permission restored.
3. A **reference count** per physical page tracks how many page tables point to it. A page is only freed when its reference count drops to zero.

> **Memory Layout Before and After COW Fork**
>
> ```
> BEFORE fork (parent only):
>
>   Parent PT                Physical Memory
>   ┌──────────┐            ┌──────────┐
>   │ VA 0x0000├──[RW]─────►│ Page A   │ REFCOUNT = 1
>   │ VA 0x1000├──[RW]─────►│ Page B   │ REFCOUNT = 1
>   │ VA 0x2000├──[RW]─────►│ Page C   │ REFCOUNT = 1
>   └──────────┘            └──────────┘
>
> AFTER COW fork (parent + child share pages):
>
>   Parent PT                Physical Memory        Child PT
>   ┌──────────┐            ┌──────────┐           ┌──────────┐
>   │ VA 0x0000├──[R,COW]──►│ Page A   │◄──[R,COW]─┤ VA0x0000 │
>   │ VA 0x1000├──[R,COW]──►│ Page B   │◄──[R,COW]─┤ VA 0x1000│
>   │ VA 0x2000├──[R,COW]──►│ Page C   │◄──[R,COW]─┤ VA 0x2000│
>   └──────────┘            └──────────┘           └──────────┘
>                            REFCOUNT = 2 for each
>
> AFTER child writes to VA 0x1000 (COW fault):
>
>   Parent PT                Physical Memory        Child PT
>   ┌──────────┐            ┌──────────┐           ┌──────────┐
>   │ VA 0x0000├──[R,COW]──►│ Page A   │◄──[R,COW]─┤ VA 0x0000│
>   │ VA 0x1000├──[R,COW]──►│ Page B   │ REFCOUNT=1┤          │
>   │ VA 0x2000├──[R,COW]──►│ Page C   │◄──[R,COW]─┤ VA 0x2000│
>   └──────────┘            │ Page B'  │◄──[RW]────┤ VA 0x1000│
>                           └──────────┘           └──────────┘
> ```

### Implementation Steps

#### Step 1: Define the COW PTE Flag

To distinguish COW pages from ordinary read-only pages, we use one bit in the RISC-V RSW (Reserved for Software) PTE bits.

```c
// kernel/riscv.h

#define PTE_COW (1L << 8) // COW pte flag
```

Also declare the spinlock that will protect our reference count array (defined later in `kalloc.c`):

```c
// kernell/riscv.h

extern struct spinlock reflock;
```

#### Step 2: Define the Reference Count Array and Index Macro

Each physical page needs a reference count. We define a global array indexed by physical page number, and a macro to convert a physical address to an index.

```c
// kernel/memlayout.h

// array for counting how many references are there to each physical page
extern uint REFCOUNT[];
#define PA2INDEX(pa) ((PGROUNDDOWN (pa) - KERNBASE) / PGSIZE)
```

The formula `(PGROUNDDOWN(pa) - KERNBASE) / PGSIZE` normalizes any physical address within the allocatable range `[KERNBASE, PHYSTOP)` to a zero-based index. `PGROUNDDOWN` ensures we always refer to the start of the page even if `pa` has an offset.

All accesses to the `REFCOUNT` array must be protected by `reflock`. Without the lock, concurrent `fork()`/`exit()`/`kfree()` calls from different CPUs can race on the same entry, leading to use-after-free or double-free. The lock is initialized in `kinit()` before any allocation happens.

#### Step 3: Implement Reference Count System in `kalloc.c`

Define the array and the lock:

```c
// kernel/kalloc.c

uint REFCOUNT[(PHYSTOP - KERNBASE) / PGSIZE] = { 0 };
struct spinlock reflock;
```

The array has one entry per physical page from `KERNBASE` to `PHYSTOP`. On xv6's 128 MB of RAM, this is `128 * 1024 * 1024 / 4096 = 32768` entries.

Initialize the lock in `kinit()`:

```c
// kernel/kalloc.c

void
kinit ()
{
  initlock (&kmem.lock, "kmem");
  initlock (&reflock, "refcount"); // <-- ADD THIS
  freerange (end, (void *)PHYSTOP);
}
```

In `freerange()`, each page is about to be `kfree()`'d. Since `kfree()` will decrement `REFCOUNT`, we set it to 1 first so the decrement lands at 0:

```c
// kernel/kalloc.c

void
freerange (void *pa_start, void *pa_end)
{
  char *p;
  p = (char *)PGROUNDUP ((uint64)pa_start);
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    {
      REFCOUNT[PA2INDEX ((uint64)p)]
          = 1; // set to 1 so kfree decrement lands at 0
      kfree (p);
    }
}
```

Modify `kfree()` to decrement the reference count and only free the page when it reaches zero:

```c
// kernel/kalloc.c

void
kfree (void *pa)
{
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    panic ("kfree");

  // Decrement reference count; only free when it reaches zero.
  acquire (&reflock);
  if (--REFCOUNT[PA2INDEX ((uint64)pa)] > 0)
    {
      release (&reflock);
      return;
    }
  release (&reflock);

  // Fill with junk to catch dangling refs.
  memset (pa, 1, PGSIZE);

  r = (struct run *)pa;

  acquire (&kmem.lock);
  r->next = kmem.freelist;
  kmem.freelist = r;
  release (&kmem.lock);
}
```

`kfree()` no longer unconditionally frees. If the page is still referenced by another process, the decrement leaves `REFCOUNT > 0` and we return early.

Modify `kalloc()` to set the initial reference count to 1 when a page is allocated:

```c
// kernel/kalloc.c

void *
kalloc (void)
{
  struct run *r;

  acquire (&kmem.lock);
  r = kmem.freelist;
  if (r)
    kmem.freelist = r->next;
  release (&kmem.lock);

  if (r)
    {
      memset ((char *)r, 5, PGSIZE); // fill with junk
      acquire (&reflock);
      REFCOUNT[PA2INDEX ((uint64)r)] = 1; // reference count set to 1
      release (&reflock);
    }
  return (void *)r;
}
```

#### Step 4: Share Pages Instead of Copying in `uvmcopy()`

Instead of allocating new physical pages for the child, we map the child's PTEs to the **same physical pages** as the parent, mark both as read-only with the COW flag, and increment the reference count.

```c
//kernel/vm.c

int
uvmcopy (pagetable_t old, pagetable_t new, uint64 sz)
{
  pte_t *pte;
  uint64 pa, i;
  uint flags;

  for (i = 0; i < sz; i += PGSIZE)
    {
      if ((pte = walk (old, i, 0)) == 0)
        continue; // page table entry hasn't been allocated
      if ((*pte & PTE_V) == 0)
        continue; // physical page hasn't been allocated

      pa = PTE2PA (*pte);

      // only COW-mark pages that are originally writable
      if (*pte & PTE_W)
        *pte = (*pte | PTE_COW) & ~PTE_W;

      sfence_vma ();

      flags = PTE_FLAGS (*pte);
      if (mappages (new, i, PGSIZE, pa, flags) != 0)
        goto err;

      acquire (&reflock);
      REFCOUNT[PA2INDEX (pa)]++;
      release (&reflock);
    }
  return 0;

err:
  uvmunmap (new, 0, i / PGSIZE, 0);
  return -1;
}
```

Note that:

1. **Only writable pages get COW-marked.** Read-only pages (e.g. text segment) are safe to share without `PTE_COW`. An attempted user write still causes a protection fault and must not be turned into a writable mapping. These shared pages also need reference counting.
2. **`sfence_vma()`** is called after modifying the parent's PTE to flush stale TLB entries. Without this, the parent CPU might still use a cached writable mapping and bypass the COW mechanism.
3. **Correction: fork-failure cleanup must release every successfully installed child mapping's reference**, including shared read-only text pages. With reference-counted `kfree()`, `uvmunmap(new, 0, i / PGSIZE, 1)` releases these references while retaining pages still referenced by the parent. The historical `do_free=0` example above, together with the Step 8 code below, leaks references for shared pages without `PTE_COW`.

#### Step 5: Handle the COW Page Fault in `vmfault()`

When a process writes to a COW page, the CPU raises a **store page fault** (scause 15). The kernel must allocate a fresh page, copy the old content, and remap.

```c
// kernel/vm.c

uint64
vmfault (pagetable_t pagetable, uint64 va, int read)
{
  uint64 mem;
  struct proc *p = myproc ();
  pte_t *pte;

  if (va >= p->sz)
    return 0;
  va = PGROUNDDOWN (va);

  pte = walk (pagetable, va, 0);

  if (pte != 0 && (*pte & PTE_V) && (*pte & PTE_COW) && !(*pte & PTE_W))
    {
      if (!(*pte & PTE_U))
        return 0; // not a user page (e.g. guard page), kill the process

      uint64 pa = PTE2PA (*pte);

      if (read)
        {
          // read fault on COW page: re-set the read flag
          *pte = *pte | PTE_R;
          sfence_vma ();
          return pa;
        }

      // optimization: if the page only has 1 reference, no copy needed
      acquire (&reflock);
      if (REFCOUNT[PA2INDEX (pa)] == 1)
        {
          release (&reflock);
          *pte = (*pte & ~PTE_COW) | PTE_W;
          sfence_vma ();
          return pa;
        }
      else
        {
          release (&reflock);
          uint flag = (PTE_FLAGS (*pte) & ~PTE_COW)
                      | PTE_W; // clear COW flag and set write flag

          if ((mem = (uint64)kalloc ()) == 0)
            return 0;

          memmove ((char *)mem, (char *)pa, PGSIZE);

          uvmunmap (pagetable, va, 1, 1);
          if (mappages (pagetable, va, PGSIZE, mem, flag) != 0)
            {
              kfree ((void *)mem);
              return 0;
            }
          return mem;
        }
    }
  else
    {
      // lazy allocation page fault (from earlier lab)
      if (ismapped (pagetable, va))
        return 0;
      mem = (uint64)kalloc ();
      if (mem == 0)
        return 0;
      memset ((void *)mem, 0, PGSIZE);
      if (mappages (p->pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0)
        {
          kfree ((void *)mem);
          return 0;
        }
      return mem;
    }
}
```

`vmfault()` would perform:

1. **Guard check `!(*pte & PTE_U)`**: The guard page (set by `uvmclear()`) has `PTE_W` but not `PTE_U`. During fork, `uvmcopy` marks it as COW. If a child triggers a fault on it, return 0 to kill the process, matching the intended behavior of a guard page violation.

2. **REFCOUNT == 1 optimization**: If this is the last (or only) reference to the physical page, there's no need to copy. We only need to clear `PTE_COW` and set `PTE_W`. This would happen when the one process has exited but another remains.

3. **General case handling (REFCOUNT > 1)**: Allocate a new page, `memmove` the content, unmap the old mapping (which calls `kfree()` → decrements `REFCOUNT`), and map the new page with write permission.

4. **`sfence_vma()`** is called after every PTE modification to ensure the TLB is flushed.

#### Step 6: Hook Page Faults in `usertrap()`

Page faults would be delivered to `usertrap()` in `kernel/trap.c`.

```c
//kernel/trap.c

  else if ((r_scause () == 15 || r_scause () == 13)
           && vmfault (p->pagetable, r_stval (), (r_scause () == 13) ? 1 : 0)
                  != 0)
    {
      // page fault on lazily-allocated page or cow fork page
    }
```

`r_stval()` contains the faulting virtual address. The third argument tells `vmfault()` whether this is a read fault (`1`) or a write fault (`0`).

When a COW fault cannot be resolved (e.g. out of memory), `vmfault()` returns 0 (failure), execution would fall through to the `else` branch which prints a diagnostic and kills the process.

#### Step 7: Handle COW Pages when Kernel Writes in `copyout()`

`copyout()` copies data from the kernel into user space. It uses `walkaddr()` to translate the virtual address, then writes directly to the physical page. If that page is COW, we must resolve it first, otherwise the kernel would silently corrupt a shared page.

```c
// kernel/vm.c

int
copyout (pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;
  pte_t *pte;

  while (len > 0)
    {
      va0 = PGROUNDDOWN (dstva);
      if (va0 >= MAXVA)
        return -1;

      pa0 = walkaddr (pagetable, va0);
      if (pa0 == 0)
        {
          if ((pa0 = vmfault (pagetable, va0, 0)) == 0) // lazy allocation
            return -1;
        }

      pte = walk (pagetable, va0, 0);

      if (*pte & PTE_COW) // Trying to write to a COW page
        {
          if ((pa0 = vmfault (pagetable, va0, 0)) == 0)
            return -1;
        }

      // forbid copyout over read-only user text pages.
      if ((*pte & PTE_W) == 0)
        return -1;

      n = PGSIZE - (dstva - va0);
      if (n > len)
        n = len;
      memmove ((void *)(pa0 + (dstva - va0)), src, n);

      len -= n;
      src += n;
      dstva = va0 + PGSIZE;
    }
  return 0;
}
```

`copyout()` would resolve the address and check for lazy allocation. Then it checks whether the PTE is still COW. If so, call `vmfault()` to perform the copy-on-write. After the fault is resolved, `pa0` points to a fresh writable page and the `memmove` proceeds safely.

#### Step 8: Decrement REFCOUNT for COW Pages in `uvmunmap()`

**Correction: the historical snippet below is not a general reference-counting rule.** `do_free=0` normally removes a mapping without releasing ownership of its physical page, as when replacing a mapping while retaining the same page. When a mapping's ownership is being released (for example, during exit or failed-fork cleanup), use reference-counted `kfree()` for every owned page. Whether a page has `PTE_COW` does not determine whether it is shared.

```c
// kernel/vm.c

void
uvmunmap (pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    panic ("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE)
    {
      if ((pte = walk (pagetable, a, 0)) == 0)
        continue;
      if ((*pte & PTE_V) == 0)
        continue;
      uint64 pa = PTE2PA (*pte);
      if (do_free)
        {
          kfree ((void *)pa);
        }
      else if (*pte & PTE_COW)
        {
          acquire (&reflock);
          REFCOUNT[PA2INDEX (pa)]--;
          release (&reflock);
        }
      *pte = 0;
    }
}
```

In the historical snippet, the `do_free=0` path decrements only pages with `PTE_COW`. That misses shared read-only pages during failed-fork cleanup. A direct decrement also bypasses `kfree()`'s handling when the count reaches zero.

A page without `PTE_COW` can have a reference count greater than 1: `uvmcopy()` above shares read-only text pages and increments their counts. `kalloc()` initializes a newly allocated page's count to 1, but sharing can increase it. `PTE_COW` means a mapping needs copy-on-write handling; it is not a shared-page flag. Keep the examples above as a record of the implementation, but apply these corrections before reusing them.
