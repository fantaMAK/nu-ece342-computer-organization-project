# Matrix multiplication for QtSpim:  C (MxP) = A (MxN) * B (NxP)
# Memory-optimized: exact-size heap allocation, no C matrix stored.

        .data
askM:   .asciiz "Rows of A (1-10): "
askN:   .asciiz "Columns of A / rows of B (1-10): "
askP:   .asciiz "Columns of B (1-10): "
askA:   .asciiz "Enter A row by row, one number per line:\n"
askB:   .asciiz "Enter B row by row, one number per line:\n"
result: .asciiz "Result C = A x B:\n"
bad:    .asciiz "Out of range, try again.\n"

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

        # ---- allocate exactly (M*N + N*P) words on the heap ----
        mul     $t0, $s0, $s1
        mul     $t1, $s1, $s2
        addu    $t0, $t0, $t1
        sll     $a0, $t0, 2
        li      $v0, 9              # sbrk
        syscall
        move    $s3, $v0            # s3 = base of A

        # ---- read A, then B (a1 advances past each matrix) ----
        la      $a0, askA
        move    $a1, $s3
        mul     $a2, $s0, $s1
        jal     read_matrix
        move    $s4, $a1            # s4 = base of B (right after A)

        la      $a0, askB
        mul     $a2, $s1, $s2
        jal     read_matrix

        sll     $s5, $s2, 2         # s5 = B row stride (P*4)
        sll     $s6, $s1, 2         # s6 = A row stride (N*4)

        li      $v0, 4
        la      $a0, result
        syscall

        # ---- multiply and print each element immediately ----
        move    $t3, $s3            # t3 = start of current A row
        move    $t0, $s0            # t0 = rows left
row:
        move    $t4, $s4            # t4 = start of current B column
        move    $t1, $s2            # t1 = columns left
col:
        move    $t5, $t3            # pointer into A row
        move    $t6, $t4            # pointer down B column
        move    $t2, $s1            # k counter
        li      $t7, 0              # sum
dot:
        lw      $t8, 0($t5)
        lw      $t9, 0($t6)
        mul     $t8, $t8, $t9
        addu    $t7, $t7, $t8
        addiu   $t5, $t5, 4
        addu    $t6, $t6, $s5
        addiu   $t2, $t2, -1
        bgtz    $t2, dot

        li      $v0, 1              # print C[i][j]
        move    $a0, $t7
        syscall
        li      $v0, 11             # print ' '
        li      $a0, 32
        syscall

        addiu   $t4, $t4, 4
        addiu   $t1, $t1, -1
        bgtz    $t1, col

        li      $v0, 11             # print '\n'
        li      $a0, 10
        syscall

        addu    $t3, $t3, $s6
        addiu   $t0, $t0, -1
        bgtz    $t0, row

        li      $v0, 10
        syscall

# ------------------------------------------------------------
# read_dim: a0 = prompt. Returns v0 in the range 1..10.
read_dim:
        move    $t0, $a0
dim_again:
        li      $v0, 4
        move    $a0, $t0
        syscall
        li      $v0, 5
        syscall
        addiu   $t1, $v0, -1
        sltiu   $t1, $t1, 10        # true if 1 <= v0 <= 10
        bnez    $t1, dim_ok
        li      $v0, 4
        la      $a0, bad
        syscall
        j       dim_again
dim_ok:
        jr      $ra

# ------------------------------------------------------------
# read_matrix: a0 = prompt, a1 = base address, a2 = element count
# On return a1 points just past the last element stored.
read_matrix:
        li      $v0, 4
        syscall
read_next:
        li      $v0, 5
        syscall
        sw      $v0, 0($a1)
        addiu   $a1, $a1, 4
        addiu   $a2, $a2, -1
        bgtz    $a2, read_next
        jr      $ra