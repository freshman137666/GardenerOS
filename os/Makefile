.RECIPEPREFIX := >

# Building
TARGET := riscv64gc-unknown-none-elf
MODE := release
KERNEL_ELF := target/$(TARGET)/$(MODE)/os
KERNEL_BIN := $(KERNEL_ELF).bin
DISASM_TMP := target/$(TARGET)/$(MODE)/asm

# BOARD
SBI ?= opensbi
BOOTLOADER := ../bootloader/$(SBI).bin

# KERNEL ENTRY
KERNEL_ENTRY_PA := 0x80200000

# Binutils
OBJDUMP := rust-objdump --arch-name=riscv64
OBJCOPY := rust-objcopy --binary-architecture=riscv64

# Disassembly
DISASM ?= -x

build: $(KERNEL_BIN)

env:
>(rustup target list | grep "riscv64gc-unknown-none-elf (installed)") || rustup target add $(TARGET)
>cargo install cargo-binutils
>rustup component add rust-src
>rustup component add llvm-tools-preview

$(KERNEL_BIN): kernel
>$(OBJCOPY) $(KERNEL_ELF) --strip-all -O binary $@

kernel:
>cargo build --release

clean:
>cargo clean

disasm: kernel
>$(OBJDUMP) $(DISASM) $(KERNEL_ELF) | less

disasm-vim: kernel
>$(OBJDUMP) $(DISASM) $(KERNEL_ELF) > $(DISASM_TMP)
>vim $(DISASM_TMP)
>rm $(DISASM_TMP)

run: build
>qemu-system-riscv64 \
>    -machine virt \
>    -nographic \
>    -bios $(BOOTLOADER) \
>    -device loader,file=$(KERNEL_BIN),addr=$(KERNEL_ENTRY_PA)

.PHONY: build env kernel clean disasm disasm-vim run
