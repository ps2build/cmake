# Old name of ps2-ee-gcc.cmake. Kept so existing projects keep building.
message(DEPRECATION "ps2dev.cmake was renamed to ps2-ee-gcc.cmake. Set CMAKE_TOOLCHAIN_FILE to ps2-ee-gcc.cmake in the same folder.")
include("${CMAKE_CURRENT_LIST_DIR}/ps2-ee-gcc.cmake")
