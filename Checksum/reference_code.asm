        .data
array:  .space 32               # 8 words
prompt: .asciiz "Enter 8 integers (one per line): "
result: .asciiz "8-bit XOR checksum: "

        .text
        .globl main
main:
        li   $v0, 4
        la   $a0, prompt
        syscall

        # Loop 1: read inputs into the array
        la   $t1, array         # t1 = pointer
        li   $t2, 8             # t2 = counter
read_loop:
        li   $v0, 5
        syscall
        sw   $v0, 0($t1)        # store input
        addi $t1, $t1, 4
        addi $t2, $t2, -1
        bgtz $t2, read_loop

        # Loop 2: XOR all array elements
        la   $t1, array
        li   $t2, 8
        li   $t0, 0             # t0 = checksum
xor_loop:
        lw   $t3, 0($t1)        # load element
        xor  $t0, $t0, $t3
        addi $t1, $t1, 4
        addi $t2, $t2, -1
        bgtz $t2, xor_loop

        andi $t0, $t0, 0xFF     # keep only 8 bits

        li   $v0, 4
        la   $a0, result
        syscall

        li   $v0, 1
        move $a0, $t0
        syscall

        li   $v0, 10
        syscall