# =====================================================================
# Program: Bubble Sort in MIPS Assembly (for QtSpim)
# Sorts a 5-element array of signed 32-bit integers in ascending order.
# =====================================================================

.data
array:      .word   42, -19, 8, 0, -7            # 5 array elements
count:      .word   5                            # Number of elements

msg_orig:   .asciiz "Original array: "
msg_sorted: .asciiz "\nSorted array:   "
space:      .asciiz " "
newline:    .asciiz "\n"

.text
.globl main

main:
    # Load base address of array and element count
    la      $s0, array          # $s0 = base address of array
    lw      $s1, count          # $s1 = n (number of elements = 5)

    # Print original array
    la      $a0, msg_orig
    li      $v0, 4              # syscall 4: print_string
    syscall

    move    $a0, $s0            # arg1: array base address
    move    $a1, $s1            # arg2: array length
    jal     print_array

    # Handle edge cases: if n <= 1, array is already sorted
    ble     $s1, 1, done_sort

    # Outer loop counter: i = 0 to n - 2
    li      $t0, 0              # $t0 = i
    addi    $t1, $s1, -1        # $t1 = n - 1 (4)

outer_loop:
    bge     $t0, $t1, done_sort # if i >= n - 1, finish sorting

    # Inner loop limit: (n - 1) - i
    sub     $t2, $t1, $t0       # $t2 = inner bound
    li      $t3, 0              # $t3 = j = 0
    li      $t4, 0              # $t4 = swapped flag (0 = false, 1 = true)

inner_loop:
    bge     $t3, $t2, check_swap # if j >= (n - 1) - i, end inner pass

    # Compute address of array[j] and array[j + 1]
    sll     $t5, $t3, 2         # $t5 = j * 4 (byte offset)
    add     $t6, $s0, $t5       # $t6 = &array[j]
    lw      $t7, 0($t6)         # $t7 = array[j]
    lw      $t8, 4($t6)         # $t8 = array[j + 1]

    # Compare: if array[j] <= array[j + 1], no swap needed
    ble     $t7, $t8, no_swap

    # Swap array[j] and array[j + 1]
    sw      $t8, 0($t6)         # array[j] = old array[j + 1]
    sw      $t7, 4($t6)         # array[j + 1] = old array[j]
    li      $t4, 1              # swapped = true

no_swap:
    addi    $t3, $t3, 1         # j++
    j       inner_loop

check_swap:
    # Optimization: if no swaps occurred in this pass, array is sorted
    beqz    $t4, done_sort

    addi    $t0, $t0, 1         # i++
    j       outer_loop

done_sort:
    # Print sorted array
    la      $a0, msg_sorted
    li      $v0, 4              # syscall 4: print_string
    syscall

    move    $a0, $s0            # arg1: array base address
    move    $a1, $s1            # arg2: array length
    jal     print_array

    la      $a0, newline
    li      $v0, 4
    syscall

    # Exit program cleanly
    li      $v0, 10             # syscall 10: exit
    syscall

# ---------------------------------------------------------------------
# Subroutine: print_array
# Arguments:
#   $a0 = base address of integer array
#   $a1 = number of elements
# Uses: $t0, $t1, $t2, $a0, $v0
# ---------------------------------------------------------------------
print_array:
    move    $t0, $a0            # $t0 = current element address
    move    $t1, $a1            # $t1 = remaining count
    li      $t2, 0              # $t2 = index

print_loop:
    bge     $t2, $t1, print_end

    lw      $a0, 0($t0)         # load current word
    li      $v0, 1              # syscall 1: print_int
    syscall

    la      $a0, space          # print space separator
    li      $v0, 4
    syscall

    addi    $t0, $t0, 4         # advance pointer by 4 bytes
    addi    $t2, $t2, 1         # index++
    j       print_loop

print_end:
    jr      $ra                 # return to caller