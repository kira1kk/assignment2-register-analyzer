# Register and Memory Operations Analyzer
 
## A. Project Overview
 
### Assignment
This assignment is to write an x86-64 NASM program that demonstrates four topics:
 
- how the general-purpose registers are organized (64-, 32-, 16- and 8-bit parts)
- how data is addressed in memory
- how arithmetic changes the processor flags
- how bitwise instructions work
 
The program is built and debugged in SASM (x64 mode) on Linux.
 
### Purpose of the analyzer
The program is a controlled experiment, not a normal application. It has almost no output. Each section sets up a known situation, and breakpoints in the SASM debugger let us read registers, flags and memory at that moment and compare them with predictions.
 
### What the program does
1. **Register operations:** loads values into RAX, RBX, RCX and RDX. It then modifies only their lower parts (AL, AH, AX, EAX and so on) to show how the parts overlap.
2. **Addressing modes:** reads from the array `numbers` using register, immediate, direct, register indirect, based-indexed, displacement and indexed-plus-displacement addressing. The results go to variables in `.bss`.
3. **Processor flags:** performs `25 - 25`, `3 - 5` (16-bit) and `127 + 1` (8-bit). After each one it copies ZF, CF, SF and OF into memory with `SETcc`.
4. **Bitwise operations:** applies AND, OR, XOR and NOT to `0x3C` and `0x0F` and stores each result.
 
The program prints nothing. It returns 0 and is inspected with the debugger.
 
## B. Register Organization
 
### General-purpose registers and their parts
RAX, RBX, RCX and RDX are 64 bits wide. Each can be accessed in smaller pieces:
 
| 64-bit | 32-bit | 16-bit | High 8-bit | Low 8-bit |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |
 
The smaller names are views of the same physical register. Changing AL changes the lowest byte of RAX. AH is bits 8 to 15.
 
**Why writing EAX zeroes the upper half of RAX.** In 64-bit mode, any instruction that writes a 32-bit register sets bits 32 to 63 to zero. Writes to 8-bit and 16-bit parts leave the other bits untouched. The reason is a design decision: zeroing avoids dependencies on the old upper bits and keeps 32-bit code fast. This is why `mov eax, 0xAABBCCDD` gives `0x00000000AABBCCDD`, and why `xor edx, edx` is enough to clear all of RDX.
 
### Special-purpose registers
 
| Register | Purpose | General calculations? | Role |
|---|---|---|---|
| RIP | Instruction pointer | No | Holds the address of the next instruction. It advances automatically after each instruction, and `ret` loads it from the stack. |
| RFLAGS | Processor flags | No | Single-bit status values (ZF, CF, SF, OF and others) set by arithmetic and logic instructions. `SETcc` and conditional jumps read them. |
| RSP | Stack pointer | No (reserved for the stack) | Points to the top of the stack. `push rbx` lowers it by 8, and `pop rbx` raises it by 8. |
| RBP | Base pointer | Possible, usually a frame pointer | The program copies RSP into it (`mov rbp, rsp`) because SASM expects this for debugging. |
| CS | Code segment | No | Selects the segment holding the executable code. |
| DS | Data segment | No | Selects the default data segment. |
| SS | Stack segment | No | Selects the segment holding the stack. |
| ES | Extra segment | No | An additional data segment. |
 
In 64-bit mode on Linux the segment registers are mostly unused, because memory is flat and segments have base 0. They are still present for compatibility. The stack is used only for saving RBX here. `push rbx` at the start and `pop rbx` before `ret` keep the stack balanced and preserve a register that the C runtime expects to be unchanged.
 
### RAX relationships
 
| Step | Instruction | RAX |
|---|---|---|
| Load 64-bit value | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` |
| AL = 0x55 | `mov al, 0x55` | `0x123456789ABCDE55` |
| AX = 0x1122 | `mov ax, 0x1122` | `0x123456789ABC1122` |
| EAX = 0xAABBCCDD | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` |
 
The first three writes change only the lower 8 and 16 bits. The 32-bit write clears the upper 32 bits.
 
