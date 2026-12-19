# Recursive Fibonacci in MIPS32 (QtSpim)
# Computes fib(n) where fib(0) = 0, fib(1) = 1, fib(n) = fib(n-1) + fib(n-2)

.data
prompt:      .asciiz "Enter a non-negative integer n: "
err_msg:     .asciiz "Error: n must be >= 0.\n"
result_pre:  .asciiz "fib("
result_mid:  .asciiz ") = "
newline:     .asciiz "\n"

.text
.globl main

main:
    # Print prompt
    li   $v0, 4             # syscall 4: print_string
    la   $a0, prompt
    syscall

    # Read integer n
    li   $v0, 5             # syscall 5: read_int
    syscall
    move $s0, $v0           # save n in $s0

    # Validate n >= 0
    bltz $s0, invalid_input

    # Call fib(n)
    move $a0, $s0           # argument $a0 = n
    jal  fib
    move $s1, $v0           # save result fib(n) in $s1

    # Print "fib(n) = <result>\n"
    li   $v0, 4
    la   $a0, result_pre
    syscall

    li   $v0, 1             # syscall 1: print_int
    move $a0, $s0
    syscall

    li   $v0, 4
    la   $a0, result_mid
    syscall

    li   $v0, 1
    move $a0, $s1
    syscall

    li   $v0, 4
    la   $a0, newline
    syscall

    j    exit_program

invalid_input:
    li   $v0, 4
    la   $a0, err_msg
    syscall

exit_program:
    li   $v0, 10            # syscall 10: exit
    syscall


# ---------------------------------------------------------
# int fib(int n)
# Input : $a0 = n (assumed n >= 0)
# Output: $v0 = fib(n)
# Stack frame (12 bytes):
#   8($sp) : saved $ra
#   4($sp) : saved $s0 (holds current n)
#   0($sp) : saved $s1 (holds fib(n - 1))
# ---------------------------------------------------------
fib:
    addi $sp, $sp, -12      # allocate 12 bytes on stack
    sw   $ra, 8($sp)        # save return address
    sw   $s0, 4($sp)        # save $s0
    sw   $s1, 0($sp)        # save $s1

    move $s0, $a0           # $s0 = n

    # Base case 1: if n == 0, return 0
    beqz $s0, base_zero

    # Base case 2: if n == 1, return 1
    li   $t0, 1
    beq  $s0, $t0, base_one

    # Recursive step 1: compute fib(n - 1)
    addi $a0, $s0, -1
    jal  fib
    move $s1, $v0           # $s1 = fib(n - 1)

    # Recursive step 2: compute fib(n - 2)
    addi $a0, $s0, -2
    jal  fib                # $v0 = fib(n - 2)

    # Combine: fib(n - 1) + fib(n - 2)
    add  $v0, $s1, $v0
    j    fib_done

base_zero:
    li   $v0, 0
    j    fib_done

base_one:
    li   $v0, 1

fib_done:
    lw   $s1, 0($sp)        # restore $s1
    lw   $s0, 4($sp)        # restore $s0
    lw   $ra, 8($sp)        # restore return address
    addi $sp, $sp, 12       # deallocate stack frame
    jr   $ra                # return to caller
