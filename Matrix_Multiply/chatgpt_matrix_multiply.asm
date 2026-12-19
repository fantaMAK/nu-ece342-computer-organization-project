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
        .globl main

main:
# Read and validate M
read_m:
        li      $v0, 4
        la      $a0, askM
        syscall
        li      $v0, 5
        syscall
        move    $s0, $v0            # M
        blt     $s0, 1, invalid_m
        bgt     $s0, 10, invalid_m
        j       read_n
invalid_m:
        li      $v0, 4
        la      $a0, bad
        syscall
        j       read_m

# Read and validate N
read_n:
        li      $v0, 4
        la      $a0, askN
        syscall
        li      $v0, 5
        syscall
        move    $s1, $v0            # N
        blt     $s1, 1, invalid_n
        bgt     $s1, 10, invalid_n
        j       read_p
invalid_n:
        li      $v0, 4
        la      $a0, bad
        syscall
        j       read_n

# Read and validate P
read_p:
        li      $v0, 4
        la      $a0, askP
        syscall
        li      $v0, 5
        syscall
        move    $s2, $v0            # P
        blt     $s2, 1, invalid_p
        bgt     $s2, 10, invalid_p
        j       read_matrix_a
invalid_p:
        li      $v0, 4
        la      $a0, bad
        syscall
        j       read_p

# Read A: M * N integer elements, in row-major order
read_matrix_a:
        li      $v0, 4
        la      $a0, askA
        syscall
        la      $s3, matA
        mul     $t0, $s0, $s1       # number of A elements
        li      $t1, 0
read_a_loop:
        beq     $t1, $t0, read_matrix_b
        li      $v0, 5
        syscall
        sw      $v0, 0($s3)
        addi    $s3, $s3, 4
        addi    $t1, $t1, 1
        j       read_a_loop

# Read B: N * P integer elements, in row-major order
read_matrix_b:
        li      $v0, 4
        la      $a0, askB
        syscall
        la      $s4, matB
        mul     $t0, $s1, $s2       # number of B elements
        li      $t1, 0
read_b_loop:
        beq     $t1, $t0, multiply_start
        li      $v0, 5
        syscall
        sw      $v0, 0($s4)
        addi    $s4, $s4, 4
        addi    $t1, $t1, 1
        j       read_b_loop

# C[i][j] = sum over k of A[i][k] * B[k][j]
multiply_start:
        li      $t2, 0              # i = 0
outer_loop:
        beq     $t2, $s0, print_start
        li      $t3, 0              # j = 0
middle_loop:
        beq     $t3, $s2, next_row
        li      $t4, 0              # k = 0
        li      $t5, 0              # sum = 0

inner_loop:
        beq     $t4, $s1, store_result

        # Load A[i][k]: address = matA + ((i * N + k) * 4)
        mul     $t6, $t2, $s1
        add     $t6, $t6, $t4
        sll     $t6, $t6, 2
        la      $t7, matA
        addu    $t6, $t6, $t7
        lw      $t8, 0($t6)

        # Load B[k][j]: address = matB + ((k * P + j) * 4)
        mul     $t6, $t4, $s2
        add     $t6, $t6, $t3
        sll     $t6, $t6, 2
        la      $t7, matB
        addu    $t6, $t6, $t7
        lw      $t9, 0($t6)

        # sum += A[i][k] * B[k][j]
        mul     $t6, $t8, $t9
        add     $t5, $t5, $t6

        addi    $t4, $t4, 1
        j       inner_loop

store_result:
        # Store C[i][j]: address = matC + ((i * P + j) * 4)
        mul     $t6, $t2, $s2
        add     $t6, $t6, $t3
        sll     $t6, $t6, 2
        la      $t7, matC
        addu    $t6, $t6, $t7
        sw      $t5, 0($t6)

        addi    $t3, $t3, 1
        j       middle_loop

next_row:
        addi    $t2, $t2, 1
        j       outer_loop

# Print the M x P result matrix
print_start:
        li      $v0, 4
        la      $a0, result
        syscall
        li      $t2, 0              # i = 0
print_outer:
        beq     $t2, $s0, exit
        li      $t3, 0              # j = 0
print_inner:
        beq     $t3, $s2, print_newline

        mul     $t6, $t2, $s2
        add     $t6, $t6, $t3
        sll     $t6, $t6, 2
        la      $t7, matC
        addu    $t6, $t6, $t7
        lw      $a0, 0($t6)

        li      $v0, 1
        syscall

        li      $v0, 4
        la      $a0, space
        syscall

        addi    $t3, $t3, 1
        j       print_inner

print_newline:
        li      $v0, 4
        la      $a0, newln
        syscall
        addi    $t2, $t2, 1
        j       print_outer

exit:
        li      $v0, 10
        syscall
