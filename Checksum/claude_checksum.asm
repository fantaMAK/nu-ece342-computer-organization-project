# 8-bit XOR checksum of an 8-element array (QtSpim)

        .data
array:      .space 32                       # 8 words (4 bytes each)
prompt:     .asciiz "Enter value "
colon:      .asciiz ": "
resDec:     .asciiz "\n8-bit XOR checksum (decimal): "
resHex:     .asciiz "\n8-bit XOR checksum (hex):     "
newline:    .asciiz "\n"

        .text
        .globl main
main:
        la   $s0, array             # $s0 = base address of array
        li   $s1, 8                 # $s1 = number of elements
        li   $t0, 0                 # $t0 = loop index i

# ---------- Input loop ----------
input_loop:
        beq  $t0, $s1, input_done

        li   $v0, 4                 # print "Enter value "
        la   $a0, prompt
        syscall

        li   $v0, 1                 # print element number (i+1)
        addi $a0, $t0, 1
        syscall

        li   $v0, 4                 # print ": "
        la   $a0, colon
        syscall

        li   $v0, 5                 # read integer -> $v0
        syscall

        andi $v0, $v0, 0xFF         # keep only the low 8 bits

        sll  $t1, $t0, 2            # byte offset = i * 4
        add  $t1, $s0, $t1          # address of array[i]
        sw   $v0, 0($t1)            # array[i] = value

        addi $t0, $t0, 1
        j    input_loop

input_done:

# ---------- XOR checksum loop ----------
        li   $t0, 0                 # i = 0
        li   $s2, 0                 # $s2 = checksum accumulator

xor_loop:
        beq  $t0, $s1, xor_done

        sll  $t1, $t0, 2
        add  $t1, $s0, $t1
        lw   $t2, 0($t1)            # $t2 = array[i]
        xor  $s2, $s2, $t2          # checksum ^= array[i]

        addi $t0, $t0, 1
        j    xor_loop

xor_done:
        andi $s2, $s2, 0xFF         # ensure result is 8-bit

# ---------- Output ----------
        li   $v0, 4
        la   $a0, resDec
        syscall

        li   $v0, 1                 # print decimal
        move $a0, $s2
        syscall

        li   $v0, 4
        la   $a0, resHex
        syscall

        li   $v0, 34                # print hex (QtSpim syscall 34)
        move $a0, $s2
        syscall

        li   $v0, 4
        la   $a0, newline
        syscall

        li   $v0, 10                # exit
        syscall