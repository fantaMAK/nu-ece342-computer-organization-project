# bubble_sort_8.asm — most efficient bubble sort, ascending, 8 ints, QtSpim/MARS
# No stack, no calls, no memory-resident loop counters. Only arr[] is in .data.

        .data
arr:    .word 5, 2, 9, 1, 7, 3, 8, 4   # 8 integers, 32 bytes

        .text
        .globl main
main:
        la   $t0, arr               # $t0 = &arr[0]  (base, hoisted)
        li   $t1, 7                 # $t1 = n-1 = 7  (outer bound)
        li   $t2, 0                 # i = 0

outer:
        move $t3, $t1
        sub  $t3, $t3, $t2          # $t3 = (n-1) - i  (inner bound)

        li   $t4, 0                 # j = 0
        move $t5, $t0               # $t5 = &arr[j]  (pointer walk, no mul)

inner:
        beq  $t4, $t3, next_i       # if j == (n-1-i), pass done

        lw   $t6, 0($t5)            # $t6 = arr[j]
        lw   $t7, 4($t5)            # $t7 = arr[j+1]

        ble  $t6, $t7, skip         # already in order
        sw   $t7, 0($t5)            # swap in place
        sw   $t6, 4($t5)

skip:
        addi $t5, $t5, 4            # &arr[j+1]
        addi $t4, $t4, 1            # j++
        j    inner

next_i:
        addi $t2, $t2, 1            # i++
        blt  $t2, $t1, outer        # while i < n-1

# ---- print ----
        move $t5, $t0               # $t5 = pointer to arr[0]
        li   $t4, 8                 # $t4 = exactly 8 elements to print
        
ploop:
        li   $v0, 1                 # syscall: print integer
        lw   $a0, 0($t5)            # load current element
        syscall

        addi $t5, $t5, 4            # advance pointer
        addi $t4, $t4, -1           # decrement counter
        beqz $t4, exit              # if counter == 0, we are done

        li   $v0, 11                # syscall: print character
        li   $a0, 32                # ASCII space
        syscall
        j    ploop

exit:
        li   $v0, 10                # syscall: exit
        syscall