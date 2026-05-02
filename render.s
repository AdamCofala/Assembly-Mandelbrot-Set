    .text
    .global render

render:
    # a0 - width
    # a1 - height
    # a2 - pBuffer
    # a3 - mid_x Q5.59
    # a4 - mid_y Q5.59
    # a5 - span_x Q5.59

    # Save callee-saved registers
    addi sp, sp, -64
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    sd s4, 40(sp)
    sd s5, 48(sp)
    sd s6, 56(sp)

    mv t0, zero         # t0 - column index
    mv t1, zero         # t1 - row index
    mv t4, zero         # t4 - CX column coordinate
    mv t5, zero         # t5 - CY row coordinate

loop:
    # t2 - offset in pixels
    mul t2, t1, a0      # t2 = (row index * W)
    add t2, t2, t0      # t2 += column index

    # t3 - offset in bytes (offset in pixels * 3)
    slli t3, t2, 1      # t3 = (t2 << 1) = (t2 * 2)
    add t3, t3, t2      # t3 += t2

    # t3 - address + offset in bytes
    add t3, t3, a2      # t3 += pBuffer

    # int64_t cx = mid_x + static_cast<int64_t>(static_cast<int128_t>(span) * static_cast<int128_t>(2 * col - W) / static_cast<int128_t>(2 * W));
    # int64_t cy = mid_y + static_cast<int64_t>(static_cast<int128_t>(span) * static_cast<int128_t>((2 * row - H) * H) / static_cast<int128_t>(2 * H * W));

    # Calculate CX
    slli t5, t0, 1      # t5 = 2 * col
    sub t5, t5, a0      # t5 = 2 * col - W
    slli t4, a0, 1      # t4 = 2 * W
    div t6, a5, t4      # t6 = span / (2 * W)
    mul t6, t6, t5      # t6 = (span / (2 * W)) * (2 * col - W)
    add t4, a3, t6      # t4 = mid_x + (span / (2 * W)) * (2 * col - W) = cx

    # Calculate CY
    slli t5, t1, 1      # t5 = 2 * row
    sub t5, t5, a1      # t5 = 2 * row - H
    slli t6, a0, 1      # t6 = 2 * W
    div t2, a5, t6      # t2 = span / (2 * W)
    mul t2, t2, t5      # t2 = (span / (2 * W)) * (2 * row - H)
    add t5, a4, t2      # t5 = mid_y + (span / (2 * W)) * (2 * row - H) = cy

mandelbrot:
    # s0 - ZX
    # s1 - ZY
    # s2 - iteration count
    # s3 - max iterations
    # s4 - four in Q5.59
    # s5 - temp for ZX^2
    # s6 - temp for ZY^2

    mv s0, zero         # ZX = 0
    mv s1, zero         # ZY = 0
    mv s2, zero         # iteration = 0
    li s3, 128          # max iterations
    li s4, 1
    slli s4, s4, 61     # 4 << 59 = 1 << 61

mandelbrot_loop:
    bge s2, s3, color

    # ZX^2 (Q5.59)
    mulh t6, s0, s0
    mul  t2, s0, s0
    slli t6, t6, 5
    srli t2, t2, 59
    add  s5, t6, t2     # s5 = ZX^2

    # ZY^2 (Q5.59)
    mulh t6, s1, s1
    mul  t2, s1, s1
    slli t6, t6, 5
    srli t2, t2, 59
    add  s6, t6, t2     # s6 = ZY^2

    # |z|^2 > 4
    add t2, s5, s6      # t2 = ZX^2 + ZY^2
    bgt t2, s4, color

    # Nowy ZY = 2*ZX*ZY + CY
    mulh t6, s0, s1
    mul  t2, s0, s1
    slli t6, t6, 5
    srli t2, t2, 59
    add  t2, t6, t2
    slli t2, t2, 1
    add  t2, t2, t5     # t2 = nowy ZY

    # Nowy ZX = ZX^2 - ZY^2 + CX
    sub s0, s5, s6
    add s0, s0, t4

    mv s1, t2           # s1 = nowy ZY

    addi s2, s2, 1
    blt s2, s3, mandelbrot_loop

color:
    sb zero, 0(t3)
    sb zero, 1(t3)
    sb zero, 2(t3)

    beq s2, s3, next_pixel

    # Gradient niebieskiego
    li  t6, 255
    mul t2, t6, s2
    divu t2, t2, s3
    addi t2, t2, 20

    sb t2, 0(t3)        # Blue
    sb t2, 1(t3)        # Green

    li t2, 20
    sb t2, 2(t3)        # Red

next_pixel:
    addi t0, t0, 1
    blt t0, a0, loop

    mv t0, zero
    addi t1, t1, 1
    blt t1, a1, loop

end_render:
# Restore registers and return
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    ld s4, 40(sp)
    ld s5, 48(sp)
    ld s6, 56(sp)
    addi sp, sp, 64

    li a0, 123
    ret
