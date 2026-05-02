# Assembly Mandelbrot

A small project that renders the Mandelbrot set using a mix of C++ and assembly.

<img width="7114" height="6719" alt="out" src="https://github.com/user-attachments/assets/1e4e6fa5-f2fa-477e-b473-f2d47ba46081" />



## Repository

- Source: main.cpp
- Assembly renderer: render.s
- Build: CMakeLists.txt, Makefile

## Prerequisites

- C++ compiler (MSVC, clang, or gcc)
- CMake (optional)
- make / NMake / MSBuild (depending on your environment)
- An assembler if needed for render.s (commonly nasm or platform assembler)

## Build (recommended, cross-platform)

1. Configure and build with CMake:

```bash
cmake -S . -B build
cmake --build build --config Release
```

2. Run the produced executable (path depends on generator):

```bash
# Example (Unix/MSYS):
./main

# Example (Windows, Visual Studio):
build\\Release\\main.exe
```

## Alternative: Make

```bash
make
# then run ./main
```

## Notes

- `render.s` is written in RISC-V assembly and requires a RISC-V CPU or an emulator (for example, QEMU or Spike). Without RISC-V hardware or emulation, the assembly renderer cannot run.
- Toolchain: install the RISC-V GNU toolchain (for example `riscv64-unknown-elf-*` or `riscv64-linux-gnu-*`). Example assemble step:

```bash
riscv64-unknown-elf-gcc -march=rv64gc -mabi=lp64 -c render.s -o render.o
```

- Cross-linking: link `render.o` with a RISC-V compatible C/C++ runtime or build the whole project for RISC-V. Example (simple cross-link):

```bash
riscv64-unknown-elf-gcc -march=rv64gc -mabi=lp64 main.cpp render.o -o main-riscv
```

- Emulation: run the RISC-V binary under QEMU or Spike (or on native RISC-V hardware):

```bash
# Run user-mode emulation with QEMU (if available):
qemu-riscv64 ./main-riscv

# Or run under Spike with proxy kernel:
spike pk ./main-riscv
```

- On Windows, use WSL2, a Linux VM, or Docker images that provide the RISC-V toolchain and QEMU, or run the code on native RISC-V hardware.
- If you want, I can add CI, a cross-build script, or Windows-specific instructions to automate this.