The same experiment is repeated for the other registers:
 
| Register | Sequence of results |
|---|---|
| RBX | `0x1111222233334444` → BL: `0x11112222333344AA` → BH: `0x111122223333BBAA` → BX: `0x111122223333CCCC` → EBX: `0x00000000DDDDDDDD` |
| RCX | `0x5555666677778888` → CL: `0x55556666777788AA` → CH: `0x555566667777BBAA` → CX: `0x555566667777CCCC` → ECX: `0x00000000DDDDDDDD` |
| RDX | `0x9999AAAABBBBCCCC` → DL: `0x9999AAAABBBBCC11` → DH: `0x9999AAAABBBB2211` → DX: `0x9999AAAABBBB3333` → EDX: `0x0000000044444444` |
 
Early in the program, `mov al, [byte_data]` replaces only AL. RAX held 100 (0x64) and all its upper bytes were zero, so it becomes 0x3A. Likewise `xor edx, edx` followed by `mov dx, [word_data]` leaves RDX = 0x1234.
 
### RIP, RSP and RFLAGS while stepping
- **RIP** increased after every instruction by the length of that instruction. Instructions have different lengths, so the increments vary. It never jumped, because the program has no branches.
- **RSP** dropped by 8 after `push rbx` (for example from `…E7E8` to `…E7E0` in my test run) and stayed constant until `pop rbx` raised it by 8 again. The exact addresses depend on the machine and on SASM, but the difference is always 8.
- **RFLAGS** was not changed by `mov`, `lea`, `push`, `pop` or `SETcc`. It changed only at `sub`, `add`, `and`, `or` and `xor`. For example, after `sub rax, 25` it showed ZF set, while after `add al, 1` it showed OF and SF set. `not` left it unchanged.
 
### Screenshots
 
![Screenshot](docs/screenshots/l55.png)
![Screenshot](docs/screenshots/l56.png)
![Screenshot](docs/screenshots/l57.png)
![Screenshot](docs/screenshots/l58.png)
![Screenshot](docs/screenshots/l59.png)
![Screenshot](docs/screenshots/l86.png)
![Screenshot](docs/screenshots/l113.png)
![Screenshot](docs/screenshots/l122.png)
![Screenshot](docs/screenshots/l131.png)
![Screenshot](docs/screenshots/l140.png)
![Screenshot](docs/screenshots/l144.png)
![Screenshot](docs/screenshots/l148.png)
![Screenshot](docs/screenshots/l152.png)
![Screenshot](docs/screenshots/l154(1).png)
![Screenshot](docs/screenshots/l154(2).png)

 
## C. Addressing Modes
 
`numbers` is an array of five 8-byte values: 10, 20, 30, 40 and 50. Each element is 8 bytes, so element `i` is at offset `i * 8`. RBX holds the address of the array (`lea rbx, [numbers]`).
 
| Mode | Instruction | Effective address | Value |
|---|---|---|---|
| Register | `mov rax, rbx` | none | copy of RBX |
| Immediate | `mov rcx, 100` | none | 100 |
| Direct (RIP-relative) | `mov rax, [numbers]` | `numbers` | 10 |
| Register indirect | `mov rax, [rbx]` | RBX | 10 |
| Based-indexed | `mov rax, [rbx + rcx*8]` (RCX=2) | RBX + 16 | 30 |
| Displacement | `mov rax, [rbx + 8]` | RBX + 8 | 20 |
| Indexed + displacement | `mov rax, [rbx + rcx*8 + 8]` (RCX=1) | RBX + 16 | 30 |
| Indexed + displacement | `mov rax, [rbx + rcx*8 + 16]` (RCX=2) | RBX + 32 | 50 |
 
### Operands
An **operand** is the data an instruction works on. A **register operand** names a register. An **immediate operand** is a constant written in the instruction itself, such as `100`. In NASM, the **destination comes first** and the **source second**, so `mov rcx, 100` means "copy 100 into RCX". Square brackets mean "the value stored at this address" rather than the address itself.
 
