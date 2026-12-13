# Assignment 1: Numeric Data Inspector

## A. Project Overview

This assignment is an introductory x86-64 assembly task in NASM syntax using SASM. The goal of Numeric Data Inspector is to show how numbers of different sizes, constants, and signed values are stored in memory and processed through CPU registers during execution.

In the implementation, variables of different sizes (`byte`, `word`, `dword`, `qword`), a negative value, and a constant are declared in `.data`, transferred through registers into `.bss`, and used for addition, subtraction, multiplication, division (quotient and remainder), and signed addition, with all outputs verified in the SASM debugger.

---

## B. Environment and Program Structure

The program was written and checked in SASM for the x86-64 architecture using the NASM assembler (Intel syntax), with register and memory inspection in the GDB debugger.

The code is split into three sections:
- `section .data` holds the initialized variables and the `MULTIPLIER` constant.
- `section .bss` reserves uninitialized memory with `resq` for saved values and arithmetic results.
- `section .text` contains the executable instructions.

Execution begins at the `main:` label declared with `global main`. CPU registers are used to load values and run operations directly in the processor, while memory in `.data` and `.bss` stores the input data, copied values, and final results.

---

## C. Data Representation

The program uses data declarations of different widths in `section .data`:
- `byte_value` (`db`) takes **1 byte (8 bits)**
- `word_value` (`dw`) takes **2 bytes (16 bits)**
- `dword_value` (`dd`) takes **4 bytes (32 bits)**
- `qword_value`, `first_number`, `second_number`, and `signed_number` (`dq`) each take **8 bytes (64 bits)**

- **Difference between `db`, `dw`, `dd`, and `dq`:** All four directives define and initialize data in memory, differing only in width: `db` is 1 byte (8 bits), `dw` is 2 bytes (16 bits), `dd` is 4 bytes (32 bits), and `dq` is 8 bytes (64 bits).
- **Difference between a variable and a constant in NASM:** Memory variables (`byte_value`, `first_number`, `stored_byte`, etc.) occupy memory locations with addresses and can be read or updated during execution, whereas `MULTIPLIER equ 3` is an assembler constant with no memory address of its own—NASM substitutes its value directly during assembly.

Hexadecimal notation makes binary data easier to read because each hex digit represents four bits. For example, decimal `42` (`0x2A`) is `00101010` in binary (8-bit form) and `0x2A` in hexadecimal.

Unsigned values represent only non-negative numbers, whereas signed values use two's complement representation so negative numbers such as `-37` and the resulting `-29` can be stored and processed alongside positive values.

On x86-64, memory uses little-endian ordering, storing the least significant byte at the lowest address. For `qword_value` (`0x1122334455667788`), the bytes in memory from lowest address to highest address appear as: `88 77 66 55 44 33 22 11`.

### Data Representation Analysis

1. **What is the difference between binary, decimal, and hexadecimal number systems?**  
   Binary (base-2) uses only `0` and `1` and matches how digital circuits store electrical states. Decimal (base-10) uses digits `0–9` and is the everyday counting system people are used to. Hexadecimal (base-16) uses `0–9` and `A–F`, where each hex digit maps directly to four binary bits, making long bit sequences and memory addresses much shorter and easier to read.

2. **Convert 42 from decimal to binary and hexadecimal.**  
   In 8-bit binary, `42` is `00101010` (or `101010` without leading zeros, since $32 + 8 + 2 = 42$). In hexadecimal, it is `0x2A` (since $2 \times 16 + 10 = 42$).

3. **How many bits are contained in a byte, word, doubleword, and quadword?**  
   A byte contains **8 bits**, a word contains **16 bits**, a doubleword (`dword`) contains **32 bits**, and a quadword (`qword`) contains **64 bits**.

4. **What is the difference between signed and unsigned integers?**  
   Unsigned integers only represent non-negative values ($0$ and above), so all bits go toward the magnitude. Signed integers represent both negative and positive values (as well as zero), using two's complement so negative numbers can be handled properly.

5. **How is a negative integer represented using two's complement?**  
   To form a negative number in two's complement, take its positive magnitude, invert all bits (`0` becomes `1` and `1` becomes `0`), and add `1`. This lets the processor use the same addition hardware for signed and unsigned values without special-case logic for subtraction.

6. **Why does x86-64 use little-endian byte ordering?**  
   Little-endian stores the least significant byte at the lowest memory address. That makes it convenient for hardware to read smaller units (like a byte, word, or doubleword) from the same starting address without recalculating byte offsets.

7. **Explain the difference between a CPU register and a memory location.**  
   A CPU register is a compact, high-speed storage location integrated directly inside the processor core, providing minimal access latency at the cost of limited capacity and a small number of available registers. By contrast, a memory location resides in main memory (RAM) at a specific address, offering much larger storage capacity while requiring more clock cycles to access than a register.

8. **What happens when a value is loaded into a 64-bit register using `MOVZX`?**  
   `MOVZX` (move with zero-extension) copies a smaller value (such as a byte or word) into a wider destination register and sets all remaining upper bits to `0`. This keeps leftover bits from earlier operations from corrupting the value.

