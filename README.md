# One Prompt, One Program: Measuring the Efficiency of AI-Generated MIPS Assembly

Computer Organization project, Fall 2026, Nile University.

AI models are usually judged on whether their code works, not on how efficiently it runs. This project asks two questions about MIPS assembly written by an AI model from **one simple prompt**:

1. Does the program work?
2. If it does, how efficiently does it run on a single-cycle processor compared with a reference version optimized for instruction count?

## Study design

- **Programs:** sorting, matrix multiplication, string processing, recursive Fibonacci, linked-list traversal and checksum.
- **Versions of each program:** one human-written reference, optimized for instruction count, and one version from each of three AI models.
- **AI models:** Gemini (AI 1), Claude (AI 2) and ChatGPT (AI 3). Each model got the same prompt template for each program, once, in a fresh chat, with no extra guidance or follow-up (except for standardizing variables such as array length). The template asks for QtSPIM-compatible code and gives no hints about registers or technique. Tested on 15/12/2026.
- **Program constraints:** sorting is limited to bubble sort; the other programs use fixed small inputs (matrix size, input string, Fibonacci index, list contents and array size) listed in the report's Program Constraints section.
- **Correctness:** every program is run in QtSPIM. It passes if it assembles, runs without an exception and produces the correct result. Failures are recorded with a reason.
- **Instruction counts:** every passing program is run in MARS to record its total executed instructions and their mix (ALU, Memory, Branch, Jump, Other). MARS counts loads and stores together as Memory, so `lw` is counted separately and `sw` is the Memory count minus `lw`.

## Delay model

Component delays are taken from Patterson and Hennessy, *Computer Organization and Design*, 5th ed., Figure 4.26. The jump time is our own assumption, because the figure has no jump.

Each instruction type (R-type, `lw`, `sw`, `beq`, `j`) needs only the components it uses, and the clock period is set by the slowest instruction, `lw`. The exact delays are in the report. From this we compute four measures for each program:

- **Single-cycle time.** The instruction count multiplied by the clock period.
- **Ideal time.** The sum, over every instruction type, of the number of instructions of that type multiplied by the time that type needs.
- **Time lost to the single clock.** The difference between the single-cycle time and the ideal time, as a percentage of the single-cycle time.
- **Slowdown.** The single-cycle time of an AI program divided by the single-cycle time of the reference version.

## Results

Almost all of the AI programs passed. The only failure is AI 1 on matrix multiplication, which did not assemble because the matrix elements were declared across multiple lines in the `.data` section, which QtSPIM rejects with a syntax error.

Across the passing programs, the AI versions took noticeably longer than the references, and none matched or beat a reference. Linked-list traversal came closest to the reference and checksum was furthest from it.

The AI programs also lose more of their time to the single clock than the references, because their extra instructions are mostly ALU, branch and jump instructions that finish before the clock tick ends.

The full tables, instruction-mix shares and per-program analysis are in the [report](report/ORG_PROJECT_report.pdf).

## Repository layout

```
.
├── README.md
├── .gitignore
├── Checksum/
│   ├── reference_code.asm
│   ├── gemini_checksum.asm
│   ├── claude_checksum.asm
│   └── chatgpt_checksum.asm
├── Linked_List/
│   ├── reference_code.asm
│   ├── gemini_linked_list.asm
│   ├── claude_linked_list.asm
│   └── chatgpt_linked_list.asm
├── Matrix_Multiply/
│   ├── reference_code.asm
│   ├── gemini_matrix_multiply.asm
│   ├── claude_matrix_multiply.asm
│   └── chatgpt_matrix_multiply.asm
├── Recursive_Fibonacci/
│   ├── reference_code.asm
│   ├── gemini_fibonacci.asm
│   ├── claude_fibonacci.asm
│   └── chatgpt_fibonacci.asm
├── Sorting/
│   ├── reference_code.asm
│   ├── gemini_sorting.asm
│   ├── claude_sorting.asm
│   └── chatgpt_sorting.asm
├── String_Processing/
│   ├── reference_code.asm
│   ├── gemini_string_processing.asm
│   ├── claude_string_processing.asm
│   └── chatgpt_string_processing.asm
├── results/
│   └── ORG_PROJECT_template_sheet.xlsx   # counts, times and charts
└── report/
    └── ORG_PROJECT_report.pdf            # the paper
```

In each program folder, `reference_code.asm` is the human-written version and the other three files are the AI versions (Gemini, Claude, ChatGPT).

## Reproducing the results

1. Open a program in **QtSPIM** and check that it assembles and prints the correct output for the input listed in the report's Program Constraints section.
2. Open the same file in **MARS**, run it and record the total instruction count and the per-type counts from the instruction statistics tool.
3. Enter the counts in the results spreadsheet. The single-cycle time, ideal time, time lost and slowdown are computed from them as defined above.

## Team

Mohamed Kashta, Mark Fady, Lina Amr, Karim Abotabl, Jomana Abdelrahman, Habiba Mohamed.
