.altmacro
.macro SAVE_GP n
    sd x\n, \n*8(sp)
.endm
.macro LOAD_GP n
    ld x\n, \n*8(sp)
.endm
    .section .text.trampoline
    .globl __alltraps
    .globl __restore
    .align 2
__alltraps:
    csrrw sp, sscratch, sp
    # 现在 sp 指向用户空间中的 TrapContext，sscratch 指向用户栈
    # 保存通用的寄存器环境
    sd x1, 1*8(sp)
    sd x3, 3*8(sp)
    .set n, 5
    .rept 27
        SAVE_GP %n
        .set n, n+1
    .endr
    csrr t0, sstatus
    csrr t1, sepc
    sd t0, 32*8(sp)
    sd t1, 33*8(sp)
    # 读取 sscratch 中的用户栈指针并保存到 TrapContext
    csrr t2, sscratch
    sd t2, 2*8(sp)
    # 加载内核页表 token (kernel_satp) 到 t0
    ld t0, 34*8(sp)
    # 加载内核中 trap_handler 的函数指针到 t1
    ld t1, 36*8(sp)
    # 切换到该任务对应的内核栈顶 (kernel_sp)
    ld sp, 35*8(sp)
    # 激活内核页表，一脚跨入内核空间
    csrw satp, t0
    sfence.vma
    # 跃迁至真正的内核陷阱分发函数
    jr t1

__restore:
    # a0: 用户空间中的 TrapContext 常量虚拟地址
    # a1: 当前需要恢复的用户空间的页表 token
    # 优先切回用户空间的独立页表
    csrw satp, a1
    sfence.vma
    # 将 TrapContext 地址暂存至 sscratch
    csrw sscratch, a0
    mv sp, a0
    # 开始基于用户空间的 TrapContext 恢复寄存器
    ld t0, 32*8(sp)
    ld t1, 33*8(sp)
    csrw sstatus, t0
    csrw sepc, t1
    ld x1, 1*8(sp)
    ld x3, 3*8(sp)
    .set n, 5
    .rept 27
        LOAD_GP %n
        .set n, n+1
    .endr
    # 彻底释放并恢复回应用的用户栈
    ld sp, 2*8(sp)
    sret
