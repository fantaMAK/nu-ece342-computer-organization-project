
.data
queryUser:       .asciiz "Enter a value: "
printResult:     .asciiz "Fibonacci Value for "
printResultFill: .asciiz " is "
errorMsg:        .asciiz "Invalid input! Enter a value between 0 and 46.\n"

.align 2
memo: .space 188             # 47 words (47 * 4 bytes)

.text
.globl main

main:
    # Initialize memoization array to -1
    la $t0, memo
    li $t1, 47
    li $t2, -1

init_loop:
    sw $t2, 0($t0)
    addiu $t0, $t0, 4
    addiu $t1, $t1, -1
    bgtz $t1, init_loop
    nop

    # Ask user for input
    la $a0, queryUser
    li $v0, 4
    syscall

    # Read integer
    li $v0, 5
    syscall

    move $s0, $v0

    # Validate input: 0 <= n <= 46
    bltz $s0, invalid
    nop

    li $t0, 46
    bgt $s0, $t0, invalid
    nop

    # Call recursive Fibonacci
    move $a0, $s0
    jal fib
    nop

    move $s1, $v0

    # Print "Fibonacci Value for "
    la $a0, printResult
    li $v0, 4
    syscall

    # Print input number
    move $a0, $s0
    li $v0, 1
    syscall

    # Print " is "
    la $a0, printResultFill
    li $v0, 4
    syscall

    # Print Fibonacci result
    move $a0, $s1
    li $v0, 1
    syscall

    j exit
    nop


invalid:
    la $a0, errorMsg
    li $v0, 4
    syscall

    j exit
    nop


# =================================
# RECURSIVE FIBONACCI WITH MEMOIZATION
# =================================

fib:
    # Base cases: F(0) = 0, F(1) = 1
    ble $a0, 1, base
    nop

    # Calculate address of memo[n]
    la $t0, memo
    sll $t1, $a0, 2
    addu $t0, $t0, $t1

    # Check if result is already calculated
    lw $t1, 0($t0)

    li $t2, -1
    bne $t1, $t2, cached
    nop

    # Create stack frame
    addiu $sp, $sp, -12

    sw $ra, 8($sp)
    sw $a0, 4($sp)

    # Calculate fib(n-1)
    addiu $a0, $a0, -1
    jal fib
    nop

    # Save fib(n-1)
    sw $v0, 0($sp)

    # Calculate fib(n-2)
    lw $a0, 4($sp)
    addiu $a0, $a0, -2
    jal fib
    nop

    # Add fib(n-1) + fib(n-2)
    lw $t0, 0($sp)
    addu $v0, $v0, $t0

    # Restore original n and return address
    lw $a0, 4($sp)
    lw $ra, 8($sp)

    # Release stack frame
    addiu $sp, $sp, 12

    # Store calculated result in memo[n]
    la $t0, memo
    sll $t1, $a0, 2
    addu $t0, $t0, $t1
    sw $v0, 0($t0)

    jr $ra
    nop


# Return previously calculated result
cached:
    move $v0, $t1
    jr $ra
    nop


# Return base case
base:
    move $v0, $a0
    jr $ra
    nop


exit:
    li $v0, 10
    syscall