### The modes
- **Register addressing:** both operands are registers. No memory is accessed.
- **Immediate addressing:** the source is a constant. No memory is accessed.
- **Direct addressing:** the address is a fixed label. With `default rel` the assembler encodes it relative to RIP, so the code works wherever it is loaded.
- **Register indirect:** the address is stored in a register. `lea` loads the address of `numbers` into RBX, and `[rbx]` then reads what is stored there. Changing RBX changes which data is read.
- **Based-indexed:** the address is `base + index × scale`. Here the base is RBX (start of the array), the index is RCX (which element) and the scale is 8 (size of one element). This is how an array loop is written.
- **Displacement:** a constant offset is added to the base, so `[rbx + 8]` is the second element. The displacement is part of the instruction and is fixed.
- **Indexed + displacement:** all parts are combined: `base + index*scale + displacement`. The two examples show that different combinations can reach the same element. `[rbx + 1*8 + 8]` and `[rbx + 2*8]` are both `numbers[2]`.
 
### Results stored in memory
 
| Variable | Value |
|---|---|
| `direct_result` | 10 |
| `indirect_result` | 10 |
| `indexed_result` | 30 |
| `second_element` | 20 |
| `third_element` | 30 |
| `fifth_element` | 50 |
 
### Screenshots
 
**Memory window with `numbers` and the result variables**
 
![Addressing mode memory](screenshots/03_addressing_memory.png)
 
## D. Processor Flags
 
| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |
 
I confirmed this table by running the program in a debugger. Each flag was also stored as 0 or 1 by `SETcc` in `zf_test_flags`, `borrow_flags` and `of_test_flags` (order ZF, CF, SF, OF):
 
| Array | Stored bytes |
|---|---|
| `zf_test_flags` | 01 00 00 00 |
| `borrow_flags` | 00 01 01 00 |
| `of_test_flags` | 00 00 01 01 |
 
### The flags
- **ZF (Zero Flag):** set when the result is zero.
- **CF (Carry Flag):** set when an unsigned operation carries out of, or borrows into, the top bit. It tells us an *unsigned* result did not fit.
- **SF (Sign Flag):** a copy of the most significant bit of the result. It is 1 when the result would be negative if read as signed.
- **OF (Overflow Flag):** set when a *signed* result does not fit in the register size, so that the sign is wrong.
 
### Why each operation gives its combination
- **25 - 25 = 0:** the result is zero, so ZF = 1. No borrow is needed (CF = 0), the top bit is 0 (SF = 0) and there is no signed overflow (OF = 0).
- **3 - 5 (16-bit):** unsigned, 3 is smaller than 5, so a borrow is needed and CF = 1. The result is `0xFFFE`, whose top bit is 1, so SF = 1. As a signed number, `0xFFFE` is -2, which is correct (3 - 5 = -2), so OF = 0. This shows that CF and OF are independent: the same bits can be an unsigned error and a signed success.
- **127 + 1 (8-bit):** the result is `0x80`. Unsigned, 128 fits in 8 bits, so CF = 0. Signed, `0x80` is -128, but the correct answer is +128, which does not fit in a signed byte. So OF = 1. The top bit is 1, so SF = 1.
 
### Unsigned carry versus signed overflow
CF and OF report problems for different interpretations of the same bits. CF concerns unsigned arithmetic. OF concerns signed arithmetic. The processor sets both on every operation, and the programmer decides which one matters. Conditional jumps for unsigned comparisons test CF, and those for signed comparisons test SF and OF.
 
The debugger also showed other flags changing (PF for parity, AF for auxiliary carry). They are not part of this experiment. `SETcc` does not modify any flag, which is why the four flags can be read one after another.
 
### Screenshots
 
**Flags after 25 - 25**
 
![Flags zero](screenshots/04_flags_zero.png)
 
**Flags after 3 - 5**
 
![Flags carry](screenshots/05_flags_carry.png)
 
**Flags after 127 + 1**
 
