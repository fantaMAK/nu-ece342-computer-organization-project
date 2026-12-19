# ==============================================================================
# Program: Console String Processor (QtSpim)
# Reads a string from the QtSpim Console window and outputs:
#   Length, Reversed, Uppercase, Vowel count, and Palindrome status
# ==============================================================================

.data
    str_input:   .space 128              # Input buffer
    str_rev:     .space 128              # Reversed string buffer
    str_upper:   .space 128              # Uppercase string buffer

    msg_prompt:  .asciiz "Enter a string: "
    msg_len:     .asciiz "Length:         "
    msg_rev:     .asciiz "Reversed:       "
    msg_upper:   .asciiz "Uppercase:      "
    msg_vowels:  .asciiz "Vowel count:    "
    msg_pal:     .asciiz "Palindrome?     "
    msg_nl:      .asciiz "\n"
    ans_yes:     .asciiz "Yes\n"
    ans_no:      .asciiz "No\n"

.text
.globl main

main:
    # Prompt user in the Console window
    li   $v0, 4
    la   $a0, msg_prompt
    syscall

    # Read string from Console (waits until Enter is pressed)
    li   $v0, 8
    la   $a0, str_input
    li   $a1, 128
    syscall

    # Strip trailing newline ('\n' or '\r')
    la   $a0, str_input
    jal  clean_input

    # 1. Compute and print length
    la   $a0, str_input
    jal  get_length
    move $s0, $v0                        # $s0 = string length

    li   $v0, 4
    la   $a0, msg_len
    syscall

    li   $v0, 1
    move $a0, $s0
    syscall

    li   $v0, 4
    la   $a0, msg_nl
    syscall

    # 2. Reverse and print string
    la   $a0, str_input
    la   $a1, str_rev
    move $a2, $s0
    jal  make_reverse

    li   $v0, 4
    la   $a0, msg_rev
    syscall

    li   $v0, 4
    la   $a0, str_rev
    syscall

    li   $v0, 4
    la   $a0, msg_nl
    syscall

    # 3. Convert to uppercase and print
    la   $a0, str_input
    la   $a1, str_upper
    jal  make_upper

    li   $v0, 4
    la   $a0, msg_upper
    syscall

    li   $v0, 4
    la   $a0, str_upper
    syscall

    li   $v0, 4
    la   $a0, msg_nl
    syscall

    # 4. Count vowels and print
    la   $a0, str_input
    jal  tally_vowels
    move $s1, $v0                        # $s1 = vowel count

    li   $v0, 4
    la   $a0, msg_vowels
    syscall

    li   $v0, 1
    move $a0, $s1
    syscall

    li   $v0, 4
    la   $a0, msg_nl
    syscall

    # 5. Check palindrome and print Yes/No
    la   $a0, str_input
    move $a1, $s0
    jal  check_pal
    move $s2, $v0                        # $s2 = 1 if palindrome, 0 otherwise

    li   $v0, 4
    la   $a0, msg_pal
    syscall

    li   $v0, 4
    beqz $s2, not_palindrome
    la   $a0, ans_yes
    syscall
    j    done

not_palindrome:
    la   $a0, ans_no
    syscall

done:
    li   $v0, 10
    syscall


# ==============================================================================
# clean_input: Replaces trailing '\n' (10) or '\r' (13) with '\0'
# ==============================================================================
clean_input:
clean_loop:
    lbu  $t0, 0($a0)
    beqz $t0, clean_end
    beq  $t0, 10, clean_cut
    beq  $t0, 13, clean_cut
    addi $a0, $a0, 1
    j    clean_loop
clean_cut:
    sb   $zero, 0($a0)
clean_end:
    jr   $ra


# ==============================================================================
# get_length: Returns length of string in $v0
# ==============================================================================
get_length:
    move $t0, $a0
    li   $v0, 0
len_next:
    lbu  $t1, 0($t0)
    beqz $t1, len_exit
    addi $v0, $v0, 1
    addi $t0, $t0, 1
    j    len_next
len_exit:
    jr   $ra


# ==============================================================================
# make_reverse: Reverses $a0 (length $a2) into $a1
# ==============================================================================
make_reverse:
    add  $t0, $a0, $a2                   # End of source string
rev_next:
    beq  $t0, $a0, rev_exit
    addi $t0, $t0, -1
    lbu  $t1, 0($t0)
    sb   $t1, 0($a1)
    addi $a1, $a1, 1
    j    rev_next
rev_exit:
    sb   $zero, 0($a1)
    jr   $ra


# ==============================================================================
# make_upper: Copies $a0 into $a1 with 'a'-'z' converted to 'A'-'Z'
# ==============================================================================
make_upper:
up_next:
    lbu  $t0, 0($a0)
    beqz $t0, up_exit
    li   $t1, 'a'
    blt  $t0, $t1, up_write
    li   $t1, 'z'
    bgt  $t0, $t1, up_write
    addi $t0, $t0, -32
up_write:
    sb   $t0, 0($a1)
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j    up_next
up_exit:
    sb   $zero, 0($a1)
    jr   $ra


# ==============================================================================
# tally_vowels: Counts A, E, I, O, U (case-insensitive) into $v0
# ==============================================================================
tally_vowels:
    li   $v0, 0
vw_next:
    lbu  $t0, 0($a0)
    beqz $t0, vw_exit
    ori  $t0, $t0, 32                    # Force ASCII letters to lowercase
    beq  $t0, 'a', vw_hit
    beq  $t0, 'e', vw_hit
    beq  $t0, 'i', vw_hit
    beq  $t0, 'o', vw_hit
    beq  $t0, 'u', vw_hit
    j    vw_step
vw_hit:
    addi $v0, $v0, 1
vw_step:
    addi $a0, $a0, 1
    j    vw_next
vw_exit:
    jr   $ra


# ==============================================================================
# check_pal: Returns 1 in $v0 if $a0 (length $a1) is a palindrome, else 0
# ==============================================================================
check_pal:
    move $t0, $a0                        # Start pointer
    add  $t1, $a0, $a1
    addi $t1, $t1, -1                    # End pointer
pal_next:
    bge  $t0, $t1, pal_yes
    lbu  $t2, 0($t0)
    lbu  $t3, 0($t1)
    bne  $t2, $t3, pal_no
    addi $t0, $t0, 1
    addi $t1, $t1, -1
    j    pal_next
pal_yes:
    li   $v0, 1
    jr   $ra
pal_no:
    li   $v0, 0
    jr   $ra