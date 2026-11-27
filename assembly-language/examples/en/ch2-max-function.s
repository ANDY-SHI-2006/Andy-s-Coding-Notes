.text
.globl main
main:
    li   a0, 17       # First argument: a0 = 17
    li   a1, 25       # Second argument: a1 = 25
    jal  ra, max      # Call max and store the return address in ra
    li   a7, 1        # System call 1: print the return value in a0
    ecall
    li   a7, 10       # System call 10: exit program
    ecall

max:
    bge  a0, a1, max_done  # If a0 >= a1, a0 is already the maximum
    mv   a0, a1            # Otherwise, move the larger a1 to the return register
max_done:
    ret                    # Return to the caller
