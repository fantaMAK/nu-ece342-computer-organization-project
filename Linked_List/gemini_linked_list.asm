# ==============================================================================
# Heap-Allocated Singly Linked List: Build & Traverse (QtSpim)
# ==============================================================================
# Node structure (8 bytes total):
#   0(addr) : int value
#   4(addr) : Node* next (0 == NULL)
#
# QtSpim Syscalls used:
#   1  : print_int      ($a0 = int)
#   4  : print_string   ($a0 = address of null-terminated string)
#   5  : read_int       (returns int in $v0)
#   9  : sbrk           ($a0 = bytes to allocate; returns address in $v0)
#   10 : exit
# ==============================================================================

.data
prompt_len:   .asciiz "Enter number of elements: "
prompt_val:   .asciiz "Enter value "
colon_space:  .asciiz ": "
msg_empty:    .asciiz "List is empty (length <= 0).\n"
msg_header:   .asciiz "\nTraversing linked list:\n"
arrow_sep:    .asciiz " -> "
msg_null:     .asciiz "NULL\n"

.text
.globl main

main:
    # --- 1. Read list length ---
    li   $v0, 4
    la   $a0, prompt_len
    syscall

    li   $v0, 5
    syscall
    move $s0, $v0              # $s0 = total length (N)

    blez $s0, empty_list       # If length <= 0, print empty message and exit

    # --- 2. Allocate head node and read first value ---
    li   $a0, 8                # 4 bytes value + 4 bytes next pointer
    li   $v0, 9                # sbrk
    syscall
    move $s1, $v0              # $s1 = head pointer
    move $s2, $s1              # $s2 = tail pointer (initially head)

    li   $t0, 1                # $t0 = 1-based element counter (i = 1)

    li   $v0, 4
    la   $a0, prompt_val
    syscall

    li   $v0, 1
    move $a0, $t0
    syscall

    li   $v0, 4
    la   $a0, colon_space
    syscall

    li   $v0, 5
    syscall
    sw   $v0, 0($s1)           # head->value = input
    sw   $zero, 4($s1)         # head->next = NULL (0)

    addi $t0, $t0, 1           # i = 2

# --- 3. Loop to allocate and append remaining (N - 1) nodes ---
build_loop:
    bgt  $t0, $s0, traverse_start   # While i <= N

    # Allocate new node on heap
    li   $a0, 8
    li   $v0, 9
    syscall
    move $t1, $v0              # $t1 = new node address

    # Prompt for value i
    li   $v0, 4
    la   $a0, prompt_val
    syscall

    li   $v0, 1
    move $a0, $t0
    syscall

    li   $v0, 4
    la   $a0, colon_space
    syscall

    li   $v0, 5
    syscall

    # Populate new node and link after tail
    sw   $v0, 0($t1)           # new_node->value = input
    sw   $zero, 4($t1)         # new_node->next = NULL (0)
    sw   $t1, 4($s2)           # tail->next = new_node
    move $s2, $t1              # tail = new_node

    addi $t0, $t0, 1           # i++
    j    build_loop

# --- 4. Traverse linked list from head to NULL ---
traverse_start:
    li   $v0, 4
    la   $a0, msg_header
    syscall

    move $t0, $s1              # $t0 = curr = head

traverse_loop:
    beqz $t0, traverse_done    # While curr != NULL (0)

    # Print curr->value
    li   $v0, 1
    lw   $a0, 0($t0)
    syscall

    # Print " -> "
    li   $v0, 4
    la   $a0, arrow_sep
    syscall

    # Advance: curr = curr->next
    lw   $t0, 4($t0)
    j    traverse_loop

traverse_done:
    li   $v0, 4
    la   $a0, msg_null
    syscall

    j    exit_program

empty_list:
    li   $v0, 4
    la   $a0, msg_empty
    syscall

exit_program:
    li   $v0, 10
    syscall