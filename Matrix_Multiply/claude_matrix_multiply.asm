# Matrix multiplication for QtSpim:  C (MxP) = A (MxN) * B (NxP)
# Matrices are stored row-major, 4 bytes per element.
# offset of X[r][c] = (r * number_of_columns + c) * 4
# Each dimension must be 1..10.

        .data
        .align  2
matA:   .space  400                 # 10 x 10 words
matB:   .space  400
matC:   .space  400

askM:   .asciiz "Rows of A (1-10): "
askN:   .asciiz "Columns of A / rows of B (1-10): "
askP:   .asciiz "Columns of B (1-10): "
askA:   .asciiz "Enter A row by row, one number per line:\n"
askB:   .asciiz "Enter B row by row, one number per line:\n"
result: .asciiz "Result C = A x B:\n"
bad:    .asciiz "Out of range, try again.\n"
space:  .asciiz " "
newln:  .asciiz "\n"

        .text
        .globl  main
main:
        # ---- read dimensions ----
        la      $a0, askM
        jal     read_dim
        move    $s0, $v0            # s0 = M

        la      $a0, askN
        jal     read_dim
        move    $s1, $v0            # s1 = N

        la      $a0, askP
        jal     read_dim
        move    $s2, $v0            # s2 = P

        # ---- read matrices ----
        la      $a0, askA
        la      $a1, matA
        move    $a2, $s0
        move    $a3, $s1
        jal     read_matrix

        la      $a0, askB
        la      $a1, matB
        move    $a2, $s1
        move    $a3, $s2
        jal     read_matrix

        # ---- multiply ----
        li      $s3, 0              # i = 0
loop_i:
        li      $s4, 0              # j = 0
loop_j:
        li      $s5, 0              # k = 0
        li      $s6, 0              # sum = 0
loop_k:
        # t1 = A[i][k]
        mul     $t0, $s3, $s1       # i * N
        addu    $t0, $t0, $s5       # + k
        sll     $t0, $t0, 2         # * 4
        lw      $t1, matA($t0)

        # t3 = B[k][j]
        mul     $t2, $s5, $s2       # k * P
        addu    $t2, $t2, $s4       # + j
        sll     $t2, $t2, 2
        lw      $t3, matB($t2)

        mul     $t4, $t1, $t3
        addu    $s6, $s6, $t4       # sum += A[i][k] * B[k][j]

        addiu   $s5, $s5, 1
        blt     $s5, $s1, loop_k

        # C[i][j] = sum
        mul     $t0, $s3, $s2       # i * P
        addu    $t0, $t0, $s4       # + j
        sll     $t0, $t0, 2
        sw      $s6, matC($t0)

        addiu   $s4, $s4, 1
        blt     $s4, $s2, loop_j

        addiu   $s3, $s3, 1
        blt     $s3, $s0, loop_i

        # ---- print result ----
        li      $v0, 4
        la      $a0, result
        syscall

        la      $t0, matC           # pointer to current element
        li      $s3, 0              # row
print_row:
        li      $s4, 0              # column
print_col:
        li      $v0, 1
        lw      $a0, 0($t0)
        syscall
        li      $v0, 4
        la      $a0, space
        syscall

        addiu   $t0, $t0, 4
        addiu   $s4, $s4, 1
        blt     $s4, $s2, print_col

        li      $v0, 4
        la      $a0, newln
        syscall
        addiu   $s3, $s3, 1
        blt     $s3, $s0, print_row

        li      $v0, 10             # exit
        syscall

# ------------------------------------------------------------
# read_dim: a0 = prompt. Returns v0 in the range 1..10.
read_dim:
        move    $t0, $a0            # keep the prompt address
dim_again:
        li      $v0, 4
        move    $a0, $t0
        syscall
        li      $v0, 5              # read integer
        syscall
        blt     $v0, 1, dim_bad
        bgt     $v0, 10, dim_bad
        jr      $ra
dim_bad:
        li      $v0, 4
        la      $a0, bad
        syscall
        j       dim_again

# ------------------------------------------------------------
# read_matrix: a0 = prompt, a1 = base address, a2 = rows, a3 = cols
read_matrix:
        li      $v0, 4
        syscall
        move    $t0, $a1            # pointer
        mul     $t1, $a2, $a3       # elements left
read_next:
        li      $v0, 5
        syscall
        sw      $v0, 0($t0)
        addiu   $t0, $t0, 4
        addiu   $t1, $t1, -1
        bgtz    $t1, read_next
        jr      $ra
