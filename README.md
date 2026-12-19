# One Prompt, One Program: Measuring the Efficiency of AI-Generated MIPS Assembly

Computer Organization project, Fall 2026, Nile University.

AI models are usually judged on whether their code works, not on how efficiently it runs. This project asks two questions about MIPS assembly written by an AI model from **one simple prompt**:

1. Does the program work?
2. If it does, how efficiently does it run on a single-cycle processor compared with a reference version optimized for instruction count?

## Study design

- **Programs (6):** sorting, matrix multiplication, string processing, recursive Fibonacci, linked-list traversal, checksum.
- **Versions per program (4):** one human-written, optimized **reference** and three AI versions, for 24 programs in total.
- **AI models:** Gemini (AI 1), Claude (AI 2), ChatGPT (AI 3). Each model got the same prompt template for each program, once, in a fresh chat, with no extra guidance or follow-up (except for standardizing variables such as array length). The template asks for QtSPIM-compatible code and gives no hints about registers or technique. This gives 18 AI programs. Tested on 15/12/2026.
- **Program constraints:** sorting is bubble sort on an array of 8; matrix multiplication uses 3x3 matrices; string processing uses a 256-character input (same text for every version); recursive Fibonacci is tested with n = 8 (reference valid range 0 to 46); linked-list traversal is heap-allocated, built from user input (length 3, values 1->2->3); checksum is array-based, from user input (array size 8).
- **Correctness:** every program is run in QtSPIM. It passes if it assembles, runs without an exception and produces the correct result. Failures are recorded with a reason.
- **Instruction counts:** every passing program is run in MARS to record its total executed instructions and their mix (ALU, Memory, Branch, Jump, Other). MARS counts loads and stores together as Memory, so `lw` is counted separately and `sw` is the Memory count minus `lw`.

## Delay model

Component delays are taken from Patterson and Hennessy, *Computer Organization and Design*, 5th ed., Figure 4.26 (page 275). The jump time is our own assumption, because the figure has no jump.

| Instruction type | Time (ps) |
|---|---|
| R-type | 600 |
| `lw` | 800 |
| `sw` | 700 |
| `beq` | 500 |
| `j` | 200 |

The clock period is 800 ps, set by `lw`. From this we compute four measures for each program:

- **Single-cycle time.** The instruction count multiplied by the clock period.
- **Ideal time.** The sum, over every instruction type, of the number of instructions of that type multiplied by the time that type needs.
- **Time lost to the single clock.** The difference between the single-cycle time and the ideal time, as a percentage of the single-cycle time.
- **Slowdown.** The single-cycle time of an AI program divided by the single-cycle time of the reference version.

## Results

17 of the 18 AI programs passed (94%). The only failure is AI 1 on matrix multiplication, which did not assemble because the matrix elements were declared across multiple lines in the `.data` section, which QtSPIM rejects with a syntax error.

Across the passing programs, the AI versions took about 1.7 times as long as the references on average, and none matched or beat a reference.

| Program | Average AI slowdown | Reference time lost | Average AI time lost |
|---|---|---|---|
| Sorting | 1.65× | 27.1% | 27.8% |
| Matrix multiplication | 1.74× | 24.4% | 26.1% |
| String processing | 1.74× | 24.3% | 30.1% |
| Recursive Fibonacci | 1.81× | 26.0% | 27.9% |
| Linked-list traversal | 1.28× | 23.1% | 27.2% |
| Checksum | 2.05× | 24.1% | 28.3% |

The AI programs also lose more of their time to the single clock, about 28% against about 25% for the references, because their extra instructions are mostly ALU, branch and jump instructions that finish before the clock tick ends.

The full tables, instruction-mix shares and per-program analysis are in the [report](report/ORG_PROJECT_report.pdf).

## Repository layout

```
.
├── <Program>/
│   ├── reference_code.asm        # human-written, optimized for instruction count
│   ├── gemini_<program>.asm      # AI 1
│   ├── claude_<program>.asm      # AI 2
│   └── chatgpt_<program>.asm     # AI 3
├── results/                      # spreadsheet with counts, times and charts
└── report/                       # the paper
```

Programs: `Sorting`, `Matrix_Multiply`, `String_Processing`, `Recursive_Fibonacci`, `Linked_List`, `Checksum`.

## Reproducing the results

1. Open a program in **QtSPIM** and check that it assembles and prints the correct output for the input listed in the report's Program Constraints section.
2. Open the same file in **MARS**, run it and record the total instruction count and the per-type counts from the instruction statistics tool.
3. Enter the counts in the results spreadsheet. The single-cycle time, ideal time, time lost and slowdown are computed from them as defined above.

## Team

Mohamed Kashta, Mark Fady, Lina Amr, Karim Abotabl, Jomana Abdelrahman, Habiba Mohamed.
