# ---------------------------------------------------------------
# string_processing.s  -  MIPS assembly for QtSpim (SPIM syscalls)
#
# Reads a string from the user, then:
#   1. Computes its length
#   2. Prints it reversed
#   3. Prints it in UPPERCASE
#   4. Counts the vowels
#   5. Checks whether it is a palindrome (case-insensitive,
#      spaces and punctuation are NOT ignored)
# ---------------------------------------------------------------

        .data
prompt:     .asciiz "Enter a string: "
msg_len:    .asciiz "Length:        "
msg_rev:    .asciiz "Reversed:      "
msg_up:     .asciiz "Uppercase:     "
msg_vow:    .asciiz "Vowel count:   "
msg_pal:    .asciiz "Palindrome?    "
yes_str:    .asciiz "Yes"
no_str:     .asciiz "No"
newline:    .asciiz "\n"

buffer:     .space 256          # original input
revbuf:     .space 256          # reversed copy
upbuf:      .space 256          # uppercase copy

        .text
        .globl main

main:
        # ---- prompt and read the string ----
        li   $v0, 4
        la   $a0, prompt
        syscall

        li   $v0, 8             # read_string
        la   $a0, buffer
        li   $a1, 256
        syscall

        # ---- compute length, strip trailing newline ----
        la   $t0, buffer
        li   $s0, 0             # $s0 = length
len_loop:
        lb   $t1, 0($t0)
        beq  $t1, $zero, len_done
        li   $t2, 10            # '\n'
        beq  $t1, $t2, len_strip
        addi $t0, $t0, 1
        addi $s0, $s0, 1
        j    len_loop
len_strip:
        sb   $zero, 0($t0)      # replace newline with null terminator
len_done:

        # ---- print length ----
        li   $v0, 4
        la   $a0, msg_len
        syscall
        li   $v0, 1
        move $a0, $s0
        syscall
        jal  print_nl

        # ---- reverse into revbuf ----
        la   $t0, buffer
        add  $t2, $t0, $s0
        addi $t2, $t2, -1       # pointer to last character
        la   $t1, revbuf        # write pointer
        li   $t3, 0             # counter
rev_loop:
        beq  $t3, $s0, rev_done
        lb   $t4, 0($t2)
        sb   $t4, 0($t1)
        addi $t1, $t1, 1
        addi $t2, $t2, -1
        addi $t3, $t3, 1
        j    rev_loop
rev_done:
        sb   $zero, 0($t1)

        li   $v0, 4
        la   $a0, msg_rev
        syscall
        la   $a0, revbuf
        syscall
        jal  print_nl

        # ---- uppercase into upbuf ----
        la   $t0, buffer
        la   $t1, upbuf
up_loop:
        lb   $t2, 0($t0)
        beq  $t2, $zero, up_done
        blt  $t2, 'a', up_store     # below 'a' -> unchanged
        bgt  $t2, 'z', up_store     # above 'z' -> unchanged
        addi $t2, $t2, -32          # convert to uppercase
up_store:
        sb   $t2, 0($t1)
        addi $t0, $t0, 1
        addi $t1, $t1, 1
        j    up_loop
up_done:
        sb   $zero, 0($t1)

        li   $v0, 4
        la   $a0, msg_up
        syscall
        la   $a0, upbuf
        syscall
        jal  print_nl

        # ---- count vowels (uses uppercase copy) ----
        la   $t0, upbuf
        li   $s1, 0                 # vowel count
vow_loop:
        lb   $t2, 0($t0)
        beq  $t2, $zero, vow_done
        beq  $t2, 'A', vow_inc
        beq  $t2, 'E', vow_inc
        beq  $t2, 'I', vow_inc
        beq  $t2, 'O', vow_inc
        beq  $t2, 'U', vow_inc
        j    vow_next
vow_inc:
        addi $s1, $s1, 1
vow_next:
        addi $t0, $t0, 1
        j    vow_loop
vow_done:
        li   $v0, 4
        la   $a0, msg_vow
        syscall
        li   $v0, 1
        move $a0, $s1
        syscall
        jal  print_nl

        # ---- palindrome check (two pointers on upbuf) ----
        la   $t0, upbuf             # left
        add  $t1, $t0, $s0
        addi $t1, $t1, -1           # right
        li   $s2, 1                 # assume palindrome
pal_loop:
        bge  $t0, $t1, pal_done     # pointers met/crossed
        lb   $t2, 0($t0)
        lb   $t3, 0($t1)
        bne  $t2, $t3, pal_fail
        addi $t0, $t0, 1
        addi $t1, $t1, -1
        j    pal_loop
pal_fail:
        li   $s2, 0
pal_done:
        li   $v0, 4
        la   $a0, msg_pal
        syscall
        beq  $s2, $zero, pal_no
        la   $a0, yes_str
        j    pal_print
pal_no:
        la   $a0, no_str
pal_print:
        li   $v0, 4
        syscall
        jal  print_nl

        # ---- exit ----
        li   $v0, 10
        syscall

# ---------------------------------------------------------------
# print_nl: prints a newline (clobbers $v0, $a0)
# ---------------------------------------------------------------
print_nl:
        li   $v0, 4
        la   $a0, newline
        syscall
        jr   $ra