# cmake

CMake toolchain files for building PS2 EE and IOP targets against a [ps2build](https://github.com/ps2build/ps2build) SDK install, so an upstream project's own CMake build runs without a `ps2.yaml`.

## Usage

`ps2build update` and [setup-sdk](https://github.com/ps2build/setup-sdk) install these files into `<sdk>/cmake/`, where `<sdk>` is the SDK folder. Each file finds the SDK from its own location. No environment variable is needed.

```sh
cmake -S . -B build -G Ninja -DCMAKE_TOOLCHAIN_FILE=<sdk>/cmake/ps2-ee-gcc.cmake
```

| File | Target | Toolchain |
|---|---|---|
| `ps2-ee-gcc.cmake` | EE | GCC from `<sdk>/toolchain` |
| `ps2-ee-llvm.cmake` | EE | clang and lld from `<sdk>/llvm-toolchain` |
| `ps2-iop-llvm.cmake` | IOP | clang and lld from `<sdk>/llvm-toolchain` |

The GCC file reads packages from `<sdk>/packages`. The LLVM files read `<sdk>/packages-llvm` when it exists and `<sdk>/packages` otherwise.

An EE executable links with the startup code, the linker script and the default libraries (`c`, `m`, `cdvd`, `pthread`, `pthreadglue`, `cglue`, `kernel`). No extra link flags are needed.

The files must stay in `<sdk>/cmake/`. A copy in another folder does not find the SDK. An environment variable does not change the SDK folder.

### IOP modules

Use `ps2-iop-llvm.cmake` as the toolchain file and call `ps2_iop_irx(<target>)` on the executable target to produce the `.irx`. Pass `EXTRA_FLAGS --allow-zero-text` for a module without an export table.

### Variables

| Variable | Description |
|---|---|
| `PS2BUILD_TOOLCHAIN_ROOT` (environment) | Overrides `<sdk>/llvm-toolchain` in the LLVM files |
| `PS2_EE_LINKFILE`, `PS2_IOP_LINKFILE` | Linker script for EE executables and IOP modules |
| `PS2_SDK_ROOT` | Set by the toolchain file to the SDK folder. Read-only |

### Old file names

The old names still work. Each prints a CMake deprecation warning and loads the new file.

| Old name | New name |
|---|---|
| `ps2dev.cmake` | `ps2-ee-gcc.cmake` |
| `ps2dev_llvm.cmake` | `ps2-ee-llvm.cmake` |
| `ps2dev_iop_llvm.cmake` | `ps2-iop-llvm.cmake` |

## License

[CC0 1.0](LICENSE).
