# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations
## Project Overview
* This assignment is focused on x86-64 registers used in assembly programming, addressing modes to access data in memory, analysis of processor flags, and logical operations.
* The purpose of the Register and Memory Operations Analyzer is to demonstrate how the x86-64 CPU organizes, accesses, and manipulates data at the hardware level.
* Implemented functionality: Register Operations and Organization (general-purpose and special-purpose registers); Addressing Modes (direct memory addressing, indirect addressing, based-indexed addressing, displacement and indexed addressing); Processor Flags (zero flag, carry flag, sign flag, overflow flag); Bitwise Operations (and, or, xor, not).
## Register Organization
### General-Purpose Registers
General-purpose registers (RAX, RBX, RCX, RDX, etc.) are small, ultra-fast storage slots inside the CPU used for everyday calculations, moving data, and keeping track of array indexes.
### Register Sizes and Relationships
In x86-64, smaller registers are not separate storage boxes—they are smaller slices of the same 64-bit register. Using RAX as an example:
* RAX (64-bit): The entire register (bits 0–63).
* EAX (32-bit): The lower half of RAX (bits 0–31).
* AX (16-bit): The lower half of EAX (bits 0–15).
* AH and AL (8-bit each): AH is the upper byte of AX (bits 8–15), and AL is the lowest byte of AX (bits 0–7).

How modifying smaller registers affects larger ones:
* Changing AL or AH only updates that specific 8-bit slice; the rest of RAX stays the same.
* Changing AX only updates the bottom 16 bits; the upper 48 bits stay the same.
* Why writing to EAX clears the upper 32 bits of RAX: when writing a value to a 32-bit register (EAX), the CPU automatically fills the upper 32 bits of RAX with zeros. This prevents old leftover data from corrupting 64-bit memory addresses and helps modern CPUs run instructions faster without waiting on previous values in the upper bits.
### Special-Purpose Registers
Unlike general-purpose registers, special-purpose registers control how the program runs and track the state of the CPU:
* RIP (Instruction Pointer): Holds the memory address of the next instruction the CPU is about to run. Every time an instruction executes, RIP automatically moves forward by the exact number of bytes that instruction took up in memory.
* RFLAGS (Processor Flags): stores individual 1-bit flags (like ZF, CF, SF, and OF) that report what happened during the last math or logic instruction.
* RSP (Stack Pointer): points to the top of the program's stack in memory.
* RBP (Base Pointer): marks the base of the current function's stack frame to help locate local variables.
* Segment Registers (CS, DS, SS, ES): separate memory segments for Code, Data, Stack, and Extra data.
### Screenshots - all screenshots starting with "1_"
## Addressing Modes
### Register vs. Immediate Addressing
* Register Addressing (mov rax, rbx): Both operands are CPU registers. Data moves directly inside the processor, which is the fastest way to copy values.
* Immediate Addressing (mov rcx, 100): The source operand is a fixed constant number written directly inside the instruction. Constants can only be source operands, never destinations.

| Instruction |	Addressing Mode	| Destination Operand	| Source Operand |
mov rax, rbx
Register Addressing	rax (Register)	rbx (Register)
mov rcx, 100
Immediate Addressing	rcx (Register)	100 (Immediate)
mov rdx, 0x1234
Immediate Addressing	rdx (Register)	0x1234 (Immediate)


### Memory Addressing Modes & Address Calculation

When reading from an array in RAM, the CPU calculates the exact memory location using this formula:
\(\text{Effective\ Address}=\text{Base}+(\text{Index}\times \text{Scale})+\text{Displacement}\)
• Base: A register holding the starting address of the array (RBX).
• Index: A register holding which element position we want (RCX).
• Scale: The size of each element in bytes (8, because each 64-bit dq integer takes up 8 bytes).
• Displacement: A fixed number of bytes added to jump forward to a specific element.
How each mode was used on numbers dq 10, 20, 30, 40, 50:
1. Direct Memory Addressing (mov rax, [numbers]): Uses the variable name directly to read the first element (10) at offset 0.
2. Register Indirect Addressing (lea rbx, [numbers] then mov rax, [rbx]): LEA loads the starting memory address of numbers into RBX, and [rbx] reads the value (10) stored at that address.
3. Based-Indexed Addressing (mov rax, [rbx + rcx*8]): With RCX = 2, the CPU calculates Base + (2 * 8) = 16 bytes forward, loading the third element (30).
4. Displacement & Indexed Addressing:
   • numbers[1] ([rbx + 8]): Steps 8 bytes forward from RBX to get 20.
   • numbers[2] ([rbx + rcx*8 + 8] with RCX = 1): Calculates (1 * 8) + 8 = 16 bytes forward to get 30.
   • numbers[4] ([rbx + 32]): Steps 4 * 8 = 32 bytes forward to get 50.
