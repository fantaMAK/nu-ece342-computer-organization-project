# Matrix Multiplication in MIPS (QtSpim)
# Computes C = A * B where:
#   A is M x K
#   B is K x N
#   C is M x N

.data
M:      .word 2          # Rows of A and C
K:      .word 3          # Cols of A and Rows of B
N:      .word 2          # Cols of B and C

# Matrix A (2 x 3)
A:      .word 1, 2, 3,
              4, 5, 6

# Matrix B (3 x 2)
B:      .word 7,  8,
              9, 10,
             11, 12

# Result matrix C (2 x 2) initialized to 0
C:      .word 0, 0,
              0, 0

space:  .asciiz " "
nl:     .asciiz "\n"
header: .asciiz "Result Matrix C:\n"

.text
.globl main

main:
    lw   $s0, M          # $s0 = M
    lw   $s1, K          # $s1 = K
    lw   $s2, N          # $s2 = N
    la   $s3, A          # $s3 = base address of A
    la   $s4, B          # $s4 = base address of B
    la   $s5, C          # $s5 = base address of C

    li   $t0, 0          # i = 0 (outer loop over rows of A)
loop_i:
    bge  $t0, $s0, print_result

    li   $t1, 0          # j = 0 (middle loop over cols of B)
loop_j:
    bge  $t1, $s2, next_i

    li   $t2, 0          # k = 0 (inner dot-product loop)
    li   $t3, 0          # sum = 0

loop_k:
    bge  $t2, $s1, store_c

    # Load A[i][k]: offset = 4 * (i * K + k)
    mul  $t4, $t0, $s1   # i * K
    add  $t4, $t4, $t2   # i * K + k
    sll  $t4, $t4, 2     # * 4
    add  $t4, $s3, $t4   # &A[i][k]
    lw   $t5, 0($t4)     # $t5 = A[i][k]

    # Load B[k][j]: offset = 4 * (k * N + j)
    mul  $t6, $t2, $s2   # k * N
    add  $t6, $t6, $t1   # k * N + j
    sll  $t6, $t6, 2     # * 4
    add  $t6, $s4, $t6   # &B[k][j]
    lw   $t7, 0($t6)     # $t7 = B[k][j]

    # sum += A[i][k] * B[k][j]
    mul  $t8, $t5, $t7
    add  $t3, $t3, $t8

    addi $t2, $t2, 1     # k++
    j    loop_k

store_c:
    # Store C[i][j] = sum: offset = 4 * (i * N + j)
    mul  $t4, $t0, $s2   # i * N
    add  $t4, $t4, $t1   # i * N + j
    sll  $t4, $t4, 2     # * 4
    add  $t4, $s5, $t4   # &C[i][j]
    sw   $t3, 0($t4)

    addi $t1, $t1, 1     # j++
    j    loop_j

next_i:
    addi $t0, $t0, 1     # i++
    j    loop_i

print_result:
    # Print header
    li   $v0, 4
    la   $a0, header
    syscall

    li   $t0, 0          # i = 0
print_i:
    bge  $t0, $s0, exit

    li   $t1, 0          # j = 0
print_j:
    bge  $t1, $s2, print_nl

    # Load C[i][j]
    mul  $t4, $t0, $s2
    add  $t4, $t4, $t1
    sll  $t4, $t4, 2
    add  $t4, $s5, $t4
    lw   $a0, 0($t4)

    # Print integer
    li   $v0, 1
    syscall

    # Print space
    li   $v0, 4
    la   $a0, space
    syscall

    addi $t1, $t1, 1
    j    print_j

print_nl:
    li   $v0, 4
    la   $a0, nl
    syscall

    addi $t0, $t0, 1
    j    print_i

exit:
    li   $v0, 10
    syscall
Expected Output
For the sample 2x3 matrix A and 3x2 matrix B:

Plaintext
Result Matrix C:
58 64
139 154
