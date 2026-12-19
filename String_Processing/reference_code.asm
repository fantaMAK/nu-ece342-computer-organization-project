# Interactive string processor (QtSpim & MARS compatible)
# Computes length, reverse, uppercase, vowel count, and palindrome status.

.data
vlut:   .space 256                  # lookup table for vowel flags (ASCII 0..255)
buf:    .space 128
rev:    .space 128
up:     .space 128

prompt: .asciiz "Enter a string: "
s_len:  .asciiz "Length:         "
s_rev:  .asciiz "\nReversed:       "
s_up:   .asciiz "\nUppercase:      "
s_vow:  .asciiz "\nVowel count:    "
s_pal:  .asciiz "\nPalindrome?     "
yes:    .asciiz "Yes\n"
no:     .asciiz "No\n"

.text
.globl main

main:
    # Mark A, E, I, O, U in the vowel lookup table
    la    $t5, vlut
    li    $t0, 1
    sb    $t0, 65($t5)              # 'A'
    sb    $t0, 69($t5)              # 'E'
    sb    $t0, 73($t5)              # 'I'
    sb    $t0, 79($t5)              # 'O'
    sb    $t0, 85($t5)              # 'U'

    # Read input string
    li    $v0, 4
    la    $a0, prompt
    syscall

    li    $v0, 8
    la    $a0, buf
    li    $a1, 128
    syscall

    # Pass 1: strip '\n', convert to uppercase, count vowels, and find end ptr
    move  $s0, $a0                  # s0 = &buf[0]
    move  $t0, $a0                  # t0 = input scan pointer
    la    $t1, up                   # t1 = uppercase output pointer
    li    $s2, 0                    # s2 = vowel count

scan:
    lbu   $t2, 0($t0)
    beqz  $t2, scan_done
    beq   $t2, 10, strip

    addiu $t3, $t2, -97             # check if 'a' <= c <= 'z'
    sltiu $t4, $t3, 26
    beqz  $t4, put_up
    addiu $t2, $t2, -32             # convert to uppercase

put_up:
    sb    $t2, 0($t1)

    addu  $t3, $t5, $t2             # branchless vowel lookup
    lbu   $t3, 0($t3)
    addu  $s2, $s2, $t3

    addiu $t0, $t0, 1
    addiu $t1, $t1, 1
    j     scan

strip:
    sb    $zero, 0($t0)
scan_done:
    sb    $zero, 0($t1)
    subu  $s1, $t0, $s0             # s1 = string length

    # Pass 2: build reversed string and check palindrome in one loop
    la    $t1, rev                  # t1 = reversed output pointer
    move  $t2, $s0                  # t2 = forward pointer
    li    $s3, 1                    # s3 = is_palindrome flag

rev_loop:
    beq   $t0, $s0, rev_done
    addiu $t0, $t0, -1
    lbu   $t3, 0($t0)
    lbu   $t4, 0($t2)
    sb    $t3, 0($t1)
    addiu $t1, $t1, 1
    addiu $t2, $t2, 1
    beq   $t3, $t4, rev_loop
    move  $s3, $zero
    j     rev_loop

rev_done:
    sb    $zero, 0($t1)

    # Print results
    li    $v0, 4
    la    $a0, s_len
    syscall
    li    $v0, 1
    move  $a0, $s1
    syscall

    li    $v0, 4
    la    $a0, s_rev
    syscall
    la    $a0, rev
    syscall

    la    $a0, s_up
    syscall
    la    $a0, up
    syscall

    la    $a0, s_vow
    syscall
    li    $v0, 1
    move  $a0, $s2
    syscall

    li    $v0, 4
    la    $a0, s_pal
    syscall
    beqz  $s3, not_pal
    la    $a0, yes
    syscall
    j     exit

not_pal:
    la    $a0, no
    syscall

exit:
    li    $v0, 10
    syscall