9. **What is the difference between `MOV` and `MOVZX`?**  
   `MOV` copies data between operands of matching sizes without changing bit width (though writing to a 32-bit register like `eax` automatically zero-extends into the upper 32 bits of `rax` on x86-64). `MOVZX` specifically takes a narrower source operand (like a byte or word) and widens it into a larger destination register by filling all upper bits with `0`.

10. **What is the role of the instruction pointer and general-purpose registers in program execution?**  
    The instruction pointer (`RIP` on x86-64) keeps track of the memory address of the next instruction to fetch and run. General-purpose registers hold working numbers, addresses, and intermediate or final calculation results while the program executes.

---

## D. Implementation and Results

In the transfer stage, data from `.data` is moved into registers and saved into reserved `resq` variables in `.bss`. `MOVZX` loads `byte_value` and `word_value` into wider registers while zero-extending the upper bits, writing to `eax` loads `dword_value` and clears the upper 32 bits of `rax`, and `MOV` transfers `qword_value`, `first_number`, and `second_number` into 64-bit registers before writing all six values to `stored_byte`, `stored_word`, `stored_dword`, `stored_qword`, `stored_first`, and `stored_second`.

In the arithmetic stage, `ADD` computes `125 + 8 = 133` (`res_add`) and `-37 + 8 = -29` (`res_signed_add`), `SUB` computes `125 - 8 = 117` (`res_sub`), and `IMUL` computes `125 * 8 = 1000` (`res_mul`). For division, `RDX` is cleared with `XOR RDX, RDX` before `DIV` divides the `RDX:RAX` dividend (`125`) by `second_number` (`8`), saving the quotient `15` in `res_div_quot` and the remainder `5` in `res_div_rem`.

### Expected vs. Actual Results

| Item | Expected | Actual (SASM / GDB) | Status |
| :--- | :--- | :--- | :--- |
| `stored_byte` (`0x2A`) | `0x2a` (42) | `0x000000000000002a` | Match |
| `stored_word` (`0x1234`) | `0x1234` | `0x0000000000001234` | Match |
| `stored_dword` (`0x12345678`) | `0x12345678` | `0x0000000012345678` | Match |
| `stored_qword` (`0x1122334455667788`) | `0x1122334455667788` | `0x1122334455667788` | Match |
| `stored_first` | `125` | `125` | Match |
| `stored_second` | `8` | `8` | Match |
| `ADD` (`125 + 8`) -> `res_add` | `133` | `133` | Match |
| `SUB` (`125 - 8`) -> `res_sub` | `117` | `117` | Match |
| `IMUL` (`125 * 8`) -> `res_mul` | `1000` | `1000` | Match |
| `DIV` quotient (`125 / 8`) -> `res_div_quot` | `15` | `15` | Match |
| `DIV` remainder (`125 % 8`) -> `res_div_rem` | `5` | `5` | Match |
| Signed `ADD` (`-37 + 8`) -> `res_signed_add` | `-29` | `-29` (`0xffffffffffffffe3` in `rax`) | Match |

### Verification Screenshots


- Registers (`info registers`):

<img src="docs/screenshots/registers.png" alt="Registers" width="480" />

- Part B Memory Values (`stored_*`):

<img src="docs/screenshots/memory_transfer.png" alt="Memory Transfer" width="480" />

- Part C Arithmetic Results (`res_*`):

<img src="docs/screenshots/memory_arithmetic.png" alt="Memory Arithmetic" width="480" />

---

## E. Instructions to Assemble and Run

1. Open `src/numeric_inspector.asm` in **SASM** (or paste the code into a new SASM project file).
2. Open **Settings -> Build** and confirm that **NASM** is selected as the assembler and **x64** mode is enabled.
3. Click **Build** (or press `Ctrl+F9`) to assemble and link the program.
4. Click **Run** to execute the program, or start **Debug** (`F5`) and inspect registers (`info registers`) and memory variables (`x/gx &stored_byte`, `x/gd &res_add`, etc.) in the GDB command bar.

---

## F. Reflection

Assembly language is not completely new from college experience, though prior practice was limited and the language still feels harder than other programming languages. Working closer to the processor made a strong impression because low-level control feels much more engaging than abstract code, and assembly itself exists to make machine instructions readable instead of working directly with raw binary. Instructions define the actions to take, memory holds data and results across steps, and registers act as fast working locations where the processor loads values and executes those instructions, so all three depend on one another during execution, even though the exact mechanics of their interaction still take time to fully grasp. Practical challenges also included matching operand and register sizes carefully, clearing `rdx` before `div`, and double-checking everything step by step in the debugger.

The main difference between assembly and high-level languages is how much hardware detail is exposed: high-level languages hide low-level mechanics and are easier to pick up, whereas assembly is more verbose and requires explicit control over registers and operations. In practice, assembly is used selectively, such as in microcontrollers, drivers, bootloaders, cryptography, performance-critical routines, or reverse engineering, while other languages cover most everyday development, including web applications, mobile apps, games, and backend systems.