![Flags overflow](screenshots/06_flags_overflow.png)
 
## E. Bitwise Operations
 
| Operation | Operand A | Operand B | Result |
|---|---|---|---|
| AND | 0x3C (0011 1100) | 0x0F (0000 1111) | 0x0C (0000 1100) |
| OR | 0x3C (0011 1100) | 0x0F (0000 1111) | 0x3F (0011 1111) |
| XOR | 0x3C (0011 1100) | 0x0F (0000 1111) | 0x33 (0011 0011) |
| NOT | 0x3C (0011 1100) | none | 0xC3 (1100 0011) |
 
### How they differ
- **AND:** a result bit is 1 only if both input bits are 1. Here B is a mask for the low four bits, so it keeps the low nibble of A (`1100`) and clears the high nibble.
- **OR:** a result bit is 1 if either input bit is 1. Here it forces the low four bits to 1 and keeps the high nibble (`0011`).
- **XOR:** a result bit is 1 if the input bits differ. The low nibble of A is flipped (`1100` becomes `0011`) and the high nibble is unchanged. XORing with a register's own value gives 0, which is why `xor eax, eax` clears a register.
- **NOT:** inverts every bit of one operand. It has no second operand.
 
### Flags
AND, OR and XOR set ZF, SF and PF according to the result and always clear CF and OF. At the breakpoint after the `and` the debugger shows only PF set, because 0x0C has an even number of one bits. NOT leaves all flags unchanged, because it is a simple inversion and not a calculation. At the two breakpoints around `not al`, the flags were identical.
 
### Results stored in memory
 
| Variable | Value |
|---|---|
| `and_result` | 0x0C |
| `or_result` | 0x3F |
| `xor_result` | 0x33 |
| `not_result` | 0xC3 |
 
### Screenshots
 
**AL after each operation and result variables in memory**
 
![Bitwise results](screenshots/07_bitwise_results.png)
 
## F. How to Compile and Run
 
**Environment:** Ubuntu x86-64 (in a UTM virtual machine) with `nasm`, `gcc`, `gdb` and SASM.
 
**Source file:** `src/register_analyzer.asm`
 
**SASM:**
1. Go to **Settings → Settings → Build**. Set the mode to **x64** and the assembler to **NASM**.
2. Open the source file with **File → Open**.
3. Build with **Build → Build** (Ctrl+F9). Run with F9 or start debugging with F5.
4. Show the registers and memory windows from the **Debug** menu, and add the variables you want to see.
5. The comments marked `BP` show where to set breakpoints. The program stops *before* the marked line runs, so you see the effect of the lines above it.
 
**Terminal:**
```bash
nasm -f elf64 -g -F dwarf src/register_analyzer.asm -o register_analyzer.o
gcc -no-pie register_analyzer.o -o register_analyzer
./register_analyzer    # prints nothing; inspect it with a debugger
echo $?                # prints 0
```
 
The last line of the source, `section .note.GNU-stack`, tells the linker that the program does not need an executable stack, which avoids a linker warning.
 
## G. Reflection
 
This project showed me that a register is not a single block of storage but a set of overlapping views. Writing AL, AX or EAX affects different parts of RAX, and the 32-bit write clears the upper half, which is easy to miss. I also learned how an address is formed from base, index, scale and displacement, and why this matches how arrays are laid out in memory. Instructions connect the two: they move data between memory and registers, update the flags as a side effect, and use RIP and RSP to keep track of where they are and where the stack is. Watching the flags in the debugger made the difference between unsigned carry and signed overflow concrete, and the bitwise operations showed how masks can select, set or flip individual bits.
 
The main challenges were predicting the exact values after partial register writes, keeping track of which instructions change the flags and which do not, and remembering that a breakpoint stops *before* a line runs. Compared with a high-level language, assembly has no variables, types or loops, only addresses, registers and the instructions that connect them, and the programmer is responsible for sizes, signedness and stack balance. This makes the code longer and easier to get wrong, but it shows what the processor actually does.
 

