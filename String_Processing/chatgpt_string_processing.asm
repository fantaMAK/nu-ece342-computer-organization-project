
.data
    prompt:     .asciiz "Enter a string: "
    lengthMsg:  .asciiz "\nLength: "
    reverseMsg: .asciiz "\nReversed: "
    upperMsg:   .asciiz "\nUppercase: "
    vowelMsg:   .asciiz "\nVowel count: "
    palMsg:     .asciiz "\nPalindrome? "
    yesMsg:     .asciiz "Yes\n"
    noMsg:      .asciiz "No\n"

    input:      .space 256
    reversed:   .space 256
    uppercase:  .space 256

.text
.globl main

main:

    # Read string
    li $v0, 4
    la $a0, prompt
    syscall

    li $v0, 8
    la $a0, input
    li $a1, 256
    syscall

    # Initialize counters
    li $t0, 0          # Length
    li $t1, 0          # Vowel count

    la $s0, input

# -------------------------
# Calculate length and vowels
# -------------------------

COUNT_LOOP:

    lb $t2, 0($s0)

    beq $t2, $zero, COUNT_DONE

    li $t3, 10
    beq $t2, $t3, COUNT_DONE

    addi $t0, $t0, 1

    # Check vowels (lowercase)
    li $t3, 97
    beq $t2, $t3, VOWEL

    li $t3, 101
    beq $t2, $t3, VOWEL

    li $t3, 105
    beq $t2, $t3, VOWEL

    li $t3, 111
    beq $t2, $t3, VOWEL

    li $t3, 117
    beq $t2, $t3, VOWEL

    # Check vowels (uppercase)
    li $t3, 65
    beq $t2, $t3, VOWEL

    li $t3, 69
    beq $t2, $t3, VOWEL

    li $t3, 73
    beq $t2, $t3, VOWEL

    li $t3, 79
    beq $t2, $t3, VOWEL

    li $t3, 85
    beq $t2, $t3, VOWEL

    j NEXT_COUNT

VOWEL:
    addi $t1, $t1, 1

NEXT_COUNT:
    addi $s0, $s0, 1
    j COUNT_LOOP

COUNT_DONE:

    # Print length
    li $v0, 4
    la $a0, lengthMsg
    syscall

    li $v0, 1
    move $a0, $t0
    syscall

# -------------------------
# Reverse string
# -------------------------

    la $s0, input
    la $s1, reversed

    add $s2, $s0, $t0
    addi $s2, $s2, -1

REVERSE_LOOP:

    blt $s2, $s0, REVERSE_DONE

    lb $t2, 0($s2)
    sb $t2, 0($s1)

    addi $s2, $s2, -1
    addi $s1, $s1, 1

    j REVERSE_LOOP

REVERSE_DONE:

    sb $zero, 0($s1)

    # Print reversed string
    li $v0, 4
    la $a0, reverseMsg
    syscall

    li $v0, 4
    la $a0, reversed
    syscall

# -------------------------
# Convert to uppercase
# -------------------------

    la $s0, input
    la $s1, uppercase

UPPER_LOOP:

    lb $t2, 0($s0)

    beq $t2, $zero, UPPER_DONE

    li $t3, 10
    beq $t2, $t3, UPPER_DONE

    # Convert lowercase to uppercase
    li $t3, 97
    blt $t2, $t3, STORE_UPPER

    li $t3, 122
    bgt $t2, $t3, STORE_UPPER

    addi $t2, $t2, -32

STORE_UPPER:

    sb $t2, 0($s1)

    addi $s0, $s0, 1
    addi $s1, $s1, 1

    j UPPER_LOOP

UPPER_DONE:

    sb $zero, 0($s1)

    # Print uppercase string
    li $v0, 4
    la $a0, upperMsg
    syscall

    li $v0, 4
    la $a0, uppercase
    syscall

# -------------------------
# Print vowel count
# -------------------------

    li $v0, 4
    la $a0, vowelMsg
    syscall

    li $v0, 1
    move $a0, $t1
    syscall

# -------------------------
# Check palindrome
# -------------------------

    la $s0, input

    add $s1, $s0, $t0
    addi $s1, $s1, -1

    li $t4, 1          # Assume palindrome

PAL_LOOP:

    bge $s0, $s1, PAL_DONE

    lb $t2, 0($s0)
    lb $t3, 0($s1)

    bne $t2, $t3, NOT_PAL

    addi $s0, $s0, 1
    addi $s1, $s1, -1

    j PAL_LOOP

NOT_PAL:

    li $t4, 0

PAL_DONE:

    # Print palindrome result
    li $v0, 4
    la $a0, palMsg
    syscall

    beq $t4, 1, PRINT_YES

    li $v0, 4
    la $a0, noMsg
    syscall

    j EXIT

PRINT_YES:

    li $v0, 4
    la $a0, yesMsg
    syscall

# -------------------------
# Exit
# -------------------------

EXIT:

    li $v0, 10
    syscall
