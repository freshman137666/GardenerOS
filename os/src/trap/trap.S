.altmacro
.macro SAVE_GP n
    sd x\n, \n*8(sp)
.endm
.macro LOAD_GP n
    ld x\n, \n*8(sp)
.endm

    .section .text
    .globl __alltraps
    .globl __restore
    .align 2
__alltraps:
    # 交换 sp 和 sscratch，交换后 sp 指向内核栈，sscratch 指向用户栈
    csrrw sp, sscratch, sp
    # 在内核栈上分配 TrapContext 空间
    addi sp, sp, -34*8
    # 保存通用寄存器 (除了 x0/x2/x4)
    sd x1, 1*8(sp)
    sd x3, 3*8(sp)
    .set n, 5
    .rept 27
        SAVE_GP %n
        .set n, n+1
    .endr
    # 保存 CSR 寄存器 sstatus 和 sepc
    csrr t0, sstatus
    csrr t1, sepc
    sd t0, 32*8(sp)
    sd t1, 33*8(sp)
    # 将用户栈指针从 sscratch 读出并保存到内核栈上
    csrr t2, sscratch
    sd t2, 2*8(sp)
    # 设置 trap_handler 的参数 (cx: &mut TrapContext)
    mv a0, sp
    call trap_handler

__restore:
    # a0 传入的是 TrapContext 在内核栈上的地址
    mv sp, a0
    # 恢复 sstatus, sepc 和用户栈指针
    ld t0, 32*8(sp)
    ld t1, 33*8(sp)
    ld t2, 2*8(sp)
    csrw sstatus, t0
    csrw sepc, t1
    csrw sscratch, t2
    # 恢复通用寄存器
    ld x1, 1*8(sp)
    ld x3, 3*8(sp)
    .set n, 5
    .rept 27
        LOAD_GP %n
        .set n, n+1
    .endr
    # 释放内核栈上的 TrapContext 空间
    addi sp, sp, 34*8
    # 回到用户栈
    csrrw sp, sscratch, sp
    sret
