
.data
    prompt_len:  .asciiz "Enter the number of nodes: "
    prompt_val:  .asciiz "Enter value: "
    output_msg:  .asciiz "\nLinked List: "
    arrow:       .asciiz " -> "
    newline:     .asciiz "\n"

.text
.globl main

main:
    # Ask user for linked list length
    li $v0, 4
    la $a0, prompt_len
    syscall

    # Read length
    li $v0, 5
    syscall
    move $s0, $v0       # s0 = number of nodes

    # Initialize pointers
    li $s1, 0           # head = NULL
    li $s2, 0           # tail = NULL
    li $s3, 0           # counter = 0

# =================================
# CREATE LINKED LIST
# =================================

create_loop:
    beq $s3, $s0, traversal

    # Allocate 8 bytes for a node
    li $v0, 9
    li $a0, 8
    syscall

    move $t0, $v0       # t0 = new node address

    # Ask for node value
    li $v0, 4
    la $a0, prompt_val
    syscall

    # Read integer
    li $v0, 5
    syscall

    # Store value in first word
    sw $v0, 0($t0)

    # Initialize next pointer to NULL
    sw $zero, 4($t0)

    # If this is the first node
    beq $s1, $zero, first_node

    # Connect previous tail to new node
    sw $t0, 4($s2)

    # Update tail
    move $s2, $t0

    j next_node

first_node:
    # Set head and tail
    move $s1, $t0
    move $s2, $t0

next_node:
    addi $s3, $s3, 1
    j create_loop

# =================================
# TRAVERSE LINKED LIST
# =================================

traversal:
    # Print output message
    li $v0, 4
    la $a0, output_msg
    syscall

    # Start from head
    move $t0, $s1

traverse_loop:
    # Stop if current pointer is NULL
    beq $t0, $zero, exit

    # Print current node's value
    lw $a0, 0($t0)
    li $v0, 1
    syscall

    # Move to next node
    lw $t0, 4($t0)

    # Check if another node exists
    beq $t0, $zero, exit

    # Print arrow
    li $v0, 4
    la $a0, arrow
    syscall

    j traverse_loop

# =================================
# EXIT
# =================================

exit:
    li $v0, 4
    la $a0, newline
    syscall

    li $v0, 10
    syscall
