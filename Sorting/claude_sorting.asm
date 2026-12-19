# ============================================================
#  sort.asm  -  Bubble sort of user-entered integers (QtSpim)
#  Reads N integers (1..100), prints them, sorts ascending,
#  then prints the sorted array.
# ============================================================

        .data
array:      .space  400                 # room for 100 words
prompt_n:   .asciiz "Enter number of elements (1-100): "
prompt_e:   .asciiz "Enter element: "
msg_orig:   .asciiz "\nOriginal array: "
msg_sort:   .asciiz "Sorted array:   "
msg_bad:    .asciiz "Invalid size. Please enter a number from 1 to 100.\n"
space:      .asciiz " "
newline:    .asciiz "\n"

        .text
        .globl main
main:
# ---------- read N ----------
get_n:
        li      $v0, 4
        la      $a0, prompt_n
        syscall
        li      $v0, 5                  # read_int
        syscall
        move    $s0, $v0                # $s0 = n
        blez    $s0, bad_n
        bgt     $s0, 100, bad_n
        j       read_elems
bad_n:
        li      $v0, 4
        la      $a0, msg_bad
        syscall
        j       get_n

# ---------- read the elements ----------
read_elems:
        la      $s1, array              # $s1 = base address
        li      $t0, 0                  # i = 0
read_loop:
        beq     $t0, $s0, read_done
        li      $v0, 4
        la      $a0, prompt_e
        syscall
        li      $v0, 5
        syscall
        sll     $t1, $t0, 2             # offset = i * 4
        addu    $t1, $t1, $s1
        sw      $v0, 0($t1)             # array[i] = input
        addi    $t0, $t0, 1
        j       read_loop
read_done:

# ---------- print original ----------
        li      $v0, 4
        la      $a0, msg_orig
        syscall
        jal     print_array

# ---------- bubble sort (ascending) ----------
        li      $t0, 0                  # i = 0
        addi    $t2, $s0, -1            # $t2 = n - 1
outer:
        bge     $t0, $t2, sort_done
        li      $t3, 0                  # swapped = false
        li      $t1, 0                  # j = 0
        sub     $t4, $t2, $t0           # inner limit = n - 1 - i
inner:
        bge     $t1, $t4, inner_done
        sll     $t5, $t1, 2
        addu    $t5, $t5, $s1           # &array[j]
        lw      $t6, 0($t5)             # array[j]
        lw      $t7, 4($t5)             # array[j+1]
        ble     $t6, $t7, no_swap
        sw      $t7, 0($t5)             # swap
        sw      $t6, 4($t5)
        li      $t3, 1                  # swapped = true
no_swap:
        addi    $t1, $t1, 1
        j       inner
inner_done:
        beqz    $t3, sort_done          # no swaps -> already sorted
        addi    $t0, $t0, 1
        j       outer
sort_done:

# ---------- print sorted ----------
        li      $v0, 4
        la      $a0, msg_sort
        syscall
        jal     print_array

        li      $v0, 10                 # exit
        syscall

# ------------------------------------------------------------
# print_array: prints n ($s0) words starting at $s1
# ------------------------------------------------------------
print_array:
        li      $t0, 0
pa_loop:
        beq     $t0, $s0, pa_done
        sll     $t1, $t0, 2
        addu    $t1, $t1, $s1
        lw      $a0, 0($t1)
        li      $v0, 1                  # print_int
        syscall
        li      $v0, 4
        la      $a0, space
        syscall
        addi    $t0, $t0, 1
        j       pa_loop
pa_done:
        li      $v0, 4
        la      $a0, newline
        syscall
        jr      $ra