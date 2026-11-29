# Old name of ps2-ee-llvm.cmake. Kept so existing projects keep building.
message(DEPRECATION "ps2dev_llvm.cmake was renamed to ps2-ee-llvm.cmake. Set CMAKE_TOOLCHAIN_FILE to ps2-ee-llvm.cmake in the same folder.")
include("${CMAKE_CURRENT_LIST_DIR}/ps2-ee-llvm.cmake")
