        .data
prompt: .asciiz "Enter n: "
result: .asciiz "fib(n) = "

        .text
        .globl main
main:
        li   $v0, 4
        la   $a0, prompt
        syscall
        li   $v0, 5
        syscall
        move $a0, $v0
        jal  fib
        move $t0, $v0
        li   $v0, 4
        la   $a0, result
        syscall
        li   $v0, 1
        move $a0, $t0
        syscall
        li   $v0, 10
        syscall

fib:
        addi $sp, $sp, -12
        sw   $ra, 8($sp)
        sw   $s0, 4($sp)
        sw   $a0, 0($sp)
        slti $t0, $a0, 2
        beqz $t0, recurse
        move $v0, $a0
        j    done
recurse:
        addi $a0, $a0, -1
        jal  fib
        move $s0, $v0
        lw   $a0, 0($sp)
        addi $a0, $a0, -2
        jal  fib
        add  $v0, $v0, $s0
done:
        lw   $a0, 0($sp)
        lw   $s0, 4($sp)
        lw   $ra, 8($sp)
        addi $sp, $sp, 12
        jr   $ra