## Processor Flags
### Part A: Why Zero Flag (ZF) Becomes 1

• Result: RAX = 0 | ZF = 1
• Explanation: The Zero Flag (ZF) checks whether all bits of the destination operand are 0. Because \(25 - 25 = 0\), every bit in RAX becomes 0, causing the CPU to set ZF = 1 (true, the result is zero).

### Part B: Why a Borrow Occurs in Unsigned Subtraction (CF)

• Result: AX = 0xFFFE | CF = 1
• Explanation: In unsigned arithmetic, 3 and 5 are treated as non-negative numbers. Because 3 is smaller than 5, subtracting 5 requires borrowing from a virtual 17th bit (\(2^{16} = 65536\)). The CPU records this unsigned underflow/borrow by setting the Carry Flag (CF = 1), wrapping the result around to \(65536 + 3 - 5 = 65534\) (0xFFFE).

### Part C: Relationship Between Sign Flag (SF) and the MSB
* Result: AX = 0xFFFE (1111 1111 1111 1110 in binary) | SF = 1
* Explanation: The Sign Flag (SF) is always an exact copy of the Most Significant Bit (MSB) (the leftmost bit—bit 15 in a 16-bit register) of the result. In two's complement signed representation, an MSB of 1 indicates a negative number (0xFFFE = -2), while an MSB of 0 indicates a positive number or zero. Because bit 15 of 0xFFFE is 1, SF is set to 1.

### Part D: Signed Overflow vs. Unsigned Carry (OF)
* Result: AL = 0x80 (1000 0000 in binary) | OF = 1, CF = 0
* Why adding 1 to 127 causes overflow: An 8-bit signed integer can only hold values from -128 to +127. 127 (0111 1111) is the maximum positive value. Adding 1 carries into the sign bit (bit 7), flipping it from 0 to 1 (1000 0000 = 0x80), which represents -128 in two's complement. Adding two positive numbers (+127 and +1) and getting a negative result (-128) is mathematically invalid in signed arithmetic, so the CPU sets OF = 1.
* Difference between Signed Overflow (OF) and Unsigned Carry (CF): The CPU doesn't know whether your numbers are signed or unsigned, so it updates both flags simultaneously:
* CF tracks unsigned boundaries (0 to 255 for 8-bit). Because \(127 + 1 = 128\) fits comfortably inside 0–255, there is no carry out of bit 7, so CF = 0.
* OF tracks signed boundaries (-128 to +127 for 8-bit). Because 128 exceeds +127 and flips the sign bit unexpectedly, OF = 1.
### Part E: Flag Analysis Table & Why Flag Combinations Differ
| Operation	| Result	| ZF	| CF	| SF	| OF |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 25 - 25 (64-bit) | 0 (0x0)	| 1	| 0	| 0	| 0 |
| 3 - 5 (16-bit) | 0xFFFE	| 0	| 1	| 1 |	0 |
| 127 + 1 (8-bit) | 0x80	| 0 |	0	| 1	| 1 |
* Why different operations produce different flag combinations: Each flag monitors a completely independent mathematical condition on the exact same bit pattern:
* In 25 - 25, the result is zero (ZF=1), non-negative (SF=0), and within both signed and unsigned bounds (CF=0, OF=0).
* In 3 - 5, 0xFFFE is an unsigned underflow (CF=1) and has a leading 1 bit (SF=1), yet in signed math -2 is completely valid (OF=0).
* In 127 + 1, 0x80 is a signed overflow (OF=1) with a leading 1 bit (SF=1), yet in unsigned math 128 fits easily within 8 bits without a carry (CF=0).

