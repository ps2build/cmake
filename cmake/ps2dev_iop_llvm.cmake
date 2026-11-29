# Old name of ps2-iop-llvm.cmake. Kept so existing projects keep building.
message(DEPRECATION "ps2dev_iop_llvm.cmake was renamed to ps2-iop-llvm.cmake. Set CMAKE_TOOLCHAIN_FILE to ps2-iop-llvm.cmake in the same folder.")
include("${CMAKE_CURRENT_LIST_DIR}/ps2-iop-llvm.cmake")
