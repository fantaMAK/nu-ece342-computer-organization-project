
.data
    array:      .space 32
    prompt:     .asciiz "Enter an integer (0-255): "
    result_msg: .asciiz "\n8-bit XOR Checksum = "
    newline:    .asciiz "\n"

.text
.globl main

main:
    # Initialize registers
    la $t0, array       # Array address
    li $t1, 0           # Loop counter
    li $t2, 0           # XOR checksum

input_loop:
    # Check if 8 elements have been entered
    beq $t1, 8, checksum_done

    # Print input prompt
    li $v0, 4
    la $a0, prompt
    syscall

    # Read integer from user
    li $v0, 5
    syscall

    # Keep only the lowest 8 bits
    andi $v0, $v0, 0x00FF

    # Store input in array
    sw $v0, 0($t0)

    # Move to next array element
    addi $t0, $t0, 4

    # Increment counter
    addi $t1, $t1, 1

    j input_loop

checksum_done:
    # Reset array address and counter
    la $t0, array
    li $t1, 0

xor_loop:
    # Stop after processing 8 elements
    beq $t1, 8, display_result

    # Load current array element
    lw $t3, 0($t0)

    # Calculate XOR checksum
    xor $t2, $t2, $t3

    # Move to next element
    addi $t0, $t0, 4

    # Increment counter
    addi $t1, $t1, 1

    j xor_loop

display_result:
    # Print result message
    li $v0, 4
    la $a0, result_msg
    syscall

    # Print checksum as integer
    li $v0, 1
    move $a0, $t2
    syscall

    # Exit program
    li $v0, 10
    syscall
