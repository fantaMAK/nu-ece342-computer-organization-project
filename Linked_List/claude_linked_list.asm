# linked_list.asm
# Reads a length and that many integers, stores them in a
# heap-allocated linked list, then traverses and prints it.
#
# Node layout (8 bytes):
#   0($node) : value (word)
#   4($node) : next  (address, 0 = NULL)
#
# Registers:
#   $s0 = head    $s1 = tail
#   $s2 = length  $s3 = loop counter

        .data
lenPrompt:  .asciiz "Enter the list length: "
valPrompt:  .asciiz "Enter a value: "
listMsg:    .asciiz "Linked list: "
arrow:      .asciiz " -> "
nullMsg:    .asciiz "NULL\n"
errMsg:     .asciiz "Length cannot be negative.\n"

        .text
        .globl main
main:
        li      $s0, 0              # head = NULL
        li      $s1, 0              # tail = NULL
        li      $s3, 0              # i = 0

        li      $v0, 4              # print_string
        la      $a0, lenPrompt
        syscall

        li      $v0, 5              # read_int
        syscall
        move    $s2, $v0            # length
        bltz    $s2, bad_length

build_loop:
        bge     $s3, $s2, print_list

        li      $v0, 4
        la      $a0, valPrompt
        syscall

        li      $v0, 5
        syscall
        move    $t0, $v0            # save value before reusing $v0

        li      $v0, 9              # sbrk: allocate 8 bytes on the heap
        li      $a0, 8
        syscall                     # $v0 = address of new node

        sw      $t0, 0($v0)         # node->value = value
        sw      $zero, 4($v0)       # node->next = NULL

        beqz    $s0, first_node
        sw      $v0, 4($s1)         # tail->next = node
        j       update_tail

first_node:
        move    $s0, $v0            # head = node

update_tail:
        move    $s1, $v0            # tail = node
        addi    $s3, $s3, 1
        j       build_loop

print_list:
        li      $v0, 4
        la      $a0, listMsg
        syscall

        move    $t1, $s0            # current = head

traverse_loop:
        beqz    $t1, traverse_done  # while (current != NULL)

        li      $v0, 1              # print_int
        lw      $a0, 0($t1)
        syscall

        li      $v0, 4
        la      $a0, arrow
        syscall

        lw      $t1, 4($t1)         # current = current->next
        j       traverse_loop

traverse_done:
        li      $v0, 4
        la      $a0, nullMsg
        syscall
        j       exit

bad_length:
        li      $v0, 4
        la      $a0, errMsg
        syscall

exit:
        li      $v0, 10
        syscall