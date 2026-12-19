# 8-bit XOR Checksum of an 8-Element Array (QtSpim)
# Reads 8 integers from the user, masks each to 8 bits (0x00..0xFF),
# XORs them together, and prints the resulting checksum.

.data
array:          .word 0, 0, 0, 0, 0, 0, 0, 0   # 8-element word array
prompt_enter:   .asciiz "Enter value "
prompt_colon:   .asciiz ": "
out_dec:        .asciiz "\n8-bit XOR Checksum (decimal): "
out_hex:        .asciiz "\n8-bit XOR Checksum (hex): 0x"
newline:        .asciiz "\n"

.text
.globl main

main:
    la   $s0, array         # $s0 = base address of array
    li   $s1, 8             # $s1 = array length (8 elements)
    li   $t0, 0             # $t0 = loop index i = 0

input_loop:
    beq  $t0, $s1, compute_xor

    # Print "Enter value <i+1>: "
    li   $v0, 4
    la   $a0, prompt_enter
    syscall

    li   $v0, 1
    addi $a0, $t0, 1
    syscall

    li   $v0, 4
    la   $a0, prompt_colon
    syscall

    # Read integer from user
    li   $v0, 5
    syscall                 # $v0 = user input

    # Store word in array[i]
    sll  $t1, $t0, 2        # $t1 = i * 4 (byte offset)
    add  $t2, $s0, $t1      # $t2 = &array[i]
    sw   $v0, 0($t2)

    addi $t0, $t0, 1        # i++
    j    input_loop

compute_xor:
    li   $t0, 0             # Reset index i = 0
    li   $s2, 0             # $s2 = 8-bit XOR accumulator = 0

xor_loop:
    beq  $t0, $s1, print_result

    sll  $t1, $t0, 2        # $t1 = i * 4
    add  $t2, $s0, $t1      # $t2 = &array[i]
    lw   $t3, 0($t2)        # $t3 = array[i]

    andi $t3, $t3, 0xFF     # Mask to 8 bits (0..255)
    xor  $s2, $s2, $t3      # checksum ^= (array[i] & 0xFF)

    addi $t0, $t0, 1        # i++
    j    xor_loop

print_result:
    # Print decimal checksum
    li   $v0, 4
    la   $a0, out_dec
    syscall

    li   $v0, 1
    move $a0, $s2
    syscall

    # Print hex checksum
    li   $v0, 4
    la   $a0, out_hex
    syscall

    li   $v0, 34            # syscall 34: print integer in hexadecimal
    move $a0, $s2
    syscall

    li   $v0, 4
    la   $a0, newline
    syscall

    # Exit program
    li   $v0, 10
    syscall