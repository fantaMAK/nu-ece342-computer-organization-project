# Linked-list traversal (reference version, optimized for instruction count)
#
# Reads n and then n integers, stores them in a singly linked list built
# on the heap, prints the list as "a -> b -> c -> null", then prints the length.
#
# Node layout (8 bytes, allocated with syscall 9):
#   0(node) = value
#   4(node) = address of the next node, or 0 for the last node
#
# Registers:
#   $s0 = n (the length of the list)
#   $s1 = last node built so far, then the node being printed
#   $s2 = number of nodes still to build
#   $s3 = address of the " -> " string, kept in a register to avoid reloading it
#
# Notes on how it saves instructions:
#   - Only one prompt is printed for all the numbers.
#   - $a0 = 8 (the node size) is set once, because syscall 9 does not change it.
#   - Both loops test their condition at the bottom, so each pass needs a single branch.
#   - The pointer trick explained at "la $s1, head" removes the special case for the first node.

        .data
head:        .word   0                          # pointer to the first node (0 = empty list)
prompt_n:    .asciiz "How many numbers? "
prompt_vals: .asciiz "Enter the numbers:\n"
arrow:       .asciiz " -> "
null_str:    .asciiz "null\n"
len_str:     .asciiz "Length: "
newline:     .asciiz "\n"

        .text
        .globl main
main:
        li      $v0, 4                          # print "How many numbers? "
        la      $a0, prompt_n
        syscall
        li      $v0, 5                          # read n
        syscall
        move    $s0, $v0                        # $s0 = n
        blez    $s0, empty                      # n <= 0: nothing to build

        li      $v0, 4                          # print "Enter the numbers:"
        la      $a0, prompt_vals
        syscall

        # Pointer trick: $s1 points 4 bytes BEFORE the variable "head".
        # Then 4($s1) is the address of "head", so storing the first node's address
        # at 4($s1) updates "head". Later, 4($s1) is the "next" field of the last node,
        # so the first node and every other node are linked with the same instruction.
        la      $s1, head
        addiu   $s1, $s1, -4
        move    $s2, $s0                        # $s2 = nodes left to build
        li      $a0, 8                          # node size in bytes (stays 8 for every syscall 9)
build:
        li      $v0, 9                          # allocate a node, address returned in $v0
        syscall
        sw      $v0, 4($s1)                     # link: previous node's next (or head) = new node
        move    $s1, $v0                        # the new node becomes the last node
        li      $v0, 5                          # read the next number
        syscall
        sw      $v0, 0($s1)                     # node.value = number
        addiu   $s2, $s2, -1                    # one fewer node to build
        bnez    $s2, build                      # repeat until all n nodes are built
        sw      $zero, 4($s1)                   # last node's next = null

        lw      $s1, head                       # $s1 = first node
        la      $s3, arrow                      # keep the arrow string address in $s3
traverse:
        lw      $a0, 0($s1)                     # $a0 = node.value
        li      $v0, 1                          # print it as an integer
        syscall
        li      $v0, 4                          # print " -> "
        move    $a0, $s3
        syscall
        lw      $s1, 4($s1)                     # follow the next pointer
        bnez    $s1, traverse                   # stop when next == null

done:
        li      $v0, 4                          # print "null"
        la      $a0, null_str
        syscall
        li      $v0, 4                          # print "Length: "
        la      $a0, len_str
        syscall
        li      $v0, 1                          # print n
        move    $a0, $s0
        syscall
        li      $v0, 4                          # print a newline
        la      $a0, newline
        syscall
        li      $v0, 10                         # exit
        syscall

empty:
        move    $s0, $zero                      # an empty list has length 0
        j       done                            # prints "null" and "Length: 0"
