
.data
array:  .word  8, 3, 9, 1, 5, 2, 7, 4
size:   .word  8

msg1:   .asciiz "Array before sorting: "
msg2:   .asciiz "\nArray after sorting: "
space:  .asciiz " "

.text
.globl main

main:

    # Print array before sorting
    li $v0, 4
    la $a0, msg1
    syscall

    la $a0, array
    lw $a1, size
    jal print_array

    # Bubble Sort
    la $s0, array
    lw $s1, size

    li $t0, 0              # Outer loop counter

outer_loop:
    addi $t1, $s1, -1
    bge $t0, $t1, sorting_done

    li $t2, 0              # Inner loop counter

inner_loop:
    sub $t3, $t1, $t0
    bge $t2, $t3, outer_next

    # Calculate address of array[j]
    sll $t4, $t2, 2
    add $t4, $s0, $t4

    lw $t5, 0($t4)         # array[j]
    lw $t6, 4($t4)         # array[j+1]

    # Compare adjacent elements
    ble $t5, $t6, no_swap

    # Swap elements
    sw $t6, 0($t4)
    sw $t5, 4($t4)

no_swap:
    addi $t2, $t2, 1
    j inner_loop

outer_next:
    addi $t0, $t0, 1
    j outer_loop

sorting_done:

    # Print sorted array
    li $v0, 4
    la $a0, msg2
    syscall

    la $a0, array
    lw $a1, size
    jal print_array

    # Exit program
    li $v0, 10
    syscall


# --------------------------------
# Procedure: Print Array
# --------------------------------

print_array:
    move $t0, $a0
    move $t1, $a1
    li $t2, 0

print_loop:
    bge $t2, $t1, print_end

    lw $a0, 0($t0)
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, space
    syscall

    addi $t0, $t0, 4
    addi $t2, $t2, 1
    j print_loop

print_end:
    jr $ra
