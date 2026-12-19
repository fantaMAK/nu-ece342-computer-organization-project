
.data
    prompt: .asciiz "Enter n: "
    result: .asciiz "Fibonacci number = "

.text
.globl main

main:
    # Print prompt
    li $v0, 4
    la $a0, prompt
    syscall

    # Read integer n
    li $v0, 5
    syscall
    move $a0, $v0

    # Call fibonacci(n)
    jal fibonacci

    # Print result
    move $t0, $v0

    li $v0, 4
    la $a0, result
    syscall

    move $a0, $t0
    li $v0, 1
    syscall

    # Exit
    li $v0, 10
    syscall


# --------------------------------
# Recursive Fibonacci Function
# --------------------------------
fibonacci:
    # Base case: if n <= 1, return n
    ble $a0, 1, base_case

    # Save registers on stack
    addi $sp, $sp, -12
    sw $ra, 8($sp)
    sw $a0, 4($sp)

    # Calculate fibonacci(n-1)
    addi $a0, $a0, -1
    jal fibonacci

    # Save fibonacci(n-1)
    sw $v0, 0($sp)

    # Calculate fibonacci(n-2)
    lw $a0, 4($sp)
    addi $a0, $a0, -2
    jal fibonacci

    # Add fibonacci(n-1) + fibonacci(n-2)
    lw $t0, 0($sp)
    add $v0, $v0, $t0

    # Restore registers
    lw $ra, 8($sp)
    addi $sp, $sp, 12

    jr $ra

base_case:
    move $v0, $a0
    jr $ra