## Bitwise Operations
### AND Operation (`0x3C AND 0x0F = 0x0C`)
* AND compares each bit position independently and outputs 1 only if both corresponding bits are 1; otherwise, it outputs 0. It is commonly used as a bitmask to clear unwanted bits while preserving specific ones.
* Which bits remain set: Reading bit positions from right (bit 0) to left (bit 7), only bits 2 and 3 (0000 1100 = 0x0C) are 1 in both 0x3C (0011 1100) and 0x0F (0000 1111), so only those two bits remain set.
### OR Operation (`0x3C OR 0x0F = 0x3F`)
* OR compares each bit position and outputs 1 if at least one of the corresponding bits is 1; it outputs 0 only if both bits are 0. It is commonly used to set (force on) specific bits.
* Which bits are set in the result: Bits 0, 1, 2, 3, 4, and 5 (0011 1111 = 0x3F) are set to 1, because every position from bit 0 to bit 5 has a 1 in either 0x3C (0011 1100) or 0x0F (0000 1111).
### XOR Operation (`0x3C XOR 0x0F = 0x33`)
* XOR (Exclusive OR) outputs 1 only when the two corresponding bits are different (1 and 0, or 0 and 1), and outputs 0 when the bits are identical (0 and 0, or 1 and 1). It is used to toggle (flip) specific bits or zero out a register (xor rax, rax).
* Which bits differ between the operands: Comparing 0x3C (0011 1100) and 0x0F (0000 1111), they differ at bits 0, 1, 4, and 5 (0011 0011 = 0x33), while bits 2 and 3 are 1 in both (so they become 0).
### NOT Operation (`NOT 0x3C = 0xC3`)
* NOT is a unary operation (takes only one operand) that computes the one's complement by flipping every bit—turning every 0 into 1 and every 1 into 0 (0011 1100 becomes 1100 0011 = 0xC3).
* Why NOT does not modify processor flags: By x86 architectural design, NOT is treated strictly as a bit-inversion utility rather than an arithmetic or test instruction. Unlike AND, OR, and XOR (which clear CF/OF and update ZF/SF so you can branch on the result), NOT leaves all flags in RFLAGS completely untouched, allowing programs to invert a bitmask mid-calculation without losing existing condition flags from a prior cmp or sub.
### Bitwise Operations Analysis Table (Hex & 8-Bit Binary)
| Operation |	Operand A |	Operand B |	Result |
| :--- | :---: | :---: | :---: |
| AND | 0x3C (0011 1100) |	0x0F (0000 1111) |	0x0C (0000 1100) |
| OR | 0x3C (0011 1100)|	0x0F (0000 1111)|	0x3F (0011 1111) |
| XOR  | 0x3C (0011 1100)|	0x0F (0000 1111)|	0x33 (0011 0011)|
| NOT | 0x3C (0011 1100)|	— |	0xC3 (1100 0011)|
* Summary of Differences: AND acts as a filter (keeps only shared 1s), OR acts as a combiner (merges all 1s from both operands), XOR acts as a difference detector (highlights where bits disagree), and NOT acts as a total inverter (flips all 8 bits of a single operand without affecting flags).
### Screenshots - "4_"
## Instructions to Assemble and Run
1. Open *SASM*.
2. Verify environment configuration (*Settings > Build > Mode: x64, Assembler: NASM*).
3. Open the source file (*File > Open > src/register_analyzer.asm*).
4. Assemble and run (*Build > Build and run*).
5. For debugging: put breakpoints on lines and click *Debug > Debug* (*Stop* for finishing, *Show registers/memory* to inspect).
## Reflection
Completing this assignment helped me see how variables and arrays actually work at the hardware level. Watching AL, AX, and EAX modify parts of RAX in the SASM debugger made register sizes and zero-extension much clearer, while practicing memory addressing modes showed how array indexing like numbers[2] is calculated using a base address, scaled index, and byte offset.

I also learned how processor flags (ZF, CF, SF, OF) track signed and unsigned limits so the CPU can make decisions for loops and if statements, and how bitwise operations (AND, OR, XOR, NOT) are used in practice for masking, setting, and flipping individual bits. The main challenge was learning to use the SASM debugger properly—such as placing breakpoints right after math instructions before RFLAGS changed and adjusting the Memory viewer to display 1-byte (b) hex values accurately.

(I'm also sorry for the formatting. I'm kinda running out of time b4 deadline.)