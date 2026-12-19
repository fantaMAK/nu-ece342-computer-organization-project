        .data
head:        .word   0
prompt_n:    .asciiz "How many numbers? "
prompt_vals: .asciiz "Enter the numbers:\n"
arrow:       .asciiz " -> "
null_str:    .asciiz "null\n"
len_str:     .asciiz "Length: "
newline:     .asciiz "\n"

        .text
        .globl main
main:
        li      $v0, 4
        la      $a0, prompt_n
        syscall
        li      $v0, 5
        syscall
        move    $s0, $v0
        blez    $s0, empty

        li      $v0, 4
        la      $a0, prompt_vals
        syscall

        la      $s1, head
        addiu   $s1, $s1, -4
        move    $s2, $s0
        li      $a0, 8
build:
        li      $v0, 9
        syscall
        sw      $v0, 4($s1)
        move    $s1, $v0
        li      $v0, 5
        syscall
        sw      $v0, 0($s1)
        addiu   $s2, $s2, -1
        bnez    $s2, build
        sw      $zero, 4($s1)

        lw      $s1, head
        la      $s3, arrow
traverse:
        lw      $a0, 0($s1)
        li      $v0, 1
        syscall
        li      $v0, 4
        move    $a0, $s3
        syscall
        lw      $s1, 4($s1)
        bnez    $s1, traverse

done:
        li      $v0, 4
        la      $a0, null_str
        syscall
        li      $v0, 4
        la      $a0, len_str
        syscall
        li      $v0, 1
        move    $a0, $s0
        syscall
        li      $v0, 4
        la      $a0, newline
        syscall
        li      $v0, 10
        syscall

empty:
        move    $s0, $zero
        j       done