# ============================================================
# 8-bit XOR checksum of an 8-element array (user input)
#
# Reads 8 integers from the user into an array in memory,
# XORs all elements together, keeps the low 8 bits, and
# prints the result.
#
# Registers:
#   $t0 = running XOR checksum
#   $t1 = pointer to the current array element
#   $t2 = loop counter (counts down from 8 to 0)
#   $t3 = element loaded from the array
#   $v0 = syscall code / value returned by the read syscall
#   $a0 = syscall argument (string address or integer to print)
#
# Syscalls used: 1 = print int, 4 = print string,
#                5 = read int,  10 = exit
# ============================================================

        .data
array:  .space 32               # reserve 32 bytes = 8 words x 4 bytes each
prompt: .asciiz "Enter 8 integers (one per line): "   # input prompt text
result: .asciiz "8-bit XOR checksum: "                # output label text

        .text
        .globl main
main:
        # ---- Print the prompt (once, before any input) ----
        li   $v0, 4             # syscall 4: print string
        la   $a0, prompt        # a0 = address of the prompt string
        syscall                 # print the prompt

        # ---- Loop 1: read 8 inputs and store them in the array ----
        la   $t1, array         # t1 = pointer to the start of the array
        li   $t2, 8             # t2 = counter, 8 elements left to read
read_loop:
        li   $v0, 5             # syscall 5: read integer
        syscall                 # the integer typed by the user is returned in v0
        sw   $v0, 0($t1)        # store the input at the current array position
        addi $t1, $t1, 4        # advance the pointer to the next word (4 bytes)
        addi $t2, $t2, -1       # one fewer element left to read
        bgtz $t2, read_loop     # if counter > 0, read the next element

        # ---- Loop 2: XOR all array elements together ----
        la   $t1, array         # reset the pointer to the start of the array
        li   $t2, 8             # reset the counter: 8 elements to process
        li   $t0, 0             # checksum starts at 0 (x XOR 0 = x)
xor_loop:
        lw   $t3, 0($t1)        # load the current element from memory
        xor  $t0, $t0, $t3      # fold it into the running checksum
        addi $t1, $t1, 4        # advance the pointer to the next word
        addi $t2, $t2, -1       # one fewer element left to process
        bgtz $t2, xor_loop      # if counter > 0, process the next element

        # ---- Reduce to 8 bits ----
        # The low 8 bits of an XOR depend only on the low 8 bits of the
        # inputs, so masking once at the end is enough (no need to mask
        # every element).
        andi $t0, $t0, 0xFF     # keep only the lowest 8 bits (result is 0-255)

        # ---- Print the result label ----
        li   $v0, 4             # syscall 4: print string
        la   $a0, result        # a0 = address of the result label
        syscall                 # print "8-bit XOR checksum: "

        # ---- Print the checksum value ----
        li   $v0, 1             # syscall 1: print integer
        move $a0, $t0           # a0 = the checksum to print
        syscall                 # print the checksum

        # ---- Exit the program ----
        li   $v0, 10            # syscall 10: exit
        syscall                 # terminate the program